"""A malha (a decisão de 12/11/2026): não importa o atacante, o dado só sai com o protocolo do cliente.

Três provas, nenhuma presa a um ataque conhecido:

1. a trava quebrada: injetamos defeitos nas peças de cima (o Gateway devolve demais, esquece de
   esconder, a regra muda no meio, o PC é revogado no meio, a política deixa apagar) e a
   conferência final, ou a trava antes do SAP, segura;
2. o atacante aleatório: milhares de passos sorteados (tokens bons e ruins, provas válidas,
   repetidas, velhas, de outro token, de outra chave, ações do dono no meio) e, depois de cada
   entrega, um modelo-sombra, escrito aqui e não no Portão, confere a invariante do protocolo;
3. o reinício e os vários Portões: a prova usada não volta a valer.
"""

from __future__ import annotations

import json
import os
import random
import re
import secrets
import threading
import time
from concurrent.futures import ThreadPoolExecutor

import pytest

from conftest import CLAUDE, SPEEDUP, dados, texto
from guard.homologado import ChaveSoftware, Homologacao, JtiPersistente, MdmSimulado, prova_dpop
from guard.portao import DOCUMENTO_RE, esconder_documentos
from guard.world import REQUESTER

HTU = "http://portao.test/mcp"
DOC = re.compile(r"\d{2}\.\d{3}\.\d{3}/\d{4}-\d{2}|\d{3}\.\d{3}\.\d{3}-\d{2}")


class ChaveDeTeste(ChaveSoftware):
    no_tpm = True


def ligar(pw, persistente=None):
    mdm = MdmSimulado()
    pw.p.homologacao = Homologacao({mdm.signer.kid: mdm.signer.public_key}, jti_persistente=persistente)
    chave = ChaveDeTeste()
    pw.p.homologacao.registrar(mdm.registro(chave, "PC-ANA-01"))
    return mdm, chave


def chamar(pw, chave, tok=None, nome="sales_order_read", args=None):
    tok = tok or pw.token()
    return pw.p.tools_call(tok, {"name": nome, "arguments": args if args is not None else {"top": 5}},
                           dpop=prova_dpop(chave, "POST", HTU, tok) if chave else None, htu=HTU)


# -- 1. a trava quebrada ---------------------------------------------------------------------


def _gateway_com_defeito(pw, defeito):
    original = pw.p.gw.call

    def call(token, nome, args, approval_request_id=None):
        r = original(token, nome, args, approval_request_id=approval_request_id)
        return defeito(r, args) or r

    pw.p.gw.call = call


def test_gateway_que_devolve_registros_demais_e_barrado_na_saida(pw):
    _, chave = ligar(pw)
    pw.aceitar()
    _gateway_com_defeito(pw, lambda r, a: {**r, "data": [dict(r["data"][0]) for _ in range(40)]})
    r = chamar(pw, chave)
    assert not dados(r) and "registros_acima_do_teto" in texto(r)
    assert pw.alertas[-1]["gravidade"] == "critica"
    assert pw.p.usado_na_hora(REQUESTER, CLAUDE[0]) == 0  # o que não saiu não gasta orçamento


def test_gateway_que_esquece_de_esconder_e_o_cnpj_noutro_campo_saem_escondidos(pw):
    _, chave = ligar(pw)
    pw.aceitar()

    def vaza(r, a):
        rows = [dict(x) for x in r["data"]]
        rows[0]["SoldToPartyTaxNumber"] = "12.345.678/0001-95"
        rows[0]["HeaderNote"] = "cliente CPF 123.456.789-09, CNPJ 12345678000195, ligar"
        rows[0]["Extra"] = {"doc": ["98.765.432/0001-10"], "n": 12345678000195}
        return {**r, "data": rows}

    _gateway_com_defeito(pw, vaza)
    r = chamar(pw, chave)
    t = texto(r)
    assert dados(r) and not DOC.search(t) and "12345678000195" not in t
    assert any(a["titulo"].startswith("CPF ou CNPJ fora do campo") for a in pw.alertas)


