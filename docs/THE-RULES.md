# The rules

Which it keeps and which it does not. They are tested one by one.

| Rule | With you | With itself |
|---|---|---|
| Moving each piece the right way | it checks you | it keeps it |
| No dropping a pawn in a column where you already have one | **it does not let you** | it keeps it |
| No dropping a piece where it can never move again | it does not let you | it keeps it |
| Promoting when the piece would otherwise be stuck | it does it for you | it always promotes |
| Not leaving your king in check | **it lets you, and you lose** | it avoids it if it can |
| **No mate by dropping a pawn** | **it lets you, and you win** | **it does it too** |
| A draw if the position repeats | **does not exist** | **does not exist** |
| A king that reaches the enemy camp | **does not exist** | **does not exist** |

## Two pawns in the same column

![it does not let you](imagenes/dos_peones.gif)

*The pawn goes back to the table.*

## The king in check

![the king in check](imagenes/rey_en_jaque.gif)

*It gives check, we move something else, and it takes the king.*

![check](imagenes/jaque.png)

*王手, "check". It says so when it gives it to you. When you give it, it says nothing.*

## The forbidden mate

In shogi **you may not give checkmate by dropping a pawn from your hand**. It is one of the few things that are forbidden.

The program has code to avoid it, but **it never gets to run**: the check before it always answers that this is not mate. So the computer can do it to you, and counts it as good when you do it.

## Over and over

We repeated the same position more than 300 times. Nothing happens.

*The pawn mate, the mate from afar, the repetition, almost all the promotions and part of the stuck pieces were tested by placing the pieces by hand. The rest, by playing with the keys.*
