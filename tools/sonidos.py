#!/usr/bin/env python3
"""Los sonidos, sacados ejecutando el motor del cartucho: la rutina que lo pide y luego la interrupcion (0x77F8) sesenta veces por segundo. Lo que escribe en
el PSG va a tools/psg_sintesis.py.   Uso: sonidos.py <carpeta_mp3>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402
from bios import Msx  # noqa: E402

PIEZAS = [("fx_espera", 0x75B4), ("fx_error", 0x75BE), ("fx_jaque", 0x75CF), ("fx_coger", 0x75EA), ("fx_deshacer", 0x7602), ("fx_golpe", 0x7623),
          ("musica_perdida", 0x7649), ("musica_ganada", 0x7674), ("sin_uso_sube", 0x75F4), ("sin_uso_baja", 0x7612)]


class Motor(Msx):
    def __init__(self):
        super().__init__(F.ROM, 0x4000)
        self.escr = []
        self.mem[0xE49A] = 1
        self.sp = 0xF000

    def _bios(self):
        if self.pc == 0x0093:
            self.escr.append((self.a & 15, self.e))
        super()._bios()

    def pide(self, rutina):
        self.escr = []
        self.llama(rutina)
        return self.escr

    def cuadro(self):
        self.escr = []
        self.llama(0x77F8)
        return self.escr


def captura(rutina):
    """Los cuadros, hasta que 0xE488 vuelve a cero."""
    m = Motor()
    e = m.pide(rutina)
    if rutina == 0x7623:                                               # el golpe espera el solo: cinco cuadros de ruido (10000 vueltas de 30 ciclos)
        return [e[:3]] + [[]] * 4 + [e[3:]]
    out = []
    while m.mem[0xE488]:
        out.append(m.cuadro())
        assert len(out) < 3000
    return out


def mp3s(carpeta):
    import psg_sintesis as ps
    os.makedirs(carpeta, exist_ok=True)
    for n, d in PIEZAS:
        c = captura(d)
        assert not ps.sonido_mudo(c), n
        print("%-16s 0x%04X %4d cuadros, %4.1f s" % (n, d, len(c), len(c) / 60), flush=True)
        veces = 10 if n == "fx_espera" else 1                          # la presentacion lo pide otra vez en cuanto acaba
        ps.a_mp3(ps.sintetiza(c * veces + [[(8, 0), (9, 0), (10, 0)]] * 12, 60, {7: 0xB8}), os.path.join(carpeta, n + ".mp3"), 1)


if __name__ == "__main__":
    mp3s(sys.argv[1] if len(sys.argv) > 1 else "work/web")