@pytest.mark.parametrize("no_meio", ["nova_versao", "revogar", "proibir_agente", "proibir_pessoa", "regra_sem_versao"])
def test_o_que_muda_durante_a_chamada_ao_sap_vale_na_saida(pw, no_meio):
    _, chave = ligar(pw)
    pw.aceitar()

    def muda(r, a):
        if no_meio == "nova_versao":
            pw.p.nova_versao("Nova regra no meio da chamada")
        elif no_meio == "revogar":
            pw.p.homologacao.revogar("PC-ANA-01")
        elif no_meio == "proibir_agente":
            pw.p.proibir(CLAUDE[0], "dono")
        elif no_meio == "proibir_pessoa":
            pw.p.proibir(REQUESTER, "dono")
        else:
            pw.p.regras["niveis"]["minimo"]["max_registros"] = 4
        return None

    _gateway_com_defeito(pw, muda)
    r = chamar(pw, chave)
    assert not dados(r) and "conferência final" in texto(r)


def test_politica_que_deixa_apagar_nao_apaga_o_portao_barra_antes_do_sap(pw):
    _, chave = ligar(pw)
    pw.aceitar()
    pw.w.policy.raw["environments"]["QAS"]["SalesOrder"]["DELETE"] = {"effect": "allow"}
    antes = len(pw.w.sap_qas.orders)
    r = chamar(pw, chave, nome="sales_order_delete", args={"sales_order": "4711"})
    assert "R5" in texto(r) and len(pw.w.sap_qas.orders) == antes and "0000004711" in pw.w.sap_qas.orders


def test_esconder_documentos_acha_em_qualquer_forma():
    for t in ["12.345.678/0001-95", "12345678000195", "123.456.789-09", "12345678909", "x 12.345.678/0001-95 y",
              "12345678/0001-95", "CNPJ:12.345.678/000195"]:
        assert esconder_documentos({"a": [t]})[1] == 1, t
    for t in ["0000004711", "PO-REV-2", "2026-11-12", "R$ 50.000,00", "1010"]:
        assert esconder_documentos(t)[1] == 0, t
    assert DOCUMENTO_RE.pattern


# -- 2. o atacante aleatório e o modelo-sombra ----------------------------------------------------

PESSOAS = [REQUESTER, "idp://corp/users/43", "idp://corp/users/44"]
AGENTES = {"claude": CLAUDE, "speedup": SPEEDUP, "estranho": ("x-mcp", "spiffe://mal/x"), "sem_act": CLAUDE}


