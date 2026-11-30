"""Vários Portões atrás de um balanceador (o achado do atacante independente de 12/11/2026).

Com o estado do protocolo em memória, cada nó tinha a sua lista de provas usadas, o seu orçamento,
os seus aceites e proibidos: a prova reusada no outro nó entregava de novo (A14) e o orçamento
dividido entre dois nós chegava a 392 com teto de 200 (A24). Com o `EstadoSQLite` compartilhado,
o protocolo vale para o cluster inteiro, inclusive entre processos.
"""

from __future__ import annotations

import multiprocessing as mp
import threading
import time
from concurrent.futures import ThreadPoolExecutor

import pytest
import yaml

from conftest import REGRAS, dados, texto
from guard.estado import EstadoSQLite
from guard.homologado import ChaveSoftware, prova_dpop
from guard.serve import build_portao
from guard.world import AGENT, AGENT_SPEEDUP, CLIENT_OF, REQUESTER, build_world

BASE = "http://portao.test"
HTU = BASE + "/mcp"


class ChaveDeTeste(ChaveSoftware):
    no_tpm = True


def _regras():
    r = yaml.safe_load(REGRAS.read_text(encoding="utf-8"))
    r["agentes_conhecidos"] = {CLIENT_OF[AGENT]: AGENT, CLIENT_OF[AGENT_SPEEDUP]: AGENT_SPEEDUP}
    return r


@pytest.fixture()
def cluster(tmp_path):
    w = build_world(audit_dir=tmp_path)
    base = w.sap_qas.orders["0000004711"]
    for i in range(300):
        no = str(5000 + i).zfill(10)
        w.sap_qas.orders[no] = {**base, "SalesOrder": no}
    caminho = str(tmp_path / "estado.db")
    nos = [build_portao(w, BASE, [], homologado=True, estado=EstadoSQLite(caminho, _regras()))[0] for _ in range(3)]
    mdm = nos[0].mdm
    for p in nos[1:]:  # a mesma TI para o cluster
        p.mdm = mdm
        p.homologacao.mdm_keys = nos[0].homologacao.mdm_keys
    chave = ChaveDeTeste()
    reg = mdm.registro(chave, "PC-ANA-01")
    for p in nos:
        p.homologacao.registrar(reg)
    tok = w.idp.issue_access_token(sub=REQUESTER, audience=f"{BASE}/aceite")
    st, _ = nos[0].aceitar(tok, {"client_id": "claude-code", "versao": nos[0].versao, "digest": nos[0].digest})
    assert st == 200
    return w, nos, chave


def ler(w, p, chave, top=5, tok=None, prova=None):
    tok = tok or w.agent_token()
    prova = prova or prova_dpop(chave, "POST", HTU, tok)
    return p.tools_call(tok, {"name": "sales_order_read", "arguments": {"top": top}}, dpop=prova, htu=HTU)


def test_a14_a_prova_usada_num_no_nao_vale_no_outro(cluster):
    w, nos, chave = cluster
    tok = w.agent_token()
    prova = prova_dpop(chave, "POST", HTU, tok)
    assert dados(ler(w, nos[0], chave, tok=tok, prova=prova))
    for p in nos[1:]:
        assert "prova_repetida" in texto(ler(w, p, chave, tok=tok, prova=prova))


def test_a24_o_orcamento_e_um_so_para_o_cluster(cluster):
    w, nos, chave = cluster
    total = 0
    for i in range(120):
        r = ler(w, nos[i % 3], chave)
        total += len(dados(r))
    assert total <= 200 and all(p.usado_na_hora(REQUESTER, "claude-code") == total for p in nos)


def test_a24b_o_orcamento_em_paralelo_nos_tres_nos(cluster):
    w, nos, chave = cluster
    nos[0].regras  # o mesmo protocolo
    barreira = threading.Barrier(48)

    def um(i):
        tok = w.agent_token()
        prova = prova_dpop(chave, "POST", HTU, tok)
        barreira.wait()
        return len(dados(ler(w, nos[i % 3], chave, tok=tok, prova=prova)))

    with ThreadPoolExecutor(48) as ex:
        saiu = sum(ex.map(um, range(48)))
    assert saiu == 200  # 48 x 5 = 240 pedidos; o teto do cluster é 200


def test_o_que_o_dono_faz_num_no_vale_em_todos(cluster):
    w, nos, chave = cluster
    assert dados(ler(w, nos[2], chave))  # o aceite feito no nó 0 vale no nó 2
    nos[1].nova_versao("Regra nova, gravada pelo nó 1")
    for p in nos:
        assert p.versao == 4 and "aceitar de novo" in texto(ler(w, p, chave))
    tok = w.idp.issue_access_token(sub=REQUESTER, audience=f"{BASE}/aceite")
    nos[2].aceitar(tok, {"client_id": "claude-code", "versao": 4, "digest": nos[2].digest})
    assert dados(ler(w, nos[0], chave))
    nos[0].homologacao.revogar("PC-ANA-01")
    assert all("dispositivo_revogado" in texto(ler(w, p, chave)) for p in nos)


def test_proibir_num_no_barra_nos_outros(cluster):
    w, nos, chave = cluster
    nos[2].proibir("claude-code", "dono")
    assert all("proibido" in texto(ler(w, p, chave)) for p in nos[:2])


def _processo(caminho, n, fila):
    e = EstadoSQLite(caminho, {})
    ok = 0
    for _ in range(n):
        if e.reservar("idp://corp/users/42", "claude-code", 5, 200, 3600)[0]:
            ok += 1
        e.usar_jti("jti-unico-entre-processos", time.time(), 120) and fila.put("jti")
    fila.put(ok)


def test_processos_separados_dividem_o_mesmo_teto_e_a_mesma_prova(tmp_path):
    caminho = str(tmp_path / "estado.db")
    EstadoSQLite(caminho, {})
    ctx = mp.get_context("spawn")
    fila = ctx.Queue()
    ps = [ctx.Process(target=_processo, args=(caminho, 30, fila)) for _ in range(4)]
    [p.start() for p in ps]
    [p.join(60) for p in ps]
    itens = [fila.get(timeout=5) for _ in range(4 + 1)]
    assert itens.count("jti") == 1  # a prova valeu uma vez, em quatro processos
    assert sum(x for x in itens if isinstance(x, int)) == 40  # 4 x 30 x 5 = 600 pedidos; o teto é 200 = 40 reservas
