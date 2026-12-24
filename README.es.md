# Shougi - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Shougi** (Pony Canyon, 1985) para MSX, un cartucho de 32 KB.

- **100 %** del binario explicado: 12.930 bytes de código y 19.838 de datos con nombre; ni un byte sin asignar.
- **52,1 %** de las instrucciones comentadas, 621 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- Qué mira el ordenador antes de mover, con los valores de cada pieza: [CÓMO PIENSA](docs/es/COMO-PIENSA.md). Qué reglas cumple y cuáles se salta: [LAS REGLAS](docs/es/LAS-REGLAS.md).
- Las teclas que no dice en pantalla y el jaque mate que no debería valer: [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).
- Cada imagen y cada sonido sale de leer la ROM o de ejecutarla en un MSX emulado por nosotros.

La web: <https://antxiko.github.io/Shougi-disassembly/es/>
(en inglés: <https://antxiko.github.io/Shougi-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `shougi.rom` (sha1 `83df4081...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
