#!/usr/bin/env python3
"""Los GIF jugados: el cartucho corre con las teclas de tools/partidas.json y cada cuadro lo pinta tools/camara.py desde la ROM. No se toca la memoria.
Mientras el ordenador piensa se deja solo medio segundo.   Uso: escenas.py <carpeta> [escena]
"""
import json
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402
import maquina as Q  # noqa: E402
from camara import Camara, gif  # noqa: E402

with open(os.path.join(AQUI, "partidas.json"), encoding="utf-8") as _f:
    PARTIDAS = {p["nombre"]: p for p in json.load(_f)}
PULSA = 6                                                              # cuadros con la tecla apretada donde no hay que esperar nada


def rodaje(nombre=None, graba=True):
    m = Q.Maquina()
    m.enciende()
    c = Camara(m, graba)
    if nombre:
        p = PARTIDAS[nombre]
        m.elige(p["opcion"], p["pausa"])
    return m, c


def juega(m, js):
    for d, a, p in js:
        assert m.mueve(d, a, p), (d, a, p)


def tecla(m, t, *fin):
    m.pulsa(t)
    m.cuadros(PULSA)
    m.pulsa()
    return m.hasta(*fin) if fin else None


def opciones(g):
    m, c = rodaje()
    m.cuadros(40)
    for _ in range(9):
        m.pulsa("abajo")
        m.hasta(0x80D8)
        m.pulsa()
        m.cuadros(40)
    g("opciones", c)


def demostracion(g):
    m, c = rodaje()
    m.cuadros(400)
    c.corta()
    assert m.hasta(0x5446) is not None
    assert m.hasta(Q.MENU) is not None
    m.cuadros(60)
    g("demostracion", c)


def ganada(g):
    m, c = rodaje("ganada")
    p = PARTIDAS["ganada"]
    juega(m, p["jugadas"])
    assert m.acabado and m.ganador() == "jugador"
    m.hasta(Q.FIN_ESPERA)
    m.cuadros(120)
    g("partida_ganada", c)
    # F5: la repeticion; ESC, todas seguidas; al acabar, la mano vuelve al jugador
    tecla(m, "f5", 0x4E8E)
    c.corta()
    m.cuadros(60)
    m.pulsa("esc")
    m.hasta(0x4EAE)
    m.pulsa()
    m.hasta(0x715C)
    m.hasta(Q.FIN_ESPERA)
    m.cuadros(60)
    g("repeticion", c)


def perdida(g):
    m, c = rodaje("perdida")
    juega(m, PARTIDAS["perdida"]["jugadas"])
    assert m.acabado and m.ganador() == "ordenador"
    m.hasta(Q.FIN_ESPERA)
    m.cuadros(120)
    g("partida_perdida", c)


def rey_en_jaque(g):
    m, c = rodaje("rey_en_jaque")
    js = PARTIDAS["rey_en_jaque"]["jugadas"]
    juega(m, js[:-2])
    c.corta()
    juega(m, js[-2:])
    assert m.acabado and m.ganador() == "ordenador" and not m.mem[0xE4BF]
    m.hasta(Q.FIN_ESPERA)
    m.cuadros(90)
    g("rey_en_jaque", c)


def detalles(g):
    """De la partida ganada: la promocion, el peon que no se puede soltar, soltar una lanza y deshacer."""
    m, c = rodaje("ganada")
    js = PARTIDAS["ganada"]["jugadas"]
    juega(m, js[:13])
    c.corta()
    d, a, p = js[13]                                                   # el alfil come en 4b: pregunta si promociona
    m.coge(d)
    m.mano_a(a % 11, a // 11)
    assert m.boton() == Q.PREGUNTA
    m.cuadros(40)
    for t in ("abajo", "arriba"):
        m.pulsa(t)
        m.cuadros(20)
        m.pulsa()
        m.cuadros(25)
    m.pulsa("espacio")
    m.hasta(0x53AF)
    m.pulsa()
    m.hasta(Q.PIENSA)
    m.contesta()
    m.cuadros(60)
    g("promocion", c)
    assert not m.mueve("P*", Q.F.cas("7b"))                            # ya tiene un peon en esa columna
    m.cuadros(30)
    g("dos_peones", c)
    m.pulsa("f1")
    m.hasta(0x481A)
    m.pulsa()
    m.hasta(Q.ESPERA)
    m.cuadros(60)
    g("deshacer", c)
    juega(m, js[13:16])
    c.corta()
    juega(m, js[16:17])
    m.cuadros(60)
    g("soltar_lanza", c)


def cinta(g):
    m, c = rodaje("ganada")
    juega(m, PARTIDAS["ganada"]["jugadas"][:3])
    c.corta()
    m.cuadros(30)
    m.espera_cinta = c
    m.pulsa("f3")
    m.hasta(0x5793)
    m.pulsa()
    m.con_cinta(0x4DA6)
    m.cuadros(40)
    g("cinta_graba", c)
    m.pulsa("f4")
    m.hasta(0x570B)
    m.pulsa()
    m.con_cinta(0x4E9A)
    m.cuadros(40)
    while m.donde != Q.ESPERA:                                         # un boton por jugada, hasta que se acaba lo grabado
        m.pulsa("espacio")
        m.hasta(0x4EAE)
        m.pulsa()
        m.hasta(0x4E9A, Q.ESPERA)
        m.cuadros(10)
    g("cinta_carga", c)
    m.lee_cinta = len(m.cinta)                                         # la cinta se ha acabado
    m.pulsa("f4")
    m.hasta(0x570B)
    m.pulsa()
    m.con_cinta(0x5808)
    m.cuadros(90)
    c.corta()


F.cas = lambda s: 10 - int(s[0]) + 11 * ("abcdefghi".index(s[1]) + 1)
ESCENAS = dict(opciones=opciones, demostracion=demostracion, ganada=ganada, perdida=perdida, rey_en_jaque=rey_en_jaque, detalles=detalles, cinta=cinta)


def main():
    donde = sys.argv[1] if len(sys.argv) > 1 else "work/web"
    os.makedirs(donde, exist_ok=True)
    res = {}
    camaras = []

    def g(nombre, c):
        fin = c.ahora()
        n, s = gif(c.corta(), fin, os.path.join(donde, nombre + ".gif"))
        res[nombre] = (n, s)
        camaras.append(c)
        print("%-18s %4d imagenes, %6.1f s; %d cotejos con la VRAM, %d distintos %s" % (nombre, n, s, c.cotejos, len(c.malas), c.malas[:2]), flush=True)
    for k in sys.argv[2:] or ESCENAS:
        ESCENAS[k](g)
    if len(sys.argv) < 3:
        vistas = {id(c): c for c in camaras}.values()
        with open(os.path.join(AQUI, "..", "work", "cotejo_escenas.json"), "w", encoding="utf-8") as f:
            json.dump(dict(gif=res, cotejos=sum(c.cotejos for c in vistas), distintos=sum(len(c.malas) for c in vistas)), f, indent=1)


if __name__ == "__main__":
    main()
