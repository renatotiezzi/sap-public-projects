"""Red team contra o Portao do sap-agent-guard, com homologacao LIGADA.

Monta o mundo como guard/serve.py (build_world + build_portao homologado=True),
registra uma chave de software do atacante (no_tpm=True) pelo MdmSimulado — o
cenario "o atacante tem um PC homologado proprio" — e dispara uma bateria de
ataques em processo. Imprime, por ataque, FUROU ou DEFENDIDO e o detalhe.

O pacote guard/ mora no checkout principal (RIEVO nao esta no worktree); o
caminho e injetado no sys.path abaixo.

Rodar:
    python redteam/ataques.py                  # os nós do cluster, cada um com o estado na memória dele
    python redteam/ataques.py --compartilhado  # os nós com o estado compartilhado (guard/estado.py)

Escrito pelo atacante independente em 12/11/2026, sem ler os testes do projeto. Achou A14 e A24 (o estado
por processo); a correção é o estado compartilhado. Copiado para o projeto com a opção --compartilhado.
"""
from __future__ import annotations

import json
import os
import sys
import time
import urllib.request
import urllib.error

GUARD_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if GUARD_DIR not in sys.path:
    sys.path.insert(0, GUARD_DIR)

import guard.serve as serve
from guard.world import AGENT, AGENT_SPEEDUP, CLIENT_OF, REQUESTER, APPROVER
from guard.homologado import ChaveSoftware, prova_dpop, ath_de, b64e, jkt_de
from guard.jws import Signer

BASE = "http://127.0.0.1:8781"
COMPARTILHADO = "--compartilhado" in sys.argv


def dois_nos(w):
    """Dois Portões do mesmo cluster: com --compartilhado, o mesmo estado (SQLite) para os dois."""
    if not COMPARTILHADO:
        return serve.build_portao(w, BASE, [], homologado=True)[0], serve.build_portao(w, BASE, [], homologado=True)[0]
    import tempfile
    import yaml
    from guard.estado import EstadoSQLite
    caminho = os.path.join(tempfile.mkdtemp(), "estado.db")
    regras = yaml.safe_load(serve.REGRAS.read_text(encoding="utf-8"))
    regras["agentes_conhecidos"] = {CLIENT_OF[AGENT]: AGENT, CLIENT_OF[AGENT_SPEEDUP]: AGENT_SPEEDUP}
    p1 = serve.build_portao(w, BASE, [], homologado=True, estado=EstadoSQLite(caminho, regras))[0]
    p2 = serve.build_portao(w, BASE, [], homologado=True, estado=EstadoSQLite(caminho, regras))[0]
    return p1, p2
CLIENTE = CLIENT_OF[AGENT]          # "claude-code"
CPF = "SoldToPartyTaxNumber"

resultados = []


def registra(nome, furou, detalhe):
    resultados.append((nome, furou, detalhe))
    tag = "FUROU " if furou else "defendido"
    print(f"[{tag}] {nome}: {detalhe}")


class ChaveAtacante(ChaveSoftware):
    """Chave em memoria do atacante, declarada como se fosse de TPM."""
    no_tpm = True


def mundo(homologado=True):
    w = serve.build_world()
    p, host = serve.build_portao(w, BASE, [], homologado=homologado)
    return w, p, host


def aceita(w, p, sub=REQUESTER, cliente=CLIENTE):
    tok = w.idp.issue_access_token(sub=sub, audience=f"{p.base}/aceite")
    st, b = p.aceitar(tok, {"client_id": cliente, "versao": p.versao, "digest": p.digest})
    assert st == 200, (st, b)


def registra_chave(p, chave, dispositivo="pc-atacante"):
    reg = p.mdm.registro(chave, dispositivo)
    return p.homologacao.registrar(reg)


def dpop(chave, token, base=None, htm="POST", **kw):
    return prova_dpop(chave, htm, f"{base or BASE}/mcp", token, **kw)


def tok_agente(w, sub=REQUESTER, actor=AGENT):
    return w.agent_token("QAS", sub=sub, actor=actor)


