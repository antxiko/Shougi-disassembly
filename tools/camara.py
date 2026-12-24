#!/usr/bin/env python3
"""La camara de los GIF. El cartucho corre con sus teclas; cada vez que va a pintar algo, tools/pinta.py pinta lo mismo desde la ROM en otra VRAM. Los GIF
salen de esa, y cada vez que el juego se para a esperar se comparan las dos, byte a byte. No se toca la memoria del juego.
"""
import ctypes as ct
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import maquina as Q  # noqa: E402
import pinta as P  # noqa: E402


def _lee(m, a, n):
    return bytes(m.mem[a:a + n])


def _tablero(p, m):
    r = m.mem
    p.tablero(_lee(m, 0xE14F, 121), _lee(m, 0xE1C8, 121), r[0xE730] == 2)


def _pieza(p, m):
    p.j, p.c = _lee(m, 0xE24F, 121), _lee(m, 0xE341, 121)
    p.pieza(m.z.l, m.z.h, m.z.a)


def _opcion(p, m):
    p.opcion(m.mem[0xE605] + 1)


def _mano(p, m):
    p.mano(m.z.h, m.z.l, None)


def _borra(p, m):
    p.llena(0x1680, 48, 0)
    p.llena(0x1780, 48, 0)


def _fin(p, m):
    p.fin(bool(m.z.a))


VACIO = 0x7247
# lo que pinta el juego -> lo que pinta esto
PINTA = {
    0x7FC2: lambda p, m: p.presentacion(1), 0x80E4: _opcion, 0x8086: lambda p, m: p.pon(0x3B00, P.F.trozo(0x8EA0, 0x44)), 0x4C93: _tablero, 0x5074: _pieza,
    0x52FD: lambda p, m: p.contador(m.z.hl), 0x53EB: lambda p, m: p.cuantas("j", m.z.h, m.z.a), 0x540B: lambda p, m: p.cuantas("c", m.z.h, m.z.a),
    0x4F45: _mano, 0x7267: lambda p, m: p.letras(m.z.de, m.z.hl, m.z.a, m.mem[0xE4F7], m.mem[0xE4F8]),
    0x4D60: lambda p, m: p.mapa(m.z.ix, m.z.l, m.z.h, m.z.c, m.z.b), 0x4D7C: lambda p, m: p.relleno(m.z.a, m.z.l, m.z.h, m.z.c, m.z.b),
    0x4D52: lambda p, m: p.repeticion(), 0x4E53: None, 0x582B: lambda p, m: p.repeticion(),
    0x41BC: lambda p, m: p.pon(0x1800, P.F.trozo(0x8D60, 0x60)), 0x55E6: lambda p, m: p.pon(0x1800, P.F.trozo(0x8D60, 0x60)),
    0x4277: lambda p, m: p.pon(0x1800, P.F.trozo(0x8E00, 0x60)), 0x5615: lambda p, m: p.pon(0x1800, P.F.trozo(0x8E00, 0x60)),
    0x41D2: lambda p, m: p.quita_mano(), 0x44AB: lambda p, m: p.quita_mano(), 0x564E: lambda p, m: p.quita_mano(), 0x5364: lambda p, m: p.quita_mano(),
    0x5391: lambda p, m: p.flecha(0x88), 0x53CB: lambda p, m: p.flecha(0x88), 0x53D9: lambda p, m: p.flecha(0x98), 0x53BD: lambda p, m: p.flecha(0xD1),
    0x44E8: _borra, 0x4A4B: _borra, 0x4E6A: _borra}
PINTA = {k: v for k, v in PINTA.items() if v}
CALMA = (0x4DA6, 0x71CA, 0x8072, 0x5396, 0x56F1, 0x4529, 0x4E8E)         # aqui no hay nada a medio pintar


