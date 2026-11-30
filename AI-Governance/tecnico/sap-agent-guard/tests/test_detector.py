"""Behavioral engine: who gets locked, how fast, and what still escapes."""
import pytest

from guard.detector import OUTCOMES, StepUp
from guard.simulate import run


@pytest.mark.parametrize("seed", range(1, 21))
def test_no_false_positive_on_humans_and_integrations(seed):
    rows = run(seed)
    assert all(r["acao"] == "nenhuma" for r in rows if r["tipo"] in ("humano", "integração"))


@pytest.mark.parametrize("seed", range(1, 21))
def test_common_agents_locked_fast(seed):
    by = {r["perfil"]: r for r in run(seed)}
    assert by["Agente local ingênuo (OData)"]["acao"] == "LOCK"
    assert by["Agente local ingênuo (OData)"]["chamadas_ate_acao"] <= 10
    assert by["Conector remoto (nuvem da IA)"]["chamadas_ate_acao"] == 1
    assert by["MCP de ABAP via ADT"]["acao"] == "LOCK"
    assert by["Agente disfarçado (UA de browser, ritmo humano)"]["acao"] == "LOCK"


def test_borrowed_integration_user_alerts():
    by = {r["perfil"]: r for r in run(3)}
    assert by["Usuário de integração usado de notebook"]["acao"] == "ALERT"


def test_known_limit_full_mimic_escapes_behavior():
    """Documented limit: an agent replaying the whole Fiori traffic at human pace is not
    caught by behavior. It is stopped by the other layers (no password on API, tokens, DLP marker)."""
    by = {r["perfil"]: r for r in run(3)}
    assert by["Agente imitando o Fiori por completo"]["acao"] == "nenhuma"


def test_step_up_records_answer_and_outcome():
    s = StepUp("DEV.CONSULTOR1", opened_at=100.0)
    out = s.respond("ia_pessoal", ts=130.0, device="iPhone corp-MDM-7731")
    assert out == OUTCOMES["ia_pessoal"] and s.answered_at - s.opened_at == 30.0
