"""Lo que el reensamblado no puede cazar. Sin numpy ni PIL ni BIOS: solo la ROM y el listado."""
import collections
import hashlib
import json
import os
import re
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402
from bios import Msx  # noqa: E402


def lee(*r):
    with open(os.path.join(RAIZ, *r), encoding="utf-8") as f:
        return f.read()


ASM, NOTAS = lee("src", "shougi.asm"), lee("src", "shougi.notes")
INS = [(int(m.group(2), 16), re.sub(r"\s+", " ", m.group(1).strip()), ";" in m.group(3))
       for m in re.finditer(r"^\t(?!def[bwms])([^;\n]+?)\s*;([0-9a-f]{4})(.*)$", ASM, re.M)]
POR_DIR = {a: t for a, t, _ in INS}
DATOS = [(int(a, 16), int(b, 16)) for a, b in re.findall(r"^D 0x([0-9A-F]{4}) 0x([0-9A-F]{4})", NOTAS, re.M)]


def donde(texto):
    """Direcciones de las instrucciones que son exactamente esa."""
    return [a for a, t, _ in INS if t == texto]


class NoSale(Exception):
    pass


class Ranuras(Msx):
    """0x4026 con las ranuras que se le den: {ranura: primeros bytes de su pagina 1}; las ampliadas, 0x80 + ranura + 4 x subranura."""

    def __init__(self, rom, paginas, ampliadas=()):
        super().__init__(rom, 0x4000)
        self.pag, self.puesta, self.pasos = paginas, None, 0
        for i in range(4):
            self.mem[0xFCC1 + i] = 0x80 if i in ampliadas else 0
        self.sp = 0xF000

    def _bios(self):
        if self.pc == 0x000C:
            self.pasos += 1
            if self.pasos > 200:
                raise NoSale("no la encuentra")
            self.a = self.pag.get(self.a, b"\xFF" * 32)[self.hl - 0x4000]
            self.pc = self._pop()
        elif self.pc == 0x0024:
            self.puesta = self.a
            self.pc = self._pop()
        else:
            super()._bios()

    def busca(self):
        try:
            self.llama(0x4026)
        except NoSale:
            return None
        return self.puesta