class Camara:
    """Se engancha a una Maquina recien encendida: sus `hasta` y `cuadros` pasan por aqui."""

    def __init__(self, m, graba=True, piensa=30):
        self.m, self.p, self.graba, self.piensa = m, P.Pintor(), graba, piensa
        self.t, self.t0, self.saltados, self.cotejos, self.malas = [], None, 0, 0, []
        self.pensando = 0
        self.p.presentacion(1)
        for a in list(PINTA) + list(CALMA) + [Q.PIENSA, Q.DECIDIDO]:
            m._para[a] = 1
        m.hasta, m.cuadros = self.hasta, self.cuadros
        self.ultima = None

    def _mira(self):
        """Un cuadro del MSX. Mientras piensa se guardan solo los `piensa` primeros."""
        self.n_cuadro = self.m.cuadro
        if self.pensando:
            self.pensando += 1
            if self.piensa is not None and self.pensando > self.piensa:
                self.saltados += 1
                return
        if self.graba:
            v = bytes(self.p.v)
            clave = (v, self.m.vr[1] & 0x40)
            if clave != self.ultima:
                self.ultima = clave
                b = (ct.c_uint8 * (256 * 192))()
                self.m.d.pantalla_de(b, (ct.c_uint8 * 16384).from_buffer_copy(v), self.m.vr, 1)
                self.t.append((self.m.cuadro - self.saltados, bytes(b)))

    def _paso(self, dirs):
        m = self.m
        for a in dirs:
            m._para[a] = 1
        m.d.corre(1)
        q = m._parado.value
        for a in dirs:
            if a not in PINTA and a not in CALMA and a not in (Q.PIENSA, Q.DECIDIDO):
                m._para[a] = 0
        if q < 0:
            self._mira()
            return None
        if q in CALMA:
            self.cotejos += 1
            if bytes(m.vram[0:0x1800]) != bytes(self.p.v[0:0x1800]) or bytes(m.vram[0x1800:0x3B58]) != bytes(self.p.v[0x1800:0x3B58]):
                self.malas.append((q, m.cuadro, [hex(i) for i in range(0x3B58) if m.vram[i] != self.p.v[i]][:12]))
                self.p.v[:] = bytes(m.vram)
        if q in PINTA:
            PINTA[q](self.p, m)
        if q == 0x4529:
            self.pensando = 1
        elif q in (Q.DECIDIDO, 0x715C):
            self.pensando = 0
        return q

    def hasta(self, *dirs, tope=60000):
        fin = self.m.cuadro + tope
        while self.m.cuadro < fin:
            q = self._paso(dirs)
            if q in dirs:
                self.m.donde = q
                return q
        self.m.donde = None

    def cuadros(self, n):
        fin = self.m.cuadro + n
        while self.m.cuadro < fin:
            self._paso(())

    def corta(self):
        """Empieza otra toma: lo grabado hasta aqui se devuelve."""
        t, self.t = self.t, []
        self.ultima = None
        return t

    def ahora(self):
        return self.m.cuadro - self.saltados


def gif(t, fin, ruta, corte=None, escala=2, rapido=1, pausa=0):
    """[(cuadro del MSX, indices)] a un GIF al ritmo del MSX: 60 cuadros por segundo, en centesimas acumuladas."""
    from PIL import Image
    ims, ini = [], []
    for c, ix in t:
        im = Image.frombytes("P", (256, 192), ix)
        im.putpalette([x for q in P.PAL for x in q])
        if corte:
            im = im.crop(corte)
        if escala > 1:
            im = im.resize((im.width * escala, im.height * escala), Image.NEAREST)
        if ims and ims[-1].tobytes() == im.tobytes():
            continue
        if ini and c - ini[-1] < 2 * rapido:                           # un GIF no baja de dos centesimas
            ims[-1] = im
            continue
        ims.append(im)
        ini.append(c)
    cs = [round((c - ini[0]) * 100 / 60 / rapido) for c in ini + [fin]]
    dur = [max(2, b - a) * 10 for a, b in zip(cs, cs[1:])]
    dur[-1] += pausa * 10
    ims[0].save(ruta, save_all=True, append_images=ims[1:], duration=dur, loop=0, optimize=False, disposal=1)
    return len(ims), sum(dur) / 1000
