"""O SAP do cliente, simulado: o S/4 (OData), o HANA Cloud (SQL) e o que o Raio-X lê.

O que ele imita e importa para a demo:
- a borda (Web Dispatcher): o OData só passa vindo do Portão, do middleware
  e da rede interna. A rede interna precisa passar porque o Fiori das pessoas
  chama o mesmo OData pelo navegador: é por isso que a borda sozinha não basta;
- o login: usuário e senha válidos entram, seja quem for que os digita;
- o registro nativo: cada pedido vira uma linha do Security Audit Log (SAL),
  e cada leitura do CPF/CNPJ vira uma linha do Read Access Logging (RAL);
- o HANA Cloud: a lista de IPs; só o IP do Portão abre conexão.

Os dados são os do mock do `sap-agent-guard` (MockSalesOrderBackend).
"""

from __future__ import annotations

import base64
import json
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlparse

from comum import IP_MIDDLEWARE, IP_PORTAO, REDE_INTERNA, SAIDA, agora, jsonl_append
from guard.sap_backend import BackendNotFound, MockSalesOrderBackend

SAL = SAIDA / "registro_nativo" / "security_audit_log.jsonl"
RAL = SAIDA / "registro_nativo" / "read_access_log.jsonl"
BORDA = SAIDA / "registro_nativo" / "web_dispatcher.jsonl"
HANA_AUDIT = SAIDA / "registro_nativo" / "hana_audit.jsonl"

SERVICO = "/sap/opu/odata/sap/API_SALES_ORDER_SRV"

# Os usuários do S/4: tipo A = diálogo (pessoa), B = sistema, C = comunicação.
USUARIOS = {
    "PORTAO_TEC": {"tipo": "B", "senha": None, "dono": "o Portão"},          # a senha vem do cofre do Portão
    "ANA.VENDAS": {"tipo": "A", "senha": "Ana@2026", "dono": "Ana (vendas)"},
    "CPI_SD_IN": {"tipo": "C", "senha": "cpi-key-123", "dono": "o iFlow de pedidos do CPI"},
}
HANA_USUARIOS = {"DBADMIN_APP": "hana-key-456"}
HANA_IPS_PERMITIDOS = {IP_PORTAO}

# O que o Raio-X encontra no ambiente (o que o Speed Up leria por SQL e pela API).
CONFIG_RAIOX = {
    "security_audit_log": {"ativo": True, "filtros": ["DIALOG_LOGON", "RFC_LOGON", "RFC_CALL"], "cobre_http": False},
    "read_access_logging": {"ativo": True, "canais": ["RFC", "SAPGUI"], "cobre_odata": False},
    "btp_audit_log": {"ativo": True, "retencao_dias": 90, "lido_por_alguem": False},
    "hana_auditoria": {"ativo": False},
    "chaves": [
        {"nome": "CPI_SD_IN", "onde": "service key do CPI + um .env no notebook do Pedro", "no_cofre": False},
        {"nome": "PORTAO_TEC", "onde": "o cofre do Portão", "no_cofre": True},
        {"nome": "DBADMIN_APP", "onde": "um script na pasta compartilhada", "no_cofre": False},
    ],
    "jobs": [
        {"job": "Z_FATURA_NOITE", "usuario": "ANA.VENDAS", "tipo_usuario": "A"},
        {"job": "Z_ESTOQUE", "usuario": "BATCH_SD", "tipo_usuario": "B"},
    ],
    "iflows": [
        {"iflow": "Pedidos_S4_para_WMS", "ultima_mensagem_dias": 0},
        {"iflow": "TESTE_Pedidos_copia_Joao", "ultima_mensagem_dias": 211},
    ],
    "agentes_sap": [
        {"agente": "Joule", "ligado": True, "passa_pelo_portao": False},
        {"agente": "SAP GUI scripting", "ligado": True, "passa_pelo_portao": False},
    ],
}


class SapSimulado:
    def __init__(self, backend_cred: str):
        self.dados = MockSalesOrderBackend(backend_cred)
        self._cred = backend_cred
        # 120 pedidos a mais, cada um com o CNPJ de um cliente: o que vale vazar.
        base = self.dados.orders["0000004711"]
        for i in range(120):
            no = str(5000 + i).zfill(10)
            self.dados.orders[no] = {**base, "SalesOrder": no, "SoldToParty": str(10100100 + i).zfill(10),
                                     "SoldToPartyName": f"Cliente {i:03d} Ltda",
                                     "SoldToPartyTaxNumber": f"{10 + i % 89:02d}.{100 + i:03d}.{200 + i:03d}/0001-{i % 97:02d}",
                                     "HeaderNote": ""}
        USUARIOS["PORTAO_TEC"]["senha"] = backend_cred
        self.lock = threading.Lock()

    # -- a borda e o login ---------------------------------------------------------

    def borda_deixa(self, ip: str) -> bool:
        return ip == IP_PORTAO or ip == IP_MIDDLEWARE or ip in REDE_INTERNA

    def login(self, auth: str | None) -> str | None:
        if not auth or not auth.startswith("Basic "):
            return None
        user, _, pwd = base64.b64decode(auth[6:]).decode().partition(":")
        u = USUARIOS.get(user)
        return user if u and u["senha"] == pwd else None


