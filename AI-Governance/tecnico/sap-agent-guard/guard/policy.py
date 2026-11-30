"""Policy Decision Point with an AuthZEN-shaped interface.

`evaluate()` takes an AuthZEN Access Evaluation request
(subject / action / resource / context) and returns
`{"decision": bool, "context": {...}}`. The `context` carries the parts the
AuthZEN 1.0 base spec leaves open and the proposed extension defines:
`reason_code`, `effect` (allow | deny | require_approval) and `obligations`.

Swapping this class for a remote AuthZEN PDP (Cerbos, Topaz, OPA behind an
AuthZEN facade...) only requires putting `effect` and `obligations` in the
response context.
"""

from __future__ import annotations

from dataclasses import dataclass
from decimal import Decimal
from pathlib import Path
from typing import Any

import yaml


def _deny(reason: str, ref: str) -> dict[str, Any]:
    return {"decision": False, "context": {"effect": "deny", "reason_code": reason, "policy_ref": ref}}


@dataclass
class Policy:
    raw: dict[str, Any]

    @classmethod
    def load(cls, path: str | Path) -> "Policy":
        return cls(yaml.safe_load(Path(path).read_text(encoding="utf-8")))

    @property
    def ref(self) -> str:
        return f"{self.raw['policy_id']}@{self.raw['version']}"

    @property
    def tenant(self) -> str:
        return self.raw["tenant"]

    @property
    def approval(self) -> dict[str, Any]:
        return self.raw.get("approval", {})

    # -- the decision ----------------------------------------------------------

    def evaluate(self, req: dict[str, Any]) -> dict[str, Any]:
        ref = self.ref
        subject, action, resource = req["subject"], req["action"]["name"], req["resource"]
        props = resource.get("properties", {})
        actor = subject.get("properties", {}).get("actor")
        ident = self.raw.get("identity", {})

        if props.get("tenant") != self.tenant:
            return _deny("wrong_tenant", ref)
        if actor is None:
            if action not in ident.get("no_actor_allowed_actions", []):
                return _deny("workload_identity_required", ref)
        elif actor not in ident.get("trusted_actors", []):
            return _deny("untrusted_actor", ref)

        entity = resource["type"].removeprefix("sap.")
        rule = self.raw.get("environments", {}).get(props.get("env"), {}).get(entity, {}).get(action)
        if not rule:
            return _deny("no_rule_default_deny", ref)

        effect = rule.get("effect", "deny")
        if effect == "deny":
            return _deny("denied_by_policy", ref)

        args = req.get("context", {}).get("arguments", {})
        orgs = rule.get("allowed_sales_orgs")
        if orgs is not None:
            org = args.get("sales_organization") or props.get("SalesOrganization")
            if org not in orgs:
                return _deny("sales_org_not_allowed", ref)

        for cond in rule.get("deny_if", []):
            if _matches(cond, req):
                return _deny(cond.get("reason", "condition_denied"), ref)

        obligations: list[dict[str, Any]] = []
        if action == "READ":
            obligations.append({"type": "max_records", "value": int(rule.get("max_records", 1))})
            obligations.append({"type": "allow_data_classes", "value": list(rule.get("allow_data_classes", []))})
        else:
            obligations.append({"type": "max_records", "value": 1})

        if effect == "allow":
            return {"decision": True, "context": {"effect": "allow", "reason_code": "allowed",
                                                  "policy_ref": ref, "obligations": obligations}}
        if effect == "require_approval":
            return {"decision": False, "context": {"effect": "require_approval", "reason_code": "approval_required",
                                                   "policy_ref": ref, "obligations": obligations}}
        return _deny("unknown_effect", ref)


def _lookup(path: str, req: dict[str, Any]) -> Any:
    head, _, field = path.partition(".")
    if head == "resource":
        return req["resource"].get("properties", {}).get(field)
    if head == "arguments":
        return req.get("context", {}).get("arguments", {}).get(field)
    return None


def _matches(cond: dict[str, Any], req: dict[str, Any]) -> bool:
    value = _lookup(cond["attr"], req)
    if value is None:
        return True  # attribute missing -> treat the guard as tripped (fail closed)
    for op in ("gt", "ge", "lt", "le", "eq"):
        if op in cond:
            a, b = Decimal(str(value)), Decimal(str(cond[op]))
            return {"gt": a > b, "ge": a >= b, "lt": a < b, "le": a <= b, "eq": a == b}[op]
    return False
