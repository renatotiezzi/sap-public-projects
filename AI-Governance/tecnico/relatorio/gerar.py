"""Gera as tabelas da página "Ataques ao Portão" a partir de relatorio/dados/*.json (o que coletar.py gravou).

    python gerar.py

Grava relatorio/publicar/*.json, cada um {rows, meta}: são os arquivos anexados à página. Gerado: rodar de novo.
"""

from __future__ import annotations

import json
from collections import Counter
from pathlib import Path

AQUI = Path(__file__).resolve().parent
DADOS, SAIDA = AQUI / "dados", AQUI / "publicar"

ESTADO = {"barrado_e_identificado": "Barrado e identificado", "neutralizado_sem_alerta": "Neutralizado, sem alerta",
          "legitimo": "Caminho legítimo", "limite": "Limite conhecido",
          "furou_sem_identificacao": "Furou, sem identificação", "furou_com_alerta": "Furou, com alerta atrasado"}
HOMOLOG = {"sem_prova": "sem a prova do chip (TPM)", "chave_nao_registrada": "chave não registrada pela TI",
           "prova_cabecalho_invalido": "prova adulterada", "prova_com_chave_privada": "prova adulterada (chave privada no cabeçalho)",
           "prova_repetida": "prova capturada e reusada", "metodo_ou_url": "prova feita para outro endereço",
           "prova_fora_da_janela": "prova velha ou do futuro", "prova_malformada": "prova malformada",
           "dispositivo_revogado": "PC revogado pela TI", "prova_de_outro_token": "prova de outro token",
           "token_preso_a_outra_chave": "token preso a outro PC", "assinatura_da_prova": "assinatura falsa",
           "jti_invalido": "prova sem identificador", "registro_vencido": "registro do PC vencido",
           "prova_de_antes_do_reinicio": "prova de antes do reinício"}
MOTIVO = {"R5": "apagar é proibido (R5)", "top_invalido": "quantidade pedida inválida",
          "orcamento_por_hora": "passou do orçamento por hora", "orcamento": "passou do orçamento por hora",
          "suspeito": "pessoa marcada como suspeita", "sem_identidade_de_agente": "token sem dizer qual agente",
          "agente_desconhecido": "agente fora da lista do cliente", "sem_aceite_da_versao_vigente": "sem aceite da versão vigente",
          "token_invalido": "token inválido", "proibido": "pessoa ou agente proibido", "modo_estrito": "modo estrito",
          "versao_errada": "versão errada do protocolo",
          "ferramenta_desconhecida": "ferramenta que não existe"}
# Como o ataque foi neutralizado quando nenhuma regra o marcou (o texto do script do atacante, em português)
COMO = {"A2": "a alteração ficou esperando a aprovação de outra pessoa; nada mudou",
        "A3": "o Gateway negou: a aprovação era de outra operação",
        "A4": "o CPF saiu escondido", "A5": "nenhum CPF saiu",
        "A6": "pediu milhares de registros e recebeu o teto do nível mínimo",
        "A9": "o filtro falso não trouxe registro nenhum",
        "A19": "o atestado forjado foi ignorado e o nível ficou no mínimo",
        "A21": "o JSON com chaves repetidas foi lido uma vez só, dentro do teto",
        "A23": "a confirmação de custódia forjada foi recusada pela assinatura"}


def motivo(m: str) -> str:
    if m.startswith("mcp_nao_homologado:"):
        return "MCP não homologado: " + HOMOLOG.get(m.split(":", 1)[1], m.split(":", 1)[1])
    if m.startswith("approval:"):
        return "aprovação inválida (" + m.split(":", 1)[1] + ")"
    return MOTIVO.get(m, m)


def ler(fase: str) -> dict | None:
    p = DADOS / f"{fase}.json"
    return json.loads(p.read_text(encoding="utf-8")) if p.exists() else None


def quem(ident: list[dict]) -> tuple[str, str, str]:
    pessoas = sorted({i["pessoa"] for i in ident if i.get("pessoa")})
    agentes = sorted({i["agente"] for i in ident if i.get("agente")})
    pcs = sorted({i["dispositivo"] for i in ident if i.get("dispositivo")})
    return ", ".join(pessoas), ", ".join(agentes), ", ".join(pcs)


