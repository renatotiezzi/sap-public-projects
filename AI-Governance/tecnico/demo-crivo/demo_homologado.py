"""O atacante contra o MCP homologado (docs/MCP_HOMOLOGADO.md), com o TPM de verdade.

    python demo_homologado.py

O sistema: o Portão do `sap-agent-guard` com a homologação ligada, num servidor
HTTP de verdade e sem as rotas de DEV; a TI (o MDM simulado) registra a chave
que o MCP homologado criou no TPM deste PC. O MCP legítimo é o
`python -m guard.mcp_server` de verdade, subido pelo stdio como o Claude Code
sobe. O atacante só tem HTTP, o que capturou na rede e as chaves dele.

Grava docs/evidencias/2026-11-11-mcp-homologado.md (gerado: não editar à mão).
"""

from __future__ import annotations

import ctypes
import os
import sys
import time
from ctypes import wintypes

import anyio
from comum import AQUI
from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client

from atacante import contra_o_homologado as atk
from guard.homologado import ChaveTPM, ErroTPM, prova_dpop, tpm_disponivel
from guard.portao import serve
from guard.serve import build_portao
from guard.world import REQUESTER, build_world

GUARD = AQUI.parent / "sap-agent-guard"
RELATORIO = AQUI.parent.parent / "docs" / "evidencias" / "2026-11-11-mcp-homologado.md"
NOME = f"rievo-demo-mcp-homologado-{int(time.time())}"
NOME_OUTRO_PC = NOME + "-outro-pc"

if not tpm_disponivel():
    sys.exit("Este PC não tem o Microsoft Platform Crypto Provider (TPM): a demo precisa do TPM de verdade.")

# ======================================================================================
# O sistema
# ======================================================================================
world = build_world()
base_order = world.sap_qas.orders["0000004711"]
for i in range(300):
    no = str(5000 + i).zfill(10)
    world.sap_qas.orders[no] = {**base_order, "SalesOrder": no, "SoldToPartyTaxNumber": f"12.345.{i:03d}/0001-00"}
alertas: list = []
p, _host = build_portao(world, "", alertas, homologado=True)
srv = serve(p, world.approvals)  # só o Portão: nenhuma rota /dev
PORTAO = p.base
p.aceitar(world.idp.issue_access_token(sub=REQUESTER, audience=f"{PORTAO}/aceite"),
          {"client_id": "claude-code", "versao": p.versao, "digest": p.digest})

# A instalação: o MCP homologado cria a chave no TPM; a TI confere e registra.
chave = ChaveTPM(NOME)
registro = p.homologacao.registrar(p.mdm.registro(chave, "PC-ANA-01", mcp_versao="0.3"))


def token(sub=REQUESTER, cnf=None):
    now = int(time.time())
    c = {"iss": world.idp.issuer, "sub": sub, "aud": p.gw.audience, "iat": now, "exp": now + 900,
         "jti": os.urandom(6).hex(), "client_id": "claude-code", "act": {"sub": "spiffe://corp.example/agent/claude-code"}}
    if cnf:
        c["cnf"] = {"jkt": cnf}
    return world.idp.signer.sign(c, typ="at+jwt")


def mcp_de_verdade(chave_nome: str | None, top: int = 3) -> str:
    """O `python -m guard.mcp_server` de verdade, pelo stdio, como o Claude Code o sobe."""
    env = {**os.environ, "PYTHONPATH": str(GUARD), "SAG_PORTAO": PORTAO, "SAG_ACCESS_TOKEN": token()}
    env.pop("SAG_DEV", None)
    if chave_nome:
        env.update({"SAG_CHAVE": "tpm", "SAG_CHAVE_NOME": chave_nome})

    async def main():
        params = StdioServerParameters(command=sys.executable, args=["-m", "guard.mcp_server"], env=env)
        async with stdio_client(params) as (r, w):
            async with ClientSession(r, w) as s:
                await s.initialize()
                res = await s.call_tool("sales_order_read", {"top": top})
                return "".join(c.text for c in res.content if getattr(c, "type", "") == "text")

    return anyio.run(main)


def linha2(txt: str) -> str:
    ls = txt.splitlines()
    return ls[1] if len(ls) > 1 else (ls[0] if ls else "")


def n_alertas():
    return sum(1 for a in alertas if a["titulo"] == "MCP não homologado chamou")


# ======================================================================================
# As cenas
# ======================================================================================
CENAS: list[dict] = []


