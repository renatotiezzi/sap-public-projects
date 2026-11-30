"""O estado que cobra o protocolo, num lugar só para todos os Portões.

O achado do atacante independente de 12/11/2026: com dois Portões atrás de um
balanceador, cada um guardava na memória as provas usadas, o orçamento, os
aceites, os proibidos, as revogações e as regras. A prova reusada no outro nó
entregava de novo, e o orçamento dividido entre dois nós passava do teto.

Toda pergunta do protocolo que depende do passado passa por aqui:

- `EstadoMemoria`: um processo só (os testes, o protótipo);
- `EstadoSQLite`: vários Portões na mesma máquina, ou o reinício; cada operação
  que confere e grava é uma transação (`BEGIN IMMEDIATE`), então dois nós não
  passam juntos pelo mesmo teto. Em produção, o mesmo contrato num Redis ou num
  banco compartilhado.
"""

from __future__ import annotations

import json
import sqlite3
import threading
import time
from typing import Any


class EstadoMemoria:
    def __init__(self, regras: dict):
        self._regras = regras
        self.lock = threading.RLock()
        self._recibos: dict[tuple[str, str], dict] = {}
        self._proibidos: set[str] = set()
        self._suspeitos: set[tuple[str, str]] = set()
        self._consumo: dict[tuple[str, str], list[list[float]]] = {}
        self._dia: dict[tuple[str, str], list[tuple[float, int]]] = {}
        self._aviso_dia: dict[tuple[str, str], float] = {}
        self._revogados: set[str] = set()
        self._jti: dict[str, float] = {}

    # as regras (o protocolo vigente)
    def regras(self) -> dict:
        return self._regras

    def gravar_regras(self, regras: dict) -> None:
        with self.lock:
            self._regras = regras

    # os aceites
    def recibo(self, sub: str, cliente: str) -> dict | None:
        with self.lock:
            return self._recibos.get((sub, cliente))

    def gravar_recibo(self, sub: str, cliente: str, claims: dict) -> None:
        with self.lock:
            self._recibos[(sub, cliente)] = claims

    def recibos(self) -> dict:
        with self.lock:
            return dict(self._recibos)

    # os proibidos e os suspeitos
    def proibir(self, alvo: str) -> None:
        with self.lock:
            self._proibidos.add(alvo)

    def proibidos(self) -> set[str]:
        with self.lock:
            return set(self._proibidos)

    def suspeito(self, sub: str, cliente: str) -> bool:
        with self.lock:
            return (sub, cliente) in self._suspeitos

    def liberar(self, sub: str, cliente: str) -> None:
        with self.lock:
            self._suspeitos.discard((sub, cliente))
            self._consumo.pop((sub, cliente), None)

    # o orçamento por hora: conferir e reservar no mesmo passo
    def reservar(self, sub: str, cliente: str, pedido: int, teto: int, janela_s: float) -> tuple[bool, int, Any]:
        corte, chave = time.time() - janela_s, (sub, cliente)
        with self.lock:
            linhas = [x for x in self._consumo.get(chave, []) if x[0] > corte]
            usado = int(sum(x[1] for x in linhas))
            if usado + pedido > teto:
                self._consumo[chave] = linhas
                self._suspeitos.add(chave)
                return False, usado, None
            reserva = [time.time(), float(pedido)]
            linhas.append(reserva)
            self._consumo[chave] = linhas
            return True, usado, reserva

    def ajustar(self, reserva: Any, n: int) -> None:
        with self.lock:
            reserva[1] = float(n)

    def usado(self, sub: str, cliente: str, janela_s: float) -> int:
        corte = time.time() - janela_s
        with self.lock:
            return int(sum(x[1] for x in self._consumo.get((sub, cliente), []) if x[0] > corte))

    # o acumulado do dia (o vazamento lento): devolve o total e se é a hora de avisar
    def somar_dia(self, sub: str, cliente: str, n: int, limite: int, janela_s: float) -> tuple[int, bool]:
        agora, chave = time.time(), (sub, cliente)
        with self.lock:
            linhas = [x for x in self._dia.get(chave, []) if x[0] > agora - janela_s] + [(agora, n)]
            self._dia[chave] = linhas
            total = sum(x[1] for x in linhas)
            avisar = total > limite and self._aviso_dia.get(chave, 0) < agora - janela_s
            if avisar:
                self._aviso_dia[chave] = agora
            return total, avisar

    # o MCP homologado: as revogações e as provas usadas
    def revogar(self, alvo: str) -> None:
        with self.lock:
            self._revogados.add(alvo)

    def revogado(self, *alvos: str | None) -> bool:
        with self.lock:
            return any(a in self._revogados for a in alvos if a)

    def usar_jti(self, jti: str, t: float, guardar_s: float) -> bool:
        with self.lock:
            for k, v in list(self._jti.items()):
                if v < t - guardar_s:
                    del self._jti[k]
            if jti in self._jti:
                return False
            self._jti[jti] = t
            return True

    def jtis(self) -> int:
        with self.lock:
            return len(self._jti)

    persistente = False


