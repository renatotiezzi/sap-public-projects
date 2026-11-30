"""O MCP homologado (docs/MCP_HOMOLOGADO.md): o atacante contra a defesa, H1 a H11.

A maior parte usa uma chave em memória que faz o papel da chave do TPM
(`ChaveDeTeste`), para rodar em qualquer máquina. Os testes marcados `tpm`
usam o TPM de verdade do Windows e pulam onde não há TPM.
"""

from __future__ import annotations

import ctypes
import json
import threading
import time

import pytest

from guard.homologado import (ChaveSoftware, ChaveTPM, ErroTPM, Homologacao, MdmSimulado, b64d, b64e, prova_dpop,
                              tpm_disponivel)
from guard.jws import JWSError, Signer
from guard.world import REQUESTER

from conftest import dados, texto

HTU = "http://portao.test/mcp"
tpm = pytest.mark.skipif(not tpm_disponivel(), reason="sem TPM neste PC")


class ChaveDeTeste(ChaveSoftware):
    """Faz o papel da chave do TPM nos testes que rodam em qualquer máquina."""
    no_tpm = True


@pytest.fixture()
def hw(pw):
    mdm = MdmSimulado()
    pw.p.homologacao = Homologacao({mdm.signer.kid: mdm.signer.public_key})
    chave = ChaveDeTeste()
    pw.p.homologacao.registrar(mdm.registro(chave, "PC-ANA-01"))
    pw.aceitar()
    return pw, mdm, chave


def chamar(pw, chave=None, tok=None, prova=None, args=None, nome="sales_order_read", htu=HTU):
    tok = tok or pw.token()
    if prova is None and chave is not None:
        prova = prova_dpop(chave, "POST", htu, tok)
    return pw.p.tools_call(tok, {"name": nome, "arguments": args or {"top": 3}}, dpop=prova, htu=HTU)


def test_h0_o_mcp_homologado_leva_o_dado_e_a_entrega_diz_de_que_pc(hw):
    pw, _, chave = hw
    r = chamar(pw, chave)
    assert len(dados(r)) == 3
    e = list(pw.p.entregas.values())[-1]
    assert e["mcp"]["dispositivo"] == "PC-ANA-01" and e["mcp"]["jkt"] == chave.jkt


def test_h1_mcp_pirata_sem_prova_leva_so_o_protocolo_e_alerta(hw):
    pw, _, _ = hw
    r = chamar(pw)
    assert not dados(r) and "PROTOCOLO DO CLIENTE" in texto(r) and "sem_prova" in texto(r)
    assert pw.alertas[-1]["titulo"] == "MCP não homologado chamou"
    assert [t["name"] for t in pw.p.tools_list({}, None)["tools"]] == ["protocolo_ler", "protocolo_aceitar"]
    assert "\"versao\"" in texto(pw.p.tools_call(pw.token(), {"name": "protocolo_ler"}))  # o protocolo segue legível


def test_h2_a_copia_da_pasta_em_outro_pc_nao_esta_registrada(hw):
    pw, mdm, _ = hw
    outro = ChaveDeTeste()  # o mesmo código, outro PC: outra chave
    assert "chave_nao_registrada" in texto(chamar(pw, outro))
    with pytest.raises(ValueError):  # e o MDM não registra chave fora do TPM
        mdm.registro(ChaveSoftware(), "PC-DE-CASA")


def test_h4_o_replay_da_prova_e_negado(hw):
    pw, _, chave = hw
    tok = pw.token()
    prova = prova_dpop(chave, "POST", HTU, tok)
    assert dados(chamar(pw, tok=tok, prova=prova))
    assert "prova_repetida" in texto(chamar(pw, tok=tok, prova=prova))


def test_h4b_o_replay_em_paralelo_so_passa_uma_vez(hw):
    pw, _, chave = hw
    tok = pw.token()
    prova = prova_dpop(chave, "POST", HTU, tok)
    saidas = []
    ts = [threading.Thread(target=lambda: saidas.append(chamar(pw, tok=tok, prova=prova))) for _ in range(16)]
    [t.start() for t in ts]
    [t.join() for t in ts]
    assert sum(1 for r in saidas if dados(r)) == 1


def test_h5_a_prova_capturada_com_outro_token(hw):
    pw, _, chave = hw
    prova = prova_dpop(chave, "POST", HTU, pw.token())
    outro = pw.token(sub="idp://corp/users/99")
    assert "prova_de_outro_token" in texto(chamar(pw, tok=outro, prova=prova))


