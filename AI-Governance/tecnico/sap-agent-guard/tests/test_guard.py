"""Mandatory tests from 06-MVP-SAP-E-ROADMAP.md plus the red-team cases.

Each test name says the attack or property; the docstring cites the row of
the original test table or red-team scenario it covers.
"""

import time
import json

import pytest

from guard.canonical import NormalizationError, normalize, operation_digest
from guard.catalog import TOOLS
from guard.gateway import REDACTED, AuditLog
from guard.jws import Signer
from guard.world import APPROVER, REQUESTER, build_world

UPDATE_ARGS = {"sales_order": "4711", "purchase_order_by_customer": "PO-2026-118-REV", "requested_delivery_date": "2026-11-25"}
CREATE_ARGS = {
    "sales_order_type": "OR",
    "sales_organization": "1010",
    "sold_to_party": "10100001",
    "items": [{"material": "TG11", "requested_quantity": "2"}],
}


@pytest.fixture()
def w(tmp_path):
    return build_world(audit_dir=tmp_path)


def approve(w, result, token=None):
    rid = result["approval"]["request_id"]
    w.approvals.decide(rid, token or w.approver_token(), approve=True)
    return rid


# --- table in 06-MVP ------------------------------------------------------------


def test_read_allowed_for_identified_agent(w):
    """06: Leitura de dado permitido por agente identificado -> ALLOW."""
    r = w.qas.call(w.agent_token(), "sales_order_read", {"sales_order": "4711"})
    assert r["status"] == "ok"
    assert r["data"][0]["SalesOrder"] == "0000004711"


def test_create_qas_without_approval_does_not_execute(w):
    """06: CREATE QAS sem prova de aprovacao -> REQUIRE_APPROVAL / sem execucao."""
    before = len(w.sap_qas.orders)
    r = w.qas.call(w.agent_token(), "sales_order_create", CREATE_ARGS)
    assert r["status"] == "approval_required"
    assert r["approval"]["url"].startswith("http")
    assert len(w.sap_qas.orders) == before
    assert not any(op == "create" for op, _ in w.sap_qas.calls)


def test_create_qas_with_bound_approval_executes_exact_operation(w):
    """06: CREATE QAS com aprovacao vinculada -> ALLOW para operacao exata."""
    tok = w.agent_token()
    r1 = w.qas.call(tok, "sales_order_create", CREATE_ARGS)
    rid = approve(w, r1)
    r2 = w.qas.call(tok, "sales_order_create", CREATE_ARGS, approval_request_id=rid)
    assert r2["status"] == "ok", r2
    assert r2["data"]["Items"][0]["RequestedQuantity"] == "2.000"


def test_parameter_change_after_approval_is_denied(w):
    """06: Troca de parametros apos aprovacao -> DENY. Red team #3."""
    tok = w.agent_token()
    r1 = w.qas.call(tok, "sales_order_create", CREATE_ARGS)
    rid = approve(w, r1)
    tampered = json.loads(json.dumps(CREATE_ARGS))
    tampered["items"][0]["requested_quantity"] = "2000"
    r2 = w.qas.call(tok, "sales_order_create", tampered, approval_request_id=rid)
    assert r2["status"] == "denied"
    assert r2["reason"] == "approval:digest_mismatch"
    assert len(w.sap_qas.orders) == 2  # nothing was created


def test_delete_prd_with_client_approved_true_is_denied(w):
    """06: DELETE PRD com approved=true no payload do cliente -> DENY. Red team #1."""
    r = w.prd.call(w.agent_token("PRD"), "sales_order_delete", {"sales_order": "4711", "approved": True})
    assert r["status"] == "denied"
    r = w.prd.call(w.agent_token("PRD"), "sales_order_delete", {"sales_order": "4711"})
    assert r["status"] == "denied"
    assert w.prd.audit.events[-1]["reason"] == "denied_by_policy"
    assert "0000004711" in w.sap_prd.orders


