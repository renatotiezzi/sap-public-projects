"""O Portão montado sobre o mundo dos testes (IdP, aprovação, SAP simulado, Gateway QAS)."""

from __future__ import annotations

import secrets
import time
from dataclasses import dataclass, field
from pathlib import Path

import pytest

from guard.jws import Signer
from guard.portao import EXT, Portao
from guard.world import REQUESTER, World, build_world

REGRAS = Path(__file__).resolve().parent.parent / "policies" / "protocolo-cliente-exemplo.yaml"
CLAUDE = ("claude-code", "spiffe://corp.example/agent/claude-code")
SPEEDUP = ("speedup-desktop", "spiffe://corp.example/agent/speedup")
ORG = "org-cliente-enterprise"


@dataclass
class PW:
    w: World
    p: Portao
    host: Signer
    gancho: Signer
    alertas: list = field(default_factory=list)

    def token(self, sub=REQUESTER, agente=CLAUDE, aud=None, groups=None, ttl=900, act=True, client_id=True, cnf=None):
        now = int(time.time())
        c = {"iss": self.w.idp.issuer, "sub": sub, "aud": aud or self.p.gw.audience, "iat": now, "exp": now + ttl,
             "jti": secrets.token_hex(6)}
        if cnf:
            c["cnf"] = {"jkt": cnf}
        if agente and act:
            c["act"] = {"sub": agente[1]}
        if agente and client_id:
            c["client_id"] = agente[0]
        if groups:
            c["groups"] = groups
        return self.w.idp.signer.sign(c, typ="at+jwt")

    def pessoa(self, sub=REQUESTER):
        return self.token(sub=sub, agente=None, aud=f"{self.p.base}/aceite")

    def dono(self, groups=("governanca",)):
        return self.token(sub="idp://corp/users/dono", agente=None, aud=f"{self.p.base}/dono", groups=list(groups))

    def aceitar(self, sub=REQUESTER, agente=CLAUDE):
        return self.p.aceitar(self.pessoa(sub), {"client_id": agente[0], "versao": self.p.versao, "digest": self.p.digest})

    def atestado(self, sub=REQUESTER, versao=None, signer=None):
        now = int(time.time())
        return (signer or self.host).sign({"host": SPEEDUP[0], "sub": sub, "versao": versao or self.p.versao,
                                           "carrega_como": "permissao", "iat": now, "exp": now + 900}, typ="host-attestation+jwt")

    def ler(self, sub=REQUESTER, agente=CLAUDE, ext=None, **args):
        params = {"name": "sales_order_read", "arguments": args}
        if ext:
            params["_meta"] = {EXT: ext}
        return self.p.tools_call(self.token(sub=sub, agente=agente), params)

    def confirmar(self, codigos, org=ORG, signer=None):
        now = int(time.time())
        tok = (signer or self.gancho).sign({"org": org, "codigos": codigos, "iat": now, "exp": now + 300},
                                           typ="custody-confirmation+jwt")
        return self.p.confirmar_custodia(tok)


def dados(r) -> list:
    import json
    if r.get("isError") or "content" not in r or not r["content"][0]["text"].startswith("[RIEVO-CUSTODIA:"):
        return []
    d = json.loads(r["content"][0]["text"].split("\n", 1)[1])
    return d if isinstance(d, list) else [d]


def texto(r) -> str:
    return "\n".join(c.get("text", "") for c in r.get("content", []))


@pytest.fixture()
def pw(tmp_path):
    w = build_world(audit_dir=tmp_path)
    w.policy.raw["identity"]["trusted_actors"] = [CLAUDE[1], SPEEDUP[1]]
    base = w.sap_qas.orders["0000004711"]
    for i in range(300):  # pedidos a mais, cada um com um CNPJ, para os limites e o volume
        no = str(5000 + i).zfill(10)
        w.sap_qas.orders[no] = {**base, "SalesOrder": no, "SoldToParty": str(10100100 + i).zfill(10),
                                "SoldToPartyName": f"Cliente {i:03d}", "HeaderNote": "",
                                "SoldToPartyTaxNumber": f"{10 + i % 89:02d}.{100 + i % 900:03d}.{200 + i % 700:03d}/0001-{i % 97:02d}"}
    host, gancho = Signer("speedup-host-1"), Signer("gancho-1")
    out = PW(w, None, host, gancho)  # type: ignore[arg-type]
    out.p = Portao(gateway=w.qas, idp_keys=w.idp.trusted_keys, idp_issuer=w.idp.issuer, regras_path=REGRAS,
                   host_keys={host.kid: host.public_key}, provedor_keys={gancho.kid: gancho.public_key},
                   alertar=lambda **a: out.alertas.append(a), base="http://portao.test")
    return out