def test_h6_a_prova_velha_ou_do_futuro(hw):
    pw, _, chave = hw
    tok = pw.token()
    for iat in (int(time.time()) - 120, int(time.time()) + 120):
        assert "prova_fora_da_janela" in texto(chamar(pw, tok=tok, prova=prova_dpop(chave, "POST", HTU, tok, iat=iat)))


def test_h6b_a_prova_para_outro_metodo_ou_outra_url(hw):
    pw, _, chave = hw
    tok = pw.token()
    assert "metodo_ou_url" in texto(chamar(pw, tok=tok, prova=prova_dpop(chave, "GET", HTU, tok)))
    assert "metodo_ou_url" in texto(chamar(pw, tok=tok, prova=prova_dpop(chave, "POST", "http://outro/mcp", tok)))


def test_h7_a_chave_registrada_no_cabecalho_assinada_por_outra(hw):
    pw, _, chave = hw
    tok = pw.token()
    falsa = prova_dpop(ChaveDeTeste(), "POST", HTU, tok, jwk=chave.jwk)
    assert "assinatura_da_prova" in texto(chamar(pw, tok=tok, prova=falsa))


def test_h7b_provas_adulteradas(hw):
    pw, _, chave = hw
    tok = pw.token()
    boa = prova_dpop(chave, "POST", HTU, tok)
    h, p, s = boa.split(".")
    claims = json.loads(b64d(p))
    claims["htu"] = HTU  # o mesmo, mas reescrito: muda a assinatura
    trocada = f"{h}.{b64e(json.dumps({**claims, 'jti': 'x' * 12}).encode())}.{s}"
    hdr = json.loads(b64d(h))
    for ruim, motivo in [("", "sem_prova"), ("a.b", "prova_malformada"), (trocada, "assinatura_da_prova"),
                         (f"{b64e(json.dumps({**hdr, 'alg': 'none'}).encode())}.{p}.", "prova_cabecalho_invalido"),
                         (f"{b64e(json.dumps({**hdr, 'alg': 'HS256'}).encode())}.{p}.{s}", "prova_cabecalho_invalido"),
                         (f"{b64e(json.dumps({**hdr, 'jwk': {**hdr['jwk'], 'd': 'AAAA'}}).encode())}.{p}.{s}",
                          "prova_com_chave_privada"),
                         (f"{b64e(json.dumps({**hdr, 'jwk': {**hdr['jwk'], 'crv': 'P-384'}}).encode())}.{p}.{s}",
                          "assinatura_da_prova")]:
        assert motivo in texto(chamar(pw, tok=tok, prova=ruim or None)), motivo


def test_h8_o_registro_forjado_nao_entra(hw):
    pw, _, _ = hw
    falso_mdm = MdmSimulado("mdm-dev")  # o mesmo kid, outra chave
    chave = ChaveDeTeste()
    with pytest.raises(JWSError):
        pw.p.homologacao.registrar(falso_mdm.registro(chave, "PC-DO-ATACANTE"))
    assert "chave_nao_registrada" in texto(chamar(pw, chave))
    sem_tpm = Signer("mdm-dev")  # e um registro sem TPM, mesmo bem assinado, também não entra
    now = int(time.time())
    mdm_ok = list(pw.p.homologacao.mdm_keys)[0]
    assert mdm_ok == "mdm-dev"
    with pytest.raises(JWSError):
        pw.p.homologacao.registrar(sem_tpm.sign({"jkt": chave.jkt, "tpm": True, "gerenciado": True, "exp": now + 60},
                                                typ="mcp-enrollment+jwt"))


def test_h8b_registro_sem_tpm_assinado_pelo_mdm_verdadeiro_e_recusado(hw):
    pw, mdm, _ = hw
    chave = ChaveSoftware()
    reg = mdm.registro(chave, "PC-VELHO", exigir_tpm=False)
    with pytest.raises(JWSError):
        pw.p.homologacao.registrar(reg)


def test_h9_o_dispositivo_revogado_pelo_dono(hw):
    pw, _, chave = hw
    assert dados(chamar(pw, chave))
    st, _ = pw.p.dono(pw.dono(), "revogar-mcp", {"alvo": "PC-ANA-01"})
    assert st == 200
    assert "dispositivo_revogado" in texto(chamar(pw, chave))
    assert pw.alertas[-1]["gravidade"] == "alta"


def test_h9b_o_registro_vencido(hw):
    pw, mdm, _ = hw
    chave = ChaveDeTeste()
    pw.p.homologacao.registrar(mdm.registro(chave, "PC-ANA-02"))
    pw.p.homologacao.registros[chave.jkt]["exp"] = int(time.time()) - 1
    assert "registro_vencido" in texto(chamar(pw, chave))


