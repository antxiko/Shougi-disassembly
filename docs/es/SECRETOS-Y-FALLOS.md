# Secretos y fallos

## Las teclas que no te cuenta

**F1** deshace, **F3** graba, **F4** carga, **F5** repite la partida, y viéndola, **RETURN** te deja seguir jugando desde ahí. En pantalla no lo pone en ningún sitio. Están explicadas en [el juego](EL-JUEGO.html).

No hay ninguna otra: hemos mirado la lista entera de teclas que atiende.

## El mate que no debería valer

Dar mate soltando un peón está prohibido en el shogi. Aquí vale, y el ordenador también lo hace. Está contado en [las reglas](LAS-REGLAS.html).

## Los fallos

- **TAPE ERRO!** Le falta una R.
- **La jugada 1.000.** El contador tiene tres cifras. Al llegar a mil, la primera sale de otro dibujo (`pinta_contador`, 0x52FD).

![el contador roto](../imagenes/fallo_jugada_1001.png)

- **Las partidas larguísimas se rompen.** La lista de jugadas no tiene límite. Con 1.364 ya no se puede grabar, y unas 120 después pisa el propio tablero.
- **Con otro cartucho puesto delante, no arranca bien.** Para encontrarse a sí mismo busca una ranura que empiece por la letra A, y eso lo cumplen todos los cartuchos. Lo hemos probado con la rutina suelta, no con dos cartuchos en un MSX.
- **Un premio que nunca da.** Iba a valorar más comerse la pieza que acabas de mover, pero borra la marca antes de mirarla.

## Los restos

- **Dos sonidos** que no pide nadie: están en [el sonido](EL-SONIDO.html).
- **Un reloj** que nadie pone en marcha.
- **Cinco baldosas** que no están en ninguna pantalla que conozcamos, una de ellas una letra B.

## Las otras copias

- **La marcada [a]** cambia cinco bytes de la búsqueda de la ranura. Acierta con otro cartucho delante, pero en las ranuras ampliadas no se encuentra nunca. La partida sale igual. Nos parece un retoque hecho a mano sobre la nuestra.
- **La marcada [f slot handling]** arregla esa búsqueda como es debido.

## Los parientes

- **Tanigawa Kouji no Shougi Shinan** (Pony Canyon, 1986) es una ampliación de este: 8.206 bytes iguales, con las aperturas y la demostración.
- **Shougi Meijin** (Toshiba-EMI, 1985) tiene **las mismas tablas de valor de las piezas**, byte a byte, y trozos del programa. Los dibujos son otros.

Este cartucho lo firma System Soft. Que también hiciera el de Toshiba-EMI es suposición nuestra. [Generation MSX](https://www.generation-msx.nl/software/system-soft/shogi/765/) da el juego como suyo, sin nombres de personas.
