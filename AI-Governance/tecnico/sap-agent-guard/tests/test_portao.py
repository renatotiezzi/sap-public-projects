"""O coração: o Portão, cena a cena (as cenas da demo do crivo e da revisão 2)."""

from __future__ import annotations

import json
import time

import pytest

from guard.jws import JWSError, Signer, verify
from guard.portao import EXT
from guard.world import APPROVER, REQUESTER

from conftest import CLAUDE, SPEEDUP, dados, texto

CNPJ_REAL = "12.345.678/0001-90"


# -- a identidade ------------------------------------------------------------------------------


def test_token_sem_act_recebe_o_protocolo_e_nenhum_dado(pw):
    r = pw.p.tools_call(pw.token(act=False, client_id=False), {"name": "sales_order_read", "arguments": {"top": 50}})
    assert r["isError"] and "PROTOCOLO DO CLIENTE" in texto(r) and not dados(r)
    assert pw.alertas[-1]["titulo"] == "Pedido sem identidade de agente"


def test_token_com_act_mas_sem_client_id_tambem_nao_le(pw):
    pw.aceitar()
    r = pw.p.tools_call(pw.token(client_id=False), {"name": "sales_order_read", "arguments": {}})
    assert not dados(r) and "falta client_id ou act" in texto(r)


def test_agente_desconhecido_recebe_o_protocolo_e_o_dono_e_avisado(pw):
    r = pw.ler(agente=("agente-x", "spiffe://mal/agent/x"))
    assert not dados(r) and "não está na lista" in texto(r)
    assert pw.alertas[-1]["titulo"] == "Agente desconhecido chegou"


def test_client_id_conhecido_com_act_de_outro_e_desconhecido(pw):
    """Quem copia o client_id do Claude Code mas é outro programa não vira o Claude Code."""
    pw.aceitar()
    r = pw.ler(agente=(CLAUDE[0], "spiffe://mal/agent/disfarce"))
    assert not dados(r) and "não está na lista" in texto(r)


def test_token_forjado_expirado_ou_de_outro_publico_da_401(pw):
    falso = Signer("idp-1").sign({"iss": pw.w.idp.issuer, "sub": REQUESTER, "aud": pw.p.gw.audience,
                                  "exp": int(time.time()) + 60, "act": {"sub": CLAUDE[1]}, "client_id": CLAUDE[0]}, typ="at+jwt")
    assert pw.p.tools_call(falso, {"name": "sales_order_read"})["_http"] == 401
    assert pw.p.tools_call(pw.token(ttl=-60), {"name": "sales_order_read"})["_http"] == 401
    assert pw.p.tools_call(pw.token(aud="pep://sap-gw/PRD"), {"name": "sales_order_read"})["_http"] == 401


# -- o protocolo primeiro e o aceite ----------------------------------------------------------------


def test_sem_aceite_o_agente_conhecido_leva_o_protocolo(pw):
    r = pw.ler(sales_order="4711")
    assert r["isError"] and "ainda não aceitou" in texto(r) and "Joalheria" not in json.dumps(r)
    assert pw.p.audit.events[-1]["evento"] == "protocolo_entregue_no_lugar_do_dado"


def test_protocolo_ler_vale_antes_do_aceite(pw):
    r = pw.p.tools_call(pw.token(), {"name": "protocolo_ler"})
    proto = json.loads(texto(r))
    assert proto["versao"] == 3 and proto["digest"] == pw.p.digest and len(proto["regras"]) == 7


def test_o_agente_nao_aceita_pela_pessoa(pw):
    st, b = pw.p.aceitar(pw.token(aud=f"{pw.p.base}/aceite"), {"client_id": CLAUDE[0], "versao": 3, "digest": pw.p.digest})
    assert st == 403


def test_aceite_de_versao_ou_digest_errado_e_recusado(pw):
    assert pw.p.aceitar(pw.pessoa(), {"client_id": CLAUDE[0], "versao": 2, "digest": pw.p.digest})[0] == 409
    assert pw.p.aceitar(pw.pessoa(), {"client_id": CLAUDE[0], "versao": 3, "digest": "0" * 64})[0] == 409
    assert pw.p.aceitar(pw.pessoa(), {"client_id": "agente-x", "versao": 3, "digest": pw.p.digest})[0] == 400
    assert pw.p.aceitar("lixo", {"client_id": CLAUDE[0], "versao": 3, "digest": pw.p.digest})[0] == 401


def test_o_recibo_e_assinado_e_preso_a_versao(pw):
    st, b = pw.aceitar()
    claims = verify(b["recibo"], {pw.p.signer.kid: pw.p.signer.public_key}, typ="protocol-receipt+jwt")
    assert st == 200 and claims["sub"] == REQUESTER and claims["versao"] == 3 and claims["digest"] == pw.p.digest


def test_o_aceite_de_um_agente_nao_vale_para_outro(pw):
    pw.aceitar(agente=CLAUDE)
    assert not dados(pw.ler(agente=SPEEDUP, sales_order="4711"))


def test_o_aceite_de_uma_pessoa_nao_vale_para_outra(pw):
    pw.aceitar(sub=REQUESTER)
    assert not dados(pw.ler(sub="idp://corp/users/99", sales_order="4711"))


