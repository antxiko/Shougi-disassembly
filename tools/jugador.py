#!/usr/bin/env python3
"""Juega contra el cartucho: tools/motor.c elige la jugada y tools/maquina.py la hace con las flechas y la barra. Las partidas, en tools/partidas.json."""
import ctypes as ct
import hashlib
import os
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import maquina as Q  # noqa: E402

FUENTE = os.path.join(Q.AQUI, "motor.c")
with open(FUENTE, "rb") as _f:
    DLL = os.path.join(Q.RAIZ, "work", "motor_%s.dll" % hashlib.md5(_f.read()).hexdigest()[:8])
_d = None


def motor():
    global _d
    if _d is None:
        if not os.path.exists(DLL):
            subprocess.check_call([Q.GCC, "-O3", "-march=native", "-shared", "-o", DLL, FUENTE], env=dict(os.environ, PATH=os.path.dirname(Q.GCC) + os.pathsep + os.environ["PATH"]))
        _d = ct.CDLL(DLL)
    return _d


def posicion(j, c, mj, mc):
    t = (ct.c_int * 121)(*[99 if a == 99 else a or (15 - b if b else 0) for a, b in zip(j, c)])
    return t, (ct.c_int * 18)(*([0, 0] + list(mj) + [0, 0] + list(mc)))


def piensa(m, prof=5, nodos=3000000):
    """(nota, (de o 'P*', a, promociona)) para el jugador."""
    t, h = posicion(*m.tableros(), *m.manos())
    o = (ct.c_int * 4)()
    v = motor().busca(t, h, 1, prof, nodos, o)
    return v, (o[0] or F.MANO[o[3] - 2] + "*", o[1], bool(o[2]))


def legales(j, c, mj, mc, bando=1):
    t, h = posicion(j, c, mj, mc)
    o = (ct.c_int * 2400)()
    n = motor().legales(t, h, bando, o)
    return [(o[4 * i] or F.MANO[o[4 * i + 3] - 2] + "*", o[4 * i + 1], bool(o[4 * i + 2])) for i in range(n)]


def en_jaque(j, c, bando):
    return bool(motor().en_jaque(posicion(j, c, [0] * 7, [0] * 7)[0], bando))
