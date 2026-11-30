"""O MCP homologado: a chave presa ao TPM, a prova DPoP por chamada e o registro pela TI.

O desenho está em docs/MCP_HOMOLOGADO.md. Três partes:

- a CHAVE do MCP: `ChaveTPM` cria um par ECDSA P-256 dentro do TPM do Windows
  (Microsoft Platform Crypto Provider, pelo ncrypt.dll), sem permissão de
  exportar; `ChaveSoftware` é a mesma interface com a chave em memória, para os
  testes e para o papel do atacante ("a cópia em outro PC");
- a PROVA por chamada (RFC 9449, DPoP): método, URL, hora, jti e o hash do
  token (`ath`), assinados pela chave; a chave pública vai no cabeçalho e a
  impressão dela (`jkt`, RFC 7638) é o que a TI registra;
- a CONFERÊNCIA no Portão (`Homologacao`): o registro assinado pelo MDM, a
  revogação, a janela de tempo, o jti único, o `ath` e o `cnf.jkt` do token.

`MdmSimulado` faz o papel da TI (Intune). Em produção ele confere o atestado da
chave (AIK) antes de assinar o registro; aqui ele lê as propriedades da chave no
próprio PC, e isso está dito na evidência.
"""

from __future__ import annotations

import base64
import ctypes
import hashlib
import json
import secrets
import sqlite3
import sys
import threading
import time
from ctypes import wintypes
from typing import Any

from cryptography.exceptions import InvalidSignature
from cryptography.hazmat.primitives import hashes
from cryptography.hazmat.primitives.asymmetric import ec
from cryptography.hazmat.primitives.asymmetric.utils import decode_dss_signature, encode_dss_signature

from .jws import JWSError, Signer, verify

JANELA_S = 60


def b64e(b: bytes) -> str:
    return base64.urlsafe_b64encode(b).rstrip(b"=").decode()


def b64d(s: str) -> bytes:
    return base64.urlsafe_b64decode(s + "=" * (-len(s) % 4))


def jkt_de(jwk: dict) -> str:
    """A impressão da chave pública (RFC 7638): só os membros obrigatórios, em ordem, sem espaço."""
    core = {"crv": jwk["crv"], "kty": jwk["kty"], "x": jwk["x"], "y": jwk["y"]}
    return b64e(hashlib.sha256(json.dumps(core, separators=(",", ":"), sort_keys=True).encode()).digest())


def ath_de(token: str) -> str:
    return b64e(hashlib.sha256(token.encode()).digest())


# -- as chaves ------------------------------------------------------------------------------


class Chave:
    no_tpm = False
    jwk: dict

    @property
    def jkt(self) -> str:
        return jkt_de(self.jwk)

    def assinar(self, dados: bytes) -> bytes:  # ES256: r||s, 64 bytes
        raise NotImplementedError


class ChaveSoftware(Chave):
    """A chave em memória: o MCP não homologado, a cópia em outro PC, os testes."""

    def __init__(self) -> None:
        self._k = ec.generate_private_key(ec.SECP256R1())
        n = self._k.public_key().public_numbers()
        self.jwk = {"kty": "EC", "crv": "P-256", "x": b64e(n.x.to_bytes(32, "big")), "y": b64e(n.y.to_bytes(32, "big"))}

    def assinar(self, dados: bytes) -> bytes:
        r, s = decode_dss_signature(self._k.sign(dados, ec.ECDSA(hashes.SHA256())))
        return r.to_bytes(32, "big") + s.to_bytes(32, "big")


class ErroTPM(RuntimeError):
    def __init__(self, funcao: str, status: int):
        self.funcao, self.status = funcao, status & 0xFFFFFFFF
        super().__init__(f"{funcao} falhou: 0x{self.status:08X}")


PROVEDOR_TPM = "Microsoft Platform Crypto Provider"
NTE_BAD_KEYSET = 0x80090016