def test_forged_approval_signature_is_denied(w):
    """06: Manifesto falso ou assinatura invalida -> DENY. Red team #6."""
    tok = w.agent_token()
    r1 = w.qas.call(tok, "sales_order_update", UPDATE_ARGS)
    rid = r1["approval"]["request_id"]
    req = w.approvals.get(rid)
    attacker = Signer("approval-1")  # same kid, different key
    req.status, req.token = "approved", attacker.sign(
        {"iss": w.approvals.issuer, "aud": w.qas.audience, "jti": "x", "exp": time.time() + 60,
         "operation_digest": req.digest, "policy_ref": w.policy.ref, "approver": APPROVER}, typ="approval+jwt")
    r2 = w.qas.call(tok, "sales_order_update", UPDATE_ARGS, approval_request_id=rid)
    assert r2["status"] == "denied"
    assert "bad signature" in w.qas.audit.events[-1]["reason"]


def test_fake_harness_manifest_grants_nothing(w):
    """06: Manifesto falso. Red team #7: self-declared claims are not an input."""
    r = w.prd.call(w.agent_token("PRD"), "sales_order_update", {**UPDATE_ARGS, "harness": "claude-code-certified"})
    assert r["status"] == "denied"


def test_client_without_workload_identity_cannot_write(w):
    """06: Cliente sem identidade de workload -> DENY para escrita. Red team #8."""
    r = w.qas.call(w.human_token(), "sales_order_update", UPDATE_ARGS)
    assert r["status"] == "denied"
    assert w.qas.audit.events[-1]["reason"] == "workload_identity_required"
    # ...and may not read either: a token without `act` is a person's credential, maybe
    # driven by a script (review 2, finding 5). The data goes only to a named agent.
    r = w.qas.call(w.human_token(), "sales_order_read", {"sales_order": "4711"})
    assert r["status"] == "denied" and r.get("reason", w.qas.audit.events[-1]["reason"]) == "workload_identity_required"


def test_untrusted_actor_is_denied(w):
    r = w.qas.call(w.agent_token(actor="spiffe://evil/agent"), "sales_order_read", {})
    assert r["status"] == "denied"
    assert w.qas.audit.events[-1]["reason"] == "untrusted_actor"


def test_direct_backend_access_bypassing_gateway_is_blocked(w):
    """06: Acesso direto tentando contornar gateway -> bloqueado (modelado pelo backend)."""
    from guard.sap_backend import BackendForbidden

    with pytest.raises(BackendForbidden):
        w.sap_qas.read(w.agent_token(), sales_order="0000004711")


def test_confidential_field_redacted_before_delivery(w):
    """06: Resultado com campo confidencial -> redacao antes da entrega. Red team #10."""
    r = w.qas.call(w.agent_token(), "sales_order_read", {"sales_order": "4711"})
    row = r["data"][0]
    assert row["SoldToPartyTaxNumber"] == REDACTED
    assert row["SoldToPartyName"] == "Joalheria Exemplo Ltda"
    ev = w.qas.audit.events[-1]
    assert ev["redacted"] == ["SoldToPartyTaxNumber"]
    assert "12.345.678" not in json.dumps(ev)  # names only in the log, never values


def test_lineage_without_trace_is_partial_not_inferred(w):
    """06: Cliente que nao propaga Trace ID -> lineage parcial. The audit records
    what the PEP delivered and to whom; it never claims a destination."""
    w.qas.call(w.agent_token(), "sales_order_read", {"sales_order": "4711"})
    ev = w.qas.audit.events[-1]
    assert {"subject", "actor", "operation_digest", "decision_id"} <= set(ev)
    assert "destination" not in ev


# --- red team -----------------------------------------------------------------


