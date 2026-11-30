"""O alerta: uma linha no registro de alertas e um e-mail (.eml) na caixa de saída.

Na demo o e-mail não é enviado: ele é gravado em `saida/emails/`, com a hora
em que saiu. A demora medida é a da hora do evento até a hora do e-mail.
"""

from __future__ import annotations

import itertools
import threading
from email.message import EmailMessage

from comum import SAIDA, agora, jsonl_append

ALERTAS = SAIDA / "alertas.jsonl"
EMAILS = SAIDA / "emails"
_seq = itertools.count(1)
_lock = threading.Lock()


def alertar(*, origem: str, gravidade: str, titulo: str, detalhe: str, evento_ts: float,
            quem: str = "", agente: str = "", chave: str | None = None, para: str = "carla.governanca@cliente-demo.example") -> dict:
    with _lock:
        n = next(_seq)
        ts = agora()
        a = {"n": n, "ts": ts, "evento_ts": evento_ts, "demora_s": round(ts - evento_ts, 3), "origem": origem,
             "gravidade": gravidade, "titulo": titulo, "detalhe": detalhe, "quem": quem, "agente": agente,
             "chave": chave or f"{origem}:{titulo}:{quem}:{agente}"}
        jsonl_append(ALERTAS, a)
        msg = EmailMessage()
        msg["From"] = "ronda@ai-governance.rievo.example"
        msg["To"] = para
        msg["Subject"] = f"[{gravidade.upper()}] {titulo}"
        msg.set_content(f"{detalhe}\n\nQuem: {quem or '-'}\nAgente: {agente or '-'}\nOrigem: {origem}\n"
                        f"Demora do evento ao e-mail: {a['demora_s']} s\n\nAbra o monitor para agir (proibir, cortar a chave).")
        EMAILS.mkdir(parents=True, exist_ok=True)
        (EMAILS / f"{n:03d}-{origem}.eml").write_text(msg.as_string(), encoding="utf-8")
        return a
