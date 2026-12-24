/* Un jugador de shogi sencillo para ganarle al cartucho: alfa-beta con profundizacion, busqueda de capturas al final y material con algo de
   seguridad del rey. No sale de la ROM. Tablero de 11 x 11 con borde 99; piezas del que ataca hacia arriba positivas (1 a 15), las otras negativas. */
#include <string.h>
#include <stdlib.h>
#include <stdint.h>
#define EXP __declspec(dllexport)
static int T[121], M[2][9]; EXP long nodos; static long tope; static int corta;
static const int VAL[16] = {0, 0, 1000, 850, 520, 480, 330, 300, 100, 1350, 1200, 0, 520, 480, 460, 560};
static const int MANO[9] = {0, 0, 1100, 950, 580, 530, 360, 330, 115};
static const int DIR[16][9] = {{0}, {-12, -11, -10, -1, 1, 10, 11, 12}, {0}, {0}, {-12, -11, -10, -1, 1, 11}, {-12, -11, -10, 10, 12}, {-23, -21}, {0}, {-11},
    {-12, -10, 10, 12}, {-11, -1, 1, 11}, {0}, {-12, -11, -10, -1, 1, 11}, {-12, -11, -10, -1, 1, 11}, {-12, -11, -10, -1, 1, 11}, {-12, -11, -10, -1, 1, 11}};
