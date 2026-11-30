"""A Ronda: o job que lê os registros em ciclos e alerta, e o Raio-X do ambiente.

Na demo o ciclo é de 0,5 segundo; no desenho, 5 minutos, com alvo de 15 e
limite de uma hora. A demora medida aqui é só a do nosso lado: a demora do
SAP real para gravar o Security Audit Log e o BTP Audit Log não está medida.
"""

from __future__ import annotations

import threading
import time
from pathlib import Path

from comum import IP_MIDDLEWARE, IP_PORTAO, agora, http, jsonl_read
from guard import detector as det
from guard.gateway import AuditLog
from guard.jws import JWSError, verify
from sistema.alertas import alertar
from sistema.sap_simulado import BORDA, HANA_AUDIT, SAL

det.MIDDLEWARE_IPS = {IP_MIDDLEWARE, IP_PORTAO}   # quem pode usar usuário técnico: o CPI e o Portão
JANELA_CUSTODIA_S = 2.0                            # demo; no real, o tempo do gancho do provedor


class Ronda:
    def __init__(self, portao, audit_path: Path, ancoras_path: Path, ciclo: float = 0.5):
        self.p = portao
        self.audit_path, self.ancoras_path = audit_path, ancoras_path
        self.ciclo = ciclo
        self.detector = det.Detector()
        self.lidos = {"sal": 0, "borda": 0, "hana": 0}
        self.ja = set()
        self.ciclos = 0
        self._stop = threading.Event()

    def _uma(self, chave: str) -> bool:
        if chave in self.ja:
            return False
        self.ja.add(chave)
        return True

    def ciclo_unico(self) -> None:
        self.ciclos += 1
        # 1. o Security Audit Log do S/4
        sal = jsonl_read(SAL)
        for e in sal[self.lidos["sal"]:]:
            if e["resultado"] != "ok":
                continue
            acao = self.detector.feed(det.Event(e["ts"], e["user"], e["user_type"], e["channel"], e["path"], e["ip"], e["ua"]))
            if acao and acao.kind == "LOCK" and self._uma(f"robo:{e['user']}"):
                alertar(origem="ronda", gravidade="alta", titulo="Robô usando o login de uma pessoa", evento_ts=e["ts"], quem=e["user"],
                        detalhe=f"O usuário de diálogo {e['user']} chamou o OData como máquina (de {e['ip']}, '{e['ua']}'): "
                                f"pontos {acao.score}, sinais {', '.join(acao.reasons)}. Pedir confirmação à pessoa pelo celular (step-up).")
            if acao and acao.kind == "ALERT" and self._uma(f"chave:{e['user']}:{e['ip']}"):
                alertar(origem="ronda", gravidade="alta", titulo="Usuário de integração usado fora do middleware", evento_ts=e["ts"], quem=e["user"],
                        detalhe=f"O usuário técnico {e['user']} entrou de {e['ip']}, que não é o CPI nem o Portão: a chave vazou. Cortar a chave no monitor.")
        self.lidos["sal"] = len(sal)
        # 2. a borda (Web Dispatcher)
        borda = jsonl_read(BORDA)
        for e in borda[self.lidos["borda"]:]:
            if self._uma(f"borda:{e['ip']}"):
                alertar(origem="ronda", gravidade="media", titulo="Tentativa de entrar no S/4 por fora do Portão", evento_ts=e["ts"],
                        detalhe=f"{e['ip']} pediu {e['path']} ('{e['ua']}') e a borda recusou (403).")
        self.lidos["borda"] = len(borda)
        # 3. o HANA Cloud
        hana = jsonl_read(HANA_AUDIT)
        for e in hana[self.lidos["hana"]:]:
            if e["resultado"] != "conectou" and self._uma(f"hana:{e['ip']}:{e['user']}"):
                alertar(origem="ronda", gravidade="alta", titulo="Conexão direta ao HANA Cloud recusada", evento_ts=e["ts"], quem=e["user"] or "",
                        detalhe=f"{e['ip']} tentou o HANA com o usuário {e['user']} (programa '{e['programa']}'); a lista de IPs recusou. "
                                f"A senha desse usuário está fora do cofre: trocar.")
        self.lidos["hana"] = len(hana)
        # 4. a custódia: entregue e não confirmado. Um alerta por sessão em cada ciclo, com todos os
        #    códigos novos daquela sessão: um alerta por entrega afoga o dono (a primeira rodada deu 193).
        with self.p.lock:
            entregas = list(self.p.entregas.values())
        por_sessao: dict[tuple[str, str], list[dict]] = {}
        for e in entregas:
            if not e["confirmado"] and agora() - e["ts"] > JANELA_CUSTODIA_S and self._uma(f"custodia:{e['codigo']}"):
                por_sessao.setdefault((e["sub"], e["cliente"]), []).append(e)
        for (sub, cliente), es in por_sessao.items():
            cods = [e["codigo"] for e in es]
            alertar(origem="ronda", gravidade="alta", titulo="Dado entregue e não confirmado pela conta corporativa",
                    evento_ts=min(e["ts"] for e in es), quem=sub, agente=cliente,
                    detalhe=f"{len(es)} entrega(s) ({sum(e['registros'] for e in es)} registros) sem confirmação da conta corporativa de IA: "
                            f"{', '.join(cods[:8])}{' …' if len(cods) > 8 else ''}. O dado pode ter ido para outra conta (R3). "
                            f"A sessão é a de {sub} com {cliente}.")
        # 5. a prova: a auditoria contra a última âncora assinada
        ok, motivo = self.conferir_auditoria()
        if not ok and self._uma(f"auditoria:{motivo}"):
            alertar(origem="ronda", gravidade="critica", titulo="A auditoria do Portão foi adulterada", evento_ts=agora(),
                    detalhe=f"A cadeia não bate com a última âncora assinada: {motivo}.")

    def conferir_auditoria(self) -> tuple[bool, str]:
        if not self.ancoras_path.exists():
            return True, "sem_ancora"
        tokens = [x for x in self.ancoras_path.read_text(encoding="utf-8").splitlines() if x.strip()]
        try:
            claims = verify(tokens[-1], {self.p.signer.kid: self.p.signer.public_key}, typ="audit-anchor+jwt")
        except JWSError as e:
            return False, f"ancora_invalida:{e}"
        lines = [x for x in self.audit_path.read_text(encoding="utf-8").splitlines() if x.strip()]
        return AuditLog.verify_against_anchor(lines, claims)

    def rodar(self):
        def loop():
            while not self._stop.is_set():
                try:
                    self.ciclo_unico()
                except Exception as ex:  # noqa: BLE001 - a Ronda não pode morrer
                    print("ronda:", ex)
                time.sleep(self.ciclo)
        threading.Thread(target=loop, daemon=True).start()

    def parar(self):
        self._stop.set()