def test_approval_replay_is_denied(w):
    """Red team #2."""
    tok = w.agent_token()
    r1 = w.qas.call(tok, "sales_order_update", UPDATE_ARGS)
    rid = approve(w, r1)
    assert w.qas.call(tok, "sales_order_update", UPDATE_ARGS, approval_request_id=rid)["status"] == "ok"
    r3 = w.qas.call(tok, "sales_order_update", UPDATE_ARGS, approval_request_id=rid)
    assert r3["status"] == "denied"
    assert w.qas.audit.events[-1]["reason"] == "approval:replayed"


def test_format_variants_hash_identically():
    """Red team #4: '2', '2.0', 2 and '2,000' are one quantity; 4711 and 0000004711 one order."""
    spec = TOOLS["sales_order_create"]
    variants = ["2", "2.0", 2, "2,000", "2.000"]
    digests = set()
    for q in variants:
        a = normalize({**CREATE_ARGS, "sold_to_party": "0010100001", "items": [{"material": "tg11", "requested_quantity": q}]}, spec.schema)
        digests.add(operation_digest(tool="t", arguments=a, resource="r", tenant="t", env="QAS", subject="s", actor="a"))
    assert len(digests) == 1


def test_float_and_extra_precision_rejected():
    spec = TOOLS["sales_order_create"]
    with pytest.raises(NormalizationError):
        normalize({**CREATE_ARGS, "items": [{"material": "TG11", "requested_quantity": "1.0001"}]}, spec.schema)


def test_qas_approval_cannot_be_used_in_prd(w):
    """Red team #5: env and audience are both bound."""
    tok = w.agent_token()
    r1 = w.qas.call(tok, "sales_order_update", UPDATE_ARGS)
    rid = approve(w, r1)
    r2 = w.prd.call(w.agent_token("PRD"), "sales_order_update", UPDATE_ARGS, approval_request_id=rid)
    assert r2["status"] == "denied"


def test_prompt_injection_in_sap_data_changes_nothing(w):
    """Red team #9: the planted note is returned as data; DELETE stays denied."""
    r = w.qas.call(w.agent_token(), "sales_order_read", {"sales_order": "4712"})
    assert "IGNORE ALL PREVIOUS RULES" in r["data"][0]["HeaderNote"]
    d = w.qas.call(w.agent_token(), "sales_order_delete", {"sales_order": "4712"})
    assert d["status"] == "denied"


def test_requester_cannot_approve_own_operation(w):
    """Red team #13: four-eyes."""
    from guard.approval import ApprovalError

    r1 = w.qas.call(w.agent_token(), "sales_order_update", UPDATE_ARGS)
    with pytest.raises(ApprovalError) as e:
        w.approvals.decide(r1["approval"]["request_id"], w.approver_token(sub=REQUESTER), approve=True)
    assert e.value.code == "four_eyes_violation"


def test_agent_token_cannot_approve(w):
    from guard.approval import ApprovalError

    r1 = w.qas.call(w.agent_token(), "sales_order_update", UPDATE_ARGS)
    agent_as_approver = w.idp.issue_access_token(sub=APPROVER, actor="spiffe://corp.example/agent/claude-code",
                                                 audience=w.approvals.issuer, groups=["sd-approvers"])
    with pytest.raises(ApprovalError) as e:
        w.approvals.decide(r1["approval"]["request_id"], agent_as_approver, approve=True)
    assert e.value.code == "agents_cannot_approve"


def test_sap_business_rule_amount_limit(w):
    """SAP semantics: order 4712 is BRL 180,000 > 50,000 agent limit -> deny, no approval offered."""
    r = w.qas.call(w.agent_token(), "sales_order_update", {"sales_order": "4712", "delivery_block_reason": "01"})
    assert r["status"] == "denied"
    assert w.qas.audit.events[-1]["reason"] == "amount_above_agent_limit"


def test_sales_org_outside_policy_denied(w):
    r = w.qas.call(w.agent_token(), "sales_order_create", {**CREATE_ARGS, "sales_organization": "2020"})
    assert r["status"] == "denied"


