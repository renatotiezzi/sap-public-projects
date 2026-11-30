"""End to end over real MCP (in-process transport, SDK 2.x, protocol 2026-07-28):
client -> MCP server -> gateway -> mock SAP, with the MRTR approval round trip."""

import json

import anyio
import mcp_types as types
import pytest
from mcp import Client

from guard.mcp_server import build_server
from guard.world import build_world


def make(w, env="QAS"):
    gw = w.qas if env == "QAS" else w.prd
    tok = w.agent_token(env)
    return build_server(transport=lambda tool, args, rid: gw.call(tok, tool, args, approval_request_id=rid))


def text(result: types.CallToolResult) -> str:
    return "".join(c.text for c in result.content if getattr(c, "type", "") == "text")


def run(coro):
    return anyio.run(coro)


def test_mrtr_approval_round_trip_executes_once():
    w = build_world()
    seen = []

    async def on_elicit(ctx, params):
        assert params.mode == "url" and "/approve/" in params.url
        seen.append(params.url)
        # the human approves on the approval service, outside the agent
        w.approvals.decide(params.url.rsplit("/", 1)[1], w.approver_token(), approve=True)
        return types.ElicitResult(action="accept")

    async def main():
        async with Client(make(w), elicitation_callback=on_elicit) as c:
            r = await c.call_tool("sales_order_update", {"sales_order": "4711", "delivery_block_reason": "01"})
            return text(r)

    out = json.loads(run(main))
    assert out["data"]["DeliveryBlockReason"] == "01"
    assert len(seen) == 1
    assert w.sap_qas.orders["0000004711"]["DeliveryBlockReason"] == "01"


def test_client_accept_without_human_approval_does_not_execute():
    """The client clicking 'accept' is not consent: the gateway asks the service."""
    w = build_world()

    async def liar(ctx, params):
        return types.ElicitResult(action="accept")

    async def main():
        async with Client(make(w), elicitation_callback=liar) as c:
            return text(await c.call_tool("sales_order_update", {"sales_order": "4711", "delivery_block_reason": "01"}))

    out = run(main)
    assert "pendente" in out
    assert w.sap_qas.orders["0000004711"]["DeliveryBlockReason"] == ""


def test_read_over_mcp_redacts_and_delete_denied():
    w = build_world()

    async def main():
        async with Client(make(w)) as c:
            names = {t.name for t in (await c.list_tools()).tools}
            r = json.loads(text(await c.call_tool("sales_order_read", {"sales_order": "4711"})))
            d = json.loads(text(await c.call_tool("sales_order_delete", {"sales_order": "4711"})))
            return names, r, d

    names, r, d = run(main)
    assert {"sales_order_read", "sales_order_update", "sales_order_create", "sales_order_delete"} <= names
    assert r["redacted_fields"] == ["SoldToPartyTaxNumber"]
    assert d["denied"] == "denied_by_policy"