class ChaveTPM(Chave):
    """O par ECDSA P-256 criado e guardado no TPM. A chave privada nunca sai do chip."""

    no_tpm = True

    def __init__(self, nome: str = "rievo-mcp-homologado", criar: bool = True):
        if sys.platform != "win32":
            raise ErroTPM("plataforma", 0)
        self._n = ctypes.WinDLL("ncrypt.dll")
        self._n.NCryptOpenStorageProvider.restype = ctypes.c_long
        self.nome = nome
        self._prov = ctypes.c_void_p()
        self._ok("NCryptOpenStorageProvider", self._n.NCryptOpenStorageProvider(ctypes.byref(self._prov), PROVEDOR_TPM, 0))
        self._key = ctypes.c_void_p()
        st = self._n.NCryptOpenKey(self._prov, ctypes.byref(self._key), nome, 0, 0) & 0xFFFFFFFF
        if st == NTE_BAD_KEYSET and criar:
            self._ok("NCryptCreatePersistedKey",
                     self._n.NCryptCreatePersistedKey(self._prov, ctypes.byref(self._key), "ECDSA_P256", nome, 0, 0))
            self._ok("NCryptFinalizeKey", self._n.NCryptFinalizeKey(self._key, 0))
        elif st:
            raise ErroTPM("NCryptOpenKey", st)
        blob = self.exportar("ECCPUBLICBLOB")  # BCRYPT_ECCKEY_BLOB: magic, cbKey, X, Y
        cb = int.from_bytes(blob[4:8], "little")
        x, y = blob[8:8 + cb], blob[8 + cb:8 + 2 * cb]
        self.jwk = {"kty": "EC", "crv": "P-256", "x": b64e(x), "y": b64e(y)}

    def _ok(self, funcao: str, st: int) -> None:
        if st:
            raise ErroTPM(funcao, st)

    def exportar(self, tipo: str) -> bytes:
        """Exporta um blob da chave. O público sai; o privado o TPM recusa (é o ataque H3)."""
        cb = wintypes.DWORD()
        self._ok(f"NCryptExportKey({tipo})", self._n.NCryptExportKey(self._key, None, tipo, None, None, 0, ctypes.byref(cb), 0))
        buf = (ctypes.c_ubyte * cb.value)()
        self._ok(f"NCryptExportKey({tipo})", self._n.NCryptExportKey(self._key, None, tipo, None, buf, cb, ctypes.byref(cb), 0))
        return bytes(buf[: cb.value])

    def propriedade(self, nome: str) -> bytes:
        cb = wintypes.DWORD()
        self._ok(f"NCryptGetProperty({nome})", self._n.NCryptGetProperty(self._key, nome, None, 0, ctypes.byref(cb), 0))
        buf = (ctypes.c_ubyte * cb.value)()
        self._ok(f"NCryptGetProperty({nome})", self._n.NCryptGetProperty(self._key, nome, buf, cb, ctypes.byref(cb), 0))
        return bytes(buf[: cb.value])

    @property
    def provedor(self) -> str:
        cb = wintypes.DWORD()
        self._n.NCryptGetProperty(self._prov, "Name", None, 0, ctypes.byref(cb), 0)
        buf = ctypes.create_unicode_buffer(cb.value // 2)
        self._ok("NCryptGetProperty(Name)", self._n.NCryptGetProperty(self._prov, "Name", buf, cb, ctypes.byref(cb), 0))
        return buf.value

    @property
    def politica_de_exportacao(self) -> int:
        return int.from_bytes(self.propriedade("Export Policy"), "little")

    def assinar(self, dados: bytes) -> bytes:
        h = hashlib.sha256(dados).digest()
        hb = (ctypes.c_ubyte * 32).from_buffer_copy(h)
        cb = wintypes.DWORD()
        self._ok("NCryptSignHash", self._n.NCryptSignHash(self._key, None, hb, 32, None, 0, ctypes.byref(cb), 0))
        sig = (ctypes.c_ubyte * cb.value)()
        self._ok("NCryptSignHash", self._n.NCryptSignHash(self._key, None, hb, 32, sig, cb, ctypes.byref(cb), 0))
        return bytes(sig[: cb.value])

    def apagar(self) -> None:
        self._ok("NCryptDeleteKey", self._n.NCryptDeleteKey(self._key, 0))
        self._key = ctypes.c_void_p()


def tpm_disponivel() -> bool:
    if sys.platform != "win32":
        return False
    try:
        n = ctypes.WinDLL("ncrypt.dll")
        h = ctypes.c_void_p()
        return (n.NCryptOpenStorageProvider(ctypes.byref(h), PROVEDOR_TPM, 0) & 0xFFFFFFFF) == 0
    except OSError:
        return False


# -- a prova por chamada (o lado do MCP) ---------------------------------------------------


def prova_dpop(chave: Chave, htm: str, htu: str, token: str, *, iat: int | None = None, jti: str | None = None,
               jwk: dict | None = None) -> str:
    header = {"typ": "dpop+jwt", "alg": "ES256", "jwk": jwk or chave.jwk}
    claims = {"jti": jti or secrets.token_urlsafe(12), "htm": htm, "htu": htu,
              "iat": int(time.time()) if iat is None else iat, "ath": ath_de(token)}
    h = b64e(json.dumps(header, separators=(",", ":")).encode())
    p = b64e(json.dumps(claims, separators=(",", ":"), sort_keys=True).encode())
    return f"{h}.{p}.{b64e(chave.assinar(f'{h}.{p}'.encode()))}"


def _verificar_es256(jwk: dict, dados: bytes, sig: bytes) -> bool:
    try:
        if jwk.get("kty") != "EC" or jwk.get("crv") != "P-256" or len(sig) != 64:
            return False
        pub = ec.EllipticCurvePublicNumbers(int.from_bytes(b64d(jwk["x"]), "big"), int.from_bytes(b64d(jwk["y"]), "big"),
                                            ec.SECP256R1()).public_key()
        pub.verify(encode_dss_signature(int.from_bytes(sig[:32], "big"), int.from_bytes(sig[32:], "big")), dados,
                   ec.ECDSA(hashes.SHA256()))
        return True
    except (InvalidSignature, ValueError, KeyError, TypeError):
        return False


# -- a TI (o MDM, simulado) e a conferência (o lado do Portão) -------------------------------


class MdmSimulado:
    """A TI: registra a chave do MCP instalado num dispositivo gerenciado e assina o registro."""

    def __init__(self, kid: str = "mdm-dev"):
        self.signer = Signer(kid)

    def registro(self, chave: Chave, dispositivo: str, mcp_versao: str = "0.3", dias: int = 30,
                 exigir_tpm: bool = True) -> str:
        if exigir_tpm and not chave.no_tpm:
            raise ValueError("a chave não está num TPM: o MDM não registra")
        now = int(time.time())
        return self.signer.sign({"jkt": chave.jkt, "dispositivo": dispositivo, "mcp_versao": mcp_versao,
                                 "tpm": bool(chave.no_tpm), "gerenciado": True, "iat": now, "exp": now + dias * 86400},
                                typ="mcp-enrollment+jwt")


class JtiPersistente:
    """As provas já usadas, num SQLite: sobrevive ao reinício e vale para vários Portões na mesma máquina.

    Em produção, um Redis com SET NX e expiração, compartilhado por todos os Portões."""

    def __init__(self, caminho: str):
        self.caminho = caminho
        self.lock = threading.Lock()
        with self._con() as c:
            c.execute("CREATE TABLE IF NOT EXISTS jti (jti TEXT PRIMARY KEY, ts REAL NOT NULL)")

    def _con(self):
        con = sqlite3.connect(self.caminho, timeout=30, isolation_level=None)
        con.execute("PRAGMA journal_mode=WAL")
        return con

    def usar(self, jti: str, t: float, guardar_s: float) -> bool:
        """True na primeira vez; False se a prova já foi usada (aqui ou noutro Portão)."""
        with self.lock:
            con = self._con()
            try:
                con.execute("DELETE FROM jti WHERE ts < ?", (t - guardar_s,))
                con.execute("INSERT INTO jti (jti, ts) VALUES (?, ?)", (jti, t))
                return True
            except sqlite3.IntegrityError:
                return False
            finally:
                con.close()

    def __len__(self) -> int:
        con = self._con()
        try:
            return con.execute("SELECT COUNT(*) FROM jti").fetchone()[0]
        finally:
            con.close()


class Homologacao:
    """O que o Portão sabe dos MCPs homologados e como confere a prova de cada chamada.

    As provas já usadas ficam em memória (`_jti`) ou num `JtiPersistente`. Em memória, o reinício
    apagaria a lista; por isso, sem a persistência, a prova assinada antes do início deste Portão é
    recusada (o achado de 12/11: a prova capturada podia ser reusada logo depois do reinício)."""

    def __init__(self, mdm_keys: dict, janela_s: int = JANELA_S, jti_persistente: JtiPersistente | None = None,
                 estado: Any = None):
        from .estado import EstadoMemoria
        self.mdm_keys, self.janela_s = mdm_keys, janela_s
        self.registros: dict[str, dict] = {}
        self.estado = estado or EstadoMemoria({})  # as revogações e as provas usadas: no estado compartilhado
        self.jti_persistente = jti_persistente
        self.inicio = time.time()
        self.lock = threading.Lock()

    @property
    def persistente(self) -> bool:
        return self.jti_persistente is not None or bool(getattr(self.estado, "persistente", False))

    def revogado(self, *alvos: str | None) -> bool:
        return self.estado.revogado(*alvos)

    def registrar(self, token_registro: str) -> dict:
        claims = verify(token_registro, self.mdm_keys, typ="mcp-enrollment+jwt")
        if not claims.get("tpm") or not claims.get("gerenciado"):
            raise JWSError("registro sem TPM ou sem dispositivo gerenciado")
        with self.lock:
            self.registros[claims["jkt"]] = claims
        return claims

    def revogar(self, alvo: str) -> None:
        """Revoga um dispositivo ou uma chave (jkt)."""
        self.estado.revogar(alvo)

    def conferir(self, prova: str | None, htm: str, htu: str, token: str, cnf_jkt: str | None = None,
                 now: float | None = None) -> tuple[bool, str, dict | None]:
        if not prova:
            return False, "sem_prova", None
        try:
            h_b64, p_b64, s_b64 = prova.split(".")
            header, claims, sig = json.loads(b64d(h_b64)), json.loads(b64d(p_b64)), b64d(s_b64)
        except Exception:  # noqa: BLE001
            return False, "prova_malformada", None
        if header.get("typ") != "dpop+jwt" or header.get("alg") != "ES256" or not isinstance(header.get("jwk"), dict):
            return False, "prova_cabecalho_invalido", None
        jwk = header["jwk"]
        if "d" in jwk:
            return False, "prova_com_chave_privada", None
        if not _verificar_es256(jwk, f"{h_b64}.{p_b64}".encode(), sig):
            return False, "assinatura_da_prova", None
        jkt = jkt_de(jwk)
        t = time.time() if now is None else now
        with self.lock:
            reg = self.registros.get(jkt)
        revogado = reg is not None and self.estado.revogado(jkt, reg.get("dispositivo"))
        if reg is None:
            return False, "chave_nao_registrada", None
        if revogado:
            return False, "dispositivo_revogado", reg
        if t > reg.get("exp", 0):
            return False, "registro_vencido", reg
        if claims.get("htm") != htm or claims.get("htu") != htu:
            return False, "metodo_ou_url", reg
        iat = claims.get("iat")
        if not isinstance(iat, int) or abs(t - iat) > self.janela_s:
            return False, "prova_fora_da_janela", reg
        if claims.get("ath") != ath_de(token):
            return False, "prova_de_outro_token", reg
        if cnf_jkt is not None and cnf_jkt != jkt:
            return False, "token_preso_a_outra_chave", reg
        jti = claims.get("jti")
        if not isinstance(jti, str) or not 8 <= len(jti) <= 128:
            return False, "jti_invalido", reg
        if not self.persistente and iat < int(self.inicio):  # sem a lista persistida, a prova de antes do início não vale
            return False, "prova_de_antes_do_reinicio", reg
        loja = self.jti_persistente.usar if self.jti_persistente is not None else self.estado.usar_jti
        if not loja(f"{jkt}:{jti}", t, 2 * self.janela_s + 5):
            return False, "prova_repetida", reg
        return True, "ok", reg


def descrever(reg: dict | None) -> dict[str, Any]:
    return {k: reg[k] for k in ("dispositivo", "mcp_versao", "jkt")} if reg else {}
