#!/usr/bin/env python3
"""Los datos de Shougi (Pony Canyon, 1985) leidos de la ROM: piezas, movimientos, valores, aperturas, letras y textos. Sin PIL ni numpy."""
import os

AQUI = os.path.dirname(os.path.abspath(__file__))
FICHERO = os.path.join(AQUI, "..", "shougi.rom")
ROM = open(FICHERO, "rb").read()


def b(a):
    return ROM[a - 0x4000]


def w(a):
    return b(a) | b(a + 1) << 8


def trozo(a, n):
    return ROM[a - 0x4000:a - 0x4000 + n]


# numero de pieza dentro de la ROM: letra de la notacion, kanji y nombre. Las del ordenador llevan 15 mas; las promovidas, 7 mas que las suyas
LETRAS = " KRBGSNLP??????"
SIGLA = ["", "K", "R", "B", "G", "S", "N", "L", "P", "+R", "+B", "", "+S", "+N", "+L", "+P"]
KANJI = ["", "王", "飛", "角", "金", "銀", "桂", "香", "歩", "龍", "馬", "", "成銀", "成桂", "成香", "と"]
MANO = "RBGSNLP"                                                        # el orden de las piezas en la mano: 0xE241 y 0xE248
VALOR = 0x8186                                                          # cuanto vale capturarla
VALOR_JUGADOR, VALOR_ATACANTE, VALOR_PROPIA = 0x8196, 0x81A6, 0x81B6
VENTAJAS = [q + "の " + v for q in ("あなた", "COM") for v in ("先手", "角落ち", "飛落ち", "飛角落ち", "六枚落ち")]


def con_signo(x):
    return x - 256 if x > 127 else x


def saltos(p):
    """0x8166: los pasos de una pieza sobre el tablero de 11 x 11, vista por el jugador."""
    a, l = w(0x8166 + 2 * p), []
    while b(a) and len(l) < 9:
        l.append(con_signo(b(a)))
        a += 1
    return l


def movimientos(p):
    """0x81C6: los (columna, fila) que se le permiten al jugador."""
    a = w(0x81C6 + 2 * p)
    return [(con_signo(b(a + i)), con_signo(b(a + 8 + i))) for i in range(8) if b(a + i) or b(a + 8 + i)]


def inicial():
    """0x4B4C: los dos tableros de 11 x 11, con 0x63 en el borde, antes de quitar las piezas de la ventaja."""
    borde = [0x63 if x in (0, 10) or y in (0, 10) else 0 for y in range(11) for x in range(11)]
    j, c = borde[:], borde[:]
    j[78:78 + 31] = trozo(0x72B3, 31)
    c[12:12 + 31] = trozo(0x7294, 31)
    return j, c


# lo que quita cada ventaja (0x4BB1): desplazamientos sobre el tablero del jugador o del ordenador
QUITA = {2: ("j", [0x5A]), 3: ("j", [0x60]), 4: ("j", [0x5A, 0x60]), 5: ("j", [0x64, 0x65, 0x6B, 0x6C, 0x5A, 0x60]),
         7: ("c", [0x1E]), 8: ("c", [0x18]), 9: ("c", [0x18, 0x1E]), 10: ("c", [0x0C, 0x0D, 0x13, 0x14, 0x18, 0x1E])}


def salida(opcion):
    j, c = inicial()
    if opcion in QUITA:
        q, l = QUITA[opcion]
        for a in l:
            (j if q == "j" else c)[a] = 0
    return j, c


def casilla(n):
    """De 0 a 120 a (columna, fila); la columna 1 es la de la izquierda, que en la notacion japonesa es la 9."""
    return n % 11, n // 11


def nombre(n):
    x, y = casilla(n)
    return "%d%s" % (10 - x, "abcdefghi"[y - 1])



def apertura(k):
    """(reglas, jugadas de serie) del libro k: 0x72D2 y 0x72EC."""
    a, reglas = w(0x72D2 + 2 * k), []
    while b(a):
        reglas.append((a,) + tuple(trozo(a, 5)))
        a += 5
    s, jug = w(0x72EC + 2 * k), []
    while b(s):
        jug.append((b(s), b(s + 1)))
        s += 2
    return reglas, jug


def demostracion():
    """0x5528: 19 vueltas de dos jugadas (pieza, columna y fila de origen, columna y fila de destino)."""
    l = []
    for i in range(19):
        t = trozo(0x5528 + 10 * i, 10)
        l += [tuple(t[:5]), tuple(t[5:])]
    return l


ALFABETO = {0x97: "©", 0x98: "1", 0x99: "9", 0x9A: "8", 0x9B: "5", 0x9C: "S", 0x9D: "Y", 0x9E: "T", 0x9F: "E", 0xA0: "M", 0xA1: "O", 0xA2: "F",
            0xA3: "C", 0xA4: "H", 0xA5: "P", 0xA6: "R", 0xA7: "N", 0xA8: "D", 0xA9: "B", 0xAA: " ", 0xB0: "I", 0xB1: "G", 0xB2: ".",
            0xF4: "A", 0xF5: "K", 0xF6: "!", 0xF7: "V", 0xF8: "L"}


def texto(a, n):
    return "".join(ALFABETO.get(x, "<%02X>" % x) for x in trozo(a, n))


if __name__ == "__main__":
    for p in range(16):
        print("%2d %-3s %-3s valor %3d jug %3d atac %3d propia %3d  pasos %s  jugador %s" % (p, SIGLA[p], KANJI[p], b(VALOR + p), b(VALOR_JUGADOR + p),
              b(VALOR_ATACANTE + p), b(VALOR_PROPIA + p), saltos(p), movimientos(p)))
    for a, n in ((0x8059, 25), (0x7227, 32), (0x7247, 32), (0x5864, 22), (0x587A, 22), (0x5890, 22), (0x58A6, 22)):
        print("%04X %r" % (a, texto(a, n)))
    for i in range(38):
        p, x, y, X, Y = demostracion()[i]
        print(i + 1, SIGLA[p if p < 16 else p - 15] + ("*" if x in (10, 255) else nombre(y * 11 + x)), nombre(Y * 11 + X), end="  ")
    print()

    def nc(o):
        return "%s*" % "PLNSGBR"[o - 0xC9] if o >= 0xC8 else nombre(o)
    for k in range(13):
        r, j = apertura(k)
        print("== libro", k, "%04X %04X" % (w(0x72D2 + 2 * k), w(0x72EC + 2 * k)))
        for t in r:
            print("   %04X" % t[0], ("si en %s hay %s: %s-%s" % (nombre(t[2]), SIGLA[t[3]], nc(t[4]), nombre(t[5]))) if t[1] == 1 else
                  "si en %s hay %s: libro %d, hasta la %d" % (nombre(t[2]), SIGLA[t[3]], t[4], t[5]))
        print("   ", " ".join("%s-%s" % (nc(o), nombre(d)) for o, d in j))
