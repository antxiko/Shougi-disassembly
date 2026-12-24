#!/usr/bin/env python3
"""Como piensa el ordenador, transcrito de la ROM (0x59CB a 0x6C39): mapas de ataques, evaluacion, reglas y comparacion. Con los mismos ocho bits y los
mismos fallos. tests/test_juego.py lo compara con el cartucho, jugada por jugada.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402

V, VJ, VA, VO = (list(F.trozo(a, 16)) for a in (0x8186, 0x8196, 0x81A6, 0x81B6))
PASOS = [F.saltos(p) for p in range(16)]
RECTAS, DIAGONALES = [F.con_signo(x) for x in F.trozo(0x5B3A, 4)], [F.con_signo(x) for x in F.trozo(0x5B3E, 4)]
LINEAS = {2: RECTAS, 3: DIAGONALES, 7: [-11], 9: RECTAS, 10: DIAGONALES}
HASTA, DESDE = F.trozo(0x62C1, 7), F.trozo(0x6B82, 7)


def distancia(a, b):
    """0x5FAB."""
    return max(abs(a // 11 - b // 11), abs(a % 11 - b % 11))


def ataques(T, O, com):
    """0x59EF y 0x5B8E: cuantas piezas de T llegan a cada casilla y la mas barata de ellas (1 a 15; 99, ninguna)."""
    n, m = [0] * 121, [99] * 121
    base, signo = (15, -1) if com else (0, 1)

    def apunta(d, p):
        n[d] += 1
        if V[p] < (99 if m[d] == 99 else V[m[d]]):
            m[d] = p

    def empuja(s, q):
        """La pieza propia en la que tropieza la linea: ataca a su vez en la misma direccion?"""
        if s in (-12, -10):
            return q in (3, 4, 5) or q >= 9
        if s in (10, 12):
            return q in (3, 5, 9, 10)
        if s == -11:
            return q not in (1, 3, 6)
        return q >= 9 or q in (2, 4)
    for c in range(12, 109):
        p = T[c]
        if p in (0, 99) or p == 99:
            continue
        p -= base
        for s in LINEAS.get(p, ()):
            d = c
            for _ in range(8):
                d += signo * s
                apunta(d, p)
                if T[d]:
                    if T[d] != 99 and empuja(s, T[d] - base):
                        n[d + signo * s] += 1
                    break
                if O[d]:
                    break
        for s in PASOS[p]:
            d = c + signo * s
            if 0 <= d < 121:
                apunta(d, p)
    return n, m


class Pensador:
    """Los tableros, las manos y lo poco que recuerda de una jugada a otra: la fase, el numero de jugadas y a donde movio el jugador."""

    def __init__(self, j, c, mj, mc, rey_j, rey_c, fase=0, jugadas=0, ultima=0):
        self.J, self.C, self.mj, self.mc = list(j), list(c), list(mj), list(mc)
        self.rj, self.rc, self.fase, self.jugadas, self.ultima = rey_j, rey_c, fase, jugadas, ultima

    @classmethod
    def de_maquina(cls, m):
        j, c = m.tableros()
        a, b = m.manos()
        r = m.mem
        return cls(j, c, a, b, r[0xE10A], r[0xE10B], r[0xE126], r[0xE469], r[0xE447])

    # -- 0x5D2D ----------------------------------------------------------
    def evalua(self, J, C, a=None, de=None, come=0):
        self.aj, self.bj = ataques(J, C, False)
        self.ac, self.bc = ataques(C, J, True)
        aj, bj, ac, bc = self.aj, self.bj, self.ac, self.bc
        e = dict(amenaza=0, donde_a=99, peligro=0, donde_p=99, amenazas=0, perdida=0, promovidas=0, se_mete=0, sueltas=0, cerca_c=0, cerca_j=0,
                 al_rey=0, entra=0, ultima=0, flojas=0, prom_j=0, pegados=0, cambio=0)
        for d in range(12, 109):
            p = J[d]
            if p == 99:
                continue
            k = distancia(d, self.rc)
            if k < 3:
                e["cerca_c"] += ac[d]
                e["cerca_j"] += aj[d]
                if k == 1:
                    e["pegados"] += aj[d]
                    e["flojas"] += aj[d] >= ac[d]
            if distancia(d, self.rj) < 3:
                e["al_rey"] += ac[d]
            if p:
                if p in (7, 8) and d < 0x37 and ac[d - 11] < aj[d - 11]:
                    e["entra"] = 1
                e["prom_j"] += p >= 9
                if not ac[d]:
                    continue
                if aj[d]:
                    x, y = VJ[p], VJ[bc[d]]
                    if x < y or x == y and not self.fase:
                        continue
                x = VJ[p]
                if x < 45:
                    e["amenazas"] = e["amenazas"] + x & 255
                    if self.ultima == d:
                        e["ultima"] = 1
                    if x > e["amenaza"]:
                        e["amenaza"], e["donde_a"] = x, d
                continue
            q = C[d] - 15
            if q < 0:
                continue
            if q in (2, 3, 4, 5) or q >= 9:
                e["sueltas"] += not ac[d]
            e["promovidas"] += q >= 9
            if not aj[d]:
                continue
            if q != 1 and ac[d]:
                if ac[d] < aj[d]:
                    if VO[q] + VO[bc[d]] < VA[bj[d]]:
                        continue
                else:
                    if VO[q] <= VA[bj[d]]:
                        continue
                    e["cambio"] = 1
            if d == a and not come:
                e["se_mete"] = 1
            x = VO[q]
            if x < 45:
                e["perdida"] = e["perdida"] + x & 255
                if x > e["peligro"]:
                    e["peligro"], e["donde_p"] = x, d
            if e["cambio"]:
                e["peligro"] = e["peligro"] - 1 & 255
                e["perdida"] = e["perdida"] - 1 & 255
        return e

    # -- 0x5FE0 ----------------------------------------------------------
    def piensa(self, mira=None):
        """La mejor jugada: (de, a, promociona, nota). `mira(jugada, nota)` ve todas."""
        e = self.evalua(self.J, self.C)
        mc, mj = self.mc, self.mj
        self.grandes = mc[0] + mc[1] + e["promovidas"]
        h = self.jugadas // 11
        propia = 8 * self.grandes + 4 * (mc[2] + mc[3]) + 2 * (mc[4] + mc[5]) + mc[6] & 255
        self.fuerza = propia + (2 * h if h >= 7 else h) & 255
        self.fuerza_dos = 8 * (mj[0] + mj[1] + e["prom_j"]) + 4 * (mj[2] + mj[3]) + 2 * (mj[4] + mj[5]) + mj[6] + propia & 255
        self.antes = e
        self.mejor = dict(de=0, a=0, promociona=0, amenaza=0, peligro=99, captura=0, amenazas=0, perdida=99, promovidas=0, cerca=99, cerca_c=0, cerca_j=99,
                          sueltas=99, de_rey=0, al_rey=0)
        self.mate, self.probadas, self.mira = False, 0, mira
        self.elegida_mate = None
        if e["amenaza"] >= 30:
            return self.mejor
        col = lambda t: [any(t[c + 11 * f] == 0x17 for f in range(1, 10)) for c in range(11)]                                   # noqa: E731
        self.peones = col(self.C)
        self.peones_j = [any(self.J[c + 11 * f] == 8 for f in range(1, 10)) for c in range(11)]
        for c in range(12, 109):
            q = self.C[c]
            if q == 99:
                continue
            for x in (self.jugadas_de(c, q - 15) if q else self.sueltas(c)):
                self.prueba(*x)
                if self.mate:
                    return self.mejor
        return self.mejor

    def jugadas_de(self, c, q):
        for s in LINEAS.get(q, ()):
            d = c
            for _ in range(8):
                d -= s
                if self.C[d]:
                    break
                yield c, d, q
                if self.J[d]:
                    break
        for s in PASOS[q]:
            d = c - s
            if 12 <= d < 109 and not self.C[d]:
                yield c, d, q

    def sueltas(self, c):
        if self.J[c]:
            return
        for k in range(7, 0, -1):
            if self.mc[k - 1] and c < HASTA[k - 1] and not (k == 7 and self.peones[c % 11]):
                yield 0xD0 - k, c, k + 1

    def prueba(self, de, a, q):
        """0x615C y 0x632E."""
        J, C, come, prom = self.J[:], self.C[:], 0, 0
        if de < 0xC8:
            come = V[J[a]] if J[a] else 0
            C[de] = J[a] = 0
            if q not in (1, 4) and q < 9 and (a >= 0x4E or de >= 0x4E):
                prom = 1
        C[a] = q + 15 + 7 * prom
        self.probadas += 1
        e = self.evalua(J, C, a, de, come)
        n = self.puntua(e, J, C, de, a, prom, come)
        if self.mira:
            self.mira((de, a, prom), n)

    # -- 0x6375 ----------------------------------------------------------
    def puntua(self, e, J, C, de, a, prom, come):
        B = lambda x: x & 255                                                                                                    # noqa: E731
        rj, rc, antes, f = self.rj, self.rc, self.antes, self.fuerza
        cerca, de_rey = distancia(a, rj), distancia(de if de < 0xC8 else a, rc)
        am, pe, per, cap, ams = e["amenaza"], e["peligro"], e["perdida"], come, e["amenazas"]
        if pe < 30 and am >= 30 and cerca < 3 and self.es_mate(J, C, de):
            self.mate, am, cap, pe = True, 60, 60, 0
            self.mejor.update(de=de, a=a, promociona=prom)
        if pe < 20 and C[a] == 0x17 and cap:
            per = B(per - 1)
        if e["se_mete"] and antes["peligro"] < 30 and not self.mate:
            per = pe = 20
            ams = am = 0
        if e["entra"]:
            per = B(per + 4)
        dp, da = e["donde_p"], e["donde_a"]
        if max(f, self.fuerza_dos) >= 15 and per < 3 and distancia(dp, rc) >= 4:
            per = B(per - pe)
        if max(f, self.fuerza_dos) >= 25:
            if distancia(da, rj) >= 4 and distancia(da, rc) >= 3:
                ams = B(ams - am)
            if pe < 7 and distancia(dp, rj) >= 3 and distancia(dp, rc) >= 3:
                per = B(per - pe)
            if cap:
                if cerca >= 4:
                    if distancia(a, rc) >= 4:
                        cap = B(cap - 3)
                elif cerca < 3:
                    cap = B(cap + 2)
        if am >= 30 and e["al_rey"] < 12 and self.grandes < 4 and f < 35 and B(ams - am) < 3:
            ams = B(ams - am)
        if de >= 0xCC and a < 0x42 and antes["peligro"] < 30 and cerca >= 3 and de_rey >= 3:
            per = B(per + 2)
        if f >= 27:
            cap = B(cap + (ams >= 3) + 3 * (ams >= 6))
        if de >= 0xCE:
            if a >= 0x59:
                ams, per = B(ams + 2), B(per - 2)
            elif antes["peligro"] < 30:
                per, ams = B(per + 2), B(ams - 2)
                if a < 0x38:
                    per = B(per + 2)
        mueve = self.C[de] if de < 0xC8 else 0
        if mueve == 16:
            cap, ams = B(cap - 1), B(ams - 2)
        if f >= 31 and am < 4 and not pe and e["al_rey"] >= 7 and distancia(da, rc) < 3:
            ams = B(ams + (e["al_rey"] - 7 >> 1))
        if am == 16 and C[a] == 0x12:
            ams, am = B(ams - am), 0
        if f >= 27 and de < 0xCE:
            per, ams = B(per + 4 * e["flojas"]), B(ams - 4 * e["flojas"])
        if de != 0xCA and self.mj[6] and not self.peones[a % 11] and a + 11 != da:
            ams = B(ams - am)
        if e["pegados"] >= 5 and mueve == 16:
            cap = 0
        if f >= 35 and am >= 30 and cap >= 2:
            per = B(per - 2)
        if f >= 20 and cap < 2 and ams >= 5:
            cap = B(cap + 1 + (ams >= 10) + (ams >= 20))
        if de >= 0xCE and a < 0x4D:
            per, ams = B(per + 3), B(ams - 3)
        if mueve >= 0x18:
            ams = B(ams + distancia(de, rj) - cerca)
        if f >= 25 and am >= 30:
            ams, cap, per = B(ams + 4), B(cap + 1), B(per - 2)
        if am >= 30 and cap >= 8:
            per = B(per - 4)
        cap, ams, per = (0 if x > 127 else x for x in (cap, ams, per))
        if self.aj[a if de == rc else rc]:
            pe = 40
        n = dict(de=de, a=a, promociona=prom, amenaza=am, peligro=pe, captura=cap, amenazas=ams, perdida=per, promovidas=e["promovidas"], cerca=cerca,
                 cerca_c=e["cerca_c"], cerca_j=e["cerca_j"], sueltas=e["sueltas"], de_rey=de_rey, al_rey=e["al_rey"])
        if self.gana(n, self.mejor):
            self.mejor = n
        return n

    def gana(self, n, m):
        """0x676C: esta jugada, mejor que la mejor?"""
        if n["peligro"] >= 40 and m["peligro"] < 40:
            return False
        if n["peligro"] < 40 and m["peligro"] >= 40:
            return True
        dp, dc, da = m["perdida"] - n["perdida"], m["captura"] - n["captura"], m["amenazas"] - n["amenazas"]      # > 0: pierde menos, come menos, amenaza menos
        if dp < 0:
            if dc > 0:
                return False
            if dc < 0:
                return -dp <= -dc
            return self.fuerza >= 18 and not n["captura"] and da < 0 and -dp < -da
        if dp > 0:
            if 30 <= m["perdida"] < 80 or dc < 0:
                return True
            if dc:
                return dp > dc or dp == dc and self.desempate(n, m)
            if self.fuerza < 18 or n["captura"] or da <= 0:
                return True
            return dp > da or dp == da and self.desempate(n, m)
        if dc:
            return dc < 0
        return self.desempate(n, m)

    def desempate(self, n, m):
        """0x6840: en orden; el primero que no empata decide."""
        for k in ("promovidas", "amenazas", "amenaza"):
            if n[k] != m[k]:
                return n[k] > m[k]
        if n["de"] >= 0xC8:
            return self.antes["peligro"] >= 30 and n["de"] < m["de"]
        for k, s in (("al_rey", 1), ("cerca_c", 1), ("cerca_j", -1), ("sueltas", -1)):
            if n[k] != m[k]:
                return s * n[k] > s * m[k]
        if n["de_rey"] >= 3 and n["cerca"] != m["cerca"]:
            return n["cerca"] < m["cerca"]
        return n["de_rey"] > m["de_rey"]

    # -- 0x693D ----------------------------------------------------------
    def es_mate(self, J, C, de):
        rj = self.rj

        def salva(J2, C2, rey):
            return not ataques(C2, J2, True)[0][rey]

        def mueve(c, d, p):
            J2, C2 = J[:], C[:]
            J2[c] = C2[d] = 0
            J2[d] = p
            return salva(J2, C2, d if p == 1 else rj)

        def con(c):
            p = J[c]
            for s in LINEAS.get(p, ()):
                d = c
                for _ in range(8):
                    d += s
                    if J[d]:
                        break
                    if mueve(c, d, p):
                        return True
                    if C[d]:
                        break
            return any(12 <= c + s < 109 and not J[c + s] and mueve(c, c + s, p) for s in PASOS[p])
        if con(rj):
            return False
        for i, s in enumerate(F.trozo(0x69A3, 9)):
            c = rj + F.con_signo(s)
            if not 12 <= c < 109 or J[c] or C[c]:
                continue
            for k in range(7, 0, -1):
                if self.mj[k - 1] and c >= DESDE[k - 1] and not (k == 7 and any(J[rj % 11 - 1 + i % 3 + 11 * f] == 8 for f in range(1, 10))):
                    J2 = J[:]
                    J2[c] = k + 1
                    if salva(J2, C, rj):
                        return False
                    break
        if any(0 < J[c] < 16 and con(c) for c in range(12, 109) if c != rj):
            return False
        return de != 0xC9                                              # un peon soltado: ni mate ni prohibido


if __name__ == "__main__":
    j, c = F.salida(1)
    p = Pensador(j, c, [0] * 7, [0] * 7, 104, 16)
    print(p.piensa(), p.probadas)
