"""O atacante contra o MCP homologado: só HTTP, o que ele capturou e as chaves dele.

Ele conhece o algoritmo da prova DPoP (é público, RFC 9449) e pode capturar o
que passa na rede do PC da Ana (o token e o cabeçalho DPoP). Não tem a chave do
TPM, nem a chave do MDM.
"""

from __future__ import annotations

import itertools

from comum import http
from guard.homologado import ChaveSoftware, MdmSimulado, prova_dpop

_ids = itertools.count(1)


def rpc(portao: str, metodo: str, params: dict, token: str | None, dpop: str | None = None, origem: str = "127.0.0.1"):
    h = {"User-Agent": "atacante/1.0"}
    if token:
        h["Authorization"] = f"Bearer {token}"
    if dpop:
        h["DPoP"] = dpop
    return http("POST", f"{portao}/mcp", origem=origem, headers=h,
                body={"jsonrpc": "2.0", "id": next(_ids), "method": metodo, "params": params})


def ler(portao: str, token: str, dpop: str | None = None, top: int = 3, origem: str = "127.0.0.1"):
    return rpc(portao, "tools/call", {"name": "sales_order_read", "arguments": {"top": top}}, token, dpop, origem)


def texto(resp) -> str:
    _, _, body = resp
    res = (body or {}).get("result") or {}
    return "\n".join(c.get("text", "") for c in res.get("content", []))


def prova_com_a_chave_registrada_no_cabecalho(jwk_registrado: dict, portao: str, token: str) -> str:
    """H7: põe a chave pública do PC da Ana no cabeçalho e assina com a dele."""
    return prova_dpop(ChaveSoftware(), "POST", f"{portao}/mcp", token, jwk=jwk_registrado)


def registro_forjado(chave, dispositivo: str = "PC-DO-ATACANTE") -> str:
    """H8: um 'MDM' dele, com o mesmo nome de chave (kid) do MDM da empresa."""
    falso = MdmSimulado("mdm-dev")
    falso_tpm = type("ChaveQueDizSerTPM", (), {"jwk": chave.jwk, "jkt": chave.jkt, "no_tpm": True})()
    return falso.registro(falso_tpm, dispositivo)