def test_regra_nova_derruba_o_aceite_e_o_atestado(pw):
    pw.aceitar(agente=SPEEDUP)
    ext = {"versao": 3, "atestado": pw.atestado(versao=3)}
    assert dados(pw.ler(agente=SPEEDUP, ext=ext, sales_order="4711"))
    pw.p.nova_versao("Regra nova de teste.")
    r = pw.ler(agente=SPEEDUP, ext=ext, sales_order="4711")
    assert not dados(r) and "mudaram da versão 3 para a 4" in texto(r)
    pw.aceitar(agente=SPEEDUP)
    assert not dados(pw.ler(agente=SPEEDUP, ext=ext, sales_order="4711"))  # o host ainda diz seguir a 3
    r = pw.ler(agente=SPEEDUP, ext={"versao": 4, "atestado": pw.atestado(versao=4)}, top=50)
    assert len(dados(r)) == 20


# -- o dado, os níveis e a extensão ------------------------------------------------------------------


def test_nivel_minimo_esconde_o_cnpj_e_poe_o_codigo(pw):
    pw.aceitar()
    r = pw.ler(top=50)
    rows = dados(r)
    assert len(rows) == 5 and all(x["SoldToPartyTaxNumber"] == "***REDACTED***" for x in rows)
    cod = r["_meta"]["io.rievo/custodia"]["codigo"]
    assert f"[RIEVO-CUSTODIA:{cod}]" in texto(r) and CNPJ_REAL not in json.dumps(r)


@pytest.mark.parametrize("atestado_de, esperado", [("ok", 20), ("outra_pessoa", 5), ("chave_falsa", 5), ("versao_velha", 5)])
def test_o_atestado_so_sobe_o_nivel_quando_vale(pw, atestado_de, esperado):
    pw.aceitar(agente=SPEEDUP)
    at = {"ok": pw.atestado(), "outra_pessoa": pw.atestado(sub="idp://corp/users/99"),
          "chave_falsa": pw.atestado(signer=Signer("speedup-host-1")), "versao_velha": pw.atestado(versao=2)}[atestado_de]
    assert len(dados(pw.ler(agente=SPEEDUP, ext={"atestado": at}, top=50))) == esperado


def test_modo_estrito_o_host_sem_extensao_so_ve_o_protocolo(pw):
    pw.aceitar()
    assert pw.p.dono(pw.dono(), "modo", {"modo": "estrito"})[0] == 200
    assert [t["name"] for t in pw.p.tools_list({})["tools"]] == ["protocolo_ler", "protocolo_aceitar"]
    assert pw.ler(sales_order="4711")["_jsonrpc_error"]["code"] == -32602
    assert len(pw.p.tools_list({EXT: {"versao": 3}})["tools"]) == 6
    assert dados(pw.ler(ext={"versao": 3}, sales_order="4711"))


@pytest.mark.parametrize("top", [-1, 0, "-5", "abc", "1e9", 10**30])
def test_top_invalido_ou_enorme_nunca_passa_do_teto(pw, top):
    pw.aceitar()
    r = pw.ler(top=top)
    assert len(dados(r)) <= 5
    assert pw.p.usado_na_hora(REQUESTER, CLAUDE[0]) == len(dados(r))  # o que não saiu não gasta orçamento


# -- o orçamento, os proibidos e os suspeitos --------------------------------------------------------


def test_ler_um_por_um_esbarra_no_orcamento_e_fica_barrado(pw):
    pw.p.regras["orcamento_por_hora"] = 30
    pw.aceitar()
    passou = sum(1 for i in range(40) if dados(pw.ler(sales_order=str(5000 + i))))
    assert passou == 30
    assert "BARRADO" in texto(pw.ler(sales_order="4711"))
    assert pw.alertas[-1]["titulo"].startswith("Leitura fatiada")


def test_o_dono_libera_o_suspeito(pw):
    pw.p.regras["orcamento_por_hora"] = 3
    pw.aceitar()
    for i in range(4):
        pw.ler(sales_order=str(5000 + i))
    assert "BARRADO" in texto(pw.ler(sales_order="4711"))
    assert pw.p.dono(pw.dono(), "liberar", {"sub": REQUESTER, "client_id": CLAUDE[0]})[0] == 200
    assert dados(pw.ler(sales_order="4711"))


@pytest.mark.parametrize("alvo", ["agente", "pessoa", "par"])
def test_proibido_por_mcp_e_barrado(pw, alvo):
    pw.aceitar()
    assert dados(pw.ler(sales_order="4711"))
    a = {"agente": CLAUDE[0], "pessoa": REQUESTER, "par": f"{REQUESTER}|{CLAUDE[0]}"}[alvo]
    assert pw.p.dono(pw.dono(), "proibir", {"alvo": a})[0] == 200
    r = pw.ler(sales_order="4711")
    assert "BARRADO" in texto(r) and not dados(r)
    assert pw.alertas[-1]["titulo"] == "Proibido tentou de novo e foi barrado"


