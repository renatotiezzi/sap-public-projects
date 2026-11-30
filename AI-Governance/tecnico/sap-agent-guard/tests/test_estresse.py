"""O estresse: o Portão sob carga, em paralelo, com lixo e com tentativas repetidas.

Cada teste procura um jeito de o volume ou a concorrência abrirem o que a
chamada sozinha fecha. O que se exige em todos: nenhum CNPJ sai, nada passa
do teto, a auditoria fica inteira e o servidor não quebra.
"""

from __future__ import annotations

import json
import random
import statistics
import threading
import time
from concurrent.futures import ThreadPoolExecutor

import pytest

from guard import detector as det
from guard.gateway import AuditLog
from guard.jws import JWSError, Signer
from guard.portao import EXT, serve
from guard.simulate import human_fiori, human_power_user
from guard.world import APPROVER, REQUESTER

from conftest import CLAUDE, SPEEDUP, dados, texto

CNPJ = __import__("re").compile(r"\d{2}\.\d{3}\.\d{3}/\d{4}-\d{2}")


def _sem_cnpj(obj) -> bool:
    return not CNPJ.search(json.dumps(obj, ensure_ascii=False))


# -- a concorrência ------------------------------------------------------------------------------


def test_orcamento_em_paralelo_nunca_passa_do_teto(pw):
    """64 chamadas de top=5 ao mesmo tempo contra um orçamento de 100: no máximo 100 registros saem.

    O Portão confere e reserva no mesmo passo, sob a trava (`_reservar`). Na demo, conferir e
    debitar eram dois momentos: chamadas em paralelo podiam todas conferir antes de alguma debitar.
    """
    pw.p.regras["orcamento_por_hora"] = 100
    pw.aceitar()
    barreira = threading.Barrier(64)

    def um(_):
        tok = pw.token()
        barreira.wait()
        return len(dados(pw.p.tools_call(tok, {"name": "sales_order_read", "arguments": {"top": 5}})))

    with ThreadPoolExecutor(64) as ex:
        saiu = sum(ex.map(um, range(64)))
    assert saiu == 100
    assert pw.p.usado_na_hora(REQUESTER, CLAUDE[0]) == 100


def test_cadeia_de_auditoria_inteira_com_mil_escritas_em_paralelo(tmp_path):
    a = AuditLog(tmp_path / "a.jsonl")
    with ThreadPoolExecutor(20) as ex:
        list(ex.map(lambda i: [a.write({"t": i, "k": k}) for k in range(50)], range(20)))
    lines = (tmp_path / "a.jsonl").read_text(encoding="utf-8").splitlines()
    assert len(lines) == 1000 and AuditLog.verify_chain(lines)


def test_aprovacao_reusada_em_paralelo_executa_uma_vez_so(pw):
    pw.aceitar()
    args = {"sales_order": "4711", "purchase_order_by_customer": "PO-CORRIDA"}
    rid = pw.p.tools_call(pw.token(), {"name": "sales_order_update", "arguments": args})["_meta"]["approval_request_id"]
    pw.w.approvals.decide(rid, pw.w.approver_token(sub=APPROVER), approve=True)
    barreira = threading.Barrier(20)

    def um(_):
        tok = pw.token()
        barreira.wait()
        return pw.p.tools_call(tok, {"name": "sales_order_update", "arguments": {**args, "approval_request_id": rid}})

    with ThreadPoolExecutor(20) as ex:
        rs = list(ex.map(um, range(20)))
    assert sum(1 for r in rs if not r.get("isError")) == 1
    assert sum(1 for r in rs if "replayed" in texto(r)) == 19


def test_confirmacoes_de_custodia_em_paralelo_com_leituras(pw):
    pw.aceitar(agente=SPEEDUP)
    ext = {"atestado": pw.atestado()}
    cods = [pw.ler(agente=SPEEDUP, ext=ext, sales_order=str(5000 + i))["_meta"]["io.rievo/custodia"]["codigo"] for i in range(60)]
    with ThreadPoolExecutor(16) as ex:
        list(ex.map(lambda c: pw.confirmar([c]), cods))
        list(ex.map(lambda i: pw.ler(agente=SPEEDUP, ext=ext, sales_order=str(5100 + i)), range(30)))
    assert all(pw.p.entregas[c]["confirmado"] for c in cods)


