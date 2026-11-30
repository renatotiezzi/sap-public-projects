"""Canonicalization and the operation digest (spec section B1).

The digest is the anchor of the whole approval model: an approval is valid for
exactly one canonical operation. Two rules make it safe:

1. Only the PEP computes it. A digest sent by a client is never trusted.
2. Arguments are normalized per field type BEFORE hashing, so "10", "10.0"
   and 10 hash the same and a format change cannot slip past an approval.

Unknown argument fields are rejected, not ignored: an input the policy does
not see is an input nobody evaluated (the COAZ-MCP draft calls this gap out).
"""

from __future__ import annotations

import hashlib
import json
import re
from dataclasses import dataclass
from datetime import date
from decimal import Decimal, InvalidOperation
from typing import Any


class NormalizationError(ValueError):
    """An argument could not be mapped to its canonical form."""


def jcs(obj: Any) -> str:
    """Deterministic JSON (RFC 8785 subset).

    Floats are forbidden on purpose: every number is normalized to a decimal
    string first, which sidesteps JCS's IEEE-754 number serialization rules.
    """

    def _check(o: Any) -> None:
        if isinstance(o, float):
            raise NormalizationError("floats must be normalized to decimal strings before hashing")
        if isinstance(o, dict):
            for v in o.values():
                _check(v)
        elif isinstance(o, list):
            for v in o:
                _check(v)

    _check(obj)
    return json.dumps(obj, sort_keys=True, separators=(",", ":"), ensure_ascii=False)


# --- field types -------------------------------------------------------------


@dataclass(frozen=True)
class Field:
    kind: str  # "doc_number" | "decimal" | "date" | "string" | "code" | "items"
    length: int = 10  # doc_number: zero-padded length (VBELN = 10)
    scale: int = 3  # decimal: fixed scale (SAP quantities use 3)
    max_len: int = 80  # string / code
    required: bool = False
    item_schema: dict[str, "Field"] | None = None


_ALNUM = re.compile(r"^[A-Za-z0-9_\-]+$")


def _norm_doc_number(v: Any, f: Field) -> str:
    s = str(v).strip()
    if not s.isdigit() or len(s) > f.length:
        raise NormalizationError(f"invalid document number {v!r}")
    return s.zfill(f.length)  # SAP ALPHA conversion: 4711 -> 0000004711


def _norm_decimal(v: Any, f: Field) -> str:
    if isinstance(v, bool):
        raise NormalizationError("boolean is not a decimal")
    try:
        d = Decimal(str(v).strip().replace(",", ".")) if not isinstance(v, Decimal) else v
    except InvalidOperation as e:
        raise NormalizationError(f"invalid decimal {v!r}") from e
    if not d.is_finite():
        raise NormalizationError(f"invalid decimal {v!r}")
    q = Decimal(1).scaleb(-f.scale)
    if d != d.quantize(q):
        raise NormalizationError(f"{v!r} has more than {f.scale} decimal places")
    return str(d.quantize(q))


def _norm_date(v: Any, f: Field) -> str:
    s = str(v).strip()
    m = re.fullmatch(r"(\d{4})-?(\d{2})-?(\d{2})", s)  # ISO or SAP DATS (YYYYMMDD)
    if not m:
        raise NormalizationError(f"invalid date {v!r}")
    try:
        return date(int(m[1]), int(m[2]), int(m[3])).isoformat()
    except ValueError as e:
        raise NormalizationError(f"invalid date {v!r}") from e


def _norm_string(v: Any, f: Field) -> str:
    if not isinstance(v, (str, int)) or isinstance(v, bool):
        raise NormalizationError(f"expected text, got {type(v).__name__}")
    s = " ".join(str(v).split())  # collapse whitespace
    if len(s) > f.max_len:
        raise NormalizationError(f"text longer than {f.max_len}")
    return s


def _norm_code(v: Any, f: Field) -> str:
    s = _norm_string(v, f).upper()
    if s and not _ALNUM.match(s):
        raise NormalizationError(f"invalid code {v!r}")
    return s


def normalize(args: dict[str, Any], schema: dict[str, Field]) -> dict[str, Any]:
    if not isinstance(args, dict):
        raise NormalizationError("arguments must be an object")
    unknown = sorted(set(args) - set(schema))
    if unknown:
        raise NormalizationError(f"unmapped argument(s): {', '.join(unknown)}")
    out: dict[str, Any] = {}
    for name, f in schema.items():
        if name not in args or args[name] is None:
            if f.required:
                raise NormalizationError(f"missing required argument {name}")
            continue
        v = args[name]
        if f.kind == "doc_number":
            out[name] = _norm_doc_number(v, f)
        elif f.kind == "decimal":
            out[name] = _norm_decimal(v, f)
        elif f.kind == "date":
            out[name] = _norm_date(v, f)
        elif f.kind == "string":
            out[name] = _norm_string(v, f)
        elif f.kind == "code":
            out[name] = _norm_code(v, f)
        elif f.kind == "items":
            if not isinstance(v, list) or not v:
                raise NormalizationError(f"{name} must be a non-empty list")
            out[name] = [normalize(i, f.item_schema or {}) for i in v]
        else:  # pragma: no cover - schema bug
            raise NormalizationError(f"unknown field kind {f.kind}")
    return out


def operation_digest(
    *, tool: str, arguments: dict[str, Any], resource: str, tenant: str, env: str, subject: str, actor: str | None
) -> str:
    material = {
        "method": "tools/call",
        "tool": tool,
        "arguments": arguments,
        "resource": resource,
        "tenant": tenant,
        "env": env,
        "subject": subject,
        "actor": actor,
    }
    return "sha256:" + hashlib.sha256(jcs(material).encode("utf-8")).hexdigest()