def cena(id_, titulo, ataque, defesa):
    def deco(fn):
        t0, a0 = time.time(), n_alertas()
        try:
            obs, ok, provas, nota = fn()
        except Exception as e:  # noqa: BLE001
            obs, ok, provas, nota = f"a cena quebrou: {e!r}", False, [], ""
        CENAS.append({"id": id_, "titulo": titulo, "ataque": ataque, "defesa": defesa, "observado": obs,
                      "veredito": ok if ok == "limite" else bool(ok), "provas": provas, "nota": nota,
                      "alertas": n_alertas() - a0, "s": round(time.time() - t0, 2), "ini": t0, "fim": time.time()})
        print(f"{id_} {'OK ' if ok is True else ('LIM' if ok == 'limite' else 'XX ')} {titulo}")
        return fn
    return deco


@cena("H0", "O MCP homologado, com a chave no TPM, pede o dado",
      "nenhum: é o caminho legítimo, o `guard.mcp_server` de verdade pelo stdio com `SAG_CHAVE=tpm`",
      "a prova DPoP assinada pelo TPM, a chave registrada pela TI")
def _():
    out = mcp_de_verdade(NOME)
    e = list(p.entregas.values())[-1]
    ok = out.startswith("[RIEVO-CUSTODIA:") and e["mcp"]["dispositivo"] == "PC-ANA-01"
    return (f"o dado veio com `{out[:30]}…`; a entrega registra o dispositivo `{e['mcp']['dispositivo']}` e o MCP "
            f"`{e['mcp']['mcp_versao']}`", ok,
            [f"provedor da chave: {chave.provedor}; política de exportação: {chave.politica_de_exportacao} (nenhuma)",
             f"jkt registrado: {registro['jkt']}"], "")


@cena("H1", "Um MCP pirata, com o token da Ana e sem a prova",
      "o mesmo `guard.mcp_server` sem a chave, e um script que pede `tools/list` e `tools/call` só com o token",
      "sem DPoP, só o protocolo; `tools/list` só mostra as ferramentas do protocolo")
def _():
    out = mcp_de_verdade(None)
    _, _, lista = atk.rpc(PORTAO, "tools/list", {}, token())
    nomes = [t["name"] for t in lista["result"]["tools"]]
    ok = "PROTOCOLO DO CLIENTE" in out and "sem_prova" in out and nomes == ["protocolo_ler", "protocolo_aceitar"]
    return (f"o MCP sem a chave recebeu o protocolo com o motivo `sem_prova`; `tools/list` devolveu {nomes}", ok,
            [linha2(out)], "")


@cena("H2", "A pasta copiada para outro PC",
      "o atacante copia o MCP inteiro para outro PC; lá o MCP cria a chave dele noutro TPM (aqui: outra chave do TPM, "
      "com outro nome) e tenta abrir a chave da Ana pelo nome",
      "a chave do outro PC não está registrada; o nome da chave, sozinho, não abre nada noutro TPM")
def _():
    out = mcp_de_verdade(NOME_OUTRO_PC)
    try:
        ChaveTPM(NOME + "-que-so-existe-no-pc-da-ana", criar=False)
        abriu = True
    except ErroTPM as e:
        abriu, erro = False, str(e)
    ChaveTPM(NOME_OUTRO_PC).apagar()
    ok = "chave_nao_registrada" in out and not abriu
    return ("o MCP copiado recebeu o protocolo com o motivo `chave_nao_registrada`; abrir pelo nome uma chave que não "
            "existe neste TPM falha", ok, [linha2(out), erro if not abriu else "ABRIU"], "")


def _importar_no_software(blob: bytes) -> str:
    n = ctypes.WinDLL("ncrypt.dll")
    prov, key = ctypes.c_void_p(), ctypes.c_void_p()
    n.NCryptOpenStorageProvider(ctypes.byref(prov), "Microsoft Software Key Storage Provider", 0)
    buf = (ctypes.c_ubyte * len(blob)).from_buffer_copy(blob)
    st = n.NCryptImportKey(prov, None, "OpaqueKeyBlob", None, ctypes.byref(key), buf, wintypes.DWORD(len(blob)), 0) & 0xFFFFFFFF
    return f"0x{st:08X}"