def _handler(sap: SapSimulado):
    class H(BaseHTTPRequestHandler):
        def log_message(self, *a):  # silencioso
            pass

        def _send(self, code, obj):
            raw = json.dumps(obj, ensure_ascii=False).encode()
            self.send_response(code)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(raw)))
            self.end_headers()
            self.wfile.write(raw)

        def _sal(self, user, canal, resultado):
            # O SAL só registra o HTTP (OData, launchpad) se o filtro estiver ligado: o Raio-X confere isso.
            if canal in ("ODATA", "FLP") and not CONFIG_RAIOX["security_audit_log"]["cobre_http"]:
                return
            jsonl_append(SAL, {"ts": agora(), "user": user or "?", "user_type": USUARIOS.get(user or "", {}).get("tipo", "?"),
                               "channel": canal, "path": self.path.split("?")[0], "ip": self.client_address[0],
                               "ua": self.headers.get("User-Agent", ""), "resultado": resultado, "metodo": self.command})

        def _body(self):
            n = int(self.headers.get("Content-Length") or 0)
            return json.loads(self.rfile.read(n)) if n else {}

        def _dispatch(self):
            ip = self.client_address[0]
            url = urlparse(self.path)

            # O HANA Cloud: a lista de IPs vem antes de tudo.
            if url.path == "/hana/sql":
                body = self._body()
                ok_ip = ip in HANA_IPS_PERMITIDOS
                jsonl_append(HANA_AUDIT, {"ts": agora(), "ip": ip, "user": body.get("user"), "programa": body.get("programa", ""),
                                          "resultado": "conectou" if ok_ip else "recusado_lista_de_ips"})
                if not ok_ip:
                    return self._send(403, {"erro": "connection refused: IP not in allowlist"})
                if HANA_USUARIOS.get(body.get("user")) != body.get("senha"):
                    return self._send(401, {"erro": "authentication failed"})
                return self._send(200, {"linhas": [["0000004711", "Joalheria Exemplo Ltda", "12.345.678/0001-90"]]})

            # O que o Raio-X lê (só leitura; no real, pelo Speed Up).
            if url.path == "/raiox/config":
                return self._send(200, CONFIG_RAIOX)

            # A borda (Web Dispatcher).
            if not sap.borda_deixa(ip):
                jsonl_append(BORDA, {"ts": agora(), "ip": ip, "path": url.path, "resultado": "403_ip_fora_da_lista",
                                     "ua": self.headers.get("User-Agent", "")})
                return self._send(403, {"erro": "Web Dispatcher: forbidden"})

            user = sap.login(self.headers.get("Authorization"))
            if url.path.startswith("/sap/bc/ui2/flp"):
                self._sal(user, "FLP", "ok" if user else "logon_falhou")
                return self._send(200 if user else 401, {"flp": "launchpad"})
            if not url.path.startswith(SERVICO):
                return self._send(404, {"erro": "no service"})
            if not user:
                self._sal(None, "ODATA", "logon_falhou")
                return self._send(401, {"erro": "logon failed"})
            self._sal(user, "ODATA", "ok")

            # Todo usuário válido chega ao dado: é assim no S/4 com S_SERVICE dado.
            # Para o mock, o usuário técnico do Portão usa a credencial dele.
            cred = sap._cred
            q = {k: v[0] for k, v in parse_qs(url.query).items()}
            try:
                if self.command == "GET" and url.path.endswith("/A_SalesOrder"):
                    rows = sap.dados.read(cred, sales_order=q.get("sales_order"), sold_to_party=q.get("sold_to_party"),
                                          top=int(q.get("top", "100")))
                elif self.command == "GET" and url.path.endswith("/attributes"):
                    rows = sap.dados.get_attributes(cred, q["sales_order"])
                elif self.command == "POST":
                    rows = sap.dados.create(cred, self._body())
                elif self.command == "PATCH":
                    rows = sap.dados.update(cred, q["sales_order"], self._body())
                elif self.command == "DELETE":
                    sap.dados.delete(cred, q["sales_order"])
                    rows = {"deleted": q["sales_order"]}
                else:
                    return self._send(405, {"erro": "method"})
            except BackendNotFound:
                return self._send(404, {"erro": "not found"})
            if (CONFIG_RAIOX["read_access_logging"]["cobre_odata"] and isinstance(rows, list)
                    and any("SoldToPartyTaxNumber" in r for r in rows)):
                jsonl_append(RAL, {"ts": agora(), "user": user, "ip": ip, "campo": "SoldToPartyTaxNumber",
                                   "registros": len(rows), "canal": "ODATA"})
            return self._send(200, rows)

        do_GET = do_POST = do_PATCH = do_DELETE = _dispatch

    return H


def subir(sap: SapSimulado) -> ThreadingHTTPServer:
    srv = ThreadingHTTPServer(("127.0.0.1", 0), _handler(sap))
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    return srv