static const int LIN[16][5] = {{0}, {0}, {-11, -1, 1, 11}, {-12, -10, 10, 12}, {0}, {0}, {0}, {-11}, {0}, {-11, -1, 1, 11}, {-12, -10, 10, 12}};
typedef struct { short de, a, prom, come, p; } J;                       /* de = 0: de la mano, p la pieza */
static int R[2];
static int atacada(int c, int s) {                                      /* la casilla c, por el bando s (1 hacia arriba, -1 hacia abajo) */
    int p, i, d; static const int o[8] = {-12, -11, -10, -1, 1, 10, 11, 12};
    for (i = 0; i < 8; i++) for (d = c + o[i], p = 1; T[d] != 99; d += o[i], p++) if (T[d]) {
        int q = T[d] * s, v = -o[i] * s, k; if (q <= 0) break;
        if (p == 1) for (k = 0; DIR[q][k]; k++) if (DIR[q][k] == v) return 1;
        for (k = 0; k < 4 && LIN[q][k]; k++) if (LIN[q][k] == v) return 1;
        break; }
    for (i = 0; i < 2; i++) { d = c + s * (i ? 23 : 21); if (d >= 0 && d < 121 && T[d] == 6 * s) return 1; }
    return 0;
}
static void haz(J *m, int s) {
    int b = s < 0; if (!m->de) { T[m->a] = m->p * s; M[b][m->p]--; return; }
    m->come = T[m->a]; T[m->a] = (m->prom ? m->p + 7 : m->p) * s; T[m->de] = 0; if (m->p == 1) R[b] = m->a;
    if (m->come) { int q = abs(m->come); M[b][q > 8 ? q - 7 : q]++; }
}
static void deshaz(J *m, int s) {
    int b = s < 0; if (!m->de) { T[m->a] = 0; M[b][m->p]++; return; }
    T[m->de] = m->p * s; T[m->a] = m->come; if (m->p == 1) R[b] = m->de;
    if (m->come) { int q = abs(m->come); M[b][q > 8 ? q - 7 : q]--; }
}
static int fila(int c, int s) { int f = c / 11; return s > 0 ? f : 10 - f; }
static int pon(J *l, int n, int de, int a, int p, int s) {
    int z = p < 9 && p != 1 && p != 4 && (fila(a, s) <= 3 || fila(de, s) <= 3);
    int fuerza = (p == 8 || p == 7) && fila(a, s) == 1 || p == 6 && fila(a, s) <= 2;
    if (z) l[n++] = (J){de, a, 1, T[a], p};
    if (!z || !fuerza && p != 8 && p != 2 && p != 3) l[n++] = (J){de, a, 0, T[a], p}; return n;
}
static int genera(J *l, int s, int caps) {
    int c, i, k, n = 0, b = s < 0;
    for (c = 12; c < 109; c++) { int q = T[c] * s; if (T[c] == 99 || q <= 0) continue;
        for (i = 0; DIR[q][i]; i++) { int d = c + DIR[q][i] * s; if (d < 12 || d > 108 || T[d] == 99 || T[d] * s > 0 || caps && !T[d] && !(q == 8 && fila(d, s) <= 3)) continue; n = pon(l, n, c, d, q, s); }
        for (i = 0; i < 4 && LIN[q][i]; i++) for (k = c + LIN[q][i] * s; T[k] != 99 && T[k] * s <= 0; k += LIN[q][i] * s) { if (!caps || T[k]) n = pon(l, n, c, k, q, s); if (T[k]) break; } }
    if (caps) return n;
    for (k = 2; k < 9; k++) if (M[b][k]) for (c = 12; c < 109; c++) if (!T[c]) {
        int f = fila(c, s); if (f == 1 && k > 5 || f == 2 && k == 6) continue;
        if (k == 8) { int h = c % 11 + 11, hay = 0; for (; h < 109; h += 11) if (T[h] == 8 * s) hay = 1; if (hay) continue; }
        l[n++] = (J){0, c, 0, 0, k}; }
    return n;
}
static int nota(int s) {
    int c, v = 0, k, b; for (c = 12; c < 109; c++) if (T[c] && T[c] != 99) { int q = abs(T[c]), g = T[c] > 0 ? 1 : -1; v += g * VAL[q];
        if (q != 1) { int r = R[g > 0], d = abs(r / 11 - c / 11), e = abs(r % 11 - c % 11); d = d > e ? d : e; if (q != 8 && d < 4) v += g * (4 - d) * 14;
                      r = R[g < 0]; d = abs(r / 11 - c / 11); e = abs(r % 11 - c % 11); d = d > e ? d : e; if ((q == 4 || q == 5) && d < 3) v += g * (3 - d) * 12; } }
    for (b = 0; b < 2; b++) for (k = 2; k < 9; k++) v += (b ? -1 : 1) * M[b][k] * MANO[k];
    return s * v;
}
static int valor(J *m) { return (m->come ? 10 * VAL[abs(m->come)] - VAL[m->p] / 10 + 10000 : 0) + m->prom * 3000 + (m->de ? 0 : -50); }
static int cmp(const void *x, const void *y) { return valor((J *)y) - valor((J *)x); }
static int quieto(int al, int be, int s, int p) {
    J l[600]; int n, i, v = nota(s); nodos++; if (v >= be || !p) return v; if (v > al) al = v;
    n = genera(l, s, 1); qsort(l, n, sizeof(J), cmp);
    for (i = 0; i < n; i++) { if (abs(l[i].come) == 1) return 30000; haz(l + i, s); if (atacada(R[s < 0], -s)) { deshaz(l + i, s); continue; } v = -quieto(-be, -al, -s, p - 1); deshaz(l + i, s);
        if (v >= be) return v; if (v > al) al = v; }
    return al;
}
static int legal(int s) { return !atacada(R[s < 0], -s); }
static J linea[32]; static int busca_(int al, int be, int s, int p, int h, J *mejor) {
    J l[600], k, x; int n, i, v, hay = 0, jaque = atacada(R[s < 0], -s); nodos++; if (nodos > tope) { corta = 1; return 0; }
    if (p <= 0 && !(jaque && h < 14)) return quieto(al, be, s, 6);
    n = genera(l, s, 0); qsort(l, n, sizeof(J), cmp);
    if (mejor && mejor->a) for (i = 0; i < n; i++) if (l[i].de == mejor->de && l[i].a == mejor->a && l[i].prom == mejor->prom && l[i].p == mejor->p) { k = l[i]; memmove(l + 1, l, i * sizeof(J)); l[0] = k; break; }
    for (i = 0; i < n; i++) {
        haz(l + i, s); if (!legal(s)) { deshaz(l + i, s); continue; }
        x.a = 0;
        if (!l[i].de && l[i].p == 8 && atacada(R[s > 0], s)) { J r[600]; int m = genera(r, -s, 0), t, sale = 0; for (t = 0; t < m && !sale; t++) { haz(r + t, -s); sale = legal(-s); deshaz(r + t, -s); } if (!sale) { deshaz(l + i, s); continue; } }
        hay = 1; v = -busca_(-be, -al, -s, p - 1, h + 1, 0); deshaz(l + i, s); if (corta) return al;
        if (v > al) { al = v; if (mejor) *mejor = l[i]; if (al >= be) return al; } }
    return hay ? al : -29000 + h;
}
/* t: 121 casillas con signo; m: 2 x 9 manos; o: de, a, promociona, pieza. Devuelve la nota */
EXP int busca(const int *t, const int *m, int s, int prof, long nodos_max, int *o) {
    int c, p, v = 0, u; J b = {0}, g = {0}; memcpy(T, t, sizeof T); memcpy(M, m, sizeof M); nodos = 0; tope = nodos_max; corta = 0;
    for (c = 0; c < 121; c++) { if (T[c] == 1) R[0] = c; if (T[c] == -1) R[1] = c; }
    for (p = 1; p <= prof; p++) { u = busca_(-32000, 32000, s, p, 0, &b); if (corta) break; v = u; g = b; if (abs(v) > 28000) break; }
    o[0] = g.de; o[1] = g.a; o[2] = g.prom; o[3] = g.p; return v;
}
EXP int en_jaque(const int *t, int s) { int c; memcpy(T, t, sizeof T); for (c = 0; c < 121; c++) if (T[c] == s) return atacada(c, -s); return 0; }
/* todas las jugadas legales: de, a, promociona, pieza */
EXP int legales(const int *t, const int *m, int s, int *o) {
    J l[600]; int c, i, n, k = 0; memcpy(T, t, sizeof T); memcpy(M, m, sizeof M); for (c = 0; c < 121; c++) { if (T[c] == 1) R[0] = c; if (T[c] == -1) R[1] = c; }
    n = genera(l, s, 0); for (i = 0; i < n; i++) { haz(l + i, s); if (legal(s)) { o[4 * k] = l[i].de; o[4 * k + 1] = l[i].a; o[4 * k + 2] = l[i].prom; o[4 * k + 3] = l[i].p; k++; } deshaz(l + i, s); }
    return k;
}