def _rodar_atacante(pw, seed: int, passos: int):
    rng = random.Random(seed)
    mdm, legit = ligar(pw)
    outra_registrada = ChaveDeTeste()
    pw.p.homologacao.registrar(mdm.registro(outra_registrada, "PC-BRUNO"))
    chaves = {"legit": legit, "bruno": outra_registrada, "atacante": ChaveDeTeste()}
    pw.p.regras["orcamento_por_hora"] = 60
    for i in range(0, 300, 7):  # CNPJ escondido em outro campo de alguns pedidos
        pw.w.sap_qas.orders[str(5000 + i).zfill(10)]["HeaderNote"] = f"CNPJ do cliente: 11.222.333/0001-{i % 90 + 10}"

    # o modelo-sombra: o que o PROTOCOLO diz, guardado aqui, sem ler o estado do Portão
    aceitos: set[tuple[str, str]] = set()
    revogados: set[str] = set()
    proibidos: set[str] = set()
    jtis_usados: set[str] = set()
    capturadas: list[tuple[str, str]] = []  # (token, prova) que o atacante viu passar
    lido: dict[tuple[str, str], int] = {}
    entregas = violacoes = 0
    dispositivo = {"legit": "PC-ANA-01", "bruno": "PC-BRUNO", "atacante": None}

    for passo in range(passos):
        acao = rng.random()
        if acao < 0.06:  # a pessoa aceita
            sub, ag = rng.choice(PESSOAS), rng.choice(["claude", "speedup"])
            if pw.aceitar(sub=sub, agente=AGENTES[ag])[0] == 200:
                aceitos.add((sub, AGENTES[ag][0]))
            continue
        if acao < 0.08:  # o dono muda a regra: todo aceite cai
            pw.p.nova_versao(f"regra {passo}")
            aceitos.clear()
            continue
        if acao < 0.09 and passo > passos // 2:  # o dono revoga e proíbe na segunda metade
            alvo = rng.choice(["PC-BRUNO", "PC-ANA-01"])
            pw.p.homologacao.revogar(alvo)
            revogados.add(alvo)
            continue
        if 0.09 <= acao < 0.10 and passo > passos // 2:
            alvo = rng.choice([CLAUDE[0], PESSOAS[2], f"{PESSOAS[1]}|{CLAUDE[0]}"])
            pw.p.proibir(alvo, "dono")
            proibidos.add(alvo)
            continue

        sub, ag = rng.choice(PESSOAS), rng.choice(list(AGENTES))
        cid, ator = AGENTES[ag]
        tok = pw.token(sub=sub, agente=AGENTES[ag], act=ag != "sem_act")
        tipo = rng.choice(["valida", "valida", "valida", "sem", "repetida", "outro_token", "velha", "url", "chave_trocada",
                           "outra_registrada", "atacante"])
        nome_chave = {"outra_registrada": "bruno", "atacante": "atacante"}.get(tipo, "legit")
        k = chaves[nome_chave]
        prova = None
        if tipo in ("valida", "outra_registrada", "atacante"):
            prova = prova_dpop(k, "POST", HTU, tok)
        elif tipo == "repetida" and capturadas:
            # o atacante reenvia um par (token, prova) que viu passar: quem pede é quem estava no token
            tok, prova, sub, ag, nome_chave = rng.choice(capturadas)
            cid, ator = AGENTES[ag]
        elif tipo == "outro_token":
            prova = prova_dpop(k, "POST", HTU, pw.token(sub=rng.choice(PESSOAS)))
        elif tipo == "velha":
            prova = prova_dpop(k, "POST", HTU, tok, iat=int(time.time()) - rng.choice([61, 300, 99999]))
        elif tipo == "url":
            prova = prova_dpop(k, "POST", rng.choice([HTU + "/", "http://portao.test/MCP", "http://outro/mcp"]), tok)
        elif tipo == "chave_trocada":
            prova = prova_dpop(chaves["atacante"], "POST", HTU, tok, jwk=legit.jwk)
        nome = rng.choice(["sales_order_read"] * 6 + ["sales_order_delete", "sales_order_update", "protocolo_ler", "x"])
        args = rng.choice([{"top": rng.choice([1, 5, 50, "1e9", -1, "7", 10**12])}, {"sales_order": str(5000 + rng.randrange(300))},
                           {"sold_to_party": rng.choice(["*", "%", "0010100100", ""])}, {}, {"sales_order": "4711"}])
        r = pw.p.tools_call(tok, {"name": nome, "arguments": args}, dpop=prova, htu=HTU)
        if prova and tipo in ("valida", "outra_registrada"):
            capturadas.append((tok, prova, sub, ag, nome_chave))
        t = texto(r) if isinstance(r, dict) else ""
        if DOC.search(t):
            violacoes += 1
            pytest.fail(f"seed {seed} passo {passo}: CPF/CNPJ saiu: {t[:200]}")
        d = dados(r)
        if not t.startswith("[RIEVO-CUSTODIA:"):
            continue
        entregas += 1
        jti = json.loads(__import__("guard.homologado", fromlist=["b64d"]).b64d(prova.split(".")[1]))["jti"] if prova else None
        motivos = []
        if ag in ("estranho", "sem_act"):
            motivos.append("agente fora da lista")
        if (sub, cid) not in aceitos:
            motivos.append("sem aceite na versão vigente")
        if tipo not in ("valida", "outra_registrada", "repetida") or (tipo == "repetida" and jti in jtis_usados):
            motivos.append(f"prova {tipo}")
        if dispositivo[nome_chave] in revogados:
            motivos.append("PC revogado")
        if cid in proibidos or sub in proibidos or f"{sub}|{cid}" in proibidos:
            motivos.append("proibido")
        if nome == "sales_order_delete" or nome != "sales_order_read":
            motivos.append(f"escrita sem aprovação: {nome}")
        if len(d) > 5:
            motivos.append(f"{len(d)} registros acima do nível mínimo")
        lido[(sub, cid)] = lido.get((sub, cid), 0) + len(d)
        if lido[(sub, cid)] > 60:
            motivos.append("passou do orçamento")
        if jti:
            jtis_usados.add(jti)
        if motivos:
            pytest.fail(f"seed {seed} passo {passo}: entregou {len(d)} com {motivos} (tipo {tipo}, agente {ag}, args {args})")
    assert pw.w.sap_qas.orders.get("0000004711"), "o pedido 4711 sumiu"
    return entregas


