#!/usr/bin/env python3
"""Las imagenes fijas, dibujadas desde la ROM con tools/pinta.py.   Uso: imagenes.py <carpeta>"""
import json
import os
import sys

from PIL import Image, ImageDraw

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402
import pinta as P  # noqa: E402

FONDO = (40, 40, 56)


def ver(p, zoom=3, caja=None, sprites=True):
    return P.imagen(p.pixeles(sprites), zoom, caja).convert("RGB")


def nuevo(opcion=1, turno="j", numero=1):
    p = P.Pintor()
    p.tablero(*F.salida(opcion))
    p.contador(numero)
    p.turno(turno)
    return p


def mosaico(ims, cols, m=8, rot=None):
    a, h = max(i.width for i in ims), max(i.height for i in ims)
    e = 14 if rot else 0
    o = Image.new("RGB", (cols * (a + m) + m, (len(ims) + cols - 1) // cols * (h + m + e) + m), FONDO)
    d = ImageDraw.Draw(o)
    for i, im in enumerate(ims):
        x, y = m + i % cols * (a + m), m + i // cols * (h + m + e)
        o.paste(im, (x, y + e))
        if rot:
            d.text((x, y), rot[i], fill=(255, 255, 255))
    return o


def pieza(n, z):
    """Una pieza sola en un tablero vacio, recortada a su casilla."""
    v = [0] * 121
    p = P.Pintor()
    p.tablero(v, v)
    p.j, p.c = (v[:], v[:])
    p.pieza(5, 5, n)
    return ver(p, z, (124, 72, 140, 88), False)


def sprites(a, n, colores, z):
    o = []
    for i in range(n):
        im = Image.new("RGB", (16, 16), FONDO)
        t = F.trozo(a + 32 * i, 32)
        for y in range(16):
            q = t[y] << 8 | t[16 + y]
            for x in range(16):
                if q >> (15 - x) & 1:
                    im.putpixel((x, y), P.PAL[colores[i]])
        o.append(im.resize((16 * z, 16 * z), 0))
    return o


def todas(donde):
    def g(n, im):
        im.save(os.path.join(donde, n + ".png"))
        print(n, im.size, flush=True)
    os.makedirs(donde, exist_ok=True)
    p = P.Pintor()
    p.presentacion(1)
    g("presentacion", ver(p))
    r = []
    for i in range(10):
        p.opcion(i + 1)
        r.append(ver(p, 3, (60, 44, 212, 68), False))
    g("opciones", mosaico(r, 2))
    for i in range(12):
        p.v[0x3B00 + 4 * i] = 0xD1
    g("habitacion_sin_jugadores", ver(p))
    a = [F.b(0x7F95 + 4 * i) & 15 for i in range(12)]
    g("sprites_jugadores", mosaico(sprites(0x7E12, 12, a, 4), 6))
    g("tablero", ver(nuevo()))
    g("ventajas", mosaico([ver(nuevo(i, "j" if i < 6 else "c"), 1) for i in range(1, 11)], 2, rot=["%d" % i for i in range(1, 11)]))
    q = [n for n in range(1, 16) if n != 11]
    g("piezas", mosaico([pieza(n, 6) for n in q] + [pieza(n + 15, 6) for n in q], 7, rot=[F.SIGLA[n] for n in q] * 2))
    g("numeros_mano", mosaico([ver(cuenta(n), 4, (216, 40, 252, 160), False) for n in (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11)], 11, rot=[str(n) for n in range(1, 12)]))
    a = [9, 9, 6]
    g("manos", mosaico([mano(k) for k in (0, 1)], 2))
    p = nuevo()
    p.pregunta(True)
    g("ventana_promocion", ver(p, 4, (8, 128, 88, 176)))
    p = nuevo(1, "j", 26)
    p.jaque()
    g("jaque", ver(p, 4, (8, 172, 168, 192)))
    ims = []
    for f in (lambda p: p.turno("j"), lambda p: p.turno("c"), lambda p: p.repeticion(), lambda p: p.mapa(0x5864, 8, 22, 11, 2), lambda p: p.mapa(0x587A, 8, 22, 11, 2),
              lambda p: p.mapa(0x5890, 8, 22, 11, 2), lambda p: p.mapa(0x7227, 8, 22, 16, 2)):
        p = nuevo()
        f(p)
        ims.append(ver(p, 4, (8, 172, 200, 192), False))
    g("rotulos", mosaico(ims, 1))
    with open(os.path.join(AQUI, "partidas.json"), encoding="utf-8") as f:
        par = {x["nombre"]: x for x in json.load(f)}
    for n, gana in (("ganada", True), ("perdida", False)):
        j, c, mj, mc = final(par[n])
        p = P.Pintor()
        p.tablero(j, c)
        p.manos(mj, mc)
        p.contador(len(par[n]["lista"]) + (1 if gana else 0))
        p.fin(gana)
        p.llena(0x1600 + 64, 0x80, 0)
        p.llena(0x1700 + 64, 0x80, 0)
        p.letras(0x7ABA if gana else 0x799A, 0x1640, 0x80 if gana else 0x70, 6, 16)
        for a, d in ((0x7B1A, 0x1678), (0x7B3A, 0x1690), (0x7A9A, 0x16A0)):
            p.letras(a, d, 0xF0, 2, 16)
        g("final_" + n, ver(p))
    p = nuevo(1, "j", 1)
    p.contador(1001)
    g("fallo_jugada_1001", ver(p, 4, (8, 172, 112, 192)))
    g("logotipos", mosaico([ver(nuevo(), 5, (208, 0, 250, 34), False), ver(nuevo(), 5, (198, 172, 250, 192), False)], 2))
    o = Image.new("RGB", (32 * 9 + 1, 8 * 9 + 1), FONDO)
    for i in range(249):
        p.baldosa(0, 0, i)
        o.paste(ver(p, 1, (0, 0, 8, 8), False), (i % 32 * 9 + 1, i // 32 * 9 + 1))
    g("baldosas", o.resize((o.width * 4, o.height * 4), 0))


def cuenta(n):
    p = nuevo()
    p.manos([0, 0, min(n, 11), 0, 0, 0, n], [0] * 7)
    return p


def mano(k):
    p = P.Pintor()
    v = [0] * 121
    p.tablero(v, v)
    p.mano(5, 5, bool(k))
    return ver(p, 5, (116, 68, 156, 116))


def final(x):
    """Las jugadas de la lista del juego sobre el tablero de salida."""
    j, c = F.salida(x["opcion"])
    mj, mc = [0] * 7, [0] * 7
    turno = 0 if x["opcion"] < 6 else 1
    for de, a, prom in x["lista"]:
        T, O, M, b = (j, c, mj, 0) if not turno else (c, j, mc, 15)
        if de >= 0xC8:
            k = de - 0xD5 if de >= 0xD5 else 7 - (de - 0xC8)
            M[k] -= 1
            T[a] = k + 2 + b
        else:
            if O[a]:
                q = O[a] - (15 - b)
                M[(q - 7 if q > 8 else q) - 2] += 1
                O[a] = 0
            T[a] = T[de] + 7 * prom
            T[de] = 0
        turno ^= 1
    return j, c, mj, mc


if __name__ == "__main__":
    todas(sys.argv[1] if len(sys.argv) > 1 else "work/web")
