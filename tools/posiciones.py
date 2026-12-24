#!/usr/bin/env python3
"""Posiciones puestas a mano en la memoria, para lo que cuesta que salga jugando. Es lo unico de este proyecto que toca la RAM del juego."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import maquina as Q  # noqa: E402


def cas(s):
    """'7g' a casilla."""
    return 10 - int(s[0]) + 11 * ("abcdefghi".index(s[1]) + 1)


def pon(m, jugador, ordenador, mano_j="", mano_c="", fase=2):
    """jugador, ordenador: 'K1i P1h +R5b'... La maquina, esperando al jugador."""
    j, c = [[0x63 if x in (0, 10) or y in (0, 10) else 0 for y in range(11) for x in range(11)] for _ in "12"]
    for t, l, mas in ((j, jugador, 0), (c, ordenador, 15)):
        for x in l.split():
            t[cas(x[-2:])] = F.SIGLA.index(x[:-2]) + mas
    r = m.mem
    for a, t in ((0xE14F, j), (0xE24F, j), (0xE1C8, c), (0xE341, c)):
        r[a:a + 121] = t
    for a, l in ((0xE241, mano_j), (0xE433, mano_j), (0xE248, mano_c), (0xE43A, mano_c)):
        r[a:a + 7] = [l.count(x) for x in F.MANO]
    r[0xE10A], r[0xE10B], r[0xE126] = j.index(1), c.index(16), fase
    return j, c


def nueva(opcion=1):
    m = Q.Maquina()
    m.enciende()
    m.elige(opcion, 7)
    return m
