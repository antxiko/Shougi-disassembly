#!/usr/bin/env python3
"""El cartucho ejecutado: un MSX1 (tools/maquina.c, compilado y manejado con ctypes) con la BIOS de un ordenador japones de verdad, 32 KB
que no se distribuyen (variable MSX_BIOS, o la de la carpeta de abajo).

    m = Maquina(); m.enciende(); m.elige(1)      hasta que el juego espera al jugador (m.donde dice donde ha parado)
    m.mueve(casilla, casilla, promociona)        la jugada, con las flechas y la barra; vuelve cuando el ordenador ha contestado
"""
import ctypes as ct
import hashlib
import os
import subprocess
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402

FUENTE = os.path.join(AQUI, "maquina.c")
with open(FUENTE, "rb") as _f:                                         # una por version: puede haber otra en marcha
    DLL = os.path.join(RAIZ, "work", "maquina_%s.dll" % hashlib.md5(_f.read()).hexdigest()[:8])
GCC = r"C:\msys64\mingw64\bin\gcc.exe"
JAPONESA = "FERPECT/FERPECT MSX1/MSX MSX - Firmware/National Matsushita CF-3300 MSX BIOS + BASIC v1.0 (1984)(Matsushita Electric Industrial)(JP)[MSX1.rom].rom"
CICLOS_CUADRO, HERCIOS = 228 * 262, 3579545
TECLAS = {"f1": (6, 5), "f3": (6, 7), "f4": (7, 0), "f5": (7, 1), "esc": (7, 2), "return": (7, 7), "espacio": (8, 0),
          "izquierda": (8, 4), "arriba": (8, 5), "abajo": (8, 6), "derecha": (8, 7)}

MENU, ESPERA, PREGUNTA, FINAL, FIN_ESPERA = 0x8072, 0x4DA6, 0x5396, 0x715C, 0x71CA
PIENSA, DECIDIDO = 0x44E8, 0x463B                                      # empieza el turno del ordenador; ya sabe que va a jugar
FILA, COLUMNA = 0xE4FB, 0xE4FC


def bios():
    # bajo make, "~" puede ser otra carpeta: se busca tambien tres por encima del proyecto
    for r in (os.environ.get("MSX_BIOS"), os.path.join(os.path.expanduser("~/Documents"), JAPONESA), os.path.join(RAIZ, "..", "..", "..", JAPONESA)):
        if r and os.path.exists(r):
            with open(r, "rb") as f:
                return f.read()[:0x8000]
    return None


class Z(ct.Structure):
    _fields_ = [(n, ct.c_uint16) for n in ("pc", "sp", "ix", "iy")] + [(n, ct.c_uint8) for n in "a f b c d e h l a2 f2 b2 c2 d2 e2 h2 l2 iff im halt r".split()]
    hl = property(lambda s: s.h << 8 | s.l)
    de = property(lambda s: s.d << 8 | s.e)
    bc = property(lambda s: s.b << 8 | s.c)