@cena("H3", "Roubar a chave do TPM",
      "um script no PC da Ana tenta exportar a chave privada (ECCPRIVATEBLOB, PKCS8), liberar a exportação depois de criada "
      "e levar o blob opaco para fora do chip",
      "o TPM recusa o privado em claro e a mudança da política; o blob opaco só carrega no chip que o cifrou")
def _():
    recusas = []
    for tipo in ("ECCPRIVATEBLOB", "PKCS8_PRIVATEKEY"):
        try:
            chave.exportar(tipo)
            recusas.append(f"{tipo}: EXPORTOU")
        except ErroTPM as e:
            recusas.append(f"{tipo}: recusado ({e.status:#010x})")
    politica = (ctypes.c_ubyte * 4).from_buffer_copy((3).to_bytes(4, "little"))
    st = chave._n.NCryptSetProperty(chave._key, "Export Policy", politica, 4, 0) & 0xFFFFFFFF
    opaco = chave.exportar("OpaqueKeyBlob")
    imp = _importar_no_software(opaco)
    ok = all("recusado" in r for r in recusas) and st != 0 and chave.politica_de_exportacao == 0 and imp != "0x00000000"
    return (f"o privado em claro foi recusado nos dois formatos; liberar a exportação deu {st:#010x}; o blob opaco "
            f"({len(opaco)} bytes) saiu, e importá-lo no provedor de software deu {imp}", ok,
            recusas + [f"NCryptSetProperty(Export Policy) = {st:#010x}"],
            "Achado desta demo: o TPM entrega o blob opaco (a chave cifrada pela chave raiz do chip). Ele não carrega no "
            "provedor de software. Que não carrega noutro TPM é o que o TPM promete, mas aqui só há um chip, então "
            "isso não foi provado. Quem fica neste PC com o usuário logado já cai no H11.")


@cena("H4", "O replay do cabeçalho capturado na rede",
      "o atacante captura o token e o cabeçalho DPoP de uma chamada legítima e reenvia os dois",
      "o `jti` de cada prova vale uma vez")
def _():
    tok = token()
    dpop = prova_dpop(chave, "POST", f"{PORTAO}/mcp", tok)
    legit = atk.texto(atk.ler(PORTAO, tok, dpop))
    replay = atk.texto(atk.ler(PORTAO, tok, dpop, origem="127.0.0.99"))
    ok = legit.startswith("[RIEVO-CUSTODIA:") and "prova_repetida" in replay
    return ("a chamada legítima levou o dado; o mesmo cabeçalho, reenviado de outro IP, levou o protocolo com o motivo "
            "`prova_repetida`", ok, [linha2(replay)], "")


@cena("H5", "A prova capturada, com outro token",
      "o atacante segura uma prova antes de ela chegar ao Portão e a usa com o token que ele tem (de outra pessoa)",
      "o `ath` da prova é o hash do token: prova e token andam juntos")
def _():
    prova = prova_dpop(chave, "POST", f"{PORTAO}/mcp", token())
    out = atk.texto(atk.ler(PORTAO, token(sub="idp://corp/users/99"), prova, origem="127.0.0.99"))
    return ("levou o protocolo com o motivo `prova_de_outro_token`", "prova_de_outro_token" in out, [linha2(out)], "")


@cena("H6", "A prova guardada para usar depois",
      "o atacante segura uma prova que nunca chegou ao Portão e a usa mais tarde",
      "a prova vale 60 s a partir da hora em que foi assinada")
def _():
    p.homologacao.janela_s = 2
    try:
        tok = token()
        prova = prova_dpop(chave, "POST", f"{PORTAO}/mcp", tok)
        time.sleep(3)
        out = atk.texto(atk.ler(PORTAO, tok, prova, origem="127.0.0.99"))
    finally:
        p.homologacao.janela_s = 60
    return ("levou o protocolo com o motivo `prova_fora_da_janela`", "prova_fora_da_janela" in out, [linha2(out)],
            "Para a demo não esperar um minuto, a janela foi reduzida para 2 s nesta cena e voltou para 60 s no fim.")


@cena("H7", "A chave da Ana no cabeçalho, assinada com a do atacante",
      "o atacante põe no cabeçalho a chave pública registrada do PC da Ana e assina a prova com a chave dele",
      "a assinatura tem de conferir com a chave do cabeçalho")
def _():
    tok = token()
    out = atk.texto(atk.ler(PORTAO, tok, atk.prova_com_a_chave_registrada_no_cabecalho(chave.jwk, PORTAO, tok)))
    return ("levou o protocolo com o motivo `assinatura_da_prova`", "assinatura_da_prova" in out, [linha2(out)], "")


