"""Gera a chave de licenca do Raio-X para um cliente (ferramenta da RIEVO; nunca vai ao cliente).

A chave e um texto assinado (PKCS#7, CMS) com a chave privada da RIEVO:
    RIEVO-RAIOX|v1|cliente=<nome>|instalacao=<numero>|sid=<SID>|validade=<AAAAMMDD>|marca=<marca>
O S/4 do cliente confere a assinatura com o certificado publico que vai dentro da classe
ZCL_RIEVO_RAIOX_LICENCA (o SSF do proprio SAP), o numero de instalacao, o SID, a validade e a marca.

A chave privada e o certificado ficam FORA do repositorio, em %USERPROFILE%/.rievo/licenca/
(rievo-licenca.key e rievo-licenca.crt). Sem a chave privada, ninguem gera licenca valida.
Guarde uma copia da pasta num cofre: perdida a chave, as licencas novas pedem uma entrega nova.

Uso:
    python gerar_licenca.py --cliente "RIEVO (laboratorio)" --instalacao 0020973751 --sid S4H \
        --validade 20271231 --marca RIEVO-LAB-0001 --saida licenca.txt
"""
import argparse
import base64
import os
import pathlib
import subprocess
import sys
import tempfile

PASTA = pathlib.Path(os.environ.get("USERPROFILE", str(pathlib.Path.home()))) / ".rievo" / "licenca"


def gerar(cliente: str, instalacao: str, sid: str, validade: str, marca: str) -> str:
    for nome, valor in (("cliente", cliente), ("instalacao", instalacao), ("sid", sid),
                        ("validade", validade), ("marca", marca)):
        if "|" in valor or "=" in valor:
            raise SystemExit(f"{nome} nao pode ter | nem =")
    if len(validade) != 8 or not validade.isdigit():
        raise SystemExit("validade no formato AAAAMMDD")
    texto = f"RIEVO-RAIOX|v1|cliente={cliente}|instalacao={instalacao}|sid={sid}|validade={validade}|marca={marca}"
    chave = PASTA / "rievo-licenca.key"
    cert = PASTA / "rievo-licenca.crt"
    if not chave.exists() or not cert.exists():
        raise SystemExit(f"Falta a chave da RIEVO em {PASTA}")
    with tempfile.TemporaryDirectory() as tmp:
        entrada = pathlib.Path(tmp) / "licenca.txt"
        saida = pathlib.Path(tmp) / "licenca.p7"
        entrada.write_bytes(texto.encode("utf-8"))
        subprocess.run(["openssl", "cms", "-sign", "-binary", "-nodetach", "-in", str(entrada),
                        "-signer", str(cert), "-inkey", str(chave), "-outform", "DER", "-out", str(saida)],
                       check=True)
        return base64.b64encode(saida.read_bytes()).decode("ascii")


def main() -> None:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--cliente", required=True)
    p.add_argument("--instalacao", required=True, help="numero de instalacao SAP do cliente (SLICENSE)")
    p.add_argument("--sid", required=True)
    p.add_argument("--validade", required=True, help="AAAAMMDD")
    p.add_argument("--marca", required=True, help="a marca da entrega (constante c_marca da classe)")
    p.add_argument("--saida", required=True, help="arquivo .txt com a chave, para o cliente instalar")
    a = p.parse_args()
    b64 = gerar(a.cliente, a.instalacao, a.sid, a.validade, a.marca)
    pathlib.Path(a.saida).write_text(b64, encoding="ascii")
    print(f"Chave gerada em {a.saida} ({len(b64)} caracteres)")


if __name__ == "__main__":
    sys.exit(main())
