# Por dentro

## Rehacer la ROM

La imagen no se distribuye. Con la tuya en la raíz como `shougi.rom` (32.768 bytes, sha1 `83df4081529fe5b8bb0a3601614d36c8384c9202`):

    make comprueba    # el sha256 del volcado
    make              # el listado, el reensamblado byte a byte y las comprobaciones
    make test         # las pruebas (las del juego necesitan gcc y una BIOS de MSX)
    make web          # las páginas, con Jekyll

## Las cifras

| | |
|---|---|
| bytes | 32.768 |
| de ellos, código | 12.930 |
| y datos, con nombre | 19.838 |
| bytes sin identificar | 0 |
| instrucciones | 5.881 |
| instrucciones comentadas | 3.065 (52,1 %) |
| rutinas y etiquetas | 621 |

El programa y sus datos acaban en 0x915D. **Lo que queda, 11.938 bytes, es relleno.**

## Las comprobaciones

- **672 turnos** del ordenador calculados aparte, con sus reglas: siempre la misma jugada.
- **44.353 pantallas** pintadas desde la ROM y comparadas con el cartucho ejecutado: 0 puntos distintos.
- Las reglas, una por una, contigo y con el ordenador.

Todo está medido en nuestro emulador, no en un MSX.

## La memoria

| Zona | Qué hay |
|---|---|
| 0xD000 | la lista de jugadas, tres bytes cada una |
| 0xE000 | qué piezas del jugador y del ordenador llegan a cada casilla |
| 0xE14F | el tablero del jugador, 11 por 11 contando el borde |
| 0xE1C8 | el del ordenador |
| 0xE241 | las piezas comidas |
| 0xE24F | la copia para probar jugadas |

## Las rutinas principales

| Dirección | Qué hace |
|---|---|
| 0x481A | deshacer |
| 0x5446 | la demostración |
| 0x5667 | enseñar la jugada del ordenador |
| 0x5D2D | las cuentas de una jugada |
| 0x676C | decidir si es mejor que la que tenía |
| 0x693D | comprobar el mate |
| 0x6C7B | comprobar tu jugada |
| 0x7FC2 | la presentación |
