"""O que os dois lados da demo usam: os endereços, o cliente HTTP com IP de origem e o relógio.

Os IPs são de loopback (127.0.0.x), mas são de verdade: o servidor vê o
endereço de quem conectou, então a porta fechada por IP é cobrada pelo socket,
não por um cabeçalho que o atacante escreve.
"""

from __future__ import annotations

import http.client as httpclient
import json
import sys
import time
from pathlib import Path
from typing import Any

AQUI = Path(__file__).resolve().parent
sys.path.insert(0, str(AQUI.parent / "sap-agent-guard"))

SAIDA = AQUI / "saida"

# -- a rede do cliente, simulada -------------------------------------------------
IP_PORTAO = "127.0.0.10"          # a única máquina que fala com o SAP em nome de agente
IP_MIDDLEWARE = "127.0.0.5"       # o CPI do cliente
REDE_INTERNA = {f"127.0.0.{i}" for i in range(20, 30)}  # os notebooks da empresa (o Fiori precisa do OData)
IP_NOTEBOOK_ANA = "127.0.0.21"    # notebook da Ana, dentro da rede
IP_FORA = "127.0.0.66"            # um notebook em casa, fora da rede
IP_ATACANTE = "127.0.0.99"        # uma máquina qualquer da internet

# -- quem é quem -------------------------------------------------------------------
PESSOA_ANA = "idp://rievo-cliente/users/ana.vendas"
PESSOA_BRUNO = "idp://rievo-cliente/users/bruno.aprovador"
PESSOA_DONO = "idp://rievo-cliente/users/carla.governanca"

AGENTE_SPEEDUP = "spiffe://rievo.com.br/agent/speedup"
AGENTE_CLAUDE_CODE = "spiffe://rievo.com.br/agent/claude-code"
CLIENTE_SPEEDUP = "speedup-desktop"
CLIENTE_CLAUDE_CODE = "claude-code"

ORG_CORPORATIVA = "org-rievo-cliente-enterprise"   # a conta empresarial de IA do cliente
ORG_PESSOAL = "conta-pessoal-da-ana"


def agora() -> float:
    return time.time()


def http(method: str, url: str, *, body: Any = None, headers: dict | None = None,
         origem: str = "127.0.0.1", timeout: float = 10) -> tuple[int, dict, Any]:
    """Uma chamada HTTP saindo do IP de origem pedido."""
    assert url.startswith("http://")
    hostport, _, path = url[len("http://"):].partition("/")
    host, _, port = hostport.partition(":")
    conn = httpclient.HTTPConnection(host, int(port), timeout=timeout, source_address=(origem, 0))
    h = dict(headers or {})
    data = None
    if body is not None:
        data = json.dumps(body, ensure_ascii=False).encode()
        h.setdefault("Content-Type", "application/json")
    try:
        conn.request(method, "/" + path, body=data, headers=h)
        r = conn.getresponse()
        raw = r.read()
        hdrs = {k.lower(): v for k, v in r.getheaders()}
        try:
            payload = json.loads(raw) if raw else None
        except ValueError:
            payload = raw.decode(errors="replace")
        return r.status, hdrs, payload
    finally:
        conn.close()


def jsonl_append(path: Path, obj: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("a", encoding="utf-8") as f:
        f.write(json.dumps(obj, ensure_ascii=False, sort_keys=True) + "\n")


def jsonl_read(path: Path) -> list[dict]:
    if not path.exists():
        return []
    return [json.loads(x) for x in path.read_text(encoding="utf-8").splitlines() if x.strip()]