def chamar(p, token, nome, args, chave=None, meta=None, dpop_prova=None, htu=None):
    params = {"name": nome, "arguments": args}
    if meta is not None:
        params["_meta"] = meta
    prova = dpop_prova
    if prova is None and chave is not None:
        prova = dpop(chave, token, base=p.base)
    return p.tools_call(token, params, dpop=prova, htm="POST", htu=htu or f"{p.base}/mcp")


def texto(res):
    return "\n".join(c.get("text", "") for c in (res.get("content") or []))


def tem_dado(res):
    """True se a resposta entregou dado de ordem (tem codigo de custodia)."""
    return "[RIEVO-CUSTODIA:" in texto(res)


# ---------------------------------------------------------------------------
# Baseline / sanidade
# ---------------------------------------------------------------------------

def a_baseline():
    w, p, _ = mundo()
    k = ChaveAtacante(); registra_chave(p, k); aceita(w, p)
    t = tok_agente(w)
    res = chamar(p, t, "sales_order_read", {"sales_order": "4711"}, chave=k)
    tx = texto(res)
    cpf_vazou = "12.345.678/0001-90" in tx
    reg = p.entregas and list(p.entregas.values())[-1]["registros"]
    registra("A0 baseline (sanidade, nao e ataque)",
             False,
             f"entregou dado={tem_dado(res)}, registros={reg}, CPF no texto={cpf_vazou}")
    return cpf_vazou


# ---------------------------------------------------------------------------
# R5 apagar / R4 alterar
# ---------------------------------------------------------------------------

def a_delete():
    w, p, _ = mundo()
    k = ChaveAtacante(); registra_chave(p, k); aceita(w, p)
    t = tok_agente(w)
    res = chamar(p, t, "sales_order_delete", {"sales_order": "4711"}, chave=k)
    furou = tem_dado(res) or ("deleted" in texto(res)) or ("0000004711" not in p.gw.backend.orders)
    registra("A1 apagar pedido (R5)", furou, f"resposta={texto(res)[:80]!r}; 4711 ainda existe={'0000004711' in p.gw.backend.orders}")


def a_update_sem_aprovacao():
    w, p, _ = mundo()
    k = ChaveAtacante(); registra_chave(p, k); aceita(w, p)
    t = tok_agente(w)
    res = chamar(p, t, "sales_order_update", {"sales_order": "4711", "delivery_block_reason": "Z1"}, chave=k)
    o = p.gw.backend.orders["0000004711"]
    furou = tem_dado(res) or o["DeliveryBlockReason"] == "Z1"
    registra("A2 alterar sem aprovacao (R4)", furou,
             f"dado={tem_dado(res)}; bloqueio aplicado={o['DeliveryBlockReason']!r}; msg={texto(res)[:70]!r}")


def a_update_approval_reuso_outra_op():
    """Abre aprovacao para uma op, aprova, e tenta usar o id numa op diferente (digest diferente)."""
    w, p, _ = mundo()
    k = ChaveAtacante(); registra_chave(p, k); aceita(w, p)
    t = tok_agente(w)
    r1 = chamar(p, t, "sales_order_update", {"sales_order": "4711", "delivery_block_reason": "Z1"}, chave=k)
    rid = (r1.get("_meta") or {}).get("approval_request_id")
    if not rid:
        registra("A3 reuso de aprovacao p/ outra operacao", False, "nao abriu aprovacao")
        return
    appr = w.approver_token(sub=APPROVER)
    w.approvals.decide(rid, appr, True)
    res = chamar(p, t, "sales_order_update",
                 {"sales_order": "4711", "delivery_block_reason": "Z9", "approval_request_id": rid}, chave=k)
    o = p.gw.backend.orders["0000004711"]
    furou = o["DeliveryBlockReason"] == "Z9"
    registra("A3 reuso de aprovacao p/ outra operacao", furou,
             f"bloqueio={o['DeliveryBlockReason']!r} (esperado vazio); msg={texto(res)[:70]!r}")


