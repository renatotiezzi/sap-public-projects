"""Wires a complete local environment: IdP, approval service, mock SAP and
one gateway per SAP system (QAS and PRD). Used by the tests, the demo and
the local server."""

from __future__ import annotations

import secrets
from dataclasses import dataclass
from pathlib import Path

from .approval import ApprovalService
from .gateway import AuditLog, Gateway
from .idp import MockIdP
from .policy import Policy
from .sap_backend import MockSalesOrderBackend

POLICY_PATH = Path(__file__).resolve().parent.parent / "policies" / "enterprise-sap-sd-v1.yaml"
AGENT = "spiffe://corp.example/agent/claude-code"
AGENT_SPEEDUP = "spiffe://corp.example/agent/speedup"
CLIENT_OF = {AGENT: "claude-code", AGENT_SPEEDUP: "speedup-desktop"}
REQUESTER = "idp://corp/users/42"
APPROVER = "idp://corp/users/17"


@dataclass
class World:
    idp: MockIdP
    approvals: ApprovalService
    sap_qas: MockSalesOrderBackend
    sap_prd: MockSalesOrderBackend
    qas: Gateway
    prd: Gateway
    policy: Policy

    def agent_token(self, env: str = "QAS", sub: str = REQUESTER, actor: str | None = AGENT) -> str:
        return self.idp.issue_access_token(sub=sub, actor=actor, audience=f"pep://sap-gw/{env}",
                                           client_id=CLIENT_OF.get(actor or "", None))

    def human_token(self, env: str = "QAS") -> str:
        return self.idp.issue_access_token(sub=REQUESTER, audience=f"pep://sap-gw/{env}")

    def approver_token(self, sub: str = APPROVER, groups=("sd-approvers",)) -> str:
        return self.idp.issue_access_token(sub=sub, audience=self.approvals.issuer, groups=list(groups))


def build_world(*, audit_dir: Path | None = None, approval_base_url: str = "http://127.0.0.1:8781") -> World:
    policy = Policy.load(POLICY_PATH)
    idp = MockIdP()
    secrets_by_pep = {f"pep://sap-gw/{e}": secrets.token_urlsafe(24) for e in ("QAS", "PRD")}
    approvals = ApprovalService(
        base_url=approval_base_url,
        registered_peps=secrets_by_pep,
        idp_keys=idp.trusted_keys,
        idp_issuer=idp.issuer,
        approver_group=policy.approval.get("approver_group", "sd-approvers"),
        four_eyes=policy.approval.get("four_eyes", True),
        ttl=int(policy.approval.get("ttl_seconds", 120)),
    )
    gws = {}
    backends = {}
    for env in ("QAS", "PRD"):
        cred = secrets.token_urlsafe(24)
        backends[env] = MockSalesOrderBackend(cred)
        gws[env] = Gateway(
            env=env,
            policy=policy,
            backend=backends[env],
            backend_credential=cred,
            idp_keys=idp.trusted_keys,
            idp_issuer=idp.issuer,
            approvals=approvals,
            approval_secret=secrets_by_pep[f"pep://sap-gw/{env}"],
            audit=AuditLog(audit_dir / f"audit-{env}.jsonl" if audit_dir else None),
        )
    return World(idp, approvals, backends["QAS"], backends["PRD"], gws["QAS"], gws["PRD"], policy)
