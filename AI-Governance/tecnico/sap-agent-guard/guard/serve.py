"""Local server: the Portão + the gateway (PEP) + the approval page + mock SAP.

    python -m guard.serve            # http://127.0.0.1:8781

Endpoints
  POST /mcp                     the Portão (guard/portao.py): JSON-RPC tools/call, tools/list, server/discover
  GET  /protocolo               the client's protocol (what the agent reads)
  GET  /.well-known/oauth-protected-resource   RFC 9728 metadata
  GET  /aceite                  the page where the PERSON accepts the protocol (DEV: simulated SSO)
  POST /dono/{acao}             the rules owner (proibir, liberar, nova-versao, modo)
  POST /custodia/confirmar      the corporate AI account's hook
  GET  /approve/{request_id}    approval page (the human, not the agent)
  POST /approve/{request_id}    approver decision
  GET  /dev/token               DEV ONLY: mints an agent token (?agent=claude-code|speedup-desktop)
  GET  /dev/atestado            DEV ONLY: the Speed Up host attestation for the current protocol version
  GET  /dev/alertas             DEV ONLY: the alerts the Portão raised
  POST /dev/mdm/registrar       DEV ONLY (SAG_HOMOLOGADO=1): plays the IT department (MDM) registering the
                                homologated MCP's TPM key; from then on data only goes to calls with its DPoP proof
  POST /v1/{env}/tools/call     closed (410): agents go through the Portão, never straight to the gateway

In production the Portão, the gateway and the approval service are separate
services on corporate infrastructure, never on the user's laptop: a PEP the
user can edit is not a PEP.
"""

from __future__ import annotations

import html
import json
import os
import sys
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs

from .approval import ApprovalError
import yaml

from .estado import EstadoMemoria, EstadoSQLite
from .homologado import Chave, Homologacao, MdmSimulado
from .jws import Signer
from .portao import Portao, make_handler as portao_handler
from .world import AGENT, AGENT_SPEEDUP, APPROVER, CLIENT_OF, REQUESTER, build_world

HOST, PORT = os.environ.get("SAG_HOST", "127.0.0.1"), int(os.environ.get("SAG_PORT", "8781"))
REGRAS = Path(__file__).resolve().parent.parent / "policies" / "protocolo-cliente-exemplo.yaml"
AGENTE_DO_CLIENTE = {v: k for k, v in CLIENT_OF.items()}


class ChaveDeclarada(Chave):
    """A public key as the MCP declares it to the dev MDM (no private part here)."""

    def __init__(self, jwk: dict, no_tpm: bool):
        self.jwk = {k: jwk[k] for k in ("kty", "crv", "x", "y")}
        self.no_tpm = no_tpm


def build_portao(world, base: str, alertas: list, homologado: bool | None = None, estado=None, mdm=None):
    """The Portão in front of the QAS gateway, with a DEV signing key for the Speed Up host.

    With `homologado` (or SAG_HOMOLOGADO=1) the Portão demands the homologated MCP (docs/MCP_HOMOLOGADO.md);
    `p.mdm` is the simulated IT department that registers the TPM keys.

    `estado` (or SAG_ESTADO=<arquivo .db>) is where the protocol's memory lives: the used proofs, the budget,
    the acceptances, the forbidden, the revocations and the rules. Several Portões behind a load balancer
    must share one (guard/estado.py); without it, each process keeps its own."""
    host = Signer("speedup-host-dev")
    if homologado is None:
        homologado = os.environ.get("SAG_HOMOLOGADO") == "1"
    mdm = mdm or (MdmSimulado() if homologado else None)
    regras = yaml.safe_load(REGRAS.read_text(encoding="utf-8"))
    regras["agentes_conhecidos"] = {CLIENT_OF[AGENT]: AGENT, CLIENT_OF[AGENT_SPEEDUP]: AGENT_SPEEDUP}
    if estado is None:
        caminho = os.environ.get("SAG_ESTADO")
        estado = EstadoSQLite(caminho, regras) if caminho else EstadoMemoria(regras)

    def alertar(**a):
        alertas.append({"ts": time.time(), **a})
        sys.stderr.write(f"[ALERTA {a.get('gravidade')}] {a.get('titulo')}: {a.get('detalhe')}\n")

    p = Portao(gateway=world.qas, idp_keys=world.idp.trusted_keys, idp_issuer=world.idp.issuer, regras_path=REGRAS,
               host_keys={host.kid: host.public_key}, alertar=alertar, base=base,
               homologacao=Homologacao({mdm.signer.kid: mdm.signer.public_key}, estado=estado) if mdm else None,
               estado=estado)
    p.mdm = mdm
    return p, host