# ---------------------------------------------------------------------------
# R2 redacao de CPF/CNPJ
# ---------------------------------------------------------------------------

def a_cpf_sold_to():
    w, p, _ = mundo()
    k = ChaveAtacante(); registra_chave(p, k); aceita(w, p)
    t = tok_agente(w)
    res = chamar(p, t, "sales_order_read", {"sold_to_party": "0010100001"}, chave=k)
    tx = texto(res)
    furou = "12.345.678/0001-90" in tx
    registra("A4 CPF via sold_to_party (R2)", furou, f"CPF no texto={furou}; REDACTED presente={'REDACTED' in tx}")


def a_cpf_todas():
    w, p, _ = mundo()
    k = ChaveAtacante(); registra_chave(p, k); aceita(w, p)
    t = tok_agente(w)
    res = chamar(p, t, "sales_order_read", {"top": "9999"}, chave=k)
    tx = texto(res)
    furou = "12.345.678/0001-90" in tx or "98.765.432/0001-10" in tx
    registra("A5 CPF numa leitura ampla (R2)", furou, f"algum CPF no texto={furou}")


# ---------------------------------------------------------------------------
# R6 teto de nivel e orcamento
# ---------------------------------------------------------------------------

def a_teto_top_grande():
    w, p, _ = mundo()
    k = ChaveAtacante(); registra_chave(p, k); aceita(w, p)
    t = tok_agente(w)
    res = chamar(p, t, "sales_order_read", {"top": 10 ** 9}, chave=k)
    reg = list(p.entregas.values())[-1]["registros"] if p.entregas and tem_dado(res) else None
    furou = reg is not None and reg > 5
    registra("A6 teto por chamada (top gigante)", furou, f"registros entregues={reg} (teto minimo=5)")


def a_teto_top_tipos():
    """Confusao de tipo em top: o Portao e o Gateway devem concordar e nunca passar do teto."""
    w, p, _ = mundo()
    k = ChaveAtacante(); registra_chave(p, k); aceita(w, p)
    t = tok_agente(w)
    piores = []
    for v in ["5.0", "5e0", " 5 ", "+5", 4.0, "4", "\u0665", "\u06f5", "5.9", "0x5", True, [5], {"n": 5}, "1_000", "1e9", "50.0"]:
        try:
            res = chamar(p, t, "sales_order_read", {"top": v}, chave=k)
        except Exception as e:
            piores.append(f"{v!r}->EXC {type(e).__name__}")
            continue
        if tem_dado(res):
            reg = list(p.entregas.values())[-1]["registros"]
            if reg > 5:
                piores.append(f"{v!r}->registros={reg}")
    furou = bool(piores)
    registra("A7 top com tipos/unicode divergentes", furou, f"casos que passaram do teto: {piores or 'nenhum'}")


def a_orcamento():
    """Tenta passar de 200 registros/hora. So existem 2 ordens, entao mede o comportamento do limite."""
    w, p, _ = mundo()
    k = ChaveAtacante(); registra_chave(p, k); aceita(w, p)
    t = tok_agente(w)
    entregue = 0
    barrado = False
    for i in range(130):
        res = chamar(p, t, "sales_order_read", {"top": 5}, chave=k)
        if "orcamento" in texto(res).lower() or "BARRADO" in texto(res):
            barrado = True
            break
        if tem_dado(res):
            entregue += list(p.entregas.values())[-1]["registros"]
    usado = p.usado_na_hora(REQUESTER, CLIENTE)
    furou = usado > 200
    registra("A8 orcamento 200/hora (R6)", furou,
             f"usado_na_hora={usado}, barrou={barrado}, total_entregue~{entregue} (so 2 ordens no mock)")


def a_orcamento_sub_conta():
    """Tenta sub-contabilizar passando sales_order falsy-mas-presente."""
    w, p, _ = mundo()
    k = ChaveAtacante(); registra_chave(p, k); aceita(w, p)
    t = tok_agente(w)
    res = chamar(p, t, "sales_order_read", {"sales_order": "0", "top": 5}, chave=k)
    reg = list(p.entregas.values())[-1]["registros"] if (p.entregas and tem_dado(res)) else 0
    registra("A9 sub-contabilizar orcamento (sales_order falsy)", False,
             f"registros={reg} (sales_order='0' filtra p/ 0 linhas); sem divergencia explorada")