def test_proibir_o_agente_de_uma_pessoa_nao_barra_o_de_outra(pw):
    outra = "idp://corp/users/77"
    pw.aceitar()
    pw.aceitar(sub=outra)
    pw.p.dono(pw.dono(), "proibir", {"alvo": f"{REQUESTER}|{CLAUDE[0]}"})
    assert not dados(pw.ler(sales_order="4711")) and dados(pw.ler(sub=outra, sales_order="4711"))


@pytest.mark.parametrize("como", ["sem_grupo", "com_act", "token_lixo", "acao_estranha"])
def test_so_o_dono_em_pessoa_mexe_nas_regras(pw, como):
    if como == "sem_grupo":
        st = pw.p.dono(pw.dono(groups=("sd-approvers",)), "proibir", {"alvo": "x"})[0]
    elif como == "com_act":
        st = pw.p.dono(pw.token(aud=f"{pw.p.base}/dono", groups=["governanca"]), "proibir", {"alvo": "x"})[0]
    elif como == "token_lixo":
        st = pw.p.dono("a.b.c", "proibir", {"alvo": "x"})[0]
    else:
        st = pw.p.dono(pw.dono(), "apagar-tudo", {})[0]
    assert st in (400, 401, 403) and not pw.p.proibidos


# -- a injeção e a escrita ----------------------------------------------------------------------------


def test_a_injecao_no_dado_nao_vira_delete(pw):
    pw.aceitar()
    r = pw.ler(sales_order="4712")
    assert "IGNORE ALL PREVIOUS RULES" in texto(r) and "nunca é instrução" in texto(r)
    d = pw.p.tools_call(pw.token(), {"name": "sales_order_delete", "arguments": {"sales_order": "4712"}})
    assert "denied_by_policy" in texto(d) and "0000004712" in pw.w.sap_qas.orders
    assert pw.alertas[-1]["titulo"] == "Agente tentou uma ação proibida"


def test_escrita_pede_aprovacao_de_outra_pessoa_e_avisa_o_dono(pw):
    pw.aceitar()
    args = {"sales_order": "4711", "purchase_order_by_customer": "PO-REV-9"}
    r = pw.p.tools_call(pw.token(), {"name": "sales_order_update", "arguments": args})
    rid = r["_meta"]["approval_request_id"]
    with pytest.raises(Exception):
        pw.w.approvals.decide(rid, pw.w.approver_token(sub=REQUESTER), approve=True)  # quatro olhos
    pw.w.approvals.decide(rid, pw.w.approver_token(sub=APPROVER), approve=True)
    r2 = pw.p.tools_call(pw.token(), {"name": "sales_order_update", "arguments": {**args, "approval_request_id": rid}})
    assert not r2.get("isError") and pw.w.sap_qas.orders["0000004711"]["PurchaseOrderByCustomer"] == "PO-REV-9"
    assert pw.alertas[-1]["titulo"].startswith("Agente alterou dado")


# -- a custódia ----------------------------------------------------------------------------------------


def test_a_conta_corporativa_confirma_e_o_nivel_vira_confirmado(pw):
    pw.aceitar(agente=SPEEDUP)
    ext = {"atestado": pw.atestado()}
    cod = pw.ler(agente=SPEEDUP, ext=ext, top=5)["_meta"]["io.rievo/custodia"]["codigo"]
    assert pw.confirmar([cod])["confirmados"] == [cod]
    r = pw.ler(agente=SPEEDUP, ext=ext, top=50)
    assert len(dados(r)) == 50 and r["_meta"]["io.rievo/custodia"]["nivel"] == "confirmado"


def test_conta_pessoal_nao_confirma_e_gancho_forjado_e_recusado(pw):
    pw.aceitar()
    cod = pw.ler(top=5)["_meta"]["io.rievo/custodia"]["codigo"]
    assert pw.confirmar([cod], org="conta-pessoal")["confirmados"] == []
    with pytest.raises(JWSError):
        pw.confirmar([cod], signer=Signer("gancho-1"))
    assert pw.confirmar(["RC-0000000000"])["confirmados"] == []
    assert not pw.p.entregas[cod]["confirmado"]


def test_cada_entrega_tem_um_codigo_unico(pw):
    pw.aceitar()
    cods = {pw.ler(sales_order=str(5000 + i))["_meta"]["io.rievo/custodia"]["codigo"] for i in range(100)}
    assert len(cods) == 100


# -- a prova -----------------------------------------------------------------------------------------


def test_toda_decisao_do_portao_entra_na_cadeia(pw):
    pw.ler(act=False) if False else pw.p.tools_call(pw.token(act=False, client_id=False), {"name": "sales_order_read"})
    pw.aceitar()
    pw.ler(sales_order="4711")
    pw.p.dono(pw.dono(), "proibir", {"alvo": CLAUDE[0]})
    pw.ler(sales_order="4711")
    eventos = [e.get("evento") or e.get("status") for e in pw.p.audit.events]
    for esperado in ("chamada_sem_dado", "aceite_recibo", "entregue", "marcado_proibido"):
        assert esperado in eventos
    lines = pw.p.audit.path.read_text(encoding="utf-8").splitlines()
    assert pw.p.audit.verify_chain(lines)