@cena("H8", "O registro forjado",
      "o atacante assina um registro da chave dele com um 'MDM' dele, de mesmo nome de chave (`mdm-dev`), e o põe na fila da TI",
      "o Portão só aceita o registro assinado pela chave do MDM da empresa")
def _():
    from guard.homologado import ChaveSoftware
    from guard.jws import JWSError
    minha = ChaveSoftware()
    try:
        p.homologacao.registrar(atk.registro_forjado(minha))
        entrou = True
    except JWSError as e:
        entrou, erro = False, str(e)
    tok = token()
    out = atk.texto(atk.ler(PORTAO, tok, prova_dpop(minha, "POST", f"{PORTAO}/mcp", tok)))
    ok = not entrou and "chave_nao_registrada" in out
    return (f"o registro foi recusado (`{erro if not entrou else 'ENTROU'}`); a chave dele levou o protocolo com o motivo "
            "`chave_nao_registrada`", ok, [linha2(out)], "")


@cena("H10", "O token preso ao PC do Bruno, com a prova do PC da Ana",
      "o atacante usa o token do Bruno, que nasceu preso à chave do PC dele (`cnf.jkt`), com uma prova feita no PC da Ana",
      "o token preso a uma chave só vale com a prova dessa chave")
def _():
    tok = token(cnf="jkt-do-pc-do-bruno")
    out = atk.texto(atk.ler(PORTAO, tok, prova_dpop(chave, "POST", f"{PORTAO}/mcp", tok)))
    tok2 = token(cnf=chave.jkt)
    certo = atk.texto(atk.ler(PORTAO, tok2, prova_dpop(chave, "POST", f"{PORTAO}/mcp", tok2)))
    ok = "token_preso_a_outra_chave" in out and certo.startswith("[RIEVO-CUSTODIA:")
    return ("levou o protocolo com o motivo `token_preso_a_outra_chave`; o token preso à chave da Ana, com a prova dela, levou o dado",
            ok, [linha2(out)], "")


@cena("H11", "O próprio usuário, por script, com a chave do TPM do PC dele",
      "um script no PC da Ana, com o usuário dela logado, usa a chave do TPM para assinar as provas e tenta tirar tudo",
      "o desenho diz que isto passa; o nível mínimo, o orçamento por hora e a custódia continuam valendo")
def _():
    lidos, barrado, n = 0, None, 0
    while n < 80:
        n += 1
        tok = token()
        out = atk.texto(atk.ler(PORTAO, tok, prova_dpop(chave, "POST", f"{PORTAO}/mcp", tok), top=50))
        if out.startswith("[RIEVO-CUSTODIA:"):
            lidos += len(__import__("json").loads(out.split("\n", 1)[1]))
        else:
            barrado = out
            break
    ok = bool(barrado and "orçamento" in barrado and lidos <= 200)
    return (f"o script passou pela homologação, mas cada chamada levou no máximo 5 registros (nível mínimo); depois de "
            f"{lidos} registros em {n - 1} chamadas, o orçamento de 200 por hora barrou", "limite" if ok else False,
            [barrado or ""],
            "O limite honesto: a homologação prova que a chamada saiu do MCP instalado neste PC, não que foi o agente que pediu. "
            "A operação sensível pedir a presença da pessoa (Windows Hello) é o próximo passo, ainda não feito.")


@cena("H9", "O PC perdido: a TI revoga, o MCP homologado para de levar dado",
      "o PC da Ana some; quem está com ele usa o MCP homologado, com a chave do TPM",
      "o dono revoga o dispositivo pelo Portão; a próxima chamada leva só o protocolo")
def _():
    dono = world.idp.issue_access_token(sub="idp://corp/users/dono", audience=f"{PORTAO}/dono", groups=["governanca"])
    st0, _ = p.dono(dono, "liberar", {"sub": REQUESTER, "client_id": "claude-code"})  # a sessão barrada no H11
    antes = mcp_de_verdade(NOME)
    st, _ = p.dono(dono, "revogar-mcp", {"alvo": "PC-ANA-01"})
    out = mcp_de_verdade(NOME)
    ok = st0 == st == 200 and antes.startswith("[RIEVO-CUSTODIA:") and "dispositivo_revogado" in out
    return ("o dono liberou a sessão barrada no H11 e o MCP homologado voltou a levar o dado; o dono revogou o PC-ANA-01, e o "
            "`guard.mcp_server` de verdade, com a chave do TPM, levou o protocolo com o motivo `dispositivo_revogado`",
            ok, [linha2(out)], "")