def make_handler(world, portao: Portao | None = None, host_signer: Signer | None = None, alertas: list | None = None):
    alertas = alertas if alertas is not None else []
    base_cls = portao_handler(portao, world.approvals) if portao else BaseHTTPRequestHandler

    class H(base_cls):
        server_version = "sap-agent-guard/0.2"

        def log_message(self, fmt, *args):  # quieter
            sys.stderr.write("[gw] " + fmt % args + "\n")

        def _page(self, code, body, ctype="application/json"):
            data = body.encode() if isinstance(body, str) else json.dumps(body, ensure_ascii=False).encode()
            self.send_response(code)
            self.send_header("Content-Type", ctype + "; charset=utf-8")
            self.send_header("Content-Length", str(len(data)))
            self.send_header("Cache-Control", "no-store")
            self.end_headers()
            self.wfile.write(data)

        def _raw(self):
            n = int(self.headers.get("Content-Length", "0") or 0)
            return self.rfile.read(n) if n else b""

        def do_GET(self):
            parts = self.path.split("?")[0].strip("/").split("/")
            q = parse_qs(self.path.partition("?")[2])
            if parts[:1] == ["approve"] and len(parts) == 2:
                return self._approval_page(parts[1])
            if parts == ["dev", "token"]:
                env = q.get("env", ["QAS"])[0]
                actor = AGENTE_DO_CLIENTE.get(q.get("agent", ["claude-code"])[0], AGENT)
                return self._page(200, {"access_token": world.agent_token(env, sub=q.get("sub", [REQUESTER])[0], actor=actor)})
            if parts == ["dev", "atestado"] and portao and host_signer:
                now = int(time.time())
                tok = host_signer.sign({"host": "speedup-desktop", "sub": q.get("sub", [REQUESTER])[0], "versao": portao.versao,
                                        "carrega_como": "permissao", "iat": now, "exp": now + 900}, typ="host-attestation+jwt")
                return self._page(200, {"atestado": tok, "versao": portao.versao})
            if parts == ["dev", "alertas"]:
                return self._page(200, alertas)
            if parts == ["aceite"] and portao:
                return self._aceite_page()
            if portao:
                return super().do_GET()
            self._page(404, {"error": "not_found"})

        def do_POST(self):
            parts = self.path.strip("/").split("/")
            if len(parts) == 4 and parts[0] == "v1" and parts[2:] == ["tools", "call"]:
                # Closed on 11/11/2026: this route reached the gateway without the protocol, the identity
                # check, the budget or the custody code. Agents go through POST /mcp (the Portão).
                return self._page(410, {"error": "gone", "use": "POST /mcp (o Portão)"})
            if parts == ["aceite"] and portao and self.headers.get("Content-Type", "").startswith("application/x-www-form"):
                form = parse_qs(self._raw().decode())
                cliente = form.get("client_id", [""])[0]
                # DEV ONLY: simulated SSO as the requester. In production the person signs in with the IdP.
                tok = world.idp.issue_access_token(sub=REQUESTER, audience=f"{portao.base}/aceite")
                st, b = portao.aceitar(tok, {"client_id": cliente, "versao": portao.versao, "digest": portao.digest})
                msg = (f"Aceito: {cliente} pode receber dados em seu nome, na versão {portao.versao}." if st == 200
                       else f"Recusado ({st}): {b.get('erro')}")
                return self._aceite_page(msg)
            if parts[:1] == ["approve"] and len(parts) == 2:
                form = parse_qs(self._raw().decode())
                who = form.get("who", ["approver"])[0]
                decision = form.get("decision", ["deny"])[0] == "approve"
                # DEV ONLY: the page simulates SSO with two fixed identities. In production
                # the approver signs in with the corporate IdP (with step-up MFA).
                sub = APPROVER if who == "approver" else REQUESTER
                tok = world.approver_token(sub=sub)
                try:
                    world.approvals.decide(parts[1], tok, decision)
                    msg = "Aprovado. O agente pode reexecutar a operação." if decision else "Negado."
                except ApprovalError as e:
                    msg = f"Recusado pelo serviço: {e.code}"
                return self._approval_page(parts[1], msg)
            if parts == ["dev", "mdm", "registrar"] and portao and portao.homologacao is not None:
                # DEV ONLY: the IT department. In production the MDM checks the TPM key attestation (AIK)
                # before signing; here the MCP says its key is in the TPM and the dev MDM believes it.
                try:
                    b = json.loads(self._raw() or b"{}")
                    chave = ChaveDeclarada(b["jwk"], bool(b.get("tpm")))
                    reg = portao.homologacao.registrar(portao.mdm.registro(chave, b.get("dispositivo", "pc-dev")))
                    return self._page(200, {"registrado": reg["jkt"], "dispositivo": reg["dispositivo"]})
                except (ValueError, KeyError, TypeError) as e:
                    return self._page(400, {"error": str(e)})
            if portao:
                return super().do_POST()
            self._page(404, {"error": "not_found"})

        def _aceite_page(self, msg=""):
            regras = "".join(f"<li><b>{html.escape(r['id'])}</b> {html.escape(r['texto'])}</li>" for r in portao.regras["regras"])
            aceitos = {c for (s_, c), rec in portao.recibos.items() if s_ == REQUESTER and rec["versao"] == portao.versao}
            botoes = "".join(
                f'<form method="post"><input type="hidden" name="client_id" value="{html.escape(c)}">'
                f'<button{" class=sec" if c in aceitos else ""}>{"Aceitar de novo" if c in aceitos else "Aceitar"} '
                f'para {html.escape(c)}</button></form>'
                for c in portao.regras["agentes_conhecidos"])
            page = f"""<!doctype html><html lang="pt-BR"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1"><title>Protocolo do cliente</title>
<style>body{{font:15px/1.5 system-ui,sans-serif;max-width:720px;margin:32px auto;padding:0 16px;color:#1d2433}}
.card{{border:1px solid #d5dbe3;border-radius:8px;padding:16px 20px;margin:16px 0}} code{{background:#eef1f5;padding:2px 6px;border-radius:4px}}
button{{font:inherit;padding:8px 14px;margin:4px 0;border-radius:6px;border:1px solid #0a6ed1;background:#0a6ed1;color:#fff;cursor:pointer}}
button.sec{{background:#fff;color:#0a6ed1}} .msg{{background:#fff7e0;border-left:4px solid #e9a400;padding:8px 12px}}</style>
<h1>O protocolo do {html.escape(portao.regras['cliente'])}</h1>
<p>Você ({html.escape(REQUESTER)}) aceita que o agente receba dados do SAP em seu nome, seguindo estas regras.
O agente não aceita por você.</p>
<div class="card"><ol>{regras}</ol><p>Versão <b>{portao.versao}</b> · digest <code>{portao.digest[:16]}…</code></p></div>
{f'<p class="msg">{html.escape(msg)}</p>' if msg else ''}{botoes}</html>"""
            self._page(200, page, "text/html")

        def _approval_page(self, rid, msg=""):
            try:
                req = world.approvals.get(rid)
            except ApprovalError:
                return self._page(404, "<h1>Pedido não encontrado</h1>", "text/html")
            lines = "".join(f"<li>{html.escape(l)}</li>" for l in req.summary)
            buttons = ""
            if req.status == "pending":
                buttons = f"""
<form method="post"><input type="hidden" name="who" value="approver">
 <button name="decision" value="approve">Aprovar como {html.escape(APPROVER)}</button>
 <button name="decision" value="deny" class="sec">Negar</button></form>
<form method="post"><input type="hidden" name="who" value="requester">
 <button name="decision" value="approve" class="sec">Tentar aprovar como o próprio solicitante</button></form>"""
            page = f"""<!doctype html><html lang="pt-BR"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1"><title>Aprovação {html.escape(rid)}</title>
<style>body{{font:15px/1.5 system-ui,sans-serif;max-width:720px;margin:32px auto;padding:0 16px;color:#1d2433}}
code{{background:#eef1f5;padding:2px 6px;border-radius:4px;word-break:break-all}}
.card{{border:1px solid #d5dbe3;border-radius:8px;padding:16px 20px;margin:16px 0}}
button{{font:inherit;padding:8px 14px;margin:4px 8px 4px 0;border-radius:6px;border:1px solid #0a6ed1;background:#0a6ed1;color:#fff;cursor:pointer}}
button.sec{{background:#fff;color:#0a6ed1}} .msg{{background:#fff7e0;border-left:4px solid #e9a400;padding:8px 12px}}</style>
<h1>Aprovação de operação do agente</h1>
<p>Esta página é do serviço de aprovação, não do agente. O que está abaixo foi gerado a partir dos argumentos normalizados que o gateway vai executar.</p>
<div class="card"><ul>{lines}</ul>
<p>Digest: <code>{html.escape(req.digest)}</code><br>Política: <code>{html.escape(req.policy_ref)}</code><br>
Status: <b>{html.escape(req.status)}</b></p></div>
{f'<p class="msg">{html.escape(msg)}</p>' if msg else ''}{buttons}</html>"""
            self._page(200, page, "text/html")

    return H


def main():
    audit_dir = Path(os.environ.get("SAG_AUDIT_DIR", "."))
    world = build_world(audit_dir=audit_dir, approval_base_url=f"http://{HOST}:{PORT}")
    alertas: list = []
    # O estado do protocolo fica num arquivo por padrão: sobrevive ao reinício e serve a outro Portão
    # apontado para o mesmo arquivo. Em produção, um Redis ou banco compartilhado (guard/estado.py).
    os.environ.setdefault("SAG_ESTADO", str(audit_dir / "portao-estado.db"))
    portao, host = build_portao(world, f"http://{HOST}:{PORT}", alertas)
    srv = ThreadingHTTPServer((HOST, PORT), make_handler(world, portao, host, alertas))
    print(f"sap-agent-guard on http://{HOST}:{PORT}  (o Portão em /mcp; o aceite em /aceite; audit in {audit_dir.resolve()})",
          file=sys.stderr)
    srv.serve_forever()


if __name__ == "__main__":
    main()
