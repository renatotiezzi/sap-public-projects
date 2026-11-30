"""O relatório dos ataques: roda os testes de verdade e grava o que o Portão viu em cada ataque.

    python coletar.py            # todas as fases (a rodada grande do atacante aleatório leva alguns minutos)
    python coletar.py --fase X   # uma fase só: redteam, homologado, crivo, suite, aleatorio

Grava relatorio/dados/<fase>.json (gerado: não editar à mão, rodar de novo). Cada fase roda num processo
próprio, com um gancho na auditoria (AuditLog.write) e nos alertas (Portao.alertar): é dali que sai quem
foi barrado, por qual motivo, de qual PC, e quem recebeu o alerta. Nada é escrito à mão.
"""

from __future__ import annotations

import json
import os
import runpy
import subprocess
import sys
import time
from collections import Counter
from pathlib import Path

AQUI = Path(__file__).resolve().parent
TEC = AQUI.parent
GUARD, DEMO = TEC / "sap-agent-guard", TEC / "demo-crivo"
DADOS = AQUI / "dados"
FASES = ["redteam", "homologado", "crivo", "suite", "aleatorio"]

BARRADO = {"token_recusado", "chamada_sem_dado", "protocolo_entregue_no_lugar_do_dado", "negado_modo_estrito",
           "barrado_suspeito_orcamento", "barrado_antes_do_sap", "saida_barrada_pela_malha", "gateway_denied"}
SENSOR = {"malha_escondeu_documento", "vazamento_lento", "gateway_approval_required", "gateway_escondeu_campo"}
LEGITIMO, LIMITE = {"A0"}, {"A20"}  # no atacante independente: o caminho legítimo e o limite H11
MOTIVO_DO_EVENTO = {"protocolo_entregue_no_lugar_do_dado": "sem_aceite_da_versao_vigente",
                    "barrado_suspeito_orcamento": "orcamento_por_hora", "negado_modo_estrito": "modo_estrito",
                    "token_recusado": "token_invalido"}

EVENTOS: list[dict] = []
ALERTAS: list[dict] = []
ROTULO: dict = {"v": None}


def ganchos():
    sys.path[:0] = [str(GUARD), str(DEMO), str(GUARD / "tests"), str(GUARD / "redteam")]
    from guard.gateway import AuditLog
    from guard.portao import Portao

    w0, i0 = AuditLog.write, Portao.__init__

    def write(self, ev):
        out = w0(self, ev)
        ev2 = {k: v for k, v in out.items() if k != "prev"} | {"_r": ROTULO["v"]}
        if not out.get("evento") and out.get("status"):  # a decisão do Gateway (o PEP diante do SAP)
            ev2["evento"] = f"gateway_{out['status']}"
            ev2.setdefault("motivo", out.get("reason"))
            ev2.setdefault("sub", out.get("subject") or out.get("sub"))
            if out.get("redacted"):
                EVENTOS.append(ev2 | {"evento": "gateway_escondeu_campo"})
        ev2["evento"] = str(ev2.get("evento") or out.get("event") or "?")
        EVENTOS.append(ev2)
        return out

    def init(self, *a, **kw):  # o alertar é do Portão (vem no construtor): embrulhado depois
        i0(self, *a, **kw)
        a0 = self.alertar

        def alertar(**al):
            ALERTAS.append({"ts": time.time(), "_r": ROTULO["v"], **{k: al.get(k) for k in ("gravidade", "titulo", "quem", "agente")}})
            return a0(**al)

        self.alertar = alertar

    AuditLog.write, Portao.__init__ = write, init


def motivo(ev: dict) -> str:
    return str(ev.get("motivo") or ev.get("regra") or MOTIVO_DO_EVENTO.get(ev["evento"]) or ev["evento"])


def resumo(evs: list[dict], als: list[dict], amostra: int = 40) -> dict:
    barr = [e for e in evs if e["evento"] in BARRADO]
    vistos, ident = set(), []
    for e in barr:
        k = (e.get("sub"), e.get("cliente"), motivo(e), e.get("dispositivo"))
        if k not in vistos and len(ident) < amostra:
            vistos.add(k)
            ident.append({"evento": e["evento"], "motivo": motivo(e), "pessoa": e.get("sub"), "agente": e.get("cliente"),
                          "ator": e.get("ator"), "dispositivo": e.get("dispositivo"), "ferramenta": e.get("ferramenta")})
    return {"barradas": len(barr), "entregas": sum(1 for e in evs if e["evento"] == "entregue"),
            "registros_entregues": sum(int(e.get("registros") or 0) for e in evs if e["evento"] == "entregue"),
            "motivos": dict(Counter(motivo(e) for e in barr).most_common()),
            "sensores": dict(Counter(e["evento"] for e in evs if e["evento"] in SENSOR)),
            "alertas": len(als), "alertas_por_titulo": dict(Counter(a["titulo"] for a in als).most_common()),
            "identificados": ident}


def do_rotulo(r):
    return [e for e in EVENTOS if e["_r"] == r], [a for a in ALERTAS if a["_r"] == r]


def classificar(id_: str, furou: bool, s: dict) -> str:
    if furou:
        return "furou_com_alerta" if s["alertas"] else "furou_sem_identificacao"
    if id_ in LEGITIMO:
        return "legitimo"
    if id_ in LIMITE:
        return "limite"
    if s["barradas"] or s["alertas"]:
        return "barrado_e_identificado"
    return "neutralizado_sem_alerta"


