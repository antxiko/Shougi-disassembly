#!/usr/bin/env python3
"""Las pantallas de Shougi dibujadas desde la ROM, sin ejecutar el juego: cada funcion transcribe la rutina que se cita y escribe en una copia de la VRAM.
Quien llama da lo que en el cartucho esta en la RAM: los tableros, las manos, el cursor y el numero de jugada.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402

PAL = [(0, 0, 0), (0, 0, 0), (33, 200, 66), (94, 220, 120), (84, 85, 237), (125, 118, 252), (212, 82, 77), (66, 235, 245), (252, 85, 84),
       (255, 121, 120), (212, 193, 84), (230, 206, 128), (33, 176, 59), (201, 91, 186), (204, 204, 204), (255, 255, 255)]


class Pintor:
    def __init__(self):
        """0x7107: SCREEN 2 con la tabla de nombres corrida, todo negro."""
        self.v = v = bytearray(0x4000)
        for i in range(0x300):
            v[0x3800 + i] = i & 255
        self.pon(0x1800, F.trozo(0x8D60, 0x190))
        self.pon(0x3B00, F.trozo(0x8EA0, 0x58))

    def pon(self, a, x):
        self.v[a:a + len(x)] = x

    def llena(self, a, n, x):
        self.v[a:a + n] = bytes([x]) * n

    # -- baldosas -------------------------------------------------------
    def baldosa(self, x, y, t):
        """0x52C1: el dibujo en 0x8246 y sus ocho colores en 0x8B07, elegidos por 0x8A0E."""
        a = y * 256 + x * 8
        self.pon(a, F.trozo(0x8246 + 8 * t, 8))
        self.pon(a + 0x2000, F.trozo(0x8B07 + 8 * F.b(0x8A0E + t), 8))

    def mapa(self, a, x, y, ancho, alto):
        """0x4D60."""
        for f in range(alto):
            for c in range(ancho):
                self.baldosa(x + c, y + f, F.b(a + f * ancho + c))

    def relleno(self, t, x, y, ancho, alto):
        """0x4D7C."""
        for f in range(alto):
            for c in range(ancho):
                self.baldosa(x + c, y + f, t)

    def baldosa_rep(self, x, y, t):
        """0x58D8: las once baldosas del aviso de la repeticion."""
        a = y * 256 + x * 8
        self.pon(a, F.trozo(0x5914 + 8 * t, 8))
        self.pon(a + 0x2000, F.trozo(0x5977 + 8 * F.b(0x596C + t), 8))

    def repeticion(self):
        """0x4D52."""
        for f in range(2):
            for c in range(11):
                self.baldosa_rep(8 + c, 22 + f, F.b(0x584E + 11 * f + c))

    def letras(self, a, vram, color, columnas, alto):
        """0x7267: columnas de `alto` bytes, de arriba abajo y luego a la derecha."""
        for c in range(columnas):
            d = vram + 8 * c
            for i in range(alto):
                self.v[d] = F.b(a + c * alto + i)
                self.v[d + 0x2000] = color
                d += 1
                if d & 7 == 0:
                    d += 0xF8

    # -- presentacion ---------------------------------------------------
    def presentacion(self, opcion=1):
        """0x7FC2."""
        self.llena(0, 0x1800, 0)
        self.llena(0x2000, 0x1800, 0xF0)
        for i in range(17):
            self.v[0x3B00 + 4 * i] = 0xD1
        self.pon(0x1940, F.trozo(0x7E12, 0x180))
        self.pon(0x3B00, F.trozo(0x7F92, 0x30))
        self.letras(0x790A, 0x0057, 0x90, 3, 24)
        self.letras(0x7952, 0x009F, 0x90, 3, 24)
        self.opcion(opcion)
        self.mapa(0x7D0A, 5, 9, 22, 12)
        self.mapa(0x8059, 4, 23, 25, 1)

    def opcion(self, n):
        """0x80E4: el rotulo de la opcion, 18 x 2 baldosas de 0x799A."""
        for f in range(2):
            for c in range(18):
                a = (6 + f) * 256 + (8 + c) * 8
                self.pon(a, F.trozo(0x799A + 8 * F.b(0x7BA2 + 36 * (n - 1) + 18 * f + c), 8))
                self.llena(a + 0x2000, 8, 0x71)

    # -- tablero --------------------------------------------------------
    def tablero(self, j, c, repite=False):
        """0x4C93. `j` y `c`, los dos tableros de 121 casillas."""
        self.j, self.c = j, c
        self.llena(0, 0x1800, 0)
        self.llena(0x2000, 0x1800, 0)
        self.mapa(0x8CB7, 2, 0, 24, 1)
        self.mapa(0x8CCF, 2, 19, 29, 5)
        self.relleno(0x60, 2, 1, 4, 14)
        self.relleno(0x60, 27, 5, 4, 14)
        self.relleno(0x61, 2, 15, 4, 1)
        self.relleno(0x62, 6, 1, 1, 15)
        self.relleno(0x62, 31, 5, 1, 15)
        self.mapa(0x8CA3, 26, 0, 5, 4)
        for y in range(1, 10):
            for x in range(1, 10):
                self.pieza(x, y, j[11 * y + x] | c[11 * y + x])
        if repite:
            self.repeticion()

    def par(self, x, y, k):
        """La mitad de 0x523C: la baldosa de arriba y la de abajo del par k de 0x8EF8."""
        self.baldosa(x, y, F.b(0x8EF8 + 2 * k))
        self.baldosa(x, y + 1, F.b(0x8EF9 + 2 * k))

    def pieza(self, x, y, p):
        """0x5074. x: 1 a 9, el tablero; 10, la mano del jugador; 255, la del ordenador (y = 1 a 7 en las dos)."""
        if x == 255:
            t = (0x1F, 0x18 - y, 0x20) if p else (0x30, 0x30, 0x30)
            cx = 4
        elif x == 10:
            t = (0x31, y - 1, 0x32) if p else (0x30, 0x30, 0x30)
            cx = 28
        else:
            cx = 2 * x + 6
            n = 11 * y + x
            izq, der = self.j[n - 1] | self.c[n - 1], self.j[n + 1] | self.c[n + 1]
            q = lambda z: 0 if z == 0 else 1 if z < 16 else 2                                   # noqa: E731
            a = [0x2D, 0x21, 0x22][q(p)] if x == 1 else [[0x2F, 0x27, 0x28], [0x25, 0x29, 0x2A], [0x26, 0x2B, 0x2C]][q(p)][q(izq)]
            d = [0x2E, 0x23, 0x24][q(p)] if x == 9 else [[0x2F, 0x25, 0x26], [0x27, 0x29, 0x2B], [0x28, 0x2A, 0x2C]][q(p)][q(der)]
            t = (a, p, d)
        cy = 2 * y - 1
        for i in range(3):
            self.par(cx - 1 + i, cy, t[i])

    def cuantas(self, quien, y, n):
        """0x53EB (jugador) y 0x540B (ordenador): el numero al lado de la pieza de la mano, si hay dos o mas."""
        a = (2 * y - 1) * 256 + (0xF0 if quien == "j" else 0x10)
        if n < 2:
            self.llena(a, 8, 255)
            self.llena(a + 256, 8, 255)
        else:
            t = (0x8F5E if quien == "j" else 0x8FEE) + 16 * (min(n, 10) - 2)
            self.pon(a, F.trozo(t, 8))
            self.pon(a + 256, F.trozo(t + 8, 8))

    def manos(self, mj, mc):
        for i in range(7):
            if mj[i]:
                self.pieza(10, 3 + i, 2 + i)
                self.cuantas("j", 3 + i, mj[i])
            if mc[i]:
                self.pieza(255, 7 - i, 0x11 + i)
                self.cuantas("c", 7 - i, mc[i])

    def contador(self, n):
        """0x52FD: tres cifras."""
        for a, k in ((0x1610, n // 100), (0x1618, n // 10 % 10), (0x1620, n % 10)):
            self.pon(a, F.trozo(0x907E + 16 * k, 8))
            self.pon(a + 256, F.trozo(0x9086 + 16 * k, 8))
        self.llena(0x3610, 24, 0xE1)
        self.llena(0x3710, 24, 0xE1)

    def turno(self, quien):
        """0x41B2 y 0x4516: あなた o COM."""
        self.letras(*((0x86CE, 0x1640, 0x91) if quien == "j" else (0x867E, 0x1640, 0x71)), 3, 16)

    def jaque(self):
        """0x47E2: 王手."""
        self.letras(0x911E, 0x1680, 0x21, 4, 16)

    def fin(self, gana):
        """0x715C: COM o あなた, の勝ち y HIT SPACE KEY!"""
        self.letras(0x7ABA if gana else 0x799A, 0x1640, 0x80 if gana else 0x70, 6, 16)
        for a, d in ((0x7B1A, 0x1678), (0x7B3A, 0x1690), (0x7A9A, 0x16A0)):
            self.letras(a, d, 0xF0, 2, 16)
        self.mapa(0x7227, 8, 22, 16, 2)

    def pregunta(self, si=True):
        """0x5359: la ventana de la promocion y su flecha."""
        self.mapa(0x8C8F, 2, 17, 5, 4)
        self.flecha(0x88 if si else 0x98)

    def flecha(self, y):
        self.v[0x3B50] = y

    def mano(self, x, y, cogida=False):
        """0x4F45: el cursor, tres sprites; 0x8E00 es la mano que lleva una pieza."""
        if cogida is not None:
            self.pon(0x1800, F.trozo(0x8E00 if cogida else 0x8D60, 0x60))
        px = 16 * x + 0x2C
        px += 16 if px == 0xCC else 0
        py = 16 * y - 4
        for i, (dy, dx) in enumerate(((0, 0), (16, 0), (0, 0))):
            self.v[0x3B00 + 4 * i] = py + dy
            self.v[0x3B01 + 4 * i] = px

    def quita_mano(self):
        for i in range(3):
            self.v[0x3B00 + 4 * i] = 0xD1

    # -- a pixeles -------------------------------------------------------
    def pixeles(self, sprites=True):
        return pixeles(self.v, sprites)


def pixeles(v, sprites=True, r7=0xF0, reg=(2, 0xE2, 0x0E, 0xFF, 0x03, 0x76, 0x03)):
    """SCREEN 2 (R4 = 3, los tres tercios) y sprites de 16 x 16, a una lista de 192 filas de 256 colores."""
    f = r7 & 15
    im = [[0] * 256 for _ in range(192)]
    for ty in range(24):
        for tx in range(32):
            n = v[0x3800 + ty * 32 + tx] + (ty >> 3) * 256
            for r in range(8):
                p, c = v[n * 8 + r], v[0x2000 + n * 8 + r]
                a, z = c >> 4 or f, c & 15 or f
                fila = im[ty * 8 + r]
                for k in range(8):
                    fila[tx * 8 + k] = a if p >> (7 - k) & 1 else z
    if sprites:
        lineas = [[] for _ in range(192)]
        for s in range(32):
            y, x, n, c = v[0x3B00 + 4 * s:0x3B04 + 4 * s]
            if y == 208:
                break
            y = (y + 1) & 255
            if y > 240:
                y -= 256
            for r in range(16):
                if 0 <= y + r < 192 and len(lineas[y + r]) < 4:
                    lineas[y + r].append((x - (32 if c & 128 else 0), n & 252, c & 15, r))
        for y, l in enumerate(lineas):
            for x, n, c, r in reversed(l):
                q = v[0x1800 + n * 8 + r] << 8 | v[0x1800 + n * 8 + 16 + r]
                if c:
                    for k in range(16):
                        if q >> (15 - k) & 1 and 0 <= x + k < 256:
                            im[y][x + k] = c
    return im


def imagen(px, zoom=1, caja=None):
    from PIL import Image
    im = Image.frombytes("P", (256, 192), bytes(c for f in px for c in f))
    im.putpalette([x for c in PAL for x in c] + [0] * 720)
    if caja:
        im = im.crop(caja)
    return im.resize((im.width * zoom, im.height * zoom), 0) if zoom > 1 else im
