# Cómo piensa

**Mira una sola jugada.** Prueba todas las que puede hacer él, y no prueba ninguna de las tuyas. Lo que sí hace es mirar muy bien cómo queda el tablero después de cada una.

## Paso a paso

1. Hace una jugada de prueba, en una copia del tablero.
2. Apunta **cuántas piezas de cada bando llegan a cada casilla**, y cuál es la más barata de ellas.
3. Con eso saca tres cuentas (`evalua`, 0x5D2D): **lo que se come**, **lo que tú podrías comerle** y **lo que él podría comerte después**.
4. Se queda con la que mejor sale (`decide`, 0x676C): la que menos pierde, o la que come más de lo que pierde.

Si varias empatan, prefiere la que tiene más piezas promovidas, luego la que más amenaza, luego la que más ataca cerca de tu rey.

**Nunca suma las piezas de cada uno para ver quién va ganando.** Solo mira lo que se juega en ese momento.

## Lo que vale cada pieza

| | Normal | Promovida |
|---|---|---|
| Rey | 40 | |
| Torre | 17 | 22 |
| Alfil | 16 | 20 |
| Oro | 8 | |
| Plata | 8 | 8 |
| Caballo | 4 | 6 |
| Lanza | 4 | 5 |
| Peón | 1 | 2 |

Son los puntos por comérsela. Tiene otras tres tablas, con ligeros cambios, para lo que amenaza y lo que arriesga.

## Unas veinte reglas

Encima de las cuentas, corrige. Algunas:

- Meterse donde se la comen, sin comer nada: 20 de castigo.
- Soltar una pieza buena lejos de los dos reyes: 2 de castigo.
- Mover el rey está mal visto.
- **Promociona siempre que puede.** No se plantea otra cosa.

Cuando tiene bastantes piezas para atacar, cambia: **acepta perder algo a cambio de amenazar más**.

## El jaque mate

Es lo único en que mira un paso más. Si da jaque **desde una o dos casillas del rey**, comprueba si tienes salida (`es_mate`, 0x693D). Si no la tienes, juega esa.

Desde más lejos no lo comprueba. Puede darte mate **sin enterarse**: pone «jaque», te hace mover, y entonces se come el rey.

## Las aperturas

Las primeras jugadas las lleva escritas: **trece libros**. Hay uno por cada ventaja, y sin ventaja **sortea** entre tres (`elige_apertura`, 0x4C65). Ese es **el único azar de todo el juego**. Después, a lo mismo contesta siempre lo mismo.

Deja el libro cuando empiezan los golpes, y como mucho a las 51 jugadas.

## Lo que tarda

Medido en 700 jugadas, en nuestro emulador:

| | |
|---|---|
| La que menos | una décima de segundo |
| Lo normal | 5 segundos |
| La que más | **26,6 segundos** |

Cuantas más piezas ha comido, más tarda: prueba a soltar cada una en cada casilla vacía.

## Cómo lo sabemos

Hemos escrito otra vez su forma de pensar, en un programa aparte (`tools/piensa.py`), y lo hemos puesto a elegir en las mismas posiciones que al cartucho: **672 turnos seguidos, en 12 partidas, y siempre la misma jugada**.