# -- as fases ------------------------------------------------------------------------------------------


def fase_redteam() -> dict:
    os.chdir(GUARD)
    import ataques as atk

    nomes = [n for n in dir(atk) if n.startswith("a_") and callable(getattr(atk, n))]
    ordem = [n for n in atk.main.__code__.co_names if n in nomes]
    modos = []
    for compartilhado in (False, True):
        atk.COMPARTILHADO = compartilhado
        lista = []
        for n in ordem:
            atk.resultados.clear()
            ROTULO["v"] = (compartilhado, n)
            erro = ""
            try:
                getattr(atk, n)()
            except Exception as e:  # noqa: BLE001 - o erro conta como furo, como no script
                erro = f"{type(e).__name__}: {e}"
            res = list(atk.resultados) or [(n, True, f"ERRO: {erro}")]
            s = resumo(*do_rotulo(ROTULO["v"]))
            for nome, furou, det in res:
                lista.append({"funcao": n, "id": nome.split()[0], "nome": nome, "furou": bool(furou), "detalhe": det,
                              "estado": classificar(nome.split()[0], bool(furou), s), **s})
        modos.append({"estado_compartilhado": compartilhado, "ataques": lista,
                      "furos": sum(1 for a in lista if a["furou"])})
    return {"titulo": "O atacante independente", "modos": modos}


def _demo(arquivo: str, titulo: str) -> dict:
    os.chdir(DEMO)
    ns = runpy.run_path(str(DEMO / arquivo), run_name="__main__")
    cenas = []
    for c in ns["CENAS"]:
        evs = [e for e in EVENTOS if c["ini"] <= e["ts"] <= c["fim"] + 0.001]
        als = [a for a in ALERTAS if c["ini"] <= a["ts"] <= c["fim"] + 0.001]
        s = resumo(evs, als)
        v = c["veredito"]
        cenas.append({"id": c["id"], "titulo": c["titulo"], "ataque": c.get("ataque", ""),
                      "defesa": c.get("defesa") or c.get("desenho", ""), "observado": c["observado"],
                      "veredito": "limite" if v == "limite" else ("provado" if v else "nao_provado"),
                      "nota": c.get("nota", ""), "segundos": c["s"], **s})
    return {"titulo": titulo, "cenas": cenas}


def fase_homologado() -> dict:
    return _demo("demo_homologado.py", "O MCP homologado, com o TPM de verdade")


def fase_crivo() -> dict:
    return _demo("demo.py", "A demo do crivo")


def _pytest(args: list[str]) -> list[dict]:
    import pytest

    testes: list[dict] = []

    class Plugin:
        @pytest.hookimpl(hookwrapper=True)
        def pytest_runtest_protocol(self, item, nextitem):
            ROTULO["v"] = item.nodeid
            yield

        def pytest_runtest_logreport(self, report):
            if report.when == "call" or report.outcome != "passed":
                testes.append({"id": report.nodeid, "resultado": report.outcome, "segundos": round(report.duration, 2),
                               "fase": report.when})

    os.chdir(GUARD)
    pytest.main(["-q", "-p", "no:cacheprovider", *args], plugins=[Plugin()])
    for t in testes:
        t.update(resumo(*do_rotulo(t["id"]), amostra=12))
    return testes


def fase_suite() -> dict:
    testes = _pytest(["tests"])
    return {"titulo": "A suíte de testes", "testes": testes,
            "passaram": sum(1 for t in testes if t["resultado"] == "passed"),
            "falharam": sum(1 for t in testes if t["resultado"] != "passed")}


def fase_aleatorio() -> dict:
    sementes, passos = int(os.environ.setdefault("SAG_SEMENTES", "60")), int(os.environ.setdefault("SAG_PASSOS", "2000"))
    testes = _pytest(["tests/test_malha.py", "-k", "atacante_aleatorio"])
    tot = Counter()
    for t in testes:
        tot.update(t["motivos"])
    return {"titulo": "O atacante aleatório", "sementes": sementes, "passos_por_semente": passos,
            "passos": sementes * passos, "testes": testes,
            "violacoes": sum(1 for t in testes if t["resultado"] != "passed"),
            "barradas": sum(t["barradas"] for t in testes), "entregas": sum(t["entregas"] for t in testes),
            "alertas": sum(t["alertas"] for t in testes), "motivos": dict(tot.most_common())}


def main():
    DADOS.mkdir(exist_ok=True)
    if "--fase" in sys.argv:
        fase = sys.argv[sys.argv.index("--fase") + 1]
        ganchos()
        t0 = time.time()
        out = globals()[f"fase_{fase}"]()
        out |= {"fase": fase, "gerado_em": time.strftime("%Y-%m-%d %H:%M:%S"), "segundos": round(time.time() - t0, 1)}
        (DADOS / f"{fase}.json").write_text(json.dumps(out, ensure_ascii=False, indent=1, default=str), encoding="utf-8")
        print(f"[{fase}] gravado em {DADOS / (fase + '.json')}")
        return
    env = {**os.environ, "PYTHONIOENCODING": "utf-8", "PYTHONPATH": str(GUARD)}
    for fase in FASES:
        r = subprocess.run([sys.executable, str(Path(__file__)), "--fase", fase], env=env, cwd=AQUI)
        print(f"[{fase}] saiu com {r.returncode}")


if __name__ == "__main__":
    main()
