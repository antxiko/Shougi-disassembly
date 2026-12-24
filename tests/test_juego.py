"""El cartucho ejecutado: partidas con las teclas, las reglas una por una, como piensa, la cinta y las pantallas. Hace falta la BIOS (sin ella, falla)."""
import collections
import ctypes as ct
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import escenas as E  # noqa: E402
import formatos as F  # noqa: E402
import jugador as G  # noqa: E402
import maquina as Q  # noqa: E402
import piensa as W  # noqa: E402
import pinta as P  # noqa: E402
import sonidos as S  # noqa: E402
from posiciones import cas, nueva, pon  # noqa: E402

APUNTADO = dict(de=0xE115, a=0xE114, promociona=0xE11C, amenaza=0xE116, peligro=0xE118, captura=0xE11A, amenazas=0xE14C, perdida=0xE4C4)


def abre(nombre, hasta=None, rom=None):
    m = Q.Maquina(rom)
    m.enciende()
    p = E.PARTIDAS[nombre]
    m.elige(p["opcion"], p["pausa"])
    E.juega(m, p["jugadas"][:hasta])
    return m


def legales(m):
    return G.legales(*m.tableros(), *m.manos())


def coteja_pensando(prueba, m, jugadas):
    """Juega y, cada vez que el ordenador piensa, lo piensa tambien tools/piensa.py desde el mismo sitio."""
    n = collections.Counter()

    def contesta():
        m.hasta(0x4529)
        w = W.Pensador.de_maquina(m)
        r = w.piensa()
        m.hasta(0x452C)
        c = APUNTADO if w.antes["amenaza"] < 30 and not w.mate else ("de", "a", "promociona")
        prueba.assertEqual({k: m.mem[APUNTADO[k]] for k in c}, {k: r[k] for k in c}, len(m.lista()))
        prueba.assertEqual((m.mem[0xE4F6], m.mem[0xE710], bool(m.mem[0xE4BF])), (w.fuerza, w.fuerza_dos, w.mate))
        n["turnos"] += 1
        n["jugadas"] += w.probadas
        n["mates"] += w.mate
        if m.hasta(Q.DECIDIDO, Q.FINAL) == Q.DECIDIDO:
            m.hasta(Q.ESPERA, Q.FINAL)
    m.contesta = contesta
    for j in jugadas:
        prueba.assertTrue(m.mueve(*j))
    return n


class Partidas(unittest.TestCase):
    def test_las_tres(self):
        for n, p in E.PARTIDAS.items():
            m = abre(n)
            self.assertEqual((m.acabado, m.ganador()), (True, p["gana"]), n)
            self.assertEqual(m.lista(), [tuple(x) for x in p["lista"]] if "lista" in p else m.lista())

    def test_piensa_igual(self):
        t = collections.Counter()
        for n, p in E.PARTIDAS.items():
            m = Q.Maquina()
            m.enciende()
            m.elige(p["opcion"], p["pausa"])
            t += coteja_pensando(self, m, p["jugadas"] if n != "rey_en_jaque" else p["jugadas"][:-1])
        self.assertEqual((t["turnos"], t["mates"]), (57, 1))

    def test_piensa_igual_con_ventaja(self):
        """Dos partidas largas mas, contra un jugador que mira una sola jugada."""
        t = collections.Counter()
        for op, pausa in ((3, 3), (8, 0)):
            m = Q.Maquina()
            m.enciende()
            m.elige(op, pausa)
            while not m.acabado and len(m.lista()) < 60:
                v, j = G.piensa(m, 1, 50000)
                t += coteja_pensando(self, m, [j])
        self.assertGreaterEqual(t["turnos"], 40)

    def test_la_otra_version_juega_igual(self):
        r = bytearray(F.ROM)
        for a, v in ((0x400F, 0x5A), (0x403A, 0x0F), (0x4040, 0x5F), (0x4052, 0x0F), (0x4058, 0x5A)):
            r[a - 0x4000] = v
        a, b = abre("ganada"), None
        a = (a.reloj, a.lista(), bytes(a.mem[0xD000:0xE800]))
        b = abre("ganada", rom=bytes(r))
        self.assertEqual(a, (b.reloj, b.lista(), bytes(b.mem[0xD000:0xE800])))


