"""Ponta a ponta pelo MCP de verdade, com o Portão num servidor HTTP de verdade:
cliente MCP -> mcp_server -> POST /mcp (o Portão) -> Gateway -> SAP simulado."""

from __future__ import annotations

import json
import re
import threading
import urllib.error
import urllib.parse
import urllib.request
from http.server import ThreadingHTTPServer

import anyio
import mcp_types as types
import pytest
from mcp import Client

from guard.mcp_server import build_server, portao_transport
from guard.serve import build_portao, make_handler
from guard.world import AGENT_SPEEDUP, build_world


@pytest.fixture()
def srv(tmp_path):
    world = build_world(audit_dir=tmp_path)
    alertas: list = []
    portao, host = build_portao(world, "", alertas)
    httpd = ThreadingHTTPServer(("127.0.0.1", 0), make_handler(world, portao, host, alertas))
    base = f"http://127.0.0.1:{httpd.server_address[1]}"
    portao.base, world.approvals.base_url = base, base
    threading.Thread(target=httpd.serve_forever, daemon=True).start()
    yield world, portao, base, alertas
    httpd.shutdown()


def get(url):
    with urllib.request.urlopen(url, timeout=10) as r:
        return r.status, r.read().decode()


def post(url, data: bytes, ctype="application/json", headers=None):
    req = urllib.request.Request(url, data=data, method="POST", headers={"Content-Type": ctype, **(headers or {})})
    try:
        with urllib.request.urlopen(req, timeout=10) as r:
            return r.status, dict(r.headers), r.read().decode()
    except urllib.error.HTTPError as e:
        return e.code, dict(e.headers), e.read().decode()


def aceitar(base, cliente):
    return post(f"{base}/aceite", urllib.parse.urlencode({"client_id": cliente}).encode(), "application/x-www-form-urlencoded")


def text(r: types.CallToolResult) -> str:
    return "".join(c.text for c in r.content if getattr(c, "type", "") == "text")


def cliente(base, agente="claude-code", on_elicit=None):
    tok = json.loads(get(f"{base}/dev/token?agent={agente}")[1])["access_token"]
    ext = None
    if agente == "speedup-desktop":
        def ext():
            a = json.loads(get(f"{base}/dev/atestado")[1])
            return {"versao": a["versao"], "atestado": a["atestado"]}
    t = portao_transport(base, token=lambda: tok, extensao=ext or (lambda: None))
    return Client(build_server(transport=t), **({"elicitation_callback": on_elicit} if on_elicit else {}))


def rows(txt):
    return json.loads(txt.split("\n", 1)[1])


def test_o_claude_code_leva_o_protocolo_depois_o_dado_com_custodia(srv):
    world, portao, base, alertas = srv

    async def antes():
        async with cliente(base) as c:
            proto = json.loads(text(await c.call_tool("protocolo_ler", {})))
            r = await c.call_tool("sales_order_read", {"top": 50})
            return proto, text(r)

    proto, txt = anyio.run(antes)
    assert proto["versao"] == 3 and "ainda não aceitou" in txt and f"{base}/aceite" in txt

    st, _, page = aceitar(base, "claude-code")
    assert st == 200 and "Aceito: claude-code" in page

    async def depois():
        async with cliente(base) as c:
            return text(await c.call_tool("sales_order_read", {"top": 50}))

    txt = anyio.run(depois)
    assert txt.startswith("[RIEVO-CUSTODIA:RC-") and "Nível: minimo" in txt
    rs = rows(txt)
    assert len(rs) <= 5 and all(r["SoldToPartyTaxNumber"] == "***REDACTED***" for r in rs)


def test_o_speed_up_com_a_extensao_sobe_de_nivel(srv):
    world, portao, base, _ = srv
    for i in range(40):  # pedidos a mais
        no = str(5000 + i).zfill(10)
        world.sap_qas.orders[no] = {**world.sap_qas.orders["0000004711"], "SalesOrder": no}
    aceitar(base, "speedup-desktop")

    async def main():
        async with cliente(base, "speedup-desktop") as c:
            return text(await c.call_tool("sales_order_read", {"top": 50}))

    txt = anyio.run(main)
    assert "Nível: elevado" in txt and len(rows(txt)) == 20


def test_escrita_pela_aprovacao_mrtr_passa_pelo_portao_e_avisa_o_dono(srv):
    world, portao, base, alertas = srv
    aceitar(base, "claude-code")
    vistos = []

    async def on_elicit(ctx, params):
        assert params.mode == "url" and params.url.startswith(f"{base}/approve/")
        vistos.append(params.url)
        world.approvals.decide(params.url.rsplit("/", 1)[1], world.approver_token(), approve=True)
        return types.ElicitResult(action="accept")

    async def main():
        async with cliente(base, on_elicit=on_elicit) as c:
            return text(await c.call_tool("sales_order_update", {"sales_order": "4711", "delivery_block_reason": "01"}))

    txt = anyio.run(main)
    assert len(vistos) == 1 and txt.startswith("[RIEVO-CUSTODIA:")
    assert world.sap_qas.orders["0000004711"]["DeliveryBlockReason"] == "01"
    assert any(a["titulo"].startswith("Agente alterou dado") for a in alertas)


def test_delete_e_negado_e_o_agente_desconhecido_nao_leva_nada(srv):
    world, portao, base, alertas = srv
    aceitar(base, "claude-code")

    async def main():
        async with cliente(base) as c:
            return text(await c.call_tool("sales_order_delete", {"sales_order": "4711"}))

    assert "denied_by_policy" in anyio.run(main) and "0000004711" in world.sap_qas.orders
    tok = world.idp.issue_access_token(sub="idp://corp/users/42", actor="spiffe://mal/x", client_id="x",
                                       audience=portao.gw.audience)
    t = portao_transport(base, token=lambda: tok, extensao=lambda: None)
    r = t("sales_order_read", {"top": 5}, None)
    assert r["isError"] and "não está na lista" in r["text"]
    assert json.loads(get(f"{base}/dev/alertas")[1])


def test_o_http_sem_token_leva_401_com_o_protocolo_e_a_rota_direta_fechou(srv):
    world, portao, base, _ = srv
    st, h, body = post(f"{base}/mcp", json.dumps({"jsonrpc": "2.0", "id": 1, "method": "tools/call",
                                                  "params": {"name": "sales_order_read"}}).encode())
    assert st == 401 and "resource_metadata=" in h.get("WWW-Authenticate", "") and "PROTOCOLO" in body
    tok = world.agent_token()
    st, _, body = post(f"{base}/v1/QAS/tools/call", json.dumps({"tool": "sales_order_read", "arguments": {}}).encode(),
                       headers={"Authorization": f"Bearer {tok}"})
    assert st == 410 and "/mcp" in body
    st, page = get(f"{base}/aceite")
    assert st == 200 and re.search(r"R5</b> Apagar pedido", page)
    meta = json.loads(get(f"{base}/.well-known/oauth-protected-resource")[1])
    assert meta["resource_policy_uri"] == f"{base}/protocolo"


def test_token_do_speed_up_sem_atestado_fica_no_minimo(srv):
    world, portao, base, _ = srv
    aceitar(base, "speedup-desktop")
    tok = world.agent_token(actor=AGENT_SPEEDUP)
    r = portao_transport(base, token=lambda: tok, extensao=lambda: None)("sales_order_read", {"top": 50}, None)
    assert "Nível: minimo" in r["text"]