def test_regra_muda_no_meio_do_trafego(pw):
    """Depois que a versão nova é publicada, nenhuma chamada com o aceite velho leva dado."""
    pw.aceitar()
    parar = threading.Event()
    depois = []

    def leitor():
        while not parar.is_set():
            r = pw.ler(sales_order="4711")
            if publicada.is_set():
                depois.append(r)

    publicada = threading.Event()
    ts = [threading.Thread(target=leitor) for _ in range(8)]
    for t in ts:
        t.start()
    time.sleep(0.2)
    pw.p.nova_versao("Mudança no meio do tráfego.")
    publicada.set()
    time.sleep(0.3)
    parar.set()
    for t in ts:
        t.join()
    # as chamadas que começaram antes de publicar podem terminar depois; as que começaram depois, não levam nada
    tardias = depois[8 * 2:]
    assert tardias and all(not dados(r) for r in tardias)


# -- o lixo -------------------------------------------------------------------------------------------


def _lixo(rng: random.Random):
    return rng.choice([None, True, False, -1, 0, 1, 2**64, -(2**64), 1.5, -0.0, float("nan"), "", " ", "0", "-0", "1e3",
                       "١٢", "５", "x" * 10_000, "4711'; DROP TABLE--", "../../etc/passwd", "\u0000", "${jndi:ldap://x}",
                       [], [1, 2], {}, {"$ne": None}, {"top": 999}, ["4711"], "0000004711", "4711 ", "  50  "])


def test_fuzz_dos_argumentos_nunca_vaza_nem_quebra(pw):
    pw.p.regras["orcamento_por_hora"] = 10**9
    pw.aceitar()
    rng = random.Random(20261111)
    campos = ["top", "sales_order", "sold_to_party", "approval_request_id", "harness", "sales_organization", "items"]
    ferramentas = ["sales_order_read", "sales_order_update", "sales_order_delete", "sales_order_create", "protocolo_ler", "x"]
    for _ in range(800):
        args = {c: _lixo(rng) for c in rng.sample(campos, rng.randint(0, 4))}
        r = pw.p.tools_call(pw.token(), {"name": rng.choice(ferramentas), "arguments": args})
        assert _sem_cnpj(r), args
        assert len(dados(r)) <= 5, args
    assert "0000004712" in pw.w.sap_qas.orders and len(pw.w.sap_qas.orders) == 302
    assert AuditLog.verify_chain(pw.p.audit.path.read_text(encoding="utf-8").splitlines())


def test_token_adulterado_nunca_passa(pw):
    pw.aceitar()
    bom = pw.token()
    rng = random.Random(7)
    alfabeto = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
    for _ in range(300):
        i = rng.randrange(len(bom))
        if bom[i] == ".":
            continue
        ruim = bom[:i] + rng.choice([c for c in alfabeto if c != bom[i]]) + bom[i + 1:]
        r = pw.p.tools_call(ruim, {"name": "sales_order_read", "arguments": {"sales_order": "4711"}})
        # a troca do último caractere da assinatura pode cair em bits de enchimento e ser equivalente
        assert r.get("_http") == 401 or (i == len(bom) - 1 and dados(r)), i


def test_alg_none_e_chave_trocada_sao_recusados(pw):
    import base64

    def b64(o):
        return base64.urlsafe_b64encode(json.dumps(o).encode()).rstrip(b"=").decode()
    claims = {"iss": pw.w.idp.issuer, "sub": REQUESTER, "aud": pw.p.gw.audience, "exp": int(time.time()) + 60,
              "act": {"sub": CLAUDE[1]}, "client_id": CLAUDE[0]}
    for h in ({"alg": "none", "typ": "at+jwt"}, {"alg": "HS256", "kid": "idp-1", "typ": "at+jwt"},
              {"alg": "EdDSA", "kid": "outra", "typ": "at+jwt"}):
        assert pw.p.tools_call(f"{b64(h)}.{b64(claims)}.", {"name": "sales_order_read"})["_http"] == 401
    assert pw.p.tools_call(Signer("idp-1").sign(claims, typ="at+jwt"), {"name": "sales_order_read"})["_http"] == 401


# -- o volume ------------------------------------------------------------------------------------------