class Listado(unittest.TestCase):
    def test_la_rom(self):
        self.assertEqual(hashlib.sha256(F.ROM).hexdigest(), "9699516e9cde3e022bff34ec01a82f105886e32b1d6e628e89f34537c7b9d304")
        self.assertEqual((F.ROM[:2], F.w(0x4002)), (b"AB", 0x4020))

    def test_mitad_comentada(self):
        self.assertEqual(len(INS), 5880)
        self.assertGreaterEqual(sum(c for _, _, c in INS), len(INS) // 2)

    def test_las_llamadas_tienen_nombre(self):
        self.assertEqual(re.findall(r"call (?:n?[zc],|p[oe]?,|m,)?L_[0-9A-F]{4}", ASM), [])

    def test_notas_en_su_sitio(self):
        d = [int(x, 16) for x in re.findall(r"^C 0x([0-9A-F]{4})", NOTAS, re.M)]
        self.assertEqual([hex(x) for x in d if x not in POR_DIR], [])
        self.assertEqual([hex(x) for x, n in collections.Counter(d).items() if n > 1], [])

    def test_ni_un_byte_sin_explicar(self):
        t = json.loads(lee("work", "shougi.trace.json"))
        dueno = bytearray(0x8000)
        for k, a, b in t["blocks"]:
            if k == "c":
                dueno[a - 0x4000:b - 0x4000] = b"\x01" * (b - a)
        self.assertEqual(sum(dueno), 12930)
        for a, b in DATOS:
            self.assertFalse(any(dueno[a - 0x4000:b - 0x4000]), hex(a))
            dueno[a - 0x4000:b - 0x4000] = b"\x02" * (b - a)
        self.assertEqual(dueno.count(0), 0)

    def test_sin_restos_de_otros(self):
        for r in [("src", "shougi.notes"), ("Makefile",), ("LICENSE",)] + [("tools", x) for x in (
                "pinta.py", "camara.py", "imagenes.py", "escenas.py", "maquina.py", "maquina.c", "motor.c", "jugador.py", "piensa.py", "sonidos.py", "formatos.py",
                "posiciones.py")]:
            t = lee(*r).lower()
            for x in ("butamaru", "hal lab", "swing", "limpia", "edificio", "jackie", "police", "champion", "consola"):
                self.assertNotIn(x, t, r)

    def test_nadie_llama(self):
        """Ni un salto ni un puntero: 0x47E8 (que es quien llamaria a 0x7612), 0x53E0 y 0x75F4."""
        for d in (0x47E8, 0x53E0, 0x75F4):
            self.assertEqual([hex(i + 0x4000) for i in range(len(F.ROM) - 1) if F.ROM[i] | F.ROM[i + 1] << 8 == d], [], hex(d))
            self.assertEqual([hex(a) for a, t, _ in INS if t.startswith(("jr", "djnz", "jp", "call")) and "%04x" % d in t.lower()], [])
        self.assertEqual([a for a, t, _ in INS if t == "call resto_sonido_baja"], [0x47E8])

    def test_el_relleno(self):
        """00 y FF, y cada 25 bytes un valor suelto que sube de tres en tres, en los dos trozos con la misma cuenta."""
        for a in range(0x4074, 0x4100, 25):
            self.assertEqual(F.b(a), (0xBC + 3 * ((a - 0x4074) // 25)) & 255)
        for a in range(0x9169, 0x9300, 25):
            self.assertEqual(F.b(a), (0xBC + 3 * ((a - 0x4074) // 25)) & 255)


class Ranura(unittest.TestCase):
    """La busqueda de la ranura (0x4026), aqui y en los otros dos volcados."""
    CON_A = bytes(F.ROM[:0x100])
    CARTUCHO = b"AB" + bytes(30)                                       # otro cartucho cualquiera

    def alt(self):
        r = bytearray(F.ROM)
        for a, v in ((0x400F, 0x5A), (0x403A, 0x0F), (0x4040, 0x5F), (0x4052, 0x0F), (0x4058, 0x5A)):
            r[a - 0x4000] = v
        return bytes(r)

    def test_solo(self):
        self.assertEqual(Ranuras(F.ROM, {1: self.CON_A}).busca(), 1)
        self.assertEqual(Ranuras(F.ROM, {2: self.CON_A}).busca(), 2)
        self.assertEqual(Ranuras(F.ROM, {0x87: self.CON_A}, (3,)).busca(), 0x87)

    def test_con_otro_cartucho_delante_falla(self):
        self.assertEqual(Ranuras(F.ROM, {1: self.CARTUCHO, 2: self.CON_A}).busca(), 1)          # pone en 0x8000 el que no es

    def test_la_otra_version(self):
        """[a]: busca una Z en 0x400F y con otro cartucho delante acierta; en una ranura ampliada compara con 0x5F y no se encuentra nunca."""
        r = self.alt()
        self.assertEqual(Ranuras(r, {1: self.CARTUCHO, 2: r[:0x100]}).busca(), 2)
        self.assertEqual(Ranuras(r, {1: r[:0x100]}).busca(), 1)
        self.assertIsNone(Ranuras(r, {0x81: r[:0x100]}, (1,)).busca())


class Datos(unittest.TestCase):
    def test_valores(self):
        q = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 12, 13, 14, 15]
        t = lambda a: [F.b(a + i) for i in q]                          # noqa: E731
        self.assertEqual(t(F.VALOR), [40, 17, 16, 8, 8, 4, 4, 1, 22, 20, 8, 6, 5, 2])
        self.assertEqual(t(F.VALOR_JUGADOR), [40, 17, 16, 8, 8, 4, 4, 1, 22, 22, 8, 8, 8, 8])
        self.assertEqual(t(F.VALOR_ATACANTE), [40, 17, 16, 8, 8, 4, 4, 1, 22, 22, 8, 8, 8, 2])
        self.assertEqual(t(F.VALOR_PROPIA), [40, 17, 16, 8, 8, 4, 4, 1, 22, 20, 8, 4, 4, 1])

    def test_pasos_y_movimientos_dicen_lo_mismo(self):
        for p in (1, 4, 5, 6, 8, 12, 13, 14, 15):
            self.assertEqual(sorted(F.saltos(p)), sorted(x + 11 * y for x, y in F.movimientos(p)))

    def test_aperturas(self):
        r = [F.apertura(k) for k in range(13)]
        self.assertEqual([len(a) for a, _ in r], [11, 2, 2, 3, 4, 1, 2, 3, 4, 6, 4, 0, 0])
        self.assertEqual([len(b) for _, b in r], [20, 20, 18, 21, 17, 19, 20, 16, 14, 16, 22, 10, 12])
        self.assertEqual({x[5] for a, _ in r for x in a if x[1] == 2}, {3, 5})                  # ningun cambio "para siempre"

    def test_textos(self):
        self.assertEqual(F.texto(0x8059, 25), "COPYRIGHT ©1985 PONY INC.")
        self.assertEqual(F.texto(0x7237, 16).strip(), "HIT SPACE KEY!")
        self.assertEqual([F.texto(a + 11, 11).strip() for a in (0x5864, 0x587A, 0x5890)], ["LOADING!", "SAVING!", "TAPE ERRO!"])

    def test_variables_que_no_se_miran(self):
        """Se escriben y no se leen en todo el listado."""
        for v in ("0e11dh", "0e49ch", "0e49fh", "0e4f1h", "0e713h", "0e715h", "0e4c3h", "0e14bh"):
            self.assertEqual([hex(a) for a, t, _ in INS if v in t and not t.startswith("ld (" + v)], [], v)

    def test_el_premio_muerto(self):
        """0xE4C0 se pone a cero en cada evaluacion (0x5D46) y solo pasa a 1 (0x5F53): el `cp 2` de 0x63E8 no se cumple."""
        self.assertEqual(donde("ld (0e4c0h),a"), [0x5D46, 0x5F55])
        self.assertEqual((POR_DIR[0x5F53], POR_DIR[0x63E8]), ("ld a,001h", "cp 002h"))

    def test_el_azar_solo_en_la_apertura(self):
        self.assertEqual((donde("call azar"), donde("ld a,r")), ([0x4C71], [0x6C5F]))


if __name__ == "__main__":
    unittest.main()
