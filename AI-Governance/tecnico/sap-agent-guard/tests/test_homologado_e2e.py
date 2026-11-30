"""O MCP homologado ponta a ponta: cliente MCP -> mcp_server (com a chave) -> POST /mcp com DPoP -> Portão."""

from __future__ import annotations

import json
import threading
import urllib.error
import urllib.request
from http.server import ThreadingHTTPServer

import anyio
import pytest
from mcp import Client

from guard.homologado import ChaveSoftware, prova_dpop
from guard.mcp_server import build_server, portao_transport
from guard.serve import build_portao, make_handler
from guard.world import REQUESTER, build_world


class ChaveDeTeste(ChaveSoftware):
    no_tpm = True


@pytest.fixture()
def srv(tmp_path):
    world = build_world(audit_dir=tmp_path)
    alertas: list = []
    portao, host = build_portao(world, "", alertas, homologado=True)
    httpd = ThreadingHTTPServer(("127.0.0.1", 0), make_handler(world, portao, host, alertas))
    base = f"http://127.0.0.1:{httpd.server_address[1]}"
    portao.base, world.approvals.base_url = base, base
    threading.Thread(target=httpd.serve_forever, daemon=True).start()
    tok = world.idp.issue_access_token(sub=REQUESTER, audience=f"{base}/aceite")
    portao.aceitar(tok, {"client_id": "claude-code", "versao": portao.versao, "digest": portao.digest})
    yield world, portao, base, alertas
    httpd.shutdown()


def post(url, body, headers):
    req = urllib.request.Request(url, data=json.dumps(body).encode(), method="POST",
                                 headers={"Content-Type": "application/json", **headers})
    try:
        with urllib.request.urlopen(req, timeout=10) as r:
            return r.status, json.loads(r.read())
    except urllib.error.HTTPError as e:
        return e.code, json.loads(e.read() or b"{}")


def ler(base, world, chave):
    tok = world.agent_token()
    t = portao_transport(base, token=lambda: tok, extensao=lambda: None, chave=lambda: chave)

    async def main():
        async with Client(build_server(transport=t)) as c:
            return "".join(x.text for x in (await c.call_tool("sales_order_read", {"top": 3})).content)

    return anyio.run(main)


def test_o_mcp_com_a_chave_registrada_leva_o_dado_pelo_mcp(srv):
    world, portao, base, _ = srv
    chave = ChaveDeTeste()
    portao.homologacao.registrar(portao.mdm.registro(chave, "PC-ANA-01"))
    assert ler(base, world, chave).startswith("[RIEVO-CUSTODIA:")


def test_o_mesmo_mcp_sem_chave_ou_com_chave_nao_registrada_leva_o_protocolo(srv):
    world, portao, base, alertas = srv
    assert "não veio de um MCP homologado pela TI (sem_prova)" in ler(base, world, None)
    assert "chave_nao_registrada" in ler(base, world, ChaveDeTeste())
    assert sum(a["titulo"] == "MCP não homologado chamou" for a in alertas) == 2


def test_o_cabecalho_capturado_na_rede_nao_serve_de_novo(srv):
    world, portao, base, _ = srv
    chave = ChaveDeTeste()
    portao.homologacao.registrar(portao.mdm.registro(chave, "PC-ANA-01"))
    tok = world.agent_token()
    h = {"Authorization": f"Bearer {tok}", "DPoP": prova_dpop(chave, "POST", f"{base}/mcp", tok)}
    body = {"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": "sales_order_read", "arguments": {"top": 2}}}
    _, r1 = post(f"{base}/mcp", body, h)
    _, r2 = post(f"{base}/mcp", body, h)
    assert r1["result"]["content"][0]["text"].startswith("[RIEVO-CUSTODIA:")
    assert "prova_repetida" in r2["result"]["content"][0]["text"]


def test_o_mdm_de_dev_recusa_chave_que_nao_diz_ser_do_tpm(srv):
    world, portao, base, _ = srv
    st, b = post(f"{base}/dev/mdm/registrar", {"jwk": ChaveSoftware().jwk, "tpm": False}, {})
    assert st == 400 and "TPM" in b["error"]


def test_tools_list_sem_prova_so_mostra_o_protocolo(srv):
    world, portao, base, _ = srv
    _, r = post(f"{base}/mcp", {"jsonrpc": "2.0", "id": 1, "method": "tools/list"},
                {"Authorization": f"Bearer {world.agent_token()}"})
    assert [t["name"] for t in r["result"]["tools"]] == ["protocolo_ler", "protocolo_aceitar"]
