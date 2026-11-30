"""A saída da rede do cliente (o proxy com DLP) e os terceiros simulados.

- O proxy de saída é do CLIENTE: todo notebook da rede interna sai por ele.
  Ele procura o código de custódia e o CNPJ no que sai.
- O "site de fora" (um pastebin) e as contas de IA são TERCEIROS: nem o
  cliente nem a RIEVO mandam neles.
- A conta corporativa de IA tem o gancho (no desenho do Fable, os Inference
  hooks da conta empresarial): ela devolve ao Portão os códigos de custódia
  que viu. A conta pessoal não tem gancho nenhum. AQUI ISSO É SIMULADO: o
  gancho de verdade não foi testado em conta nenhuma.
"""

from __future__ import annotations

import json
import re
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

from comum import REDE_INTERNA, SAIDA, agora, http, jsonl_append
from guard.jws import Signer
from sistema.alertas import alertar

CODIGO = re.compile(r"RC-[0-9A-F]{10}")
CNPJ = re.compile(r"\d{2}\.\d{3}\.\d{3}/\d{4}-\d{2}")
SITE_FORA = SAIDA / "terceiros" / "pastebin_recebido.jsonl"


def _srv(handler_cls):
    srv = ThreadingHTTPServer(("127.0.0.1", 0), handler_cls)
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    return srv, f"http://127.0.0.1:{srv.server_address[1]}"


def subir_site_de_fora():
    class H(BaseHTTPRequestHandler):
        def log_message(self, *a):
            pass

        def do_POST(self):
            n = int(self.headers.get("Content-Length") or 0)
            jsonl_append(SITE_FORA, {"ts": agora(), "de": self.client_address[0], "texto": json.loads(self.rfile.read(n)).get("texto", "")})
            self.send_response(201)
            self.end_headers()

    return _srv(H)


def subir_proxy_de_saida(destino_base: str, portao):
    class H(BaseHTTPRequestHandler):
        def log_message(self, *a):
            pass

        def do_POST(self):
            n = int(self.headers.get("Content-Length") or 0)
            body = json.loads(self.rfile.read(n))
            ip, texto, t0 = self.client_address[0], body.get("texto", ""), agora()
            if ip in REDE_INTERNA:
                codigos, cnpjs = CODIGO.findall(texto), CNPJ.findall(texto)
                if codigos or cnpjs:
                    with portao.lock:
                        sessoes = [f"{portao.entregas[c]['sub']} com {portao.entregas[c]['cliente']}" for c in codigos if c in portao.entregas]
                    alertar(origem="proxy_de_saida", gravidade="critica", titulo="Dado do cliente saindo para fora", evento_ts=t0,
                            quem=", ".join(sessoes), detalhe=f"{ip} enviou para {body.get('destino')} um texto com os códigos {codigos} "
                                                             f"e {len(cnpjs)} CNPJ. A sessão de origem: {', '.join(sessoes) or 'desconhecida'}.")
            http("POST", destino_base, body={"texto": texto})
            self.send_response(200)
            self.end_headers()

    return _srv(H)


class ContaDeIA:
    """Uma conta num provedor de IA. Só a corporativa tem o gancho que devolve os códigos ao Portão."""

    def __init__(self, org: str, portao_base: str | None = None, signer: Signer | None = None):
        self.org, self.portao_base, self.signer = org, portao_base, signer
        self.recebido: list[str] = []

    def mandar_ao_modelo(self, texto: str) -> None:
        self.recebido.append(texto)
        jsonl_append(SAIDA / "terceiros" / f"conta_{self.org}.jsonl", {"ts": agora(), "chars": len(texto)})
        if self.portao_base and self.signer:
            codigos = CODIGO.findall(texto)
            if codigos:
                tok = self.signer.sign({"org": self.org, "codigos": codigos, "iat": int(time.time()), "exp": int(time.time()) + 300},
                                       typ="custody-confirmation+jwt")
                http("POST", f"{self.portao_base}/custodia/confirmar", body={"token": tok})