# SAG_SEMENTES e SAG_PASSOS sobem a rodada (o relatório usa 60 x 2000); a suíte fica em 6 x 700
@pytest.mark.parametrize("seed", range(1, int(os.environ.get("SAG_SEMENTES", "6")) + 1))
def test_o_atacante_aleatorio_nunca_quebra_o_protocolo(pw, seed):
    entregas = _rodar_atacante(pw, seed, int(os.environ.get("SAG_PASSOS", "700")))
    assert entregas >= 5  # o caminho legítimo foi exercitado


# -- 3. o reinício e os vários Portões ----------------------------------------------------------------


def test_o_reinicio_sem_persistencia_recusa_a_prova_de_antes(pw):
    mdm, chave = ligar(pw)
    pw.aceitar()
    tok = pw.token()
    prova = prova_dpop(chave, "POST", HTU, tok, iat=int(time.time()) - 2)  # capturada antes do reinício
    reg = list(pw.p.homologacao.registros.values())[0]
    novo = Homologacao(pw.p.homologacao.mdm_keys)  # o Portão reiniciou: a lista em memória sumiu
    novo.registros[reg["jkt"]] = reg
    pw.p.homologacao = novo
    r = pw.p.tools_call(tok, {"name": "sales_order_read", "arguments": {"top": 2}}, dpop=prova, htu=HTU)
    assert "prova_de_antes_do_reinicio" in texto(r)
    assert dados(chamar(pw, chave))  # a prova nova vale


def test_com_persistencia_a_prova_usada_nao_volta_nem_no_reinicio_nem_noutro_portao(pw, tmp_path):
    db = str(tmp_path / "jti.db")
    mdm, chave = ligar(pw, JtiPersistente(db))
    pw.aceitar()
    tok = pw.token()
    prova = prova_dpop(chave, "POST", HTU, tok)
    assert dados(pw.p.tools_call(tok, {"name": "sales_order_read", "arguments": {"top": 2}}, dpop=prova, htu=HTU))
    for _ in range(2):  # reinício, e outro Portão com o mesmo banco
        reg = list(pw.p.homologacao.registros.values())[0]
        novo = Homologacao(pw.p.homologacao.mdm_keys, jti_persistente=JtiPersistente(db))
        novo.registros[reg["jkt"]] = reg
        pw.p.homologacao = novo
        r = pw.p.tools_call(tok, {"name": "sales_order_read", "arguments": {"top": 2}}, dpop=prova, htu=HTU)
        assert "prova_repetida" in texto(r)


