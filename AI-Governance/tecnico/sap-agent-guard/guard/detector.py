"""Real-time behavioral engine: spot dialog users driving SAP APIs like an agent,
lock them and ask the human out of band.

Input: one event per request, as it reaches the SAP edge (ICM HTTP log, Web
Dispatcher, gateway, SM20 for RFC). Output: actions (ALERT, LOCK + STEP_UP).

Principles (from the review):
- Only dialog users (type A). System/communication users (B/C) are integration
  and are not scored, except for the "borrowed credential" rule.
- Behavior SUSPECTS, it does not PROVE. A lock always comes with a step-up to
  the user's phone, a channel the agent does not control.
- The one hard rule: a dialog user calling from a published AI-provider egress
  range is an agent, full stop.
"""

from __future__ import annotations

import ipaddress
import statistics
from collections import defaultdict, deque
from dataclasses import dataclass, field
from typing import Iterable

# Placeholders: load the real lists from the providers' published pages
# (Anthropic: platform.claude.com/docs/en/api/ip-addresses) at deploy time.
AI_PROVIDER_EGRESS = [ipaddress.ip_network(n) for n in ("160.79.104.0/21",)]
MIDDLEWARE_IPS = {"10.10.0.5", "10.10.0.6"}  # CPI / PI / Boomi egress of THIS client

BROWSER_UA = ("Mozilla/",)
ECLIPSE_UA = ("Eclipse/", "ADT/", "vscode-abap")
SCRIPT_UA = ("node", "python", "axios", "undici", "go-http", "curl", "okhttp", "java/")


@dataclass(frozen=True)
class Event:
    ts: float  # seconds
    user: str
    user_type: str  # A dialog | B system | C communication | S service
    channel: str  # FLP (launchpad/UI bootstrap) | GUI | ODATA | RFC | ADT
    path: str
    ip: str
    ua: str = ""


@dataclass
class Action:
    ts: float
    user: str
    kind: str  # ALERT | LOCK
    score: int
    reasons: list[str]


@dataclass
class _State:
    api: deque = field(default_factory=lambda: deque(maxlen=400))  # (ts, path)
    last_ui: float = -1e9
    first_seen: float | None = None
    locked: bool = False
    alerted_borrow: bool = False


WEIGHTS = {
    "ai_cloud_ip": 100,       # hard rule
    "script_user_agent": 35,
    "no_ui_session": 25,
    "burst": 30,
    "machine_regularity": 30,
    "metadata_scan": 30,
    "adt_sweep": 40,
    "high_rate": 20,
    "off_hours": 10,
    "direct_entity_calls": 45,  # browser UA but no $batch: real UI5 apps batch their OData
}
LOCK_AT = 70