class Maquina:
    def __init__(self, rom=None):
        if not os.path.exists(DLL):
            subprocess.check_call([GCC, "-O3", "-march=native", "-shared", "-o", DLL, FUENTE], env=dict(os.environ, PATH=os.path.dirname(GCC) + os.pathsep + os.environ["PATH"]))
        d = self.d = ct.CDLL(DLL)                                      # una maquina por proceso
        v = self._v = lambda n, t: t.in_dll(d, n)                      # noqa: E731
        self.mem, self.vram, self.vr = v("ram", ct.c_uint8 * 65536), v("vram", ct.c_uint8 * 16384), v("vr", ct.c_uint8 * 8)
        self.teclas, self.z, self.psg = v("teclas", ct.c_uint8 * 16), v("z", Z), v("psg", ct.c_uint8 * 16)
        self.visto, self.leido = v("visto", ct.c_uint8 * 65536), v("leido_de", ct.c_uint8 * 65536)
        self._son, self._sont, self._ns = v("sonido", ct.c_uint32 * (1 << 20)), v("sonido_t", ct.c_uint32 * (1 << 20)), v("n_sonido", ct.c_int)
        self._cuadro, self._reloj = v("cuadro", ct.c_int64), v("reloj", ct.c_int64)
        self._para, self._parado = v("para", ct.c_uint8 * 65536), v("parado", ct.c_int)
        b = bios()
        assert b, "hace falta la ROM de una BIOS japonesa de MSX1 (variable MSX_BIOS)"
        ct.memmove(v("bios", ct.c_uint8 * 0x8000), b, 0x8000)
        self.cartucho = v("cartucho", ct.c_uint8 * 0x8000)
        ct.memmove(self.cartucho, rom or F.ROM, 0x8000)
        d.prepara()
        self.cinta, self.lee_cinta, self.donde, self.ve, self.espera_cinta, self.letras = [], 0, None, None, None, 0

    cuadro = property(lambda s: s._cuadro.value)
    reloj = property(lambda s: s._reloj.value)

    def w(self, a):
        return self.mem[a] | self.mem[a + 1] << 8

    def cuadros(self, n):
        for _ in range(n if self.ve else 1):
            self.d.corre(1 if self.ve else n)
            if self.ve:
                self.ve(self)

    def hasta(self, *dirs, tope=60000):
        """Corre hasta que toque ejecutar una de esas direcciones (si ya esta en ella, hasta la proxima vez) y devuelve cual, o None."""
        for n in dirs:
            self._para[n] = 1
        n = 0
        while True:
            self.d.corre(1 if self.ve else tope)
            n += 1
            if self._parado.value >= 0 or n >= (tope if self.ve else 1):
                break
            self.ve(self)                                              # la camara mira al acabar cada cuadro
        for a in dirs:
            self._para[a] = 0
        self.donde = self._parado.value if self._parado.value >= 0 else None
        return self.donde

    def pulsa(self, *que):
        """Esas teclas apretadas, y ninguna mas."""
        for i in range(16):
            self.teclas[i] = 0xFF
        for q in que:
            f, b = TECLAS[q]
            self.teclas[f] &= ~(1 << b) & 0xFF

    # ------------------------------------------------------------ arrancar
    def enciende(self):
        assert self.hasta(F.w(0x4002)) is not None                     # la BIOS encuentra el cartucho y salta a INIT
        ct.memset(self.leido, 0, 65536)                                # el arranque del MSX lee toda la memoria: no cuenta
        ct.memset(self.visto, 0, 65536)
        self._ns.value = 0
        assert self.hasta(MENU) is not None                            # la presentacion, ya pintada

    def elige(self, opcion=1, pausa=0):
        """Abajo hasta la opcion y la barra. `pausa`: cuadros de espera antes de la barra; cambian el sorteo de la apertura."""
        for _ in range(opcion - 1):
            self.pulsa("abajo")
            self.hasta(0x80D8)
            self.pulsa()
            self.hasta(MENU)
        self.cuadros(pausa)
        self.pulsa("espacio")
        self.hasta(0x8086)
        self.pulsa()
        return self.hasta(ESPERA, FINAL)

    # ------------------------------------------------------------ jugar
    def _flecha(self, cual):
        self.pulsa(cual)
        assert self.hasta(0x4E3D) is not None, cual
        self.pulsa()
        while self.mem[0xE71B]:
            self.cuadros(1)

    def mano_a(self, columna, fila):
        def filas():
            while self.mem[FILA] != fila:
                self._flecha("abajo" if self.mem[FILA] < fila else "arriba")

        def columnas():
            while self.mem[COLUMNA] != columna:
                self._flecha("derecha" if self.mem[COLUMNA] < columna else "izquierda")
        for f in ((columnas, filas) if self.mem[COLUMNA] == 10 else (filas, columnas)):
            f()

    def boton(self):
        """La barra, y hasta que el juego vuelva a esperar algo."""
        self.pulsa("espacio")
        assert self.hasta(0x41ED) is not None
        self.pulsa()
        return self.hasta(ESPERA, PREGUNTA, PIENSA, FINAL)

    def coge(self, desde):
        """Casilla, o 'P*' y compania para una pieza de la mano."""
        if isinstance(desde, str):
            self.mano_a(10, 3 + F.MANO.index(desde[0]))
        else:
            self.mano_a(desde % 11, desde // 11)
        return self.boton()

    def mueve(self, desde, a, promociona=True):
        """Devuelve False si el juego no acepta la jugada; si la acepta, espera la respuesta del ordenador."""
        n = self.lista()
        self.coge(desde)
        if not self.mem[0xE71A]:
            return False
        self.mano_a(a % 11, a // 11)
        q = self.boton()
        self.preguntado = q == PREGUNTA
        if q == PREGUNTA:
            if not promociona:
                self.pulsa("abajo")
                self.hasta(0x53D2)
            self.pulsa("espacio")
            self.hasta(0x53AF)
            self.pulsa()
            q = self.hasta(ESPERA, PIENSA, FINAL)
        if q != PIENSA:
            return len(self.lista()) > len(n)
        self.contesta()
        return True

    def contesta(self):
        t = self.reloj
        q = self.hasta(DECIDIDO, FINAL)
        self.penso = self.reloj - t
        if q == DECIDIDO:
            self.hasta(ESPERA, FINAL)

    acabado = property(lambda s: s.donde == FINAL)

    def ganador(self):
        """En 0x715C: A = 0, gana el ordenador."""
        return "jugador" if self.z.a else "ordenador"

    # ------------------------------------------------------------ mirar
    def tableros(self):
        return list(self.mem[0xE14F:0xE14F + 121]), list(self.mem[0xE1C8:0xE1C8 + 121])

    def manos(self):
        return list(self.mem[0xE241:0xE248]), list(self.mem[0xE248:0xE24F])

    def lista(self):
        """Las jugadas apuntadas desde 0xD004: (de, a, promociona)."""
        fin = self.mem[0xD002] | self.mem[0xD003] << 8
        return [tuple(self.mem[a:a + 3]) for a in range(0xD004, fin, 3)]

    def guarda(self):
        """Todo lo que cambia, para volver a este punto."""
        b = (ct.c_uint8 * self.d.estado(None, 1))()
        self.d.estado(b, 1)
        return b, self.donde

    def recupera(self, e):
        self.d.estado(e[0], 0)
        self.donde = e[1]

    def indices(self, sprites=True):
        b = (ct.c_uint8 * (256 * 192))()
        self.d.pantalla(b, int(sprites))
        return bytes(b)

    def sonidos(self):
        """[(ciclo, registro, valor)] escritos en el PSG desde la ultima vez."""
        n = self._ns.value
        o = [(self._sont[i], self._son[i] >> 8, self._son[i] & 255) for i in range(n)]
        self._ns.value = 0
        return o

    # ------------------------------------------------------------ la cinta: se contesta en las entradas de la BIOS
    def con_cinta(self, *fin):
        """Corre hasta `fin` haciendo de grabadora: 0x00E1 a 0x00F3."""
        B = (0xE1, 0xE4, 0xE7, 0xEA, 0xED, 0xF0, 0xF3)
        while True:
            q = self.hasta(*B, *fin)
            if q in fin or q is None:
                return q
            z = self.z
            z.f &= 0xFE
            if self.espera_cinta:                                      # lo que tarda de verdad a 1200 baudios: cabecera y once bits por letra
                self.espera_cinta.saltados -= {0xE1: 100, 0xEA: 100}.get(q, 0) + (self.letras % 11 < 6 if q in (0xE4, 0xED) else 0)
                self.letras += 1
            if q == 0xED:
                self.cinta.append(z.a)
            elif q == 0xE4:
                if self.lee_cinta < len(self.cinta):
                    z.a = self.cinta[self.lee_cinta]
                    self.lee_cinta += 1
                else:
                    z.f |= 1
            z.pc = self.mem[z.sp] | self.mem[z.sp + 1] << 8            # como un ret
            z.sp += 2


def notacion(j, promo_posible=False):
    """(de, a, promociona) a texto: 7g-7f, P*5e, 2d-2c+."""
    de, a, p = j
    if de >= 0xD0:
        return "%s*%s" % (F.MANO[de - 0xD5], F.nombre(a))
    if de >= 0xC8:
        return "%s*%s" % (F.MANO[7 - (de - 0xC8)], F.nombre(a))
    return "%s-%s%s" % (F.nombre(de), F.nombre(a), "+" if p else "")