def raio_x(sap_base: str) -> list[dict]:
    """Só leitura. No real, pelo Speed Up (sap.abap.data.query, sap.btp.*, sap.cpi.*)."""
    _, _, c = http("GET", f"{sap_base}/raiox/config")
    achados = []

    def a(grav, o_que, porque, fazer):
        achados.append({"gravidade": grav, "achado": o_que, "porque": porque, "fazer": fazer})

    if not c["security_audit_log"]["cobre_http"]:
        a("alta", "O Security Audit Log não registra o logon HTTP", "o OData de um robô com login de pessoa não aparece", "ligar o filtro de logon HTTP no SM19/RSAU_CONFIG")
    if not c["read_access_logging"]["cobre_odata"]:
        a("alta", "O RAL não cobre o OData", "a leitura do CNPJ pelo OData não fica registrada", "configurar o RAL para o canal OData V2/V4")
    if not c["hana_auditoria"]["ativo"]:
        a("alta", "A auditoria do HANA Cloud está desligada", "a conexão de fora não deixa rastro", "criar a política de auditoria do CONNECT e do SELECT")
    if not c["btp_audit_log"]["lido_por_alguem"]:
        a("media", "Ninguém lê o BTP Audit Log", "90 dias e depois some", "ligar a Ronda à API do Audit Log")
    for k in c["chaves"]:
        if not k["no_cofre"]:
            a("alta", f"A chave {k['nome']} está fora do cofre", k["onde"], "trocar a senha e guardar só no cofre do Portão")
    for j in c["jobs"]:
        if j["tipo_usuario"] == "A":
            a("media", f"O job {j['job']} roda com o usuário de diálogo {j['usuario']}", "um robô usa o login de uma pessoa", "passar para um usuário de sistema")
    for f in c["iflows"]:
        if f["ultima_mensagem_dias"] > 90:
            a("baixa", f"O iFlow {f['iflow']} não tem mensagem há {f['ultima_mensagem_dias']} dias", "integração de teste esquecida", "apagar depois de confirmar com o dono")
    for g in c["agentes_sap"]:
        if g["ligado"] and not g["passa_pelo_portao"]:
            a("alta", f"{g['agente']} está ligado e não passa pelo Portão", "o protocolo do cliente não chega a ele", "decidir: desligar, ou cobrir pela Ronda")
    return achados
