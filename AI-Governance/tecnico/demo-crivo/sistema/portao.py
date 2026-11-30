"""O Portão da demo: o de `guard/portao.py`, ligado aos alertas e às regras da demo.

O coração nasceu aqui na demo de 11/11/2026 e foi para o `sap-agent-guard` no mesmo dia.
"""

from __future__ import annotations

from comum import AQUI, SAIDA
from guard.portao import Portao as _Portao, serve
from sistema.alertas import alertar


def Portao(**kw) -> _Portao:  # noqa: N802 - mantém o nome que a demo usa
    return _Portao(regras_path=AQUI / "regras" / "protocolo.yaml", alertar=alertar,
                   entregas_path=SAIDA / "portao" / "entregas.jsonl", **kw)


def subir(p: _Portao, approvals, idp=None):
    return serve(p, approvals)