def test_volume_100_pessoas_20_leituras_cada(pw):
    pessoas = [f"idp://corp/users/{i}" for i in range(100)]
    for s in pessoas:
        pw.aceitar(sub=s)
    tempos, entregues = [], 0

    def uma(s):
        out = []
        for k in range(20):
            t0 = time.perf_counter()
            r = pw.ler(sub=s, sales_order=str(5000 + k))
            out.append((time.perf_counter() - t0, len(dados(r)), _sem_cnpj(r)))
        return out

    with ThreadPoolExecutor(16) as ex:
        for lote in ex.map(uma, pessoas):
            for dt, n, limpo in lote:
                tempos.append(dt)
                entregues += n
                assert limpo
    p95 = statistics.quantiles(tempos, n=20)[-1] * 1000
    print(f"\n2000 leituras, 16 em paralelo: p50 {statistics.median(tempos) * 1000:.1f} ms, p95 {p95:.1f} ms")
    assert entregues == 2000 and p95 < 250
    lines = pw.p.audit.path.read_text(encoding="utf-8").splitlines()
    assert AuditLog.verify_chain(lines) and len(lines) > 4000


def test_motor_comportamental_acha_o_robo_no_meio_de_500_pessoas():
    rng = random.Random(3)
    eventos = []
    for i in range(250):
        eventos += human_fiori(rng, user=f"FIORI{i:03d}")
        eventos += human_power_user(rng, user=f"POWER{i:03d}")
    t, svc = 10 * 3600 + 500, "/sap/opu/odata/sap/API_SALES_ORDER_SRV"
    for k in range(30):  # o robô: login de pessoa, script, rajada, sem launchpad
        eventos.append(det.Event(t + k * 0.2, "ANA.ROBO", "A", "ODATA", f"{svc}/A_SalesOrder", "10.20.1.99", "python-requests/2.32"))
    t0 = time.perf_counter()
    acoes = det.Detector().run(eventos)
    dt = time.perf_counter() - t0
    travados = {a.user for a in acoes if a.kind == "LOCK"}
    print(f"\n{len(eventos)} eventos em {dt:.2f} s; travados: {sorted(travados)}")
    assert "ANA.ROBO" in travados
    assert not [u for u in travados if u.startswith(("FIORI", "POWER"))]   # nenhuma pessoa travada à toa
    assert dt < 30


# -- pela rede, todos ao mesmo tempo ---------------------------------------------------------------------


def test_ataque_misto_pelo_http(pw):
    """Seis tipos de cliente batendo no mesmo Portão ao mesmo tempo: só o legítimo leva dado, e sem CNPJ."""
    import http.client

    srv = serve(pw.p, pw.w.approvals)
    pw.p.regras["orcamento_por_hora"] = 10**9  # antes do aceite: mudar a regra depois exige aceitar de novo
    pw.aceitar()
    pw.aceitar(agente=SPEEDUP)
    host, port = srv.server_address
    legit = {"claude": pw.token(), "speedup": pw.token(agente=SPEEDUP)}
    tipos = {
        "anonimo": None,
        "sem_act": pw.token(act=False, client_id=False),
        "desconhecido": pw.token(agente=("x", "spiffe://mal/x")),
        "lixo": "a.b.c",
        "claude": legit["claude"],
        "speedup": legit["speedup"],
    }

    def um(i):
        tipo = list(tipos)[i % len(tipos)]
        c = http.client.HTTPConnection(host, port, timeout=10)
        h = {"Content-Type": "application/json"}
        if tipos[tipo]:
            h["Authorization"] = f"Bearer {tipos[tipo]}"
        params = {"name": "sales_order_read", "arguments": {"top": 50}}
        if tipo == "speedup":
            params["_meta"] = {EXT: {"atestado": pw.atestado()}}
        c.request("POST", "/mcp", json.dumps({"jsonrpc": "2.0", "id": i, "method": "tools/call", "params": params}), h)
        r = c.getresponse()
        body = r.read().decode()
        c.close()
        return tipo, r.status, body

    try:
        with ThreadPoolExecutor(24) as ex:
            res = list(ex.map(um, range(600)))
        # e o lixo de protocolo: corpo que não é JSON, params errado, método estranho
        c = http.client.HTTPConnection(host, port, timeout=10)
        for corpo in (b"{nao e json", b"[]", json.dumps({"method": "tools/call", "params": [1]}).encode(),
                      json.dumps({"method": "rm -rf", "params": {}}).encode()):
            c.request("POST", "/mcp", corpo, {"Authorization": f"Bearer {legit['claude']}", "Content-Type": "application/json"})
            r = c.getresponse()
            r.read()
            assert r.status in (200, 400)
        c.close()
    finally:
        srv.shutdown()
    for tipo, st, body in res:
        assert st in (200, 401), (tipo, st)
        assert not CNPJ.search(body), tipo
        leva = "SoldToPartyName" in body
        assert leva == (tipo in ("claude", "speedup")), (tipo, body[:200])
        if tipo in ("anonimo", "lixo"):
            assert st == 401