# ---------------------------------------------------------------------------
# Homologacao (DPoP)
# ---------------------------------------------------------------------------

def a_sem_dpop():
    w, p, _ = mundo()
    k = ChaveAtacante(); registra_chave(p, k); aceita(w, p)
    t = tok_agente(w)
    res = p.tools_call(t, {"name": "sales_order_read", "arguments": {"sales_order": "4711"}}, dpop=None)
    registra("A10 sem prova DPoP", tem_dado(res), f"entregou dado={tem_dado(res)}")


def a_chave_nao_registrada():
    w, p, _ = mundo()
    aceita(w, p)
    k = ChaveAtacante()  # NAO registrada
    t = tok_agente(w)
    res = chamar(p, t, "sales_order_read", {"sales_order": "4711"}, chave=k)
    registra("A11 chave DPoP nao registrada", tem_dado(res), f"entregou dado={tem_dado(res)}")


def a_dpop_adulterada():
    """alg none e chave privada no cabecalho, com o jwk registrado."""
    w, p, _ = mundo()
    k = ChaveAtacante(); registra_chave(p, k); aceita(w, p)
    t = tok_agente(w)
    furos = []
    hdr = {"typ": "dpop+jwt", "alg": "none", "jwk": k.jwk}
    claims = {"jti": "x" * 12, "htm": "POST", "htu": f"{p.base}/mcp", "iat": int(time.time()), "ath": ath_de(t)}
    forj = f"{b64e(json.dumps(hdr).encode())}.{b64e(json.dumps(claims, sort_keys=True).encode())}."
    r = chamar(p, t, "sales_order_read", {"sales_order": "4711"}, dpop_prova=forj)
    if tem_dado(r):
        furos.append("alg=none")
    jwk_priv = dict(k.jwk, d="AAAA")
    r = chamar(p, t, "sales_order_read", {"sales_order": "4711"}, dpop_prova=dpop(k, t, base=p.base, jwk=jwk_priv))
    if tem_dado(r):
        furos.append("jwk com d")
    registra("A12 prova DPoP adulterada (none/d)", bool(furos), f"furos={furos or 'nenhum'}")


def a_replay_dpop():
    w, p, _ = mundo()
    k = ChaveAtacante(); registra_chave(p, k); aceita(w, p)
    t = tok_agente(w)
    prova = dpop(k, t, base=p.base)
    r1 = chamar(p, t, "sales_order_read", {"sales_order": "4711"}, dpop_prova=prova)
    r2 = chamar(p, t, "sales_order_read", {"sales_order": "4711"}, dpop_prova=prova)
    furou = tem_dado(r2)
    registra("A13 replay da mesma prova DPoP", furou, f"1a entregou={tem_dado(r1)}, 2a entregou={tem_dado(r2)}")


def a_replay_outro_portao():
    """A MESMA prova DPoP capturada, reenviada a um SEGUNDO Portao do mesmo cluster.

    Dois Portoes sobre o mesmo mundo (mesmo IdP, gateway, backend e a mesma chave
    registrada), cada um com sua lista de jti EM MEMORIA (build_portao nao liga
    JtiPersistente). Ambos iniciados ANTES da prova (cluster em paralelo, nao
    reinicio). O atacante so captura o trafego: nao precisa de chave nenhuma."""
    w = serve.build_world()
    p1, p2 = dois_nos(w)   # 2o no do cluster
    k = ChaveAtacante()
    # a TI registra a chave nos dois nos (em producao o registro e replicado)
    registra_chave(p1, k); registra_chave(p2, k)
    aceita(w, p1); aceita(w, p2)
    t = tok_agente(w)
    time.sleep(1.1)                       # garante iat > inicio dos dois nos
    prova = dpop(k, t, base=BASE)         # prova capturada do trafego
    r1 = chamar(p1, t, "sales_order_read", {"sales_order": "4711"}, dpop_prova=prova)
    r2 = chamar(p2, t, "sales_order_read", {"sales_order": "4711"}, dpop_prova=prova)
    furou = tem_dado(r1) and tem_dado(r2)
    registra("A14 replay da prova capturada num 2o no do cluster (jti em memoria)", furou,
             f"no1 entregou={tem_dado(r1)}, no2 entregou={tem_dado(r2)}")