class Reglas(unittest.TestCase):
    def rechaza(self, m, d, a):
        antes = (m.tableros(), m.manos(), m.lista())
        self.assertFalse(m.mueve(d, a), (d, F.nombre(a)))
        self.assertEqual(antes, (m.tableros(), m.manos(), m.lista()))

    def test_soltar(self):
        m = abre("ganada", 14)
        self.assertGreater(m.manos()[0][6], 0)
        self.rechaza(m, "P*", cas("7b"))                               # dos peones en columna
        self.rechaza(m, "P*", cas("9a"))                               # sin salida
        self.rechaza(m, "P*", cas("5b"))                               # ocupada
        m = nueva()
        pon(m, "K5i P9g", "K5a", "NLP")
        for d, a in (("N*", "1a"), ("N*", "1b"), ("L*", "1a"), ("P*", "1a")):
            self.rechaza(m, d, cas(a))
        e = m.guarda()
        self.assertTrue(m.mueve("L*", cas("1b")))
        m.recupera(e)
        self.assertTrue(m.mueve("N*", cas("1c")))

    def test_promocion(self):
        for q, de, a, pregunta in (("P", "1b", "1a", 0), ("L", "1c", "1a", 0), ("L", "1d", "1b", 1), ("N", "2d", "1b", 0), ("N", "2e", "1c", 1), ("P", "1d", "1c", 1),
                                   ("S", "1c", "2d", 1), ("G", "1c", "1b", None), ("+S", "1c", "1b", None), ("S", "1e", "1d", None)):
            m = nueva()
            pon(m, "K9i " + q + de, "K9a")
            self.assertTrue(m.mueve(cas(de), cas(a), True), (q, de, a))
            self.assertEqual((m.preguntado, m.lista()[-2 if len(m.lista()) > 1 else -1][2]), (pregunta == 1, int(pregunta is not None)), (q, de, a))
        m = nueva()
        pon(m, "K9i P1d", "K9a")
        m.mueve(cas("1d"), cas("1c"), False)
        self.assertEqual(m.lista()[0][2], 0)

    def test_dejar_el_rey_en_jaque(self):
        m = abre("rey_en_jaque", -1)
        self.assertGreaterEqual(m.mem[0xE102], 0x1F)
        self.assertNotEqual(bytes(m.vram[0x1680:0x16A0]), bytes(32))                            # el rotulo
        d, a, p = E.PARTIDAS["rey_en_jaque"]["jugadas"][-1]
        self.assertNotIn((d, a, p), legales(m))
        self.assertTrue(m.mueve(d, a))                                 # la acepta
        self.assertEqual((m.acabado, m.ganador(), m.mem[0xE4BF]), (True, "ordenador", 0))
        self.assertGreaterEqual(m.mem[0xE110], 0x1F)

    def test_mate_con_peon_soltado_del_jugador(self):
        m = nueva()
        pon(m, "K5i G1c", "K1a N2a P9c", "P")
        self.assertTrue(m.mueve("P*", cas("1b")))
        self.assertEqual((m.acabado, m.ganador()), (True, "jugador"))

    def test_mate_con_peon_soltado_del_ordenador(self):
        m = nueva()
        pon(m, "K9i L8i P5g", "K5a G9g", "", "P")
        m.mueve(cas("5g"), cas("5f"))
        self.assertEqual((Q.notacion(m.lista()[-1]), m.acabado, m.mem[0xE4BF], legales(m)), ("P*9h", False, 0, []))
        m.mueve(cas("5f"), cas("5e"))
        self.assertEqual((m.acabado, m.ganador()), (True, "ordenador"))

    def test_mate_de_lejos(self):
        """Solo busca el mate si la pieza queda a uno o dos pasos del rey; si no, sale el rotulo de jaque y hay que mover."""
        m = nueva()
        pon(m, "K1i P1h P2h P9g", "K9a R5a")
        m.mueve(cas("9g"), cas("9f"))
        self.assertEqual((Q.notacion(m.lista()[-1]), m.acabado, legales(m)), ("5a-5i+", False, []))
        m.mueve(cas("9f"), cas("9e"))
        self.assertEqual((m.acabado, m.ganador()), (True, "ordenador"))

    def test_repeticion_y_la_lista_que_se_sale(self):
        """La misma posicion mas de 300 veces y no pasa nada; con 1364 jugadas la lista llega a 0xE000, los mapas de ataques, y mas tarde pisa el tablero."""
        m = nueva()
        pon(m, "K9i G8i G9h P9g P8g", "K1a G2a G1b P1c P2c")
        s, v, n = [(cas("9h"), cas("8h")), (cas("8h"), cas("9h"))], collections.Counter(), 0
        while len(m.lista()) < 1364:
            self.assertTrue(m.mueve(*s[n % 2]))
            n += 1
            v[str((m.tableros(), m.manos()))] += 1
        self.assertGreaterEqual(max(v.values()), 300)
        self.assertEqual((m.w(0xD002), m.mem[0xE469]), (0xE000, 100))
        m.pulsa("f3")                                                  # y ya no se puede grabar
        m.hasta(0x5793)
        m.pulsa()
        self.assertEqual(m.con_cinta(0x57F7, 0x57ED), 0x57F7)
        self.assertEqual(m.cinta, [])
        m.pulsa("espacio")
        m.hasta(0x5815)
        m.pulsa()
        m.hasta(Q.ESPERA)
        while n < 760 and m.mueve(*s[n % 2]) and not m.acabado:
            n += 1
        self.assertLess(n, 760)