class EstadoSQLite(EstadoMemoria):
    """O mesmo contrato num arquivo SQLite, compartilhado pelos Portões e pelo reinício."""

    persistente = True

    def __init__(self, caminho: str, regras: dict):
        self.caminho = caminho
        self.lock = threading.RLock()
        self._local = threading.local()
        c = self._con()
        if True:  # executescript fecha a transação por conta própria: fica fora do _tx
            c.executescript("""
              CREATE TABLE IF NOT EXISTS regras (id INTEGER PRIMARY KEY CHECK (id = 1), json TEXT NOT NULL);
              CREATE TABLE IF NOT EXISTS recibos (sub TEXT, cliente TEXT, json TEXT NOT NULL, PRIMARY KEY (sub, cliente));
              CREATE TABLE IF NOT EXISTS proibidos (alvo TEXT PRIMARY KEY);
              CREATE TABLE IF NOT EXISTS suspeitos (sub TEXT, cliente TEXT, PRIMARY KEY (sub, cliente));
              CREATE TABLE IF NOT EXISTS consumo (id INTEGER PRIMARY KEY AUTOINCREMENT, sub TEXT, cliente TEXT, ts REAL, n REAL);
              CREATE INDEX IF NOT EXISTS consumo_ix ON consumo (sub, cliente, ts);
              CREATE TABLE IF NOT EXISTS dia (sub TEXT, cliente TEXT, ts REAL, n INTEGER);
              CREATE TABLE IF NOT EXISTS aviso_dia (sub TEXT, cliente TEXT, ts REAL, PRIMARY KEY (sub, cliente));
              CREATE TABLE IF NOT EXISTS revogados (alvo TEXT PRIMARY KEY);
              CREATE TABLE IF NOT EXISTS jti (jti TEXT PRIMARY KEY, ts REAL NOT NULL);
            """)
        with self._tx() as c:
            c.execute("INSERT OR IGNORE INTO regras (id, json) VALUES (1, ?)", (json.dumps(regras, ensure_ascii=False),))

    def _con(self) -> sqlite3.Connection:
        con = getattr(self._local, "con", None)
        if con is None:
            con = sqlite3.connect(self.caminho, timeout=30, isolation_level=None, check_same_thread=True)
            con.execute("PRAGMA journal_mode=WAL")
            con.execute("PRAGMA busy_timeout=30000")
            self._local.con = con
        return con

    class _Tx:
        def __init__(self, con):
            self.con = con

        def __enter__(self):
            self.con.execute("BEGIN IMMEDIATE")
            return self.con

        def __exit__(self, et, ev, tb):
            self.con.execute("ROLLBACK" if et else "COMMIT")
            return False

    def _tx(self):
        return self._Tx(self._con())

    def _um(self, sql: str, args: tuple = ()):
        return self._con().execute(sql, args).fetchone()

    def regras(self) -> dict:
        return json.loads(self._um("SELECT json FROM regras WHERE id = 1")[0])

    def gravar_regras(self, regras: dict) -> None:
        with self._tx() as c:
            c.execute("UPDATE regras SET json = ? WHERE id = 1", (json.dumps(regras, ensure_ascii=False),))

    def recibo(self, sub, cliente):
        r = self._um("SELECT json FROM recibos WHERE sub = ? AND cliente = ?", (sub, cliente))
        return json.loads(r[0]) if r else None

    def gravar_recibo(self, sub, cliente, claims):
        with self._tx() as c:
            c.execute("INSERT OR REPLACE INTO recibos (sub, cliente, json) VALUES (?, ?, ?)", (sub, cliente, json.dumps(claims)))

    def recibos(self):
        return {(s, c): json.loads(j) for s, c, j in self._con().execute("SELECT sub, cliente, json FROM recibos")}

    def proibir(self, alvo):
        with self._tx() as c:
            c.execute("INSERT OR IGNORE INTO proibidos (alvo) VALUES (?)", (alvo,))

    def proibidos(self):
        return {r[0] for r in self._con().execute("SELECT alvo FROM proibidos")}

    def suspeito(self, sub, cliente):
        return self._um("SELECT 1 FROM suspeitos WHERE sub = ? AND cliente = ?", (sub, cliente)) is not None

    def liberar(self, sub, cliente):
        with self._tx() as c:
            c.execute("DELETE FROM suspeitos WHERE sub = ? AND cliente = ?", (sub, cliente))
            c.execute("DELETE FROM consumo WHERE sub = ? AND cliente = ?", (sub, cliente))

    def reservar(self, sub, cliente, pedido, teto, janela_s):
        agora = time.time()
        with self._tx() as c:
            c.execute("DELETE FROM consumo WHERE ts <= ?", (agora - janela_s,))
            usado = int(c.execute("SELECT COALESCE(SUM(n), 0) FROM consumo WHERE sub = ? AND cliente = ?",
                                  (sub, cliente)).fetchone()[0])
            if usado + pedido > teto:
                c.execute("INSERT OR IGNORE INTO suspeitos (sub, cliente) VALUES (?, ?)", (sub, cliente))
                return False, usado, None
            rid = c.execute("INSERT INTO consumo (sub, cliente, ts, n) VALUES (?, ?, ?, ?)",
                            (sub, cliente, agora, float(pedido))).lastrowid
            return True, usado, rid

    def ajustar(self, reserva, n):
        with self._tx() as c:
            c.execute("UPDATE consumo SET n = ? WHERE id = ?", (float(n), reserva))

    def usado(self, sub, cliente, janela_s):
        return int(self._um("SELECT COALESCE(SUM(n), 0) FROM consumo WHERE sub = ? AND cliente = ? AND ts > ?",
                            (sub, cliente, time.time() - janela_s))[0])

    def somar_dia(self, sub, cliente, n, limite, janela_s):
        agora = time.time()
        with self._tx() as c:
            c.execute("DELETE FROM dia WHERE ts <= ?", (agora - janela_s,))
            c.execute("INSERT INTO dia (sub, cliente, ts, n) VALUES (?, ?, ?, ?)", (sub, cliente, agora, n))
            total = c.execute("SELECT SUM(n) FROM dia WHERE sub = ? AND cliente = ?", (sub, cliente)).fetchone()[0]
            ult = c.execute("SELECT ts FROM aviso_dia WHERE sub = ? AND cliente = ?", (sub, cliente)).fetchone()
            avisar = total > limite and (not ult or ult[0] < agora - janela_s)
            if avisar:
                c.execute("INSERT OR REPLACE INTO aviso_dia (sub, cliente, ts) VALUES (?, ?, ?)", (sub, cliente, agora))
            return int(total), avisar

    def revogar(self, alvo):
        with self._tx() as c:
            c.execute("INSERT OR IGNORE INTO revogados (alvo) VALUES (?)", (alvo,))

    def revogado(self, *alvos):
        alvos = [a for a in alvos if a]
        if not alvos:
            return False
        q = ",".join("?" * len(alvos))
        return self._um(f"SELECT 1 FROM revogados WHERE alvo IN ({q})", tuple(alvos)) is not None

    def usar_jti(self, jti, t, guardar_s):
        try:
            with self._tx() as c:
                c.execute("DELETE FROM jti WHERE ts < ?", (t - guardar_s,))
                c.execute("INSERT INTO jti (jti, ts) VALUES (?, ?)", (jti, t))
            return True
        except sqlite3.IntegrityError:
            return False

    def jtis(self):
        return self._um("SELECT COUNT(*) FROM jti")[0]