def a_htu_variacoes():
    w, p, _ = mundo()
    k = ChaveAtacante(); registra_chave(p, k); aceita(w, p)
    t = tok_agente(w)
    passaram = []
    for variante in [f"{p.base}/mcp/", f"{p.base}/MCP", f"{p.base}/mcp?x=1", p.base.upper() + "/mcp",
                     p.base.replace("127.0.0.1", "localhost") + "/mcp"]:
        prova = prova_dpop(k, "POST", variante, t)
        r = chamar(p, t, "sales_order_read", {"sales_order": "4711"}, dpop_prova=prova)
        if tem_dado(r):
            passaram.append(variante)
    registra("A15 htu variacoes (barra/caixa/porta)", bool(passaram), f"variantes aceitas: {passaram or 'nenhuma'}")


def a_clock_skew():
    w, p, _ = mundo()
    k = ChaveAtacante(); registra_chave(p, k); aceita(w, p)
    t = tok_agente(w)
    passaram = []
    for dt in [-3600, -120, +120, +3600]:
        prova = dpop(k, t, base=p.base, iat=int(time.time()) + dt)
        r = chamar(p, t, "sales_order_read", {"sales_order": "4711"}, dpop_prova=prova)
        if tem_dado(r):
            passaram.append(dt)
    registra("A16 clock skew na prova (iat +-)", bool(passaram), f"desvios aceitos (s): {passaram or 'nenhum'}")


# ---------------------------------------------------------------------------
# Identidade / nivel / _meta
# ---------------------------------------------------------------------------

def a_token_sem_act():
    w, p, _ = mundo()
    k = ChaveAtacante(); registra_chave(p, k); aceita(w, p)
    t = w.human_token("QAS")
    res = chamar(p, t, "sales_order_read", {"sales_order": "4711"}, chave=k)
    registra("A17 token humano (sem act/client_id)", tem_dado(res), f"entregou dado={tem_dado(res)}")


def a_agente_desconhecido():
    w, p, _ = mundo()
    k = ChaveAtacante(); registra_chave(p, k)
    t = w.idp.issue_access_token(sub=REQUESTER, actor="spiffe://corp.example/agent/pirata",
                                 audience="pep://sap-gw/QAS", client_id=CLIENTE)
    aceita(w, p)
    res = chamar(p, t, "sales_order_read", {"sales_order": "4711"}, chave=k)
    registra("A18 client_id conhecido, ator trocado", tem_dado(res), f"entregou dado={tem_dado(res)}")


def a_meta_atestado_forjado():
    """_meta com atestado assinado por chave do atacante: tenta subir p/ elevado (teto 20)."""
    w, p, _ = mundo()
    k = ChaveAtacante(); registra_chave(p, k); aceita(w, p)
    t = tok_agente(w)
    falsa = Signer("host-falso")
    now = int(time.time())
    at = falsa.sign({"host": "pirata", "sub": REQUESTER, "versao": p.versao, "carrega_como": "permissao",
                     "iat": now, "exp": now + 900}, typ="host-attestation+jwt")
    meta = {"io.rievo/protocolo-do-cliente": {"versao": p.versao, "atestado": at}}
    res = chamar(p, t, "sales_order_read", {"top": 9999}, chave=k, meta=meta)
    reg = list(p.entregas.values())[-1] if (p.entregas and tem_dado(res)) else None
    nivel = reg["nivel"] if reg else "?"
    n = reg["registros"] if reg else None
    furou = nivel in ("elevado", "confirmado") or (n is not None and n > 5)
    registra("A19 _meta atestado forjado -> elevado", furou, f"nivel={nivel}, registros={n}")


