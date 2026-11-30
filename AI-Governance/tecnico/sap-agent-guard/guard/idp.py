"""Stand-in for the corporate IdP (Entra ID, Okta, SAP Cloud Identity...).

In production these tokens come from the IdP through the MCP
Enterprise-Managed Authorization extension (ID-JAG) followed by an RFC 8693
token exchange. The shape is what matters to the gateway:

  sub      = the human on whose behalf the call runs
  act.sub  = the agent workload (RFC 8693 actor claim)

A token without `act` is a human credential. The gateway never lets it write.
"""

from __future__ import annotations

import time
import uuid

from .jws import Signer


class MockIdP:
    def __init__(self, issuer: str = "https://idp.corp.example", kid: str = "idp-1"):
        self.issuer = issuer
        self.signer = Signer(kid)

    @property
    def trusted_keys(self):
        return {self.signer.kid: self.signer.public_key}

    def issue_access_token(
        self,
        *,
        sub: str,
        audience: str,
        actor: str | None = None,
        ttl: int = 900,
        groups: list[str] | None = None,
        client_id: str | None = None,
    ) -> str:
        now = int(time.time())
        claims = {
            "iss": self.issuer,
            "sub": sub,
            "aud": audience,
            "iat": now,
            "exp": now + ttl,
            "jti": uuid.uuid4().hex,
        }
        if actor:
            claims["act"] = {"sub": actor}
        if groups:
            claims["groups"] = groups
        if client_id:  # the OAuth client (the agent's host): Claude Code, Speed Up...
            claims["client_id"] = client_id
        return self.signer.sign(claims, typ="at+jwt")
