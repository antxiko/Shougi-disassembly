# Las reglas

Cuáles cumple y cuáles no. Están probadas una a una.

| Regla | Contigo | Consigo mismo |
|---|---|---|
| Mover cada pieza como toca | te lo comprueba | lo cumple |
| No soltar un peón donde ya tienes otro en la columna | **no te deja** | lo cumple |
| No soltar una pieza donde no podrá moverse más | no te deja | lo cumple |
| Promocionar si no, la pieza se queda sin salida | lo hace por ti | promociona siempre |
| No dejar tu rey en jaque | **te deja, y pierdes** | lo evita si puede |
| **No dar mate soltando un peón** | **te deja, y ganas** | **también lo hace** |
| Empate si se repite la posición | **no existe** | **no existe** |
| Rey que llega al campo contrario | **no existe** | **no existe** |

## Dos peones en la misma columna

![no te deja](../imagenes/dos_peones.gif)

*El peón vuelve a la mesa.*

## El rey en jaque

![el rey en jaque](../imagenes/rey_en_jaque.gif)

*Nos da jaque, movemos otra cosa, y se come el rey.*

![jaque](../imagenes/jaque.png)

*王手, «jaque». Lo avisa cuando te lo da él. Cuando se lo das tú, no dice nada.*

## El mate prohibido

En el shogi **no se puede dar jaque mate soltando un peón de la mano**. Es de las pocas cosas prohibidas.

El programa tiene código para no hacerlo, pero **nunca llega a ejecutarse**: la comprobación que va antes contesta siempre que eso no es mate. Así que el ordenador te lo puede dar, y a ti te lo da por bueno.

## Repetir y repetir

Hemos repetido la misma posición más de 300 veces. No pasa nada.

*El mate del peón, el mate de lejos, la repetición, casi todas las promociones y parte de las piezas sin salida los hemos probado poniendo las piezas a mano. Lo demás, jugando con las teclas.*
