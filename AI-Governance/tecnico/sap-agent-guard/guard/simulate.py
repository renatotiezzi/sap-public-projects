"""Traffic simulator: humans, integrations and agents hitting the same SAP.

    python -m guard.simulate

Prints, per profile, whether the engine locked it and how long it took from
the first API call. Deterministic (fixed seed).
"""

from __future__ import annotations

import random

from .detector import Detector, Event

DAY = 10 * 3600  # 10:00 local
SVC = "/sap/opu/odata/sap/API_SALES_ORDER_SRV"
CHROME = "Mozilla/5.0 (Windows NT 10.0) Chrome/131"


def human_fiori(rng, user="ANA.KEYUSER"):
    """Key user in the launchpad: bootstrap, then OData calls from the UI5 app with think time."""
    ev = [Event(DAY, user, "A", "FLP", "/sap/bc/ui2/flp", "10.20.1.15", CHROME),
          Event(DAY + 1, user, "A", "ASSET", "/sap/bc/ui5_ui5/sap/sd_so_manage/Component-preload.js", "10.20.1.15", CHROME)]
    t = DAY + 2
    for _ in range(60):
        ev.append(Event(t, user, "A", "ODATA", f"{SVC}/$batch", "10.20.1.15", CHROME))
        t += rng.uniform(4, 90)
        if rng.random() < 0.1:
            ev.append(Event(t, user, "A", "FLP", "/sap/bc/ui2/flp", "10.20.1.15", CHROME))
    return ev


def human_power_user(rng, user="CARLOS.FI"):
    """Fast analyst in the launchpad: bursts of clicks, still a UI session behind it."""
    ev, t = [Event(DAY, user, "A", "FLP", "/sap/bc/ui2/flp", "10.20.1.30", CHROME)], DAY + 1
    for _ in range(25):
        for _ in range(rng.randint(3, 6)):  # a list page fires several OData calls at once
            ev.append(Event(t, user, "A", "ODATA", f"{SVC}/$batch", "10.20.1.30", CHROME))
            t += rng.uniform(0.05, 0.4)
        t += rng.uniform(3, 20)
    return ev


def developer_eclipse(rng, user="JOAO.DEV"):
    ev, t = [], DAY
    for _ in range(40):
        ev.append(Event(t, user, "A", "ADT", f"/sap/bc/adt/oo/classes/zcl_obj_{rng.randint(1, 8)}/source/main",
                        "10.20.2.7", "Eclipse/4.33 ADT/3.48"))
        t += rng.uniform(8, 120)
    return ev


def integration_cpi(rng, user="CPI_SD_IN"):
    ev, t = [], DAY
    for _ in range(300):
        ev.append(Event(t, user, "C", "ODATA", f"{SVC}/A_SalesOrder", "10.10.0.5", "SAP CPI"))
        t += 0.5
    return ev


def borrowed_integration_user(rng, user="CPI_SD_IN"):
    return [Event(DAY + 500, user, "C", "ODATA", f"{SVC}/A_SalesOrder", "10.20.3.44", "python-requests/2.32")]


def agent_local_naive(rng, user="DEV.CONSULTOR1"):
    """Claude Code + home-made MCP server on the laptop, using the dev's password."""
    ev, t = [], DAY
    ev.append(Event(t, user, "A", "ODATA", f"{SVC}/$metadata", "10.20.3.50", "node"))
    t += 0.4
    for i in range(80):
        es = ["A_SalesOrder", "A_SalesOrderItem", "A_SalesOrderPartner", "A_SalesOrderPricingElement"][i % 4]
        ev.append(Event(t, user, "A", "ODATA", f"{SVC}/{es}", "10.20.3.50", "node"))
        t += rng.uniform(0.2, 1.2)
    return ev


def agent_remote_connector(rng, user="FUNC.CONSULTOR2"):
    """Custom connector in Claude.ai: calls come from the provider's egress."""
    return [Event(DAY + i * 3, user, "A", "ODATA", f"{SVC}/A_SalesOrder", "160.79.105.12", "Claude-User") for i in range(5)]