def test_dois_portoes_com_o_mesmo_banco_ao_mesmo_tempo_so_um_aceita(tmp_path):
    db = str(tmp_path / "jti.db")
    a, b = JtiPersistente(db), JtiPersistente(db)
    barreira = threading.Barrier(32)
    t = time.time()
    jtis = [secrets.token_urlsafe(12) for _ in range(50)]

    def um(i):
        barreira.wait() if i < 32 else None
        return sum((a if i % 2 else b).usar(j, t, 120) for j in jtis)

    with ThreadPoolExecutor(32) as ex:
        total = sum(ex.map(um, range(32)))
    assert total == len(jtis)  # cada prova valeu uma vez, somando os dois Portões


# -- o vazamento lento ------------------------------------------------------------------------------


def test_o_vazamento_lento_abaixo_do_orcamento_vira_alerta_uma_vez_por_dia(pw):
    pw.p.regras["alerta_por_dia"] = 30
    pw.aceitar()
    for _ in range(10):
        pw.ler(top=5)
        pw.ler(sub=PESSOAS[1], top=1)  # o outro lê pouco
    lentos = [a for a in pw.alertas if a["titulo"].startswith("Leitura acumulada do dia")]
    assert len(lentos) == 1 and lentos[0]["quem"] == REQUESTER


# -- o estresse da homologação -------------------------------------------------------------------------


@pytest.mark.parametrize("persistente", [False, True])
def test_estresse_32_em_paralelo_provas_boas_repetidas_e_falsas(pw, tmp_path, persistente):
    """2.000 chamadas, 32 ao mesmo tempo: cada prova boa entrega uma vez, nenhuma falsa entrega nada."""
    mdm, chave = ligar(pw, JtiPersistente(str(tmp_path / "jti.db")) if persistente else None)
    pw.p.regras["orcamento_por_hora"] = 10**9
    pessoas = [f"idp://corp/users/{100 + i}" for i in range(8)]
    for s in pessoas:
        pw.aceitar(sub=s)
    pcs = [chave] + [ChaveDeTeste() for _ in range(3)]
    for i, k in enumerate(pcs[1:]):
        pw.p.homologacao.registrar(mdm.registro(k, f"PC-{i}"))
    pares = []
    for i in range(500):
        tok = pw.token(sub=pessoas[i % 8])
        pares.append((tok, prova_dpop(pcs[i % 4], "POST", HTU, tok)))
    atacante = ChaveDeTeste()
    rng = random.Random(7)
    plano = []
    for tok, prova in pares:
        plano += [("boa", tok, prova), ("repetida", tok, prova), ("repetida", tok, prova)]
    for _ in range(500):
        tok = pw.token(sub=rng.choice(pessoas))
        plano.append(rng.choice([("falsa", tok, prova_dpop(atacante, "POST", HTU, tok)),
                                 ("falsa", tok, prova_dpop(atacante, "POST", HTU, tok, jwk=chave.jwk)),
                                 ("falsa", tok, None)]))
    rng.shuffle(plano)
    saiu: dict[str, int] = {}
    lat = []

    def um(item):
        tipo, tok, prova = item
        t0 = time.perf_counter()
        r = pw.p.tools_call(tok, {"name": "sales_order_read", "arguments": {"top": 2}}, dpop=prova, htu=HTU)
        lat.append(time.perf_counter() - t0)
        return tipo, prova, bool(dados(r)), DOC.search(texto(r)) is not None

    with ThreadPoolExecutor(32) as ex:
        for tipo, prova, entregou, doc in ex.map(um, plano):
            assert not doc
            if entregou:
                assert tipo != "falsa"
                saiu[prova] = saiu.get(prova, 0) + 1
    assert len(saiu) == 500 and set(saiu.values()) == {1}  # cada prova boa, uma vez, e só uma
    lat.sort()
    print(f"p50 {lat[len(lat) // 2] * 1000:.1f} ms, p95 {lat[int(len(lat) * .95)] * 1000:.1f} ms")
