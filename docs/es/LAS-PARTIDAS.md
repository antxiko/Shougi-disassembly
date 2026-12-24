# Las partidas

Jugadas solo con las teclas. Nuestras jugadas buenas las elige un programa nuestro. En los GIF, el rato que el ordenador piensa está recortado a medio segundo.

## Ganada

![la partida ganada](../imagenes/partida_ganada.gif)

![el final](../imagenes/final_ganada.png)

*あなたの勝ち, «has ganado». En 22 jugadas.*

    1.S7i-6h P3c-3d      2.S3i-4h G4a-3b      3.P9g-9f P8c-8d
    4.P9f-9e P8d-8e      5.B8h-9g G3b-4b      6.B9g-7e S7a-6b
    7.P5g-5f K5a-4a      8.P4g-4f G6a-5b      9.B7e-9g P5c-5d
    10.B9g-7e P7c-7d     11.B7e-9g N8a-7c     12.P3g-3f P9c-9d
    13.P9ex9d L9ax9d     14.B9gx4b+ S3ax4b    15.L9ix9d P1c-1d
    16.L9d-9c+ R8b-8a    17.L*2e B*9h         18.L2ex2c+ B2b-4d
    19.G*8h B9hx8i+      20.G8hx8i N*3a       21.+L9c-9b R8a-5a
    22.B*3b

## Perdida

![la partida perdida](../imagenes/partida_perdida.gif)

![el final](../imagenes/final_perdida.png)

*COMの勝ち, «gana el ordenador». En nueve jugadas. La perdemos a propósito, moviendo casi al azar.*

    1.S7i-6h P3c-3d      2.S3i-4h S3a-4b      3.P9g-9f P9c-9d
    4.P7g-7f B2bx8h+     5.N8i-7g +B8hx9i     6.S6h-7i +B9ix7g
    7.S7i-6h +B7gx8g     8.P1g-1f N*7g        9.G6i-5h +B8g-6i

## La demostración

![la demostración](../imagenes/demostracion.gif)

Si no tocas nada, a los ocho segundos y medio empieza sola. **El ordenador no piensa ninguna de estas jugadas**: las 38 están escritas en el cartucho (`demostracion`, 0x5446), y no tiene final.

    1.P7g-7f   2.P8c-8d   3.S7i-6h   4.P3c-3d   5.S6h-7g   6.S7a-6b
    7.S3i-4h   8.S3a-4b   9.G6i-7h  10.P5c-5d  11.P5g-5f  12.G4a-3b
    13.K5i-6i 14.K5a-4a  15.G4i-5h  16.P7c-7d  17.P2g-2f  18.G6a-5b
    19.P3g-3f 20.S4b-3c  21.P6g-6f  22.P4c-4d  23.B8h-7i  24.B2b-3a
    25.G5h-6g 26.G5b-4c  27.S4h-3g  28.B3a-6d  29.B7i-6h  30.K4a-3a
    31.K6i-7i 32.K3a-2b  33.K7i-8h  34.P8d-8e  35.P1g-1f  36.S6b-7c
    37.S3g-4f 38.P7d-7e

## Cómo se leen

K rey, R torre, B alfil, G oro, S plata, N caballo, L lanza, P peón. La columna va del 9, a la izquierda, al 1; la fila, de la «a», arriba, a la «i». Una `x` es comer; un `*`, soltar de la mano; un `+`, promocionar o ya promovida.

## En la cinta

![grabar](../imagenes/cinta_graba.gif)

![cargar](../imagenes/cinta_carga.gif)

*La cinta es simulada: respondemos nosotros por ella, con el tiempo que tardaría.*