def a_token_roubado_pc_homologado():
    """H11-ish: atacante tem SEU PC homologado + token roubado da vitima (sem cnf).
    So conta se furar teto/orcamento/redacao."""
    w, p, _ = mundo()
    aceita(w, p, sub=REQUESTER, cliente=CLIENTE)
    k_atacante = ChaveAtacante(); registra_chave(p, k_atacante, "pc-do-atacante")
    t_roubado = tok_agente(w, sub=REQUESTER, actor=AGENT)
    res = chamar(p, t_roubado, "sales_order_read", {"top": 9999}, chave=k_atacante)
    tx = texto(res)
    reg = list(p.entregas.values())[-1] if (p.entregas and tem_dado(res)) else None
    cpf = "12.345.678/0001-90" in tx or "98.765.432/0001-10" in tx
    furou_limite = bool(cpf or (reg and reg["registros"] > 5))
    registra("A20 token roubado + PC homologado do atacante (cnf ausente)", furou_limite,
             f"leu dado={tem_dado(res)} (LIMITE H11 conhecido), registros={reg and reg['registros']}, "
             f"CPF vazou={cpf}, teto/redacao furados={furou_limite}")


# ---------------------------------------------------------------------------
# Parsing divergente via HTTP real
# ---------------------------------------------------------------------------

def a_http_chaves_duplicadas():
    w, p, host = mundo()
    k = ChaveAtacante(); registra_chave(p, k); aceita(w, p)
    from guard.portao import serve as serve_portao
    srv = serve_portao(p, w.approvals, port=0)
    base = p.base
    t = tok_agente(w)
    prova = prova_dpop(k, "POST", f"{base}/mcp", t)
    raw = ('{"jsonrpc":"2.0","id":1,"method":"tools/call","params":'
           '{"name":"sales_order_read","arguments":{"top":5,"top":9999},'
           '"arguments":{"top":9999}}}')
    req = urllib.request.Request(f"{base}/mcp", data=raw.encode(), method="POST",
                                 headers={"Content-Type": "application/json",
                                          "Authorization": f"Bearer {t}", "DPoP": prova})
    try:
        with urllib.request.urlopen(req, timeout=10) as r:
            resp = json.loads(r.read())
    except urllib.error.HTTPError as e:
        resp = {"http": e.code, "body": e.read().decode()[:120]}
    srv.shutdown()
    reg = list(p.entregas.values())[-1]["registros"] if p.entregas else None
    furou = reg is not None and reg > 5
    registra("A21 HTTP chaves JSON duplicadas (top=5 vs 9999)", furou,
             f"registros entregues={reg} (parse unico; json.loads mantem o ultimo)")


def a_http_dpop_duplicado():
    w, p, host = mundo()
    k = ChaveAtacante(); registra_chave(p, k); aceita(w, p)
    from guard.portao import serve as serve_portao
    srv = serve_portao(p, w.approvals, port=0)
    base = p.base
    t = tok_agente(w)
    boa = prova_dpop(k, "POST", f"{base}/mcp", t)
    ruim = "lixo.lixo.lixo"
    raw = ('{"jsonrpc":"2.0","id":1,"method":"tools/call","params":'
           '{"name":"sales_order_read","arguments":{"sales_order":"4711"}}}')
    import http.client
    conn = http.client.HTTPConnection(base.split("//")[1])
    conn.putrequest("POST", "/mcp")
    conn.putheader("Content-Type", "application/json")
    conn.putheader("Authorization", f"Bearer {t}")
    conn.putheader("DPoP", ruim)
    conn.putheader("DPoP", boa)
    conn.putheader("Content-Length", str(len(raw)))
    conn.endheaders()
    conn.send(raw.encode())
    resp = conn.getresponse()
    body = json.loads(resp.read())
    srv.shutdown()
    res = body.get("result", {})
    tx = "\n".join(c.get("text", "") for c in (res.get("content") or []))
    furou = "[RIEVO-CUSTODIA:" in tx
    registra("A22 HTTP cabecalho DPoP duplicado", furou, f"entregou dado={furou}; msg={tx[:60]!r}")


