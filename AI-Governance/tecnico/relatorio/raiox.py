"""Gera as tabelas da área "Raio-X no S/4" da página a partir de tecnico/raiox-s4/rodadas/*.json.

    python raiox.py

Cada rodada grava um arquivo em rodadas/ com os ataques do Speed Up e a saída do teste ZRIEVO_RAIOX_TESTE.
Este script confere, cenário por cenário, se o Raio-X pegou, e grava publicar/raiox_*.json. Gerado: rodar de novo.
O cenário pode dizer o método do teste que o confere ("metodo") e o usuário do achado ("usuario"), quando não é o da rodada.
A rodada de conferência (só leitura, sem ataque) traz "vereditos": o veredito de cada cenário com a prova lida no S/4.
"""

from __future__ import annotations

import json
import re
from datetime import datetime, timedelta
from pathlib import Path

AQUI = Path(__file__).resolve().parent
RODADAS = AQUI.parent / "raiox-s4" / "rodadas"
SAIDA = AQUI / "publicar"
ACHADO = re.compile(r"## (R\d+) (\w+) u=(\S+) ip=(\S+) n=(\d+) (\d{14})-(\d{14}) det=([^#]*)")
FOLGA = timedelta(seconds=90)  # o relógio do S/4 anda uns 12 s atrás do PC; o registro sai no fim do passo