def agent_abap_mcp(rng, user="DEV.CONSULTOR3"):
    """ABAP MCP server over ADT reading the code base."""
    ev, t = [], DAY
    for i in range(60):
        ev.append(Event(t, user, "A", "ADT", f"/sap/bc/adt/oo/classes/zcl_sd_{i}/source/main", "10.20.3.61",
                        "undici"))
        t += rng.uniform(0.3, 2.0)
    return ev


def agent_disguised(rng, user="DEV.CONSULTOR4"):
    """Evasive agent: browser user agent, human-like pauses, no $metadata scan, fakes a launchpad hit,
    but calls entities directly (no $batch)."""
    ev, t = [Event(DAY, user, "A", "FLP", "/sap/bc/ui2/flp", "10.20.3.70", CHROME)], DAY + 3
    for _ in range(120):
        ev.append(Event(t, user, "A", "ODATA", f"{SVC}/A_SalesOrder('{rng.randint(4700, 4799)}')", "10.20.3.70", CHROME))
        t += rng.uniform(5, 45)
    return ev


def agent_full_mimic(rng, user="DEV.CONSULTOR5"):
    """Determined attacker: replays launchpad + UI5 asset loads and wraps every call in $batch, at human pace."""
    ev = [Event(DAY, user, "A", "FLP", "/sap/bc/ui2/flp", "10.20.3.80", CHROME),
          Event(DAY + 1, user, "A", "ASSET", "/sap/bc/ui5_ui5/sap/sd_so_manage/Component-preload.js", "10.20.3.80", CHROME)]
    t = DAY + 3
    for i in range(120):
        ev.append(Event(t, user, "A", "ODATA", f"{SVC}/$batch", "10.20.3.80", CHROME))
        t += rng.uniform(5, 45)
        if i % 15 == 0:
            ev.append(Event(t, user, "A", "FLP", "/sap/bc/ui2/flp", "10.20.3.80", CHROME))
    return ev


PROFILES = [
    ("Humano no Fiori", human_fiori, "humano"),
    ("Humano rápido (analista)", human_power_user, "humano"),
    ("Dev no Eclipse ADT", developer_eclipse, "humano"),
    ("Integração CPI (usuário C)", integration_cpi, "integração"),
    ("Usuário de integração usado de notebook", borrowed_integration_user, "abuso"),
    ("Agente local ingênuo (OData)", agent_local_naive, "agente"),
    ("Conector remoto (nuvem da IA)", agent_remote_connector, "agente"),
    ("MCP de ABAP via ADT", agent_abap_mcp, "agente"),
    ("Agente disfarçado (UA de browser, ritmo humano)", agent_disguised, "agente"),
    ("Agente imitando o Fiori por completo", agent_full_mimic, "agente"),
]


def run(seed: int = 7):
    rng = random.Random(seed)
    rows = []
    for name, fn, kind in PROFILES:
        events = fn(rng)
        det = Detector()
        acts = det.run(events)
        api = [e for e in events if e.channel in ("ODATA", "RFC", "ADT")]
        first = api[0].ts if api else events[0].ts
        a = acts[0] if acts else None
        rows.append({
            "perfil": name,
            "tipo": kind,
            "acao": a.kind if a else "nenhuma",
            "segundos": round(a.ts - first, 1) if a else None,
            "chamadas_ate_acao": sum(1 for e in api if a and e.ts <= a.ts) if a else None,
            "motivos": a.reasons if a else [],
        })
    return rows


def main():
    for r in run():
        when = f"{r['segundos']}s / {r['chamadas_ate_acao']} chamadas" if r["acao"] != "nenhuma" else "-"
        print(f"{r['perfil']:<42} {r['tipo']:<11} {r['acao']:<8} {when:<22} {', '.join(r['motivos'])}")


if __name__ == "__main__":
    main()
