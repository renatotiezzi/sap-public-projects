"""Tool catalog: what each MCP tool means in SAP terms.

The mapping from tool to (entity, action) lives on the gateway, not in the
MCP server's tool description. A malicious or confused MCP server can rename
or re-describe a tool; it cannot change what the gateway thinks the call does.
"""

from __future__ import annotations

from dataclasses import dataclass

from .canonical import Field


@dataclass(frozen=True)
class ToolSpec:
    name: str
    entity: str
    action: str  # READ | CREATE | UPDATE | DELETE
    schema: dict[str, Field]
    target_key: str | None = None  # argument that identifies the existing record


ITEM = {
    "material": Field("code", max_len=40, required=True),
    "requested_quantity": Field("decimal", scale=3, required=True),
}

TOOLS: dict[str, ToolSpec] = {
    "sales_order_read": ToolSpec(
        "sales_order_read",
        "SalesOrder",
        "READ",
        {
            "sales_order": Field("doc_number", length=10),
            "sold_to_party": Field("doc_number", length=10),
            "top": Field("decimal", scale=0),
        },
    ),
    "sales_order_create": ToolSpec(
        "sales_order_create",
        "SalesOrder",
        "CREATE",
        {
            "sales_order_type": Field("code", max_len=4, required=True),
            "sales_organization": Field("code", max_len=4, required=True),
            "sold_to_party": Field("doc_number", length=10, required=True),
            "purchase_order_by_customer": Field("string", max_len=35),
            "requested_delivery_date": Field("date"),
            "items": Field("items", required=True, item_schema=ITEM),
        },
    ),
    "sales_order_update": ToolSpec(
        "sales_order_update",
        "SalesOrder",
        "UPDATE",
        {
            "sales_order": Field("doc_number", length=10, required=True),
            "purchase_order_by_customer": Field("string", max_len=35),
            "requested_delivery_date": Field("date"),
            "delivery_block_reason": Field("code", max_len=2),
        },
        target_key="sales_order",
    ),
    "sales_order_delete": ToolSpec(
        "sales_order_delete",
        "SalesOrder",
        "DELETE",
        {"sales_order": Field("doc_number", length=10, required=True)},
        target_key="sales_order",
    ),
}

# Data classification of fields the backend can return. Anything a READ
# returns that is not listed here is treated as "confidential" (default deny).
DATA_CLASSES: dict[str, dict[str, str]] = {
    "SalesOrder": {
        "SalesOrder": "internal",
        "SalesOrderType": "internal",
        "SalesOrganization": "internal",
        "SoldToParty": "internal",
        "SoldToPartyName": "internal",
        "SoldToPartyTaxNumber": "confidential",  # CPF/CNPJ: LGPD personal data
        "PurchaseOrderByCustomer": "internal",
        "RequestedDeliveryDate": "internal",
        "DeliveryBlockReason": "internal",
        "TotalNetAmount": "internal",
        "TransactionCurrency": "public",
        "HeaderNote": "internal",
        "Items": "internal",
    }
}
