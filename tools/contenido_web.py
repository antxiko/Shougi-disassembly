#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Shougi'
EDITOR = 'Pony / System Soft'
ANIO = 1985
REPOSITORIO = 'https://github.com/antxiko/Shougi-disassembly'
SHA1 = '83df4081529fe5b8bb0a3601614d36c8384c9202'
TAM = 32768
CODIGO = 12930
DATOS = 19838
RUTINAS = 621
INSTRUCCIONES = 5881
COMENTARIOS = 3065


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Shougi</em> es un juego de Pony de 1985 para MSX. Todos los derechos sobre el juego siguen siendo de sus titulares. '
       'Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se distribuye.',
 'en': '<em>Shougi</em> is a 1985 Pony game for the MSX. All rights in the game remain with their holders. This is preservation, '
       'study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Shougi - desensamblado comentado',
        'claim': 'El shogi, el ajedrez japon&eacute;s, contra el ordenador. Aqu&iacute; est&aacute; <b>c&oacute;mo piensa</b>, '
                 'con lo que vale cada pieza para &eacute;l: <b>mira una sola jugada</b>. Y sus secretos: <b>teclas que no salen '
                 'en pantalla</b>, un jaque mate prohibido que <b>acepta y tambi&eacute;n da</b>, y un aviso con una errata.',
        'ficha': ['Pony - <b>(c) 1985</b>',
                  'firma <b>System Soft</b>',
                  '<b>32 KB</b>',
                  '<b>MSX</b>',
                  'Volcado <b>83df4081...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro. Donde hemos puesto las piezas a mano para probar algo, est&aacute; '
                 'dicho.'},
 'en': {'titulo': 'Shougi - commented disassembly',
        'claim': 'Shogi, Japanese chess, against the computer. Here is <b>how it thinks</b>, with what each piece is worth to '
                 'it: <b>it looks at a single move</b>. And its secrets: <b>keys that never appear on screen</b>, a forbidden '
                 'checkmate it <b>accepts and also gives</b>, and a message with a typo.',
        'ficha': ['Pony - <b>(c) 1985</b>',
                  'signed by <b>System Soft</b>',
                  '<b>32 KB</b>',
                  '<b>MSX</b>',
                  'Dump <b>83df4081...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours. Where we set up the pieces by hand to test something, it says so.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'what shogi is, the ten options and the controls',
   'qu&eacute; es el shogi, las diez opciones y los controles'),
  ('HOW-IT-THINKS.html',
   'COMO-PIENSA.html',
   'How it thinks',
   'C&oacute;mo piensa',
   'what it looks at, what each piece is worth and how long it takes',
   'qu&eacute; mira, cu&aacute;nto vale cada pieza y lo que tarda'),
  ('THE-RULES.html',
   'LAS-REGLAS.html',
   'The rules',
   'Las reglas',
   'which ones it keeps and which it skips',
   'cu&aacute;les cumple y cu&aacute;les se salta'),
  ('THE-MATCHES.html',
   'LAS-PARTIDAS.html',
   'The matches',
   'Las partidas',
   'one won, one lost and the demo, move by move',
   'una ganada, una perdida y la demostraci&oacute;n, jugada a jugada'),
  ('THE-PICTURES.html',
   'LOS-DIBUJOS.html',
   'The pictures',
   'Los dibujos',
   'the pieces, the screens and the hand',
   'las piezas, las pantallas y la mano'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'the two tunes and the effects, in MP3',
   'las dos melod&iacute;as y los efectos, en MP3'),
  ('THE-TEXTS.html',
   'LOS-TEXTOS.html',
   'The texts',
   'Los textos',
   'all of them, in Japanese and translated',
   'todos, en japon&eacute;s y traducidos')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the hidden keys, the typo, the leftovers and the other copies',
   'las teclas ocultas, la errata, los restos y las otras copias')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'rebuilding the ROM, the figures and the memory',
   'rehacer la ROM, las cifras y la memoria')]]

VIEJAS = {}

LOGOTIPO = 'presentacion.png'
