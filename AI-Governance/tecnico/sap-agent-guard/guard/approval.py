"""Independent approval service (spec sections B4 and B5).

Trust properties:
- Only registered PEPs can open a request (server-to-server).
- The service recomputes the operation digest from the arguments it SHOWS the
  approver, so what the human reads and what gets hashed cannot diverge.
- The approver authenticates with the corporate IdP (here: an IdP-signed
  token), must be in the approver group and, with four-eyes, must not be the
  requester.
- The output is a short-lived JWS bound to the digest, the PEP audience and
  the policy version. It is single use; the PEP consumes the `jti`.
"""

from __future__ import annotations

import secrets
import threading
import time
from dataclasses import dataclass, field
from typing import Any

from .canonical import operation_digest
from .jws import JWSError, Signer, verify


class ApprovalError(Exception):
    def __init__(self, code: str, msg: str = ""):
        super().__init__(msg or code)
        self.code = code


@dataclass
class ApprovalRequest:
    request_id: str
    pep: str
    operation: dict[str, Any]  # tool, arguments, resource, tenant, env, subject, actor
    digest: str
    policy_ref: str
    summary: list[str]
    created: float
    expires: float
    status: str = "pending"  # pending | approved | denied
    token: str | None = None
    approver: str | None = None
    history: list[str] = field(default_factory=list)


class ApprovalService:
    def __init__(
        self,
        *,
        issuer: str = "https://approve.corp.example",
        base_url: str = "http://127.0.0.1:8781",
        registered_peps: dict[str, str] | None = None,  # pep audience -> shared secret for s2s calls
        idp_keys: dict | None = None,
        idp_issuer: str = "https://idp.corp.example",
        approver_group: str = "sd-approvers",
        four_eyes: bool = True,
        ttl: int = 120,
    ):
        self.issuer = issuer
        self.base_url = base_url.rstrip("/")
        self.signer = Signer("approval-1")
        self._peps = registered_peps or {}
        self._idp_keys = idp_keys or {}
        self._idp_issuer = idp_issuer
        self.approver_group = approver_group
        self.four_eyes = four_eyes
        self.ttl = ttl
        self._lock = threading.Lock()
        self._reqs: dict[str, ApprovalRequest] = {}

    @property
    def trusted_keys(self):
        return {self.signer.kid: self.signer.public_key}

    def _check_pep(self, pep: str, secret: str) -> None:
        expected = self._peps.get(pep)
        if expected is None or not secrets.compare_digest(expected, secret):
            raise ApprovalError("unknown_pep")

    # -- PEP-facing (server to server) -----------------------------------------

    def open_request(self, *, pep: str, pep_secret: str, operation: dict[str, Any], digest: str,
                     policy_ref: str) -> ApprovalRequest:
        self._check_pep(pep, pep_secret)
        recomputed = operation_digest(**operation)
        if recomputed != digest:
            raise ApprovalError("digest_mismatch", "PEP digest does not match the operation shown to the approver")
        now = time.time()
        req = ApprovalRequest(
            request_id="apr-" + secrets.token_urlsafe(9),
            pep=pep,
            operation=operation,
            digest=digest,
            policy_ref=policy_ref,
            summary=render(operation),
            created=now,
            expires=now + self.ttl,
        )
        with self._lock:
            self._reqs[req.request_id] = req
        return req

    def fetch(self, *, pep: str, pep_secret: str, request_id: str) -> ApprovalRequest:
        self._check_pep(pep, pep_secret)
        with self._lock:
            req = self._reqs.get(request_id)
        if req is None or req.pep != pep:
            raise ApprovalError("unknown_request")
        return req

    def url_for(self, request_id: str) -> str:
        return f"{self.base_url}/approve/{request_id}"

    # -- approver-facing ---------------------------------------------------------

    def get(self, request_id: str) -> ApprovalRequest:
        with self._lock:
            req = self._reqs.get(request_id)
        if req is None:
            raise ApprovalError("unknown_request")
        return req

    def decide(self, request_id: str, approver_token: str, approve: bool) -> ApprovalRequest:
        try:
            who = verify(approver_token, self._idp_keys, issuer=self._idp_issuer, audience=self.issuer)
        except JWSError as e:
            raise ApprovalError("approver_not_authenticated", str(e)) from e
        if who.get("act"):
            raise ApprovalError("agents_cannot_approve")  # a delegated (agent) token is never an approver
        with self._lock:
            req = self._reqs.get(request_id)
            if req is None:
                raise ApprovalError("unknown_request")
            if req.status != "pending":
                raise ApprovalError("already_decided")
            if time.time() > req.expires:
                raise ApprovalError("request_expired")
            if self.approver_group not in who.get("groups", []):
                raise ApprovalError("not_an_approver")
            if self.four_eyes and who["sub"] == req.operation["subject"]:
                raise ApprovalError("four_eyes_violation", "the requester cannot approve their own operation")
            req.approver = who["sub"]
            if not approve:
                req.status = "denied"
                req.history.append(f"denied by {who['sub']}")
                return req
            now = int(time.time())
            req.token = self.signer.sign(
                {
                    "iss": self.issuer,
                    "aud": req.pep,
                    "jti": secrets.token_urlsafe(16),
                    "iat": now,
                    "exp": now + self.ttl,
                    "request_id": req.request_id,
                    "operation_digest": req.digest,
                    "policy_ref": req.policy_ref,
                    "approver": who["sub"],
                    "requester": req.operation["subject"],
                    "actor": req.operation["actor"],
                },
                typ="approval+jwt",
            )
            req.status = "approved"
            req.history.append(f"approved by {who['sub']}")
            return req


_LABELS = {
    "sales_order": "Ordem de venda",
    "sales_order_type": "Tipo de ordem",
    "sales_organization": "Organização de vendas",
    "sold_to_party": "Emissor da ordem",
    "purchase_order_by_customer": "Pedido do cliente",
    "requested_delivery_date": "Data de remessa desejada",
    "delivery_block_reason": "Bloqueio de remessa",
    "material": "Material",
    "requested_quantity": "Quantidade",
}

_VERBS = {"sales_order_create": "CRIAR", "sales_order_update": "ALTERAR", "sales_order_delete": "ELIMINAR"}


def _show(key: str, value: Any) -> str:
    """Display a value for a pt-BR approver. Canonical '2.000' (SAP scale 3) reads as
    'two thousand' in Brazil; an approval screen that can be misread is a bypass."""
    if value == "":
        return "(vazio)"
    if key == "requested_quantity":
        from decimal import Decimal

        n = Decimal(value).normalize()
        txt = f"{n:f}".replace(".", ",")
        return f"{txt} (canônico {value})"
    return str(value)


def render(op: dict[str, Any]) -> list[str]:
    """Human-readable lines rendered by the service itself from normalized args."""
    lines = [
        f"{_VERBS.get(op['tool'], op['tool'])} em {op['env']} ({op['resource']})",
        f"Solicitante: {op['subject']}  via agente: {op['actor']}",
    ]
    for k, v in op["arguments"].items():
        if k == "items":
            for n, it in enumerate(v, 1):
                lines.append(f"Item {n}: " + ", ".join(f"{_LABELS.get(a, a)} = {_show(a, b)}" for a, b in it.items()))
        else:
            lines.append(f"{_LABELS.get(k, k)} = {_show(k, v)}")
    return lines