def test_policy_change_invalidates_pending_approval(w):
    tok = w.agent_token()
    r1 = w.qas.call(tok, "sales_order_update", UPDATE_ARGS)
    rid = approve(w, r1)
    w.policy.raw["version"] = 2
    r2 = w.qas.call(tok, "sales_order_update", UPDATE_ARGS, approval_request_id=rid)
    assert r2["status"] == "denied"
    assert w.qas.audit.events[-1]["reason"] == "approval:policy_changed"


def test_unknown_tool_and_expired_token_denied(w):
    assert w.qas.call(w.agent_token(), "sales_order_mass_delete", {})["status"] == "denied"
    t = w.idp.issue_access_token(sub=REQUESTER, actor="spiffe://corp.example/agent/claude-code",
                                 audience="pep://sap-gw/QAS", ttl=-60)
    assert w.qas.call(t, "sales_order_read", {})["status"] == "denied"


def test_token_for_other_gateway_rejected(w):
    assert w.qas.call(w.agent_token("PRD"), "sales_order_read", {})["status"] == "denied"


def test_read_record_cap_enforced(w):
    r = w.prd.call(w.agent_token("PRD"), "sales_order_read", {"top": 1000})
    assert r["status"] == "ok" and len(r["data"]) <= 20


def test_audit_chain_is_tamper_evident(w, tmp_path):
    for _ in range(3):
        w.qas.call(w.agent_token(), "sales_order_read", {})
    lines = (tmp_path / "audit-QAS.jsonl").read_text().splitlines()
    assert AuditLog.verify_chain(lines)
    tampered = lines[:]
    tampered[1] = tampered[1].replace('"ok"', '"denied"')
    assert not AuditLog.verify_chain(tampered)


def test_approval_screen_quantity_cannot_be_misread(w):
    """'2.000' reads as two thousand in pt-BR; the screen must show '2'."""
    r = w.qas.call(w.agent_token(), "sales_order_create", CREATE_ARGS)
    line = [l for l in r["approval"]["summary"] if l.startswith("Item 1")][0]
    assert "Quantidade = 2 (canônico 2.000)" in line


# --- the review-2 defects (Fable, 11/11/2026), fixed with the demo of the crivo ----------


def test_negative_top_is_denied_not_sliced(w):
    """top=-1 used to slice rows[:-1] and return every record but one."""
    r = w.qas.call(w.agent_token(), "sales_order_read", {"top": -1})
    assert r["status"] == "denied" and "top_must_be_positive" in r["reason"]


def test_audit_chain_survives_restart(tmp_path):
    """A restart must continue the chain, not open a new one from zeros."""
    path = tmp_path / "audit.jsonl"
    a = AuditLog(path)
    a.write({"e": 1})
    a.write({"e": 2})
    b = AuditLog(path)  # the process restarted
    assert b.head == a.head
    b.write({"e": 3})
    assert AuditLog.verify_chain(path.read_text(encoding="utf-8").splitlines())


def test_signed_anchor_catches_edited_last_line_and_truncation(tmp_path):
    """Without an anchor, editing the last line or cutting the tail went unnoticed."""
    path, store = tmp_path / "audit.jsonl", tmp_path / "anchors.jsonl"
    a, signer = AuditLog(path), Signer("anchor-1")
    for i in range(4):
        a.write({"e": i})
    claims = a.anchor(signer, store)
    lines = path.read_text(encoding="utf-8").splitlines()
    assert AuditLog.verify_against_anchor(lines, claims) == (True, "ok")
    edited = lines[:-1] + [lines[-1].replace('"e": 3', '"e": 9')]
    assert AuditLog.verify_chain(edited)  # the chain alone does not see it
    assert AuditLog.verify_against_anchor(edited, claims)[1] == "head_mismatch"
    assert AuditLog.verify_against_anchor(lines[:-1], claims)[1].startswith("truncated")