def test_h10_o_token_preso_a_outra_chave(hw):
    pw, mdm, chave = hw
    outra = ChaveDeTeste()
    pw.p.homologacao.registrar(mdm.registro(outra, "PC-BRUNO"))
    tok = pw.token(cnf=outra.jkt)  # o token nasceu preso ao PC do Bruno
    assert "token_preso_a_outra_chave" in texto(chamar(pw, chave, tok=tok))
    assert dados(chamar(pw, chave, tok=pw.token(cnf=chave.jkt)))


def test_h11_limite_o_proprio_usuario_por_script_passa_mas_as_outras_camadas_seguem(hw):
    pw, _, chave = hw
    r = chamar(pw, chave, args={"top": 50})
    assert len(dados(r)) == 5 and "Nível: minimo" in texto(r)  # o nível mínimo vale para o script
    barrado = None
    for _ in range(60):  # o script tenta tirar tudo: o orçamento por hora barra
        r = chamar(pw, chave, args={"top": 5})
        if "orçamento" in texto(r):
            barrado = r
            break
    assert barrado is not None and pw.p.usado_na_hora(REQUESTER, "claude-code") <= 200


def test_h4c_o_jti_tem_tamanho_e_o_cache_nao_cresce_sem_fim(hw):
    pw, _, chave = hw
    tok = pw.token()
    assert "jti_invalido" in texto(chamar(pw, tok=tok, prova=prova_dpop(chave, "POST", HTU, tok, jti="curto")))
    h = pw.p.homologacao
    h.estado._jti = {f"velho-{i:04d}": time.time() - 1000 for i in range(500)}
    assert dados(chamar(pw, chave))
    assert h.estado.jtis() == 1


def test_sem_homologacao_configurada_nada_muda(pw):
    pw.aceitar()
    assert dados(pw.ler(top=3))


# -- o TPM de verdade --------------------------------------------------------------------


@pytest.fixture()
def chave_tpm():
    k = ChaveTPM(f"rievo-teste-{int(time.time() * 1000)}")
    yield k
    k.apagar()


@tpm
def test_tpm_h0_a_chave_do_tpm_assina_a_prova_que_o_portao_aceita(pw, chave_tpm):
    mdm = MdmSimulado()
    pw.p.homologacao = Homologacao({mdm.signer.kid: mdm.signer.public_key})
    pw.p.homologacao.registrar(mdm.registro(chave_tpm, "ESTE-PC"))
    pw.aceitar()
    assert chave_tpm.provedor == "Microsoft Platform Crypto Provider"
    assert len(dados(chamar(pw, chave_tpm))) == 3


@tpm
def test_tpm_h3_a_chave_privada_nao_sai_do_tpm(chave_tpm):
    assert chave_tpm.politica_de_exportacao == 0
    for tipo in ("ECCPRIVATEBLOB", "PKCS8_PRIVATEKEY"):
        with pytest.raises(ErroTPM):
            chave_tpm.exportar(tipo)
    # Achado de 11/11: o blob opaco sai. É a chave cifrada pela chave raiz deste chip: só carrega neste TPM.
    # Quem o leva para outro PC não assina nada lá; quem fica neste PC já cai no H11.
    opaco = chave_tpm.exportar("OpaqueKeyBlob")
    assert len(opaco) > 64 and chave_tpm.jwk["x"].encode() not in opaco
    # o atacante tenta liberar a exportação depois de criada: o TPM recusa
    politica = (ctypes.c_ubyte * 4).from_buffer_copy((3).to_bytes(4, "little"))  # ALLOW_EXPORT | ALLOW_PLAINTEXT_EXPORT
    st = chave_tpm._n.NCryptSetProperty(chave_tpm._key, "Export Policy", politica, 4, 0) & 0xFFFFFFFF
    assert st != 0 and chave_tpm.politica_de_exportacao == 0


@tpm
def test_tpm_h2_o_outro_pc_tem_outra_chave(pw, chave_tpm):
    mdm = MdmSimulado()
    pw.p.homologacao = Homologacao({mdm.signer.kid: mdm.signer.public_key})
    pw.p.homologacao.registrar(mdm.registro(chave_tpm, "ESTE-PC"))
    pw.aceitar()
    outro = ChaveTPM(f"rievo-teste-outro-{int(time.time() * 1000)}")
    try:
        assert outro.jkt != chave_tpm.jkt
        assert "chave_nao_registrada" in texto(chamar(pw, outro))
    finally:
        outro.apagar()
    with pytest.raises(ErroTPM):  # a pasta copiada leva só o nome: noutro TPM, o nome não abre nada
        ChaveTPM(f"rievo-nunca-criada-{int(time.time() * 1000)}", criar=False)
