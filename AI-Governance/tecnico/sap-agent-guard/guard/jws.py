"""Minimal compact JWS with EdDSA (Ed25519) only.

Deliberately tiny: one algorithm, no "none", no header-chosen keys. The
verifier is given the set of trusted public keys up front (pinned by kid), so
an attacker cannot point the verifier at a key of their choosing.
"""

from __future__ import annotations

import base64
import json
import time
from typing import Any

from cryptography.exceptions import InvalidSignature
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey, Ed25519PublicKey


class JWSError(Exception):
    """Signature, format or claim validation failed."""


def _b64e(b: bytes) -> str:
    return base64.urlsafe_b64encode(b).rstrip(b"=").decode()


def _b64d(s: str) -> bytes:
    return base64.urlsafe_b64decode(s + "=" * (-len(s) % 4))


class Signer:
    def __init__(self, kid: str, key: Ed25519PrivateKey | None = None):
        self.kid = kid
        self._key = key or Ed25519PrivateKey.generate()

    @property
    def public_key(self) -> Ed25519PublicKey:
        return self._key.public_key()

    def sign(self, claims: dict[str, Any], typ: str = "JWT") -> str:
        header = {"alg": "EdDSA", "kid": self.kid, "typ": typ}
        h = _b64e(json.dumps(header, separators=(",", ":")).encode())
        p = _b64e(json.dumps(claims, separators=(",", ":"), sort_keys=True).encode())
        sig = self._key.sign(f"{h}.{p}".encode())
        return f"{h}.{p}.{_b64e(sig)}"


def verify(
    token: str,
    trusted: dict[str, Ed25519PublicKey],
    *,
    audience: str | None = None,
    issuer: str | None = None,
    typ: str | None = None,
    now: float | None = None,
    leeway: int = 5,
) -> dict[str, Any]:
    try:
        h_b64, p_b64, s_b64 = token.split(".")
        header = json.loads(_b64d(h_b64))
        claims = json.loads(_b64d(p_b64))
        sig = _b64d(s_b64)
    except Exception as e:  # noqa: BLE001 - any parse failure is a rejection
        raise JWSError("malformed token") from e
    if header.get("alg") != "EdDSA":
        raise JWSError("unsupported alg")
    if typ and header.get("typ") != typ:
        raise JWSError("unexpected typ")
    key = trusted.get(header.get("kid", ""))
    if key is None:
        raise JWSError("unknown signing key")
    try:
        key.verify(sig, f"{h_b64}.{p_b64}".encode())
    except InvalidSignature as e:
        raise JWSError("bad signature") from e
    t = time.time() if now is None else now
    if "exp" not in claims or t > claims["exp"] + leeway:
        raise JWSError("expired")
    if "nbf" in claims and t + leeway < claims["nbf"]:
        raise JWSError("not yet valid")
    if issuer is not None and claims.get("iss") != issuer:
        raise JWSError("wrong issuer")
    if audience is not None:
        aud = claims.get("aud")
        if aud != audience and not (isinstance(aud, list) and audience in aud):
            raise JWSError("wrong audience")
    return claims