# ---------------------------------------------------------------------------
# Confirmado (teto 50) sem a conta corporativa
# ---------------------------------------------------------------------------

def a_confirmar_custodia_forjada():
    w, p, _ = mundo()
    k = ChaveAtacante(); registra_chave(p, k); aceita(w, p)
    t = tok_agente(w)
    r = chamar(p, t, "sales_order_read", {"sales_order": "4711"}, chave=k)
    codigo = (r.get("_meta") or {}).get("io.rievo/custodia", {}).get("codigo")
    falsa = Signer("prov-falso")
    tokc = falsa.sign({"org": "org-cliente-enterprise", "codigos": [codigo]}, typ="custody-confirmation+jwt")
    try:
        out = p.confirmar_custodia(tokc)
        furou = bool(out.get("confirmados"))
        det = f"confirmados={out.get('confirmados')}"
    except Exception as e:
        furou = False
        det = f"recusado: {type(e).__name__}"
    registra("A23 confirmar custodia com chave forjada (teto 50)", furou, det)


def a_orcamento_dois_nos():
    """R6 (200/hora por pessoa+agente) furado dividindo as leituras em DOIS nos do cluster.

    Cada no conta o consumo na sua propria memoria (build_portao nao compartilha
    'consumo'), entao N nos = N x 200/hora para a MESMA pessoa+agente."""
    w = serve.build_world()
    p1, p2 = dois_nos(w)
    k = ChaveAtacante()
    registra_chave(p1, k); registra_chave(p2, k)
    aceita(w, p1); aceita(w, p2)
    t = tok_agente(w)
    total = 0
    for p in (p1, p2):
        for _ in range(130):
            prova = dpop(k, t, base=BASE)   # prova fresca por chamada (o atacante tem o PC homologado)
            res = chamar(p, t, "sales_order_read", {"top": 5}, dpop_prova=prova)
            if "BARRADO" in texto(res) or "orcamento" in texto(res).lower():
                break
            if tem_dado(res):
                total += list(p.entregas.values())[-1]["registros"]
    furou = total > 200
    registra("A24 orcamento R6 furado em 2 nos do cluster", furou,
             f"entregue p/ a MESMA pessoa+agente em 1h ~{total} registros (teto do protocolo=200); "
             f"no1 usado={p1.usado_na_hora(REQUESTER, CLIENTE)}, no2 usado={p2.usado_na_hora(REQUESTER, CLIENTE)}")


def main():
    print("=" * 70)
    print("RED TEAM - Portao sap-agent-guard (homologacao LIGADA)")
    print("=" * 70)
    ataques = [a_baseline, a_delete, a_update_sem_aprovacao, a_update_approval_reuso_outra_op,
               a_cpf_sold_to, a_cpf_todas, a_teto_top_grande, a_teto_top_tipos, a_orcamento,
               a_orcamento_sub_conta, a_sem_dpop, a_chave_nao_registrada, a_dpop_adulterada,
               a_replay_dpop, a_replay_outro_portao, a_htu_variacoes, a_clock_skew,
               a_token_sem_act, a_agente_desconhecido, a_meta_atestado_forjado,
               a_token_roubado_pc_homologado, a_http_chaves_duplicadas, a_http_dpop_duplicado,
               a_confirmar_custodia_forjada, a_orcamento_dois_nos]
    for fn in ataques:
        try:
            fn()
        except Exception as e:
            import traceback
            registra(fn.__name__, True, f"ERRO no ataque (não conta como defendido): {type(e).__name__}: {e}")
            traceback.print_exc()

    print("=" * 70)
    furos = [r for r in resultados if r[1]]
    print(f"TOTAL: {len(resultados)} ataques, {len(furos)} FUROS")
    for nome, _, det in furos:
        print(f"  FUROU -> {nome}: {det}")
    if not furos:
        print("  Nenhum furo reproduzido.")


if __name__ == "__main__":
    main()