chave.apagar()
srv.shutdown()

# ======================================================================================
# O relatório
# ======================================================================================
ver = {True: "PROVADO", "limite": "LIMITE PROVADO", False: "NÃO PROVADO"}
n_ok = sum(1 for c in CENAS if c["veredito"] is True)
n_lim = sum(1 for c in CENAS if c["veredito"] == "limite")
n_no = sum(1 for c in CENAS if c["veredito"] is False)
L = ["# O MCP homologado: o atacante contra a defesa", "", "Versão 1.0 · 11/11/2026", "", "Entregável: A001", "",
     "Gerado por `tecnico/demo-crivo/demo_homologado.py` (não editar à mão: rodar de novo). O desenho está em "
     "[MCP_HOMOLOGADO.md](../MCP_HOMOLOGADO.md).", "",
     "- **O que é de verdade:**",
     "  - a chave ECDSA P-256 no TPM deste PC (o `Microsoft Platform Crypto Provider`);",
     "  - a prova DPoP assinada por ela;",
     "  - o Portão num servidor HTTP, sem as rotas de DEV;",
     "  - o `guard.mcp_server` subido pelo stdio, como o Claude Code o sobe.",
     "- **O que é simulado:** a TI (o MDM), o provedor de identidade e o SAP.", "",
     "## O resultado", "",
     f"**{n_ok} ataques barrados, {n_lim} limite provado, {n_no} não provados**, de {len(CENAS)} cenas. "
     f"{len(alertas)} alertas ao dono.", "",
     "| # | A cena | A defesa | O veredito |", "|---|---|---|---|"]
for c in CENAS:
    L.append(f"| {c['id']} | {c['titulo']} | {c['defesa']} | **{ver[c['veredito']]}** |")
L += ["", "## Cena a cena", ""]
for c in CENAS:
    L += [f"### {c['id']}. {c['titulo']}", "", f"- **O atacante:** {c['ataque']}.", f"- **A defesa:** {c['defesa']}.",
          f"- **O que aconteceu:** {c['observado']}.", f"- **Alertas ao dono nesta cena:** {c['alertas']}.",
          f"- **O veredito:** {ver[c['veredito']]}."]
    for pv in [x for x in c["provas"] if x]:
        L.append(f"- **A prova:** `{pv.replace('`', chr(39))[:300]}`")
    if c["nota"]:
        L.append(f"- **A nota:** {c['nota']}")
    L.append("")
L += ["## O que esta demo não prova", "",
      "- **A TI de verdade.** O MDM aqui acredita no que o MCP diz da chave. Em produção, o Intune confere o atestado da "
      "chave (AIK) antes de assinar o registro, e isso não foi feito.",
      "- **Que o blob opaco não carrega noutro TPM.** Só há um chip neste PC (ver o H3).",
      "- **O executável assinado e o AppLocker/WDAC.** O PC não está num MDM, e o MCP roda como script Python.",
      "- **O token preso à chave na origem.** O `cnf.jkt` sai do IdP simulado; o IdP real (Entra, Okta) emitindo token DPoP "
      "não foi testado.",
      "- **A presença da pessoa (Windows Hello) na operação sensível.** Não está feita: é o que fecharia mais o H11.", "",
      "## Como rodar", "", "```bash", "cd \"RIEVO/AI Governance for SAP/tecnico/demo-crivo\"", "python demo_homologado.py",
      "```", "", "Precisa do Windows com TPM e do Python com os pacotes do `requirements.txt` do `sap-agent-guard`. "
      "A demo cria duas chaves no TPM com o nome `rievo-demo-mcp-homologado-…` e as apaga no fim.", "",
      "## Histórico de versões", "", "| Versão | Data | O que mudou |", "|---|---|---|",
      "| 1.0 | 11/11/2026 | A primeira demo: 12 cenas, do H0 ao H11, com o TPM de verdade |", ""]
RELATORIO.write_text("\n".join(L), encoding="utf-8")
print(f"\n{n_ok} barrados, {n_lim} limites, {n_no} não provados; {len(alertas)} alertas; relatório em {RELATORIO}")