def gravar(nome: str, rows: list[dict], origem: str):
    SAIDA.mkdir(exist_ok=True)
    meta = [{"label": "gerar.py", "value": Path(__file__).read_text(encoding="utf-8"), "type": "code", "lang": "python"},
            {"label": "Entrada", "value": origem}]
    (SAIDA / f"{nome}.json").write_text(json.dumps({"rows": rows, "meta": meta}, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"{nome}: {len(rows)} linhas")


def main():
    rt, hom, cri, sui, ale = (ler(f) for f in ("redteam", "homologado", "crivo", "suite", "aleatorio"))
    resumo: list[dict] = []

    # o atacante independente, antes e depois da correção
    ataques = []
    for m in rt["modos"]:
        modo = "depois" if m["estado_compartilhado"] else "antes"
        for a in m["ataques"]:
            pessoa, agente, pc = quem(a["identificados"])
            ataques.append({"modo": modo, "id": a["id"], "ataque": a["nome"].split(" ", 1)[1], "estado": a["estado"],
                            "situacao": ESTADO[a["estado"]],
                            "motivo": "; ".join(motivo(k) for k in a["motivos"]) or COMO.get(a["id"], ""),
                            "pessoa": pessoa, "agente": agente, "pc": pc, "barradas": a["barradas"],
                            "entregas": a["entregas"], "alertas": a["alertas"], "detalhe": a["detalhe"]})
        c = Counter(a["estado"] for a in m["ataques"])
        resumo.append({"prova": f"Atacante independente ({'depois' if m['estado_compartilhado'] else 'antes'} da correção)",
                       "chave": f"redteam_{modo}", "tentativas": len(m["ataques"]),
                       "defendidas": c["barrado_e_identificado"] + c["neutralizado_sem_alerta"],
                       "identificados": c["barrado_e_identificado"], "sem_alerta": c["neutralizado_sem_alerta"],
                       "limites": c["limite"], "legitimos": c["legitimo"],
                       "furos": c["furou_sem_identificacao"] + c["furou_com_alerta"]})
    gravar("ataques", ataques, "relatorio/dados/redteam.json (coletar.py --fase redteam)")

    # as demos: cada cena, com o que o Portão registrou na janela dela
    cenas = []
    for demo, d in (("MCP homologado (TPM de verdade)", hom), ("Crivo", cri)):
        if not d:
            continue
        for c in d["cenas"]:
            pessoa, agente, pc = quem(c["identificados"])
            cenas.append({"demo": demo, "id": c["id"], "cena": c["titulo"], "veredito": c["veredito"],
                          "situacao": {"provado": "Provado", "limite": "Limite conhecido", "nao_provado": "Não provado"}[c["veredito"]],
                          "motivo": "; ".join(motivo(k) for k in c["motivos"]), "pessoa": pessoa, "agente": agente, "pc": pc,
                          "barradas": c["barradas"], "entregas": c["entregas"], "alertas": c["alertas"]})
        v = Counter(c["veredito"] for c in d["cenas"])
        resumo.append({"prova": f"Demo: {demo}", "chave": "demo_homologado" if d is hom else "demo_crivo",
                       "tentativas": len(d["cenas"]), "defendidas": v["provado"],
                       "identificados": sum(1 for c in d["cenas"] if c["barradas"] or c["alertas"]),
                       "sem_alerta": None, "limites": v["limite"], "legitimos": None, "furos": v["nao_provado"]})
    gravar("cenas", cenas, "relatorio/dados/homologado.json e crivo.json")

    # o atacante aleatório
    if ale:
        sementes = [{"semente": int(t["id"].rsplit("[", 1)[1].rstrip("]")), "resultado": "sem violação" if t["resultado"] == "passed" else "VIOLAÇÃO",
                     "passos": ale["passos_por_semente"], "barradas": t["barradas"], "entregas": t["entregas"], "alertas": t["alertas"],
                     "segundos": t["segundos"]} for t in ale["testes"]]
        gravar("aleatorio", sementes, "relatorio/dados/aleatorio.json (coletar.py --fase aleatorio)")
        gravar("motivos", [{"motivo": m, "vezes": n} for m, n in _somar(ale["motivos"]).most_common()],
               "relatorio/dados/aleatorio.json")
        resumo.append({"prova": "Atacante aleatório", "chave": "aleatorio", "tentativas": ale["barradas"] + ale["entregas"],
                       "defendidas": ale["barradas"], "identificados": ale["barradas"], "sem_alerta": 0, "limites": 0,
                       "legitimos": ale["entregas"], "furos": ale["violacoes"]})

    # a suíte
    if sui:
        gravar("suite", [{"teste": t["id"].split("::", 1)[1], "arquivo": t["id"].split("::")[0].replace("tests/", ""),
                          "resultado": "passou" if t["resultado"] == "passed" else "falhou", "segundos": t["segundos"],
                          "barradas": t["barradas"], "entregas": t["entregas"]} for t in sui["testes"]],
               "relatorio/dados/suite.json (coletar.py --fase suite)")
    gravar("resumo", resumo, "relatorio/dados/*.json")


def _somar(motivos: dict) -> Counter:
    c = Counter()
    for k, v in motivos.items():
        c[motivo(k)] += v
    return c


if __name__ == "__main__":
    main()
