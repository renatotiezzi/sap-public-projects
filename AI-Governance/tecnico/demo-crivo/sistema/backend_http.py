"""O adaptador do Portão para o SAP simulado: HTTP de verdade, saindo do IP do Portão,
com o usuário técnico cuja senha mora só no cofre do Portão."""

from __future__ import annotations

import base64
from urllib.parse import urlencode

from comum import IP_PORTAO, http
from guard.sap_backend import BackendForbidden, BackendNotFound

SERVICO = "/sap/opu/odata/sap/API_SALES_ORDER_SRV"


class HttpSapBackend:
    def __init__(self, base: str):
        self.base = base

    def _req(self, cred: str, method: str, path: str, query: dict | None = None, body=None):
        auth = "Basic " + base64.b64encode(f"PORTAO_TEC:{cred}".encode()).decode()
        q = ("?" + urlencode({k: v for k, v in (query or {}).items() if v is not None})) if query else ""
        st, _, payload = http(method, f"{self.base}{SERVICO}{path}{q}", body=body, origem=IP_PORTAO,
                              headers={"Authorization": auth, "User-Agent": "rievo-portao/0.2"})
        if st in (401, 403):
            raise BackendForbidden(str(st))
        if st == 404:
            raise BackendNotFound(path)
        return payload

    def read(self, cred, *, sales_order=None, sold_to_party=None, top=20):
        return self._req(cred, "GET", "/A_SalesOrder", {"sales_order": sales_order, "sold_to_party": sold_to_party, "top": top})

    def get_attributes(self, cred, sales_order):
        return self._req(cred, "GET", "/attributes", {"sales_order": sales_order})

    def create(self, cred, data):
        return self._req(cred, "POST", "/A_SalesOrder", body=data)

    def update(self, cred, sales_order, data):
        return self._req(cred, "PATCH", "/A_SalesOrder", {"sales_order": sales_order}, body=data)

    def delete(self, cred, sales_order):
        self._req(cred, "DELETE", "/A_SalesOrder", {"sales_order": sales_order})