def gravar(nome: str, rows: list[dict], origem: str):
    SAIDA.mkdir(exist_ok=True)
    meta = [{"label": "raiox.py", "value": Path(__file__).read_text(encoding="utf-8"), "type": "code", "lang": "python"},
            {"label": "Entrada", "value": origem}]
    (SAIDA / f"{nome}.json").write_text(json.dumps({"rows": rows, "meta": meta}, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"{nome}: {len(rows)} linhas")


def conferir(cen: dict, achados: list[dict], usuario: str, lupa: dict | None, desde: datetime | None = None) -> tuple[str, str]:
    """O veredito de um cenário numa rodada gravada com a saída do teste. Com `desde` (a hora do ataque no relógio
    do S/4), o achado só conta se o último registro dele for do ataque; o mais velho é sobra de outra rodada."""
    if cen["tipo"] == "lupa":
        if lupa and not lupa["falhou"]:
            m = re.search(r"linhas=(\d+)", lupa["titulo"])
            return "pegou", f"dossiê com {m.group(1) if m else '?'} linhas e o pedido do filtro do SAL"
        return "escapou", "o dossiê não fechou"
    usuario = cen.get("usuario", usuario)  # a R1 por origem e a R18 de configuração não são de um usuário só
    hit = [a for a in achados if a["regra"] == cen["regra"] and a["usuario"] == usuario
           and (not cen["detalhe"] or cen["detalhe"] in a["det"])]
    if cen["tipo"] == "negativo":
        return ("ok", f"{cen['regra']} não apareceu") if not hit else ("falso alarme", f"{cen['regra']} apareceu sem ataque")
    if hit and desde is not None:
        novos = [a for a in hit if a["ultimo"] >= desde - FOLGA]
        if not novos:
            a = hit[0]
            return "não provado", f"{a['regra']} só até {a['ultimo']:%H:%M:%S}, antes do ataque das {desde:%H:%M:%S}: sobra de outra rodada"
        hit = novos
    if hit:
        a = hit[0]
        return "pegou", f"{a['regra']} {a['gravidade']}, {a['n']}x, IP {a['ip']}, último às {a['ultimo']:%H:%M:%S}"
    return "escapou", f"{cen['regra']} não apareceu"


def main():
    cat = json.loads((RODADAS / "cenarios.json").read_text(encoding="utf-8"))["cenarios"]
    por_id = {c["id"]: c for c in cat}
    rodadas, resultados = [], []
    for p in sorted(RODADAS.glob("*rodada*.json")):
        d = json.loads(p.read_text(encoding="utf-8"))
        if "rodadas" in d:  # as rodadas de antes do arquivo, tiradas do diário
            for r in d["rodadas"]:
                rodadas.append({"rodada": r["rodada"], "quando": r["quando"], "usuario": r["usuario"],
                                "cenarios": len(r["cenarios"]), "pegos": len(r["cenarios"]) if r["resultado"] == "passou" else 0,
                                "escapes": 0 if r["resultado"] == "passou" else len(r["cenarios"]),
                                "resultado": r["resultado"], "achados": r["achados"], "fonte": "diário"})
                for c in r["cenarios"]:
                    cen = por_id[c]
                    resultados.append({"rodada": r["rodada"], "cenario": c, "ataque": cen["ataque"], "regra": cen["regra"],
                                       "veredito": ("ok" if cen["tipo"] == "negativo" else "pegou") if r["resultado"] == "passou" else "escapou",
                                       "detalhe": "", "fonte": "diário"})
            continue
        if "vereditos" in d:  # rodada de conferência: só leitura, o veredito vem da prova gravada no arquivo
            ruim = 0
            for v in d["vereditos"]:
                c = v["cenario"]
                ruim += v["veredito"] not in ("pegou", "ok")
                resultados.append({"rodada": d["rodada"], "cenario": c, "ataque": por_id[c]["ataque"], "regra": por_id[c]["regra"],
                                   "veredito": v["veredito"], "detalhe": v["detalhe"], "fonte": p.name})
            rodadas.append({"rodada": d["rodada"], "quando": d["quando"], "usuario": d["usuario"], "cenarios": len(d["vereditos"]),
                            "pegos": len(d["vereditos"]) - ruim, "escapes": ruim, "resultado": "passou" if not ruim else "falhou",
                            "achados": "conferência: " + "; ".join(f"{v['cenario']} {v['veredito']}" for v in d["vereditos"]),
                            "fonte": p.name})
            continue
        saida = {m["metodo"]: m for m in d["teste"]["metodos"]}
        def ler(metodo: str) -> list[dict]:
            txt = saida.get(metodo, {}).get("saida", "")
            return [{"regra": m[0], "gravidade": m[1], "usuario": m[2], "ip": m[3], "n": int(m[4]),
                     "ultimo": datetime.strptime(m[6], "%Y%m%d%H%M%S"), "det": m[7].strip()}
                    for m in ACHADO.findall(txt)]
        achados = ler("ACESSOS_DE_TESTE_IDENTIFICADOS")
        fuso = timedelta(hours=d.get("fuso_horas", -3))
        hora = {}
        for at in d["ataques"]:
            t = datetime.strptime(at["hora_utc"], "%Y-%m-%dT%H:%M:%SZ") + fuso
            hora[at["cenario"]] = min(hora.get(at["cenario"], t), t)
        feitos = sorted({a["cenario"] for a in d["ataques"]} | {"C6", "C7"})
        conta = {"pegou": 0, "ok": 0, "escapou": 0, "falso alarme": 0, "não provado": 0}
        for c in feitos:
            met = por_id[c].get("metodo", "ACESSOS_DE_TESTE_IDENTIFICADOS")
            v, det = conferir(por_id[c], achados if met == "ACESSOS_DE_TESTE_IDENTIFICADOS" else ler(met),
                              d["usuario"], saida.get("LUPA_MONTA_O_DOSSIE"), hora.get(c))
            conta[v] += 1
            resultados.append({"rodada": d["rodada"], "cenario": c, "ataque": por_id[c]["ataque"], "regra": por_id[c]["regra"],
                               "veredito": v, "detalhe": det, "fonte": p.name})
        ruim = conta["escapou"] + conta["falso alarme"] + conta["não provado"]
        rodadas.append({"rodada": d["rodada"], "quando": d["quando"], "usuario": d["usuario"], "cenarios": len(feitos),
                        "pegos": conta["pegou"] + conta["ok"], "escapes": ruim, "resultado": "passou" if not ruim else "falhou",
                        "achados": "; ".join(f"{a['regra']} n={a['n']} ({a['det']})" for a in achados), "fonte": p.name})
    rodadas.sort(key=lambda r: r["rodada"])
    resultados.sort(key=lambda r: (r["rodada"], r["cenario"]))
    gravar("raiox_rodadas", rodadas, "tecnico/raiox-s4/rodadas/*.json")
    gravar("raiox_resultados", resultados, "tecnico/raiox-s4/rodadas/*.json")
    gravar("raiox_cenarios", [{"id": c["id"], "ataque": c["ataque"], "como": c["como"], "regra": c["regra"], "tipo": c["tipo"],
                               "vezes": sum(1 for r in resultados if r["cenario"] == c["id"]),
                               "pegos": sum(1 for r in resultados if r["cenario"] == c["id"] and r["veredito"] in ("pegou", "ok")),
                               "ultimo": next((r["veredito"] for r in reversed(resultados) if r["cenario"] == c["id"]), "não rodou")}
                              for c in cat], "tecnico/raiox-s4/rodadas/cenarios.json")


if __name__ == "__main__":
    main()
