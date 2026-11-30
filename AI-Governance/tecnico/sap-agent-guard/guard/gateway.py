"""The Policy Enforcement Point.

Everything the agent can do to SAP goes through `Gateway.call()`. The order of
checks is the security argument, so it is spelled out:

  1. authenticate the access token (signature, issuer, audience, expiry)
  2. map the tool to (entity, action) from the gateway's own catalog
  3. normalize arguments; unknown fields are rejected
  4. compute the operation digest (only here, never from the client)
  5. look up resource attributes in SAP (PIP) for UPDATE / DELETE
  6. ask the PDP (AuthZEN-shaped request)
  7. require_approval -> open or verify an approval bound to the digest
  8. execute with the gateway's technical credential, apply obligations
  9. write a hash-chained audit event
"""

from __future__ import annotations

import hashlib
import json
import secrets
import threading
import time
from pathlib import Path
from typing import Any

from .approval import ApprovalError, ApprovalService
from .canonical import NormalizationError, normalize, operation_digest
from .catalog import DATA_CLASSES, TOOLS
from .jws import JWSError, verify
from .policy import Policy
from .sap_backend import BackendForbidden, BackendNotFound, SalesOrderBackend

REDACTED = "***REDACTED***"


class AuditLog:
    """Append-only JSONL where each event carries the hash of the previous one."""

    def __init__(self, path: str | Path | None = None):
        self.path = Path(path) if path else None
        self.events: list[dict[str, Any]] = []
        self._prev = "0" * 64
        self._lock = threading.Lock()
        # Resume the chain from the file: a restart must not open a new chain.
        if self.path and self.path.exists():
            lines = [ln for ln in self.path.read_text(encoding="utf-8").splitlines() if ln.strip()]
            if lines:
                self._prev = hashlib.sha256(lines[-1].encode()).hexdigest()

    @property
    def head(self) -> str:
        """Hash of the last event: what an external anchor signs."""
        return self._prev

    def anchor(self, signer, store: str | Path) -> dict[str, Any]:
        """Sign the current head and append it to a store the Portão does not rewrite.

        Without an anchor, editing the last line or cutting the tail of the log
        goes unnoticed: the chain is still internally consistent.
        """
        with self._lock:
            claims = {"head": self._prev, "count": self._count_lines(), "ts": int(time.time()),
                      "exp": int(time.time()) + 10 * 365 * 86400, "log": str(self.path.name if self.path else "")}
        token = signer.sign(claims, typ="audit-anchor+jwt")
        with Path(store).open("a", encoding="utf-8") as f:
            f.write(token + "\n")
        return claims

    def _count_lines(self) -> int:
        if self.path and self.path.exists():
            return sum(1 for ln in self.path.read_text(encoding="utf-8").splitlines() if ln.strip())
        return len(self.events)

    def write(self, event: dict[str, Any]) -> dict[str, Any]:
        with self._lock:
            event = {"ts": round(time.time(), 3), **event, "prev": self._prev}
            line = json.dumps(event, sort_keys=True, ensure_ascii=False)
            self._prev = hashlib.sha256(line.encode()).hexdigest()
            self.events.append(event)
            if self.path:
                with self.path.open("a", encoding="utf-8") as f:
                    f.write(line + "\n")
            return event

    @staticmethod
    def verify_chain(lines: list[str]) -> bool:
        prev = "0" * 64
        for line in lines:
            if json.loads(line)["prev"] != prev:
                return False
            prev = hashlib.sha256(line.encode()).hexdigest()
        return True

    @staticmethod
    def verify_against_anchor(lines: list[str], anchor_claims: dict[str, Any]) -> tuple[bool, str]:
        """The chain must be intact AND reach the signed head with the signed count."""
        if not AuditLog.verify_chain(lines):
            return False, "chain_broken"
        n = anchor_claims["count"]
        if len(lines) < n:
            return False, f"truncated:{len(lines)}<{n}"
        head = hashlib.sha256(lines[n - 1].encode()).hexdigest() if n else "0" * 64
        if head != anchor_claims["head"]:
            return False, "head_mismatch"
        return True, "ok"