class Detector:
    def __init__(self, *, ui_session_ttl: float = 900, local_hour_offset: float = 0):
        self.ui_ttl = ui_session_ttl
        self.hour_offset = local_hour_offset
        self.state: dict[str, _State] = defaultdict(_State)
        self.actions: list[Action] = []

    def feed(self, ev: Event) -> Action | None:
        st = self.state[ev.user]
        if st.first_seen is None:
            st.first_seen = ev.ts

        # integration users: only the "borrowed credential" rule
        if ev.user_type in ("B", "C", "S"):
            if ev.ip not in MIDDLEWARE_IPS and not st.alerted_borrow:
                st.alerted_borrow = True
                return self._act(ev, "ALERT", 0, ["integration_user_outside_middleware"])
            return None

        if ev.channel in ("FLP", "GUI", "ASSET"):
            st.last_ui = ev.ts
            return None
        if st.locked:
            return None
        st.api.append((ev.ts, ev.path, ev.ua))
        score, reasons = self._score(ev, st)
        if score >= LOCK_AT:
            st.locked = True
            return self._act(ev, "LOCK", score, reasons)
        return None

    # -- signals ---------------------------------------------------------------

    def _score(self, ev: Event, st: _State) -> tuple[int, list[str]]:
        r: list[str] = []
        ip = ipaddress.ip_address(ev.ip)
        if any(ip in n for n in AI_PROVIDER_EGRESS):
            r.append("ai_cloud_ip")
        ua = ev.ua.lower()
        if ev.ua and not ev.ua.startswith(BROWSER_UA + ECLIPSE_UA) and any(s in ua for s in SCRIPT_UA):
            r.append("script_user_agent")
        if ev.channel == "ODATA" and ev.ts - st.last_ui > self.ui_ttl:
            r.append("no_ui_session")  # OData with no launchpad session behind it

        odata = [(p, u) for _, p, u in list(st.api)[-20:] if "/odata/" in p and not p.endswith("$metadata")]
        if len(odata) >= 20 and all(u.startswith(BROWSER_UA) for _, u in odata):
            if sum(1 for p, _ in odata if not p.endswith("$batch")) >= 15:
                r.append("direct_entity_calls")

        recent = [t for t, _, _ in st.api if ev.ts - t <= 60]
        if len([t for t in recent if ev.ts - t <= 5]) >= 10:
            r.append("burst")
        if len(recent) >= 40:
            r.append("high_rate")
        last = [t for t, _, _ in list(st.api)[-12:]]
        if len(last) >= 12:
            gaps = [b - a for a, b in zip(last, last[1:])]
            mean = statistics.mean(gaps)
            if mean > 0 and statistics.pstdev(gaps) / mean < 0.25:
                r.append("machine_regularity")
        win = [(t, p) for t, p, _ in st.api if ev.ts - t <= 30]
        if any(p.endswith("$metadata") for _, p in win):
            sets = {p.split("/")[-1].split("?")[0] for _, p in win if "odata" in p and not p.endswith("$metadata")}
            if len(sets) >= 3:
                r.append("metadata_scan")
        if ev.channel == "ADT":
            objs = {p for t, p, _ in st.api if ev.ts - t <= 120 and "/sap/bc/adt/" in p}
            if len(objs) >= 20:
                r.append("adt_sweep")
        hour = ((ev.ts / 3600) + self.hour_offset) % 24
        if hour < 6 or hour >= 22:
            r.append("off_hours")
        return sum(WEIGHTS[x] for x in r), r

    def _act(self, ev: Event, kind: str, score: int, reasons: list[str]) -> Action:
        a = Action(ev.ts, ev.user, kind, score, reasons)
        self.actions.append(a)
        return a

    def run(self, events: Iterable[Event]) -> list[Action]:
        for e in sorted(events, key=lambda e: e.ts):
            self.feed(e)
        return self.actions


# -- out-of-band step-up -------------------------------------------------------

STEP_UP_QUESTIONS = [
    "Você está usando o SAP agora pela API (não pela tela)?",
    "Está usando alguma ferramenta de IA ou automação? Qual?",
    "Essa ferramenta é a homologada pela empresa?",
]

OUTCOMES = {
    "nao_fui_eu": "Manter bloqueio, encerrar sessões, trocar senha, abrir incidente de segurança.",
    "ia_pessoal": "Manter bloqueio de API para o usuário; liberar tela; orientar migração ao canal homologado.",
    "ia_homologada": "Desbloquear; a partir de agora só via gateway com credencial de agente.",
    "sem_ia": "Desbloquear com registro; ajustar linha de base do usuário (falso positivo).",
    "sem_resposta": "Manter bloqueio até contato do gestor.",
}


@dataclass
class StepUp:
    user: str
    opened_at: float
    questions: list[str] = field(default_factory=lambda: list(STEP_UP_QUESTIONS))
    answer: str | None = None
    answered_at: float | None = None
    device: str | None = None

    def respond(self, answer: str, ts: float, device: str) -> str:
        if answer not in OUTCOMES:
            raise ValueError(answer)
        self.answer, self.answered_at, self.device = answer, ts, device
        return OUTCOMES[answer]