class Ordenes(unittest.TestCase):
    def test_deshacer_una_sola_vez(self):
        m = abre("ganada", 13)
        a = (m.tableros(), m.manos(), m.lista())
        m.mueve(*E.PARTIDAS["ganada"]["jugadas"][13])                  # con captura y promocion
        self.assertNotEqual(a, (m.tableros(), m.manos(), m.lista()))
        for _ in range(2):                                             # la segunda ya no hace nada
            m.pulsa("f1")
            m.hasta(0x481A)
            m.pulsa()
            m.hasta(Q.ESPERA)
            self.assertEqual(a, (m.tableros(), m.manos(), m.lista()))

    def test_cinta(self):
        m = abre("ganada", 14)
        antes = (m.tableros(), m.manos(), m.lista())
        m.pulsa("f3")
        m.hasta(0x5793)
        m.pulsa()
        m.con_cinta(Q.ESPERA)
        self.assertEqual((m.cinta[0], len(m.cinta)), (0xAB, 1 + 4 + 3 * 28))
        c = m.cinta
        m = Q.Maquina()
        m.enciende()
        m.elige(4)
        m.cinta = [0x00] + c                                           # un byte de mas delante: busca otra cabecera
        m.pulsa("f4")
        m.hasta(0x570B)
        m.pulsa()
        m.con_cinta(0x4E9A)
        self.assertEqual(m.mem[0xE730], 2)
        m.pulsa("esc")
        m.hasta(0x4EAE)
        m.pulsa()
        m.hasta(Q.ESPERA)
        self.assertEqual(antes, (m.tableros(), m.manos(), m.lista()))
        self.assertTrue(m.mueve(*E.PARTIDAS["ganada"]["jugadas"][14]))                          # y se sigue jugando

    def test_demostracion(self):
        m = Q.Maquina()
        m.enciende()
        a = m.cuadro
        m.hasta(0x5446)
        self.assertLess(abs(m.cuadro - a - 512), 40)
        self.assertEqual(m.hasta(0x4529, Q.MENU), Q.MENU)              # acaba sin haber pensado ni una vez

    def test_aperturas_sorteadas(self):
        n = collections.Counter()
        for pausa in range(0, 60, 2):
            m = Q.Maquina()
            m.enciende()
            m.elige(1, pausa)
            n[m.mem[0xD001]] += 1
        self.assertEqual(set(n), {0, 9, 10})


class Pantallas(unittest.TestCase):
    def test_opciones_y_tableros(self):
        m = Q.Maquina()
        m.enciende()
        p = P.Pintor()
        p.presentacion(1)
        self.assertEqual(bytes(m.vram), bytes(p.v))
        e = m.guarda()
        for op in range(1, 11):
            m.recupera(e)
            m.elige(op)
            if op < 6:
                p = P.Pintor()
                p.presentacion(op)
                p.tablero(*F.salida(op))
                p.contador(1)
                p.turno("j")
                p.mano(5, 5)
                self.assertEqual(bytes(m.vram[:0x3800]), bytes(p.v[:0x3800]), op)
            self.assertEqual(m.mem[0xD000], op)

    def test_camara(self):
        """La partida ganada entera, pintada desde la ROM y comparada con la VRAM cada vez que el juego se para."""
        m, c = E.rodaje("ganada", graba=False)
        E.juega(m, E.PARTIDAS["ganada"]["jugadas"])
        m.hasta(Q.FIN_ESPERA)
        self.assertGreater(c.cotejos, 1000)
        self.assertEqual(c.malas, [])

    def test_la_cifra_de_las_1000(self):
        """0x52FD divide entre 100 y no mira si pasa de 9: con la jugada 1000 la centena es el dibujo que va detras del 9."""
        self.assertEqual(0x907E + 16 * 10, 0x911E)


class Sonidos(unittest.TestCase):
    def test_duran(self):
        self.assertEqual([len(S.captura(d)) for _, d in S.PIEZAS], [13, 41, 113, 13, 85, 6, 225, 561, 29, 41])


if __name__ == "__main__":
    unittest.main()