class Gateway:
    def __init__(
        self,
        *,
        env: str,
        policy: Policy,
        backend: SalesOrderBackend,
        backend_credential: str,
        idp_keys: dict,
        idp_issuer: str,
        approvals: ApprovalService,
        audience: str | None = None,
        approval_secret: str = "",
        audit: AuditLog | None = None,
    ):
        self.env = env
        self.policy = policy
        self.backend = backend
        self._cred = backend_credential
        self._idp_keys = idp_keys
        self._idp_issuer = idp_issuer
        self.approvals = approvals
        self.audience = audience or f"pep://sap-gw/{env}"
        self._approval_secret = approval_secret
        self.audit = audit or AuditLog()
        self._used_jti: dict[str, float] = {}
        self._jti_lock = threading.Lock()

    # -- helpers -------------------------------------------------------------

    def _resource_uri(self, target: str | None) -> str:
        base = f"sap://{self.policy.tenant}/{self.env}/sales-orders"
        return f"{base}/{target}" if target else base

    def _consume_jti(self, jti: str, exp: float) -> bool:
        with self._jti_lock:
            now = time.time()
            for k in [k for k, v in self._used_jti.items() if v < now - 60]:
                del self._used_jti[k]
            if jti in self._used_jti:
                return False
            self._used_jti[jti] = exp
            return True

    def _out(self, status: str, base: dict[str, Any], **extra: Any) -> dict[str, Any]:
        result = {"status": status, "decision_id": base["decision_id"], **extra}
        self.audit.write({**base, "status": status, **{k: v for k, v in extra.items() if k in ("reason", "redacted", "approval_jti", "request_id")}})
        return result

    # -- the call --------------------------------------------------------------

    def call(self, access_token: str, tool: str, arguments: dict[str, Any] | None,
             approval_request_id: str | None = None) -> dict[str, Any]:
        base: dict[str, Any] = {"decision_id": "dec-" + secrets.token_hex(6), "env": self.env, "tool": tool,
                                "policy_ref": self.policy.ref}

        # 1. authenticate
        try:
            tok = verify(access_token, self._idp_keys, issuer=self._idp_issuer, audience=self.audience, typ="at+jwt")
        except JWSError as e:
            return self._out("denied", base, reason=f"invalid_token:{e}")
        subject = tok["sub"]
        actor = (tok.get("act") or {}).get("sub")
        base.update(subject=subject, actor=actor)

        # 2. catalog
        spec = TOOLS.get(tool)
        if spec is None:
            return self._out("denied", base, reason="unknown_tool")

        # 3. normalize
        try:
            args = normalize(arguments or {}, spec.schema)
        except NormalizationError as e:
            return self._out("denied", base, reason=f"invalid_arguments:{e}")

        target = args.get(spec.target_key) if spec.target_key else args.get("sales_order")
        resource = self._resource_uri(target)

        # 4. digest
        operation = {"tool": tool, "arguments": args, "resource": resource, "tenant": self.policy.tenant,
                     "env": self.env, "subject": subject, "actor": actor}
        digest = operation_digest(**operation)
        base.update(action=spec.action, resource=resource, operation_digest=digest)

        # 5. PIP
        props: dict[str, Any] = {"env": self.env, "tenant": self.policy.tenant}
        if spec.action in ("UPDATE", "DELETE"):
            try:
                props.update(self.backend.get_attributes(self._cred, target))
            except BackendNotFound:
                return self._out("denied", base, reason="not_found")

        # 6. PDP
        authzen = {
            "subject": {"type": "identity", "id": subject, "properties": {"actor": actor}},
            "action": {"name": spec.action},
            "resource": {"type": f"sap.{spec.entity}", "id": resource, "properties": props},
            "context": {"arguments": args, "operation_digest": digest},
        }
        decision = self.policy.evaluate(authzen)
        dctx = decision["context"]
        obligations = {o["type"]: o["value"] for o in dctx.get("obligations", [])}

        # 7. approval
        approval_jti = None
        if not decision["decision"]:
            if dctx["effect"] != "require_approval":
                return self._out("denied", base, reason=dctx["reason_code"])
            if not approval_request_id:
                try:
                    req = self.approvals.open_request(pep=self.audience, pep_secret=self._approval_secret,
                                                      operation=operation, digest=digest,
                                                      policy_ref=self.policy.ref)
                except ApprovalError as e:
                    return self._out("denied", base, reason=f"approval_service:{e.code}")
                return self._out("approval_required", base, request_id=req.request_id, approval={
                    "request_id": req.request_id,
                    "url": self.approvals.url_for(req.request_id),
                    "expires_in": int(req.expires - time.time()),
                    "summary": req.summary,
                })
            try:
                req = self.approvals.fetch(pep=self.audience, pep_secret=self._approval_secret,
                                           request_id=approval_request_id)
            except ApprovalError as e:
                return self._out("denied", base, reason=f"approval:{e.code}", request_id=approval_request_id)
            if req.status == "pending":
                if time.time() > req.expires:
                    return self._out("denied", base, reason="approval:expired", request_id=req.request_id)
                return self._out("approval_required", base, request_id=req.request_id, approval={
                    "request_id": req.request_id, "url": self.approvals.url_for(req.request_id),
                    "expires_in": int(req.expires - time.time()), "summary": req.summary, "state": "pending"})
            if req.status != "approved" or not req.token:
                return self._out("denied", base, reason="approval:denied_by_approver", request_id=req.request_id)
            try:
                claims = verify(req.token, self.approvals.trusted_keys, issuer=self.approvals.issuer,
                                audience=self.audience, typ="approval+jwt")
            except JWSError as e:
                return self._out("denied", base, reason=f"approval:{e}", request_id=req.request_id)
            if claims["operation_digest"] != digest:
                return self._out("denied", base, reason="approval:digest_mismatch", request_id=req.request_id)
            if claims["policy_ref"] != self.policy.ref:
                return self._out("denied", base, reason="approval:policy_changed", request_id=req.request_id)
            if self.policy.approval.get("four_eyes", True) and claims["approver"] == subject:
                return self._out("denied", base, reason="approval:four_eyes", request_id=req.request_id)
            if not self._consume_jti(claims["jti"], claims["exp"]):
                return self._out("denied", base, reason="approval:replayed", request_id=req.request_id)
            approval_jti = claims["jti"]

        # 8. execute + obligations
        try:
            if spec.action == "READ":
                cap = int(obligations.get("max_records", 1))
                top = int(args.get("top", cap))
                if top < 1:  # top=-1 used to slice rows[:-1] and return everything but one
                    return self._out("denied", base, reason="invalid_arguments:top_must_be_positive")
                top = min(top, cap)
                rows = self.backend.read(self._cred, sales_order=args.get("sales_order"),
                                         sold_to_party=args.get("sold_to_party"), top=top)
                rows, redacted = _redact(rows, spec.entity, set(obligations.get("allow_data_classes", [])))
                return self._out("ok", base, data=rows, redacted=redacted)
            if spec.action == "CREATE":
                data = self.backend.create(self._cred, args)
            elif spec.action == "UPDATE":
                data = self.backend.update(self._cred, target, {k: v for k, v in args.items() if k != "sales_order"})
            else:
                self.backend.delete(self._cred, target)
                data = {"deleted": target}
        except BackendForbidden:
            return self._out("denied", base, reason="backend_forbidden")
        except BackendNotFound:
            return self._out("denied", base, reason="not_found")
        data, redacted = _redact([data], spec.entity, {"public", "internal"})
        return self._out("ok", base, data=data[0], approval_jti=approval_jti, redacted=redacted)


def _redact(rows: list[dict[str, Any]], entity: str, allowed: set[str]) -> tuple[list[dict[str, Any]], list[str]]:
    classes = DATA_CLASSES.get(entity, {})
    hidden: set[str] = set()
    out = []
    for r in rows:
        clean = {}
        for k, v in r.items():
            if classes.get(k, "confidential") in allowed:
                clean[k] = v
            else:
                clean[k] = REDACTED
                hidden.add(k)
        out.append(clean)
    return out, sorted(hidden)  # names only, never values, go to the audit log
