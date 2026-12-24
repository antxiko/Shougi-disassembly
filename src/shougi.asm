; ==========================================================================
; Shougi - ROM de 32 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; Direcciones que solo aparecen como VALOR -en un `ld`, no en
; un salto-: son punteros que el codigo se pasa o numeros que
; casualmente coinciden con una direccion. No hay nada que
; trazar en ellas; el equ existe para que el listado ensamble.
; ----------------------------------------------------------------------
l6b81h:	equ 0x06b81

; ----------------------------------------------------------------------
; DATOS cabecera: "AB" y la direccion de INIT (0x4020); lo demas, ceros
;   0x4000..0x4020  (32 bytes)
DATA_cabecera:
	defb 041h,042h	; 4000
	defw 04020h	; 4002  -> arranque
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4004  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 400c  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4014  ........
	defb 000h,000h,000h,000h	; 401c

; ======================================================================
; CODIGO 0x4020..0x406c  (76 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ARRANQUE =====
; Shougi, de Pony Canyon (1985). La pantalla de la partida lo firma SYSTEM SOFT. El jugador lleva las piezas de abajo; el ordenador, las de arriba.
; El tablero son 121 bytes, 11 x 11, con un borde de 0x63: casilla = columna + 11 x fila. Hay dos, uno por bando: 0xE14F el del jugador y 0xE1C8 el del ordenador.
; Piezas: 1 rey, 2 torre, 3 alfil, 4 oro, 5 plata, 6 caballo, 7 lanza, 8 peon; con 7 mas, promovidas (9 torre, 10 alfil, 12 plata, 13 caballo, 14 lanza, 15 peon). Las del ordenador, con 15 mas.
; Las manos: 0xE241 la del jugador y 0xE248 la del ordenador, siete cuentas: torre, alfil, oro, plata, caballo, lanza y peon.
; Para pensar hay una copia: tableros en 0xE24F y 0xE341, manos en 0xE433 y 0xE43A.
; La partida se apunta desde 0xD000: opcion, libro, donde acaba, y tres bytes por jugada (de donde, a donde, si promociona).
; ----------------------------------------------------------------------
arranque:		; INIT: la BIOS salta aqui
	call pone_pagina_2		;4020   ; primero, el resto del cartucho a la vista
	jp principal		;4023   ; y al programa
pone_pagina_2:		; Busca en que ranura esta el cartucho y la pone tambien de 0x8000 a 0xBFFF
	ld a,000h		;4026   ; empieza por la ranura 0
L_4028:
	ld e,a			;4028
	ld hl,0fcc1h		;4029   ; EXPTBL: que ranuras estan ampliadas
	ld c,a			;402c
	ld b,000h		;402d
	add hl,bc			;402f
	ld a,(hl)			;4030
	cp 080h		;4031   ; bit 7: esta lo esta
	ld a,e			;4033
	jr nz,L_4050		;4034   ; si no, una sola lectura
	set 7,a		;4036   ; con la marca de ampliada
L_4038:
	push af			;4038
	ld hl,04000h		;4039   ; el primer byte de la pagina 1 de esa ranura
	call 0000ch		;403c   ; BIOS RDSLT - Reads the value of an address in another slot
	cp 041h		;403f   ; una "A": se conforma con la primera letra de "AB"
	jr z,L_4063		;4041   ; dentro del cartucho... o de cualquier otro que haya en una ranura anterior
	pop af			;4043
	add a,004h		;4044   ; la siguiente subranura
	bit 4,a		;4046   ; hasta cuatro
	jr z,L_4038		;4048
	res 7,a		;404a   ; fuera la marca de ampliada
	res 4,a		;404c   ; y a la ranura siguiente
	jr L_405C		;404e
L_4050:
	push af			;4050
	ld hl,04000h		;4051   ; el primer byte de la pagina 1 de esa ranura
	call 0000ch		;4054   ; BIOS RDSLT - Reads the value of an address in another slot
	cp 041h		;4057   ; la misma comprobacion, sin subranuras
	jr z,L_4063		;4059
	pop af			;405b
L_405C:
	inc a			;405c   ; ranura siguiente
	bit 2,a		;405d   ; si se acaban las cuatro se queda dando vueltas
	jr z,L_4028		;405f
	ei			;4061   ; RDSLT deja las interrupciones cortadas
	ret			;4062
L_4063:
	pop af			;4063
	ld hl,08000h		;4064   ; la pagina 2, a esa misma ranura
	call 00024h		;4067   ; BIOS ENASLT - Switches to specified slot and page definitively
	ei			;406a   ; y ENASLT tambien
	ret			;406b

; ----------------------------------------------------------------------
; DATOS relleno_1: Relleno que no lee nadie: 00 y FF alternos, lo que habia en
;   la memoria. Cada 25 bytes, un valor suelto que sube de tres en tres (BC,
;   BF, C2...); sigue igual en 0x915F
;   0x406c..0x4100  (148 bytes)
DATA_relleno_1:
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0bch,000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h	; 406c  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0bfh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 4085  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0c2h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 409e  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0c5h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 40b7  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0c8h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 40d0  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0cbh,000h,0ffh,000h,0ffh,000h,0ffh,010h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 40e9  .......................

; ======================================================================
; CODIGO 0x4100..0x5528  (5160 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL PROGRAMA =====
; ----------------------------------------------------------------------
principal:		; El programa
	ld sp,0ffffh		;4100   ; la pila, en lo mas alto; el juego no vuelve a la BIOS
	ld a,001h		;4103   ; opcion 1 mientras no se elija otra
	ld (0e465h),a		;4105   ; la opcion elegida, de 1 a 10
	call prepara_video		;4108   ; la pantalla
	di			;410b
	ld hl,0fd9fh		;410c   ; H.TIMI: la BIOS pasa por aqui en cada cuadro
	ld (hl),0c3h		;410f   ; un jp
	inc hl			;4111
	ld de,077f8h		;4112   ; a la rutina del sonido
	ld (hl),e			;4115   ; la direccion, en dos bytes
	inc hl			;4116
	ld (hl),d			;4117
	ei			;4118
presentacion_otra_vez:
	call presentacion		;4119   ; la presentacion; vuelve con la opcion en A
	ld (0e465h),a		;411c   ; la opcion, de 1 a 10
partida_nueva:
	xor a			;411f   ; no hay ninguna jugada que deshacer
	ld (0e46ah),a		;4120   ; para deshacer: a donde movio el jugador
	ld (0e472h),a		;4123   ; para deshacer: a donde movio el ordenador
	ld (0e469h),a		;4126   ; jugadas hechas entre los dos (hasta 100)
	ld hl,00001h		;4129   ; la jugada 1
	ld (0e477h),hl		;412c   ; el numero de jugada que se ensenia
	ld hl,00505h		;412f   ; la mano, en el centro del tablero
	ld (0e4fbh),hl		;4132   ; fila y columna de la mano
	call monta_tablero		;4135   ; las piezas en su sitio
	call pinta_tablero		;4138   ; todo a la pantalla
	ld ix,0d000h		;413b   ; la lista de jugadas se guarda aqui
	ld a,(0e465h)		;413f   ; la opcion elegida, de 1 a 10
	ld (ix+000h),a		;4142   ; lo primero, la opcion
	ld a,(0e466h)		;4145   ; el libro de aperturas (0x63, se acabo)
	ld (ix+001h),a		;4148   ; lo segundo, el libro que ha salido
	ld a,004h		;414b   ; y donde acaba la lista: 0xD004
	ld (ix+002h),a		;414d
	ld a,0d0h		;4150
	ld (ix+003h),a		;4152
	xor a			;4155
	ld (0e126h),a		;4156   ; la fase: 0, apertura
	ld (0e470h),a		;4159   ; jugadas con contacto; a la quinta se acaba la apertura
	ld a,005h		;415c
	ld (0e441h),a		;415e   ; la columna donde esta la mano
	ld (0e444h),a		;4161   ; la fila donde esta la mano
	ld a,068h		;4164   ; casilla 104: el rey en su sitio
	ld (0e10ah),a		;4166   ; la casilla del rey del jugador
	ld a,010h		;4169   ; casilla 16: el otro rey
	ld (0e10bh),a		;416b   ; la casilla del rey del ordenador
	ld a,(0e730h)		;416e   ; repeticion o demostracion?
	or a			;4171
	jr z,L_4183		;4172
	cp 002h		;4174   ; 2, repeticion
	jr z,L_417E		;4176
	call demostracion		;4178   ; 1, demostracion
	jp presentacion_otra_vez		;417b
L_417E:
	ld a,001h		;417e   ; en la repeticion el ordenador no usa el libro
	ld (0e126h),a		;4180   ; la fase: 0, apertura
L_4183:
	ld a,(0e465h)		;4183   ; la opcion elegida, de 1 a 10
	cp 006h		;4186   ; de la 6 en adelante empieza el ordenador
	jp c,turno_jugador		;4188
	ld hl,(0e477h)		;418b   ; el numero de jugada que se ensenia
	call pinta_contador		;418e   ; el numero de jugada
	jp turno_ordenador		;4191   ; sale el ordenador

; ----------------------------------------------------------------------
; ===== EL TURNO DEL JUGADOR =====
; ----------------------------------------------------------------------
turno_jugador:		; Le toca al jugador
	call copia_a_pruebas		;4194   ; tablero de pruebas = tablero de verdad
	ld hl,(0e477h)		;4197   ; el numero de jugada que se ensenia
	call pinta_contador		;419a   ; el numero de jugada
	ld a,(0e730h)		;419d   ; en la repeticion no se ensenia de quien es el turno
	cp 002h		;41a0
	jr z,L_41B5		;41a2
	ld hl,01003h		;41a4   ; tres letras de 16 lineas
	ld (0e4f7h),hl		;41a7   ; ancho y alto del dibujo
	ld hl,01640h		;41aa   ; donde
	ld de,086ceh		;41ad   ; el rotulo del jugador (0x86CE)
	ld a,091h		;41b0   ; en rojo claro
	call pinta_letras		;41b2   ; las letras
L_41B5:
	xor a			;41b5   ; la mano, vacia
	ld (0e71ah),a		;41b6   ; la pieza que lleva la mano
	ld (0e737h),a		;41b9   ; 1 = la jugada ya esta empezada
	ld hl,08d60h		;41bc   ; los dibujos de la mano abierta
	ld de,01800h		;41bf
	ld bc,00060h		;41c2
	call 0005ch		;41c5   ; BIOS LDIRVM - Block transfers to VRAM from memory
	call espera_soltar		;41c8   ; que suelte antes la tecla de la jugada anterior
	ld a,(0e730h)		;41cb   ; 0, partida; 1, demostracion; 2, repeticion
	cp 002h		;41ce   ; en la repeticion
	jr nz,coge_o_suelta		;41d0
	ld a,0d1h		;41d2   ; la mano fuera de la pantalla: Y = 209
	ld hl,03b00h		;41d4
	call 0004dh		;41d7   ; BIOS WRTVRM - Writes data in VRAM
	ld a,0d1h		;41da   ; el segundo sprite
	ld hl,03b04h		;41dc
	call 0004dh		;41df   ; BIOS WRTVRM - Writes data in VRAM
	ld a,0d1h		;41e2   ; y el tercero
	ld hl,03b08h		;41e4
	call 0004dh		;41e7   ; BIOS WRTVRM - Writes data in VRAM
coge_o_suelta:		; Espera a que apunte a una casilla y pulse
	call mueve_mano		;41ea   ; espera al jugador
	ld a,l			;41ed   ; la fila
	ld (0e444h),a		;41ee   ; la fila donde esta la mano
	ld a,h			;41f1   ; la columna
	ld (0e441h),a		;41f2   ; la columna donde esta la mano
	cp 00ah		;41f5   ; columna 10: la mesa del jugador, o una orden
	jr nz,L_4208		;41f7
	ld a,(0e444h)		;41f9   ; la fila donde esta la mano
	cp 002h		;41fc   ; fila 2: deshacer
	jp z,deshacer		;41fe
	cp 001h		;4201   ; fila 1: a empezar la repeticion
	jp z,partida_nueva		;4203
	jr L_4219		;4206   ; las demas, piezas de la mano
L_4208:
	ld a,(0e441h)		;4208   ; la columna donde esta la mano
	ld d,a			;420b
	ld a,(0e444h)		;420c   ; la fila donde esta la mano
	ld e,a			;420f
	call casilla_de		;4210   ; el numero de casilla
	ld (0e447h),a		;4213   ; la casilla de llegada
	jp L_42BA		;4216   ; una casilla del tablero
L_4219:
	ld a,(0e444h)		;4219   ; la fila donde esta la mano
	add a,0d2h		;421c   ; 0xD5 a 0xDB: las siete clases de pieza de la mano
	ld (0e447h),a		;421e   ; la casilla de llegada
	ld a,(0e444h)		;4221   ; la fila donde esta la mano
	sub 003h		;4224   ; filas 3 a 9: torre, alfil, oro, plata, caballo, lanza y peon
	call mano_jugador		;4226   ; cuantas tiene en la mano
	or a			;4229   ; tiene alguna?
	jr nz,L_4259		;422a
L_422C:
	call lleva_la_mano		;422c   ; no se puede: la mano vuelve a donde estaba
	ld a,(0e442h)		;422f   ; la columna de donde salio la pieza
	cp 00ah		;4232   ; venia de la mesa?
	jr z,L_423C		;4234
L_4236:
	call sonido_error		;4236   ; el ruido
	jp turno_jugador		;4239   ; y a pedir otra
L_423C:
	ld a,(0e71ah)		;423c   ; la pieza que lleva la mano
	or a			;423f   ; llevaba una pieza de la mano: hay que devolverla
	jr z,L_4236		;4240
	ld a,(0e445h)		;4242   ; la fila de donde salio la pieza
	ld e,a			;4245
	ld d,000h		;4246
	ld hl,0e430h		;4248   ; 0xE430 + fila: las manos de prueba
	add hl,de			;424b
	inc (hl)			;424c   ; una mas
	ld a,(hl)			;424d
	push af			;424e
	ld a,(0e445h)		;424f   ; la fila de donde salio la pieza
	ld h,a			;4252
	pop af			;4253
	call cuantas_jugador		;4254   ; y su numero
	jr L_4236		;4257
L_4259:
	ld a,(0e71ah)		;4259   ; la pieza que lleva la mano
	or a			;425c
	jr nz,L_422C		;425d   ; ya llevaba una: la jugada no vale
	call sonido_coger		;425f   ; coge la pieza
	ld a,(0e441h)		;4262   ; la columna donde esta la mano
	ld (0e442h),a		;4265   ; la columna de donde salio la pieza
	ld a,(0e444h)		;4268   ; la fila donde esta la mano
	ld (0e445h),a		;426b   ; la fila de donde salio la pieza
	ld a,(0e447h)		;426e   ; la casilla de llegada
	ld (0e448h),a		;4271   ; la casilla de salida (de 0xD5 a 0xDB, de la mano)
	call copia_a_pruebas		;4274   ; el tablero de pruebas, para pintar sin la pieza cogida
	ld hl,08e00h		;4277   ; los dibujos de la mano que lleva algo
	ld de,01800h		;427a
	ld bc,00060h		;427d
	call 0005ch		;4280   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld a,(0e442h)		;4283   ; la columna de donde salio la pieza
	cp 00ah		;4286   ; de la mesa o del tablero?
	jr z,L_429B		;4288
	ld a,(0e448h)		;428a   ; la casilla de salida (de 0xD5 a 0xDB, de la mano)
	call prueba_jugador		;428d   ; la pieza que ha cogido
	ld (0e71ah),a		;4290   ; la pieza que lleva la mano
	xor a			;4293
	ld (hl),a			;4294   ; su casilla se queda vacia en el tablero de pruebas
	call espera_soltar		;4295   ; hasta que suelte
	jp coge_o_suelta		;4298   ; y a elegir el destino
L_429B:
	ld a,(0e445h)		;429b   ; la fila de donde salio la pieza
	dec a			;429e   ; fila menos 1: el numero de la pieza
	ld (0e71ah),a		;429f   ; la pieza que lleva la mano
	ld e,a			;42a2
	ld d,000h		;42a3
	ld hl,0e431h		;42a5   ; 0xE431 + numero: las manos de prueba
	add hl,de			;42a8   ; una menos
	dec (hl)			;42a9
	ld a,(hl)			;42aa
	push af			;42ab
	ld a,(0e445h)		;42ac   ; la fila de donde salio la pieza
	ld h,a			;42af
	pop af			;42b0
	call cuantas_jugador		;42b1   ; y su numero
	call espera_soltar		;42b4   ; hasta que suelte
	jp coge_o_suelta		;42b7
L_42BA:
	ld a,(0e447h)		;42ba   ; la casilla de llegada
	call casilla_jugador		;42bd   ; que pieza del jugador hay ahi
	or a			;42c0   ; no hay pieza suya: es un destino
	jr z,L_42C7		;42c1
	cp 010h		;42c3   ; 1 a 15: pieza suya, la coge
	jr c,L_4259		;42c5
L_42C7:
	ld a,(0e71ah)		;42c7   ; la pieza que lleva la mano
	or a			;42ca
	jp z,L_422C		;42cb   ; no llevaba nada
	xor a			;42ce   ; de entrada, la jugada vale
	ld (0e45ah),a		;42cf   ; 1 = la jugada no vale
	call comprueba_jugada		;42d2   ; se puede hacer?
	ld a,(0e45ah)		;42d5   ; 1 = la jugada no vale
	or a			;42d8   ; no se puede mover asi
	jp nz,L_422C		;42d9
	xor a			;42dc
	ld (0e467h),a		;42dd   ; si promociona
	ld a,(0e442h)		;42e0   ; la columna de donde salio la pieza
	cp 00ah		;42e3   ; las que salen de la mano no promocionan
	jr z,L_4328		;42e5
	ld a,(0e445h)		;42e7   ; la fila de donde salio la pieza
	cp 004h		;42ea   ; sale de las tres filas de arriba?
	jr c,L_42F5		;42ec
	ld a,(0e444h)		;42ee   ; la fila donde esta la mano
	cp 004h		;42f1   ; o llega a ellas?
	jr nc,L_4328		;42f3
L_42F5:
	ld a,(0e448h)		;42f5   ; que pieza es
	call casilla_jugador		;42f8   ; que pieza del jugador hay ahi
	cp 004h		;42fb   ; el oro no promociona
	jr z,L_4328		;42fd
	cp 001h		;42ff   ; el rey tampoco
	jr z,L_4328		;4301
	cp 009h		;4303   ; ni la que ya lo esta
	jr nc,L_4328		;4305
	cp 006h		;4307   ; caballo, lanza o peon
	jr c,L_4312		;4309
	ld a,(0e444h)		;430b   ; la fila donde esta la mano
	cp 001h		;430e   ; en la primera fila no tendrian salida
	jr z,L_4323		;4310
L_4312:
	ld a,(hl)			;4312
	cp 006h		;4313   ; el caballo
	jr nz,L_431E		;4315
	ld a,(0e444h)		;4317   ; la fila donde esta la mano
	cp 002h		;431a   ; tampoco en la segunda
	jr z,L_4323		;431c
L_431E:
	call pregunta_promocion		;431e   ; las demas, que elija
	jr L_4328		;4321
L_4323:
	ld a,001h		;4323   ; obligatorio
	ld (0e467h),a		;4325   ; si promociona
L_4328:
	ld a,(0e447h)		;4328   ; se guarda la jugada por si pide deshacerla
	ld (0e46ah),a		;432b   ; para deshacer: a donde movio el jugador
	xor a			;432e
	ld (0e46bh),a		;432f   ; para deshacer: que se comio el jugador
	ld (0e46ch),a		;4332   ; para deshacer: que pieza solto el jugador
	ld a,(0e448h)		;4335   ; la casilla de salida (de 0xD5 a 0xDB, de la mano)
	cp 06dh		;4338   ; 0x6D o mas: sale de la mano
	jr c,L_4345		;433a
	xor a			;433c
	ld (0e46dh),a		;433d   ; para deshacer: de donde movio el jugador
	ld (0e46eh),a		;4340   ; para deshacer: que pieza movio el jugador
	jr L_4353		;4343
L_4345:
	ld a,(0e448h)		;4345   ; la casilla de salida (de 0xD5 a 0xDB, de la mano)
	ld (0e46dh),a		;4348   ; para deshacer: de donde movio el jugador
	call casilla_jugador		;434b   ; que pieza del jugador hay ahi
	ld (0e46eh),a		;434e   ; para deshacer: que pieza movio el jugador
	jr L_4399		;4351
L_4353:
	ld a,(0e445h)		;4353   ; la fila de donde salio la pieza
	sub 003h		;4356   ; el numero de clase
	call mano_jugador		;4358   ; cuantas tiene en la mano
	dec (hl)			;435b   ; la gasta
	ld a,(hl)			;435c
	push af			;435d
	ld a,(0e445h)		;435e   ; la fila de donde salio la pieza
	ld h,a			;4361
	pop af			;4362
	call cuantas_jugador		;4363   ; y pinta las que quedan
	ld a,(0e447h)		;4366   ; la casilla de llegada
	call casilla_jugador_ix		;4369   ; que pieza del jugador hay ahi
	ld a,(0e445h)		;436c   ; la fila de donde salio la pieza
	dec a			;436f
	ld (ix+000h),a		;4370   ; la pieza, en su casilla
	ld (0e46ch),a		;4373   ; para deshacer: que pieza solto el jugador
	ld a,(0e442h)		;4376   ; la columna de donde salio la pieza
	ld l,a			;4379
	ld a,(0e445h)		;437a   ; la fila de donde salio la pieza
	ld h,a			;437d
	ld a,(0e445h)		;437e   ; la fila de donde salio la pieza
	sub 003h		;4381
	call mano_jugador_iy		;4383   ; cuantas tiene en la mano
	or a			;4386
	jr nz,L_438C		;4387   ; si le queda alguna igual
	xor a			;4389
	jr L_4390		;438a
L_438C:
	ld a,(0e445h)		;438c   ; se sigue viendo en la mesa
	dec a			;438f
L_4390:
	ld (0e47bh),hl		;4390   ; fila y columna que se quedan vacias
	ld (0e47dh),a		;4393   ; lo que hay que pintar alli
	jp L_441F		;4396
L_4399:
	xor a			;4399
	ld (0e46fh),a		;439a   ; si se ha comido algo
	ld a,(0e447h)		;439d   ; la casilla de llegada
	call casilla_ordenador_ix		;43a0   ; que pieza del ordenador hay ahi
	cp 018h		;43a3   ; 18 o mas: era una promovida
	jr c,L_43AE		;43a5
	ld (0e46bh),a		;43a7   ; para deshacer: que se comio el jugador
	sub 018h		;43aa   ; vuelve a ser la pieza sin promocionar
	jr L_43B7		;43ac
L_43AE:
	cp 011h		;43ae   ; 11 a 17: una sin promocionar
	jr c,L_43CE		;43b0   ; menos de 11: la casilla estaba vacia
	ld (0e46bh),a		;43b2   ; para deshacer: que se comio el jugador
	sub 011h		;43b5   ; la clase, de 0 a 6
L_43B7:
	ld (0e471h),a		;43b7   ; que clase de pieza se ha comido
	call mano_jugador_iy		;43ba   ; cuantas tiene en la mano
	inc (iy+000h)		;43bd   ; una mas en la mano del jugador
	ld a,(iy+000h)		;43c0
	ld (0e479h),a		;43c3   ; cuantas hay ya en la mano
	xor a			;43c6
	ld (ix+000h),a		;43c7   ; y fuera del tablero del ordenador
	inc a			;43ca
	ld (0e46fh),a		;43cb   ; si se ha comido algo
L_43CE:
	ld a,(0e447h)		;43ce   ; la casilla de llegada
	call casilla_jugador_ix		;43d1   ; que pieza del jugador hay ahi
	ld a,(0e448h)		;43d4   ; la casilla de salida (de 0xD5 a 0xDB, de la mano)
	call casilla_jugador_iy		;43d7   ; la pieza que se mueve
	ld a,(0e467h)		;43da   ; si promociona
	or a			;43dd
	jr nz,L_43E5		;43de
	ld a,(iy+000h)		;43e0
	jr L_43EA		;43e3
L_43E5:
	ld a,(iy+000h)		;43e5
	add a,007h		;43e8   ; promovida es la misma con 7 mas
L_43EA:
	ld (ix+000h),a		;43ea
	xor a			;43ed
	ld (iy+000h),a		;43ee   ; la casilla de salida, vacia
	ld a,(0e442h)		;43f1   ; la columna de donde salio la pieza
	ld l,a			;43f4
	ld a,(0e445h)		;43f5   ; la fila de donde salio la pieza
	ld h,a			;43f8
	xor a			;43f9
	ld (0e47bh),hl		;43fa   ; fila y columna que se quedan vacias
	ld (0e47dh),a		;43fd   ; lo que hay que pintar alli
	ld a,(0e46fh)		;4400   ; si se ha comido algo
	cp 001h		;4403   ; si se ha comido algo
	jr nz,L_441F		;4405
	ld a,(0e471h)		;4407   ; que clase de pieza se ha comido
	add a,003h		;440a
	ld h,a			;440c
	ld a,(0e479h)		;440d   ; cuantas hay ya en la mano
	call cuantas_jugador		;4410   ; el numero de las que tiene
	ld l,00ah		;4413   ; columna 10: la mesa del jugador
	ld a,(0e471h)		;4415   ; que clase de pieza se ha comido
	inc a			;4418
	inc a			;4419
	ld h,a			;441a
	inc h			;441b
	call pinta_pieza		;441c   ; y la pieza, en su sitio de la mesa
L_441F:
	ld a,(0e441h)		;441f   ; la columna donde esta la mano
	ld l,a			;4422
	ld a,(0e444h)		;4423   ; la fila donde esta la mano
	ld h,a			;4426
	ld a,(ix+000h)		;4427
	ld (0e47eh),hl		;442a   ; fila y columna de llegada
	ld (0e480h),a		;442d   ; la pieza que hay que pintar
	ld a,(0e447h)		;4430   ; la casilla de llegada
	call casilla_jugador_ix		;4433   ; que pieza del jugador hay ahi
	cp 001h		;4436   ; si es el rey
	jr nz,L_4440		;4438
	ld a,(0e447h)		;443a   ; la casilla de llegada
	ld (0e10ah),a		;443d   ; donde esta ahora
L_4440:
	call golpe_de_pieza		;4440   ; suena la pieza
	ld a,(0e47dh)		;4443   ; lo que hay que pintar alli
	ld hl,(0e47bh)		;4446   ; fila y columna que se quedan vacias
	call pinta_pieza		;4449   ; borra de donde sale
	ld a,(0e480h)		;444c   ; la pieza que hay que pintar
	ld hl,(0e47eh)		;444f   ; fila y columna de llegada
	call pinta_pieza		;4452   ; y la pinta donde llega
	ld hl,(0e477h)		;4455   ; una jugada mas
	inc hl			;4458
	ld (0e477h),hl		;4459   ; el numero de jugada que se ensenia
	call pinta_contador		;445c   ; el numero de jugada
	ld ix,(0d002h)		;445f   ; donde acaba la lista de jugadas
	ld a,(0e448h)		;4463   ; la casilla de salida (de 0xD5 a 0xDB, de la mano)
	ld (ix+000h),a		;4466   ; a la lista: de donde
	ld a,(0e447h)		;4469   ; la casilla de llegada
	ld (ix+001h),a		;446c   ; a donde
	ld a,(0e467h)		;446f   ; si promociona
	ld (ix+002h),a		;4472   ; y si promociona
	inc ix		;4475   ; tres bytes por jugada
	inc ix		;4477
	inc ix		;4479
	ld (0d002h),ix		;447b   ; donde acaba la lista de jugadas
	ld a,(0e730h)		;447f   ; en la repeticion
	cp 002h		;4482
	jr nz,L_44AB		;4484
	ld a,00ah		;4486
	call espera		;4488   ; un rato para verla
	ld hl,(0d002h)		;448b   ; donde acaba la lista de jugadas
	ld a,(0e734h)		;448e   ; era la ultima?
	cp l			;4491
	jr nz,L_44AB		;4492
	ld a,(0e735h)		;4494   ; donde acaba lo grabado, la mitad alta
	cp h			;4497
	jr nz,L_44AB		;4498
	xor a			;449a   ; pues se acaba la repeticion y se sigue jugando desde aqui
	ld (0e730h),a		;449b   ; 0, partida; 1, demostracion; 2, repeticion
	ld ix,058a6h		;449e   ; borra el rotulo
	ld hl,01608h		;44a2
	ld bc,0020bh		;44a5
	call pinta_mapa		;44a8   ; y lo pinta
L_44AB:
	ld a,0d1h		;44ab   ; la mano, fuera
	ld hl,03b00h		;44ad
	call 0004dh		;44b0   ; BIOS WRTVRM - Writes data in VRAM
	ld a,0d1h		;44b3
	ld hl,03b04h		;44b5
	call 0004dh		;44b8   ; BIOS WRTVRM - Writes data in VRAM
	ld a,0d1h		;44bb
	ld hl,03b08h		;44bd
	call 0004dh		;44c0   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0e469h)		;44c3   ; jugadas hechas entre los dos (hasta 100)
	cp 064h		;44c6   ; la cuenta se queda en 100
	jp nc,L_44CF		;44c8
	inc a			;44cb
	ld (0e469h),a		;44cc   ; jugadas hechas entre los dos (hasta 100)
L_44CF:
	cp 033h		;44cf   ; con 51 jugadas
	jr c,L_44DC		;44d1
	ld hl,0e126h		;44d3   ; la fase: 0, apertura
	ld a,(hl)			;44d6
	cp 002h		;44d7   ; la fase sube, sin pasar de 2
	jr nc,L_44DC		;44d9
	inc (hl)			;44db
L_44DC:
	ld a,(0e469h)		;44dc   ; jugadas hechas entre los dos (hasta 100)
	cp 047h		;44df   ; con 71 jugadas
	jr c,turno_ordenador		;44e1
	ld a,003h		;44e3   ; la fase 3: solo cuenta que no es 0
	ld (0e126h),a		;44e5   ; la fase: 0, apertura

; ----------------------------------------------------------------------
; ===== EL TURNO DEL ORDENADOR =====
; ----------------------------------------------------------------------
turno_ordenador:		; Le toca al ordenador
	ld hl,01680h		;44e8   ; borra el rotulo del jaque
	xor a			;44eb
	ld bc,00030h		;44ec
	call 00056h		;44ef   ; BIOS FILVRM - Fills VRAM with value
	ld hl,01780h		;44f2
	xor a			;44f5
	ld bc,00030h		;44f6
	call 00056h		;44f9   ; BIOS FILVRM - Fills VRAM with value
	xor a			;44fc
	ld (0e4bfh),a		;44fd   ; todavia no hay mate
	ld a,(0e730h)		;4500   ; 0, partida; 1, demostracion; 2, repeticion
	cp 002h		;4503   ; en la repeticion no piensa: juega lo grabado
	jp z,L_45CC		;4505
	ld hl,01003h		;4508   ; tres letras de 16 lineas
	ld (0e4f7h),hl		;450b   ; ancho y alto del dibujo
	ld hl,01640h		;450e   ; donde
	ld de,0867eh		;4511   ; el rotulo "COM" (0x867E)
	ld a,071h		;4514   ; en azul claro
	call pinta_letras		;4516   ; las letras
	di			;4519   ; sin interrupciones: mientras piensa no hay sonido ni cuenta de cuadros
	call copia_a_pruebas		;451a   ; tablero de pruebas = tablero de verdad
	call borra_ataques		;451d   ; los mapas de ataques, desde cero
	call ataques_del_jugador		;4520   ; a donde llega el jugador
	call ataques_del_ordenador		;4523   ; a donde llega el ordenador
	call copia_de_pruebas		;4526   ; tablero de verdad = tablero de pruebas
	call piensa		;4529   ; busca la mejor jugada
	ei			;452c
	ld a,(0e126h)		;452d   ; la fase: 0, apertura
	or a			;4530   ; solo en la apertura
	jr nz,L_4578		;4531
	ld a,(0e469h)		;4533   ; jugadas hechas entre los dos (hasta 100)
	cp 007h		;4536   ; en las siete primeras jugadas
	jp nc,L_455C		;4538
	ld a,(0e447h)		;453b   ; la casilla de llegada
	cp 03dh		;453e   ; el jugador ha movido a 0x3D (4e)
	jp z,L_4625		;4540
	cp 047h		;4543   ; a 0x47 (5f)
	jp z,L_4625		;4545
	cp 01eh		;4548   ; o a 0x1E (2b, donde estaba el alfil): responde de memoria sin mirar nada
	jp z,L_4625		;454a
	ld a,(0e466h)		;454d   ; el libro de aperturas (0x63, se acabo)
	cp 00ah		;4550   ; con el libro 10
	jr nz,L_455C		;4552
	ld a,(0e447h)		;4554   ; la casilla de llegada
	cp 045h		;4557   ; tambien si mueve a 0x45 (7f)
	jp z,L_4625		;4559
L_455C:
	ld a,(0e447h)		;455c   ; la casilla de llegada
	cp 034h		;455f   ; un movimiento a 0x34 (2d)
	jr nz,L_4578		;4561
	ld a,(0e448h)		;4563   ; la casilla de salida (de 0xD5 a 0xDB, de la mano)
	cp 060h		;4566   ; desde 0x60 (2h): la torre ha subido por su columna
	jr nz,L_4578		;4568
	ld a,(0e466h)		;456a   ; el libro de aperturas (0x63, se acabo)
	cp 009h		;456d   ; con el libro 9
	jr nz,L_4578		;456f
	ld a,(0e126h)		;4571   ; la fase: 0, apertura
	or a			;4574
	jp z,L_4625		;4575   ; respuesta de memoria
L_4578:
	ld a,(0e110h)		;4578   ; lo primero, lo que ya podia comerse antes de mover
	cp 01fh		;457b   ; 0x28, el rey: el jugador lo ha dejado en jaque y pierde
	jp nc,fin_perdido		;457d
	ld a,(0e118h)		;4580   ; el peligro que deja la mejor jugada
	cp 01fh		;4583   ; el rey propio: no tiene salida y pierde
	jp nc,fin_ganado		;4585
	ld a,(0e126h)		;4588   ; la fase: 0, apertura
	or a			;458b
	jr nz,L_45AC		;458c
	ld a,(0e110h)		;458e   ; hay algo en juego?
	ld hl,0e112h		;4591   ; el peligro que ya habia antes de mover
	or (hl)			;4594   ; el peligro de antes
	ld hl,0e11ah		;4595   ; la captura de la mejor
	or (hl)			;4598   ; o la captura
	jr nz,L_459D		;4599
	jr L_45A1		;459b
L_459D:
	ld hl,0e470h		;459d   ; una jugada con contacto
	inc (hl)			;45a0
L_45A1:
	ld a,(0e470h)		;45a1   ; jugadas con contacto; a la quinta se acaba la apertura
	cp 005h		;45a4   ; cinco
	jr c,L_45AC		;45a6
	ld hl,0e126h		;45a8   ; y se acabo la apertura
	inc (hl)			;45ab
L_45AC:
	ld a,(0e110h)		;45ac   ; amenaza
	ld hl,0e112h		;45af   ; el peligro que ya habia antes de mover
	or (hl)			;45b2   ; o peligro
	ld hl,0e11ah		;45b3   ; la captura de la mejor
	or (hl)			;45b6   ; o captura
	ld hl,0e126h		;45b7   ; la fase: 0, apertura
	or (hl)			;45ba   ; o ya no es la apertura
	jr nz,L_45DF		;45bb   ; juega lo que ha pensado
	ld a,(0e14ch)		;45bd   ; si no hay nada en juego
	ld hl,0e116h		;45c0   ; la amenaza de la mejor
	cp (hl)			;45c3   ; la suma de amenazas igual que la mayor
	jr z,L_4625		;45c4   ; de memoria
	cp 008h		;45c6   ; si amenaza 8 o mas en total
	jr nc,L_45DF		;45c8   ; tambien lo que ha pensado
	jr L_4625		;45ca
L_45CC:
	ld hl,(0d002h)		;45cc   ; la jugada grabada: de donde
	ld a,(hl)			;45cf
	ld (0e115h),a		;45d0   ; de donde sale la mejor
	inc hl			;45d3   ; a donde
	ld a,(hl)			;45d4
	ld (0e114h),a		;45d5   ; la mejor jugada hasta ahora
	inc hl			;45d8   ; y si promociona
	ld a,(hl)			;45d9
	ld (0e11ch),a		;45da   ; si la mejor promociona
	jr L_45DF		;45dd
L_45DF:
	ld a,(0e11ch)		;45df   ; la jugada elegida pasa a donde se ejecuta
	ld (0e468h),a		;45e2   ; si promociona
	ld a,(0e114h)		;45e5   ; la mejor jugada hasta ahora
	ld (0e461h),a		;45e8   ; a donde mueve el ordenador
	ld a,(0e115h)		;45eb   ; de donde sale la mejor
	ld (0e462h),a		;45ee   ; de donde mueve el ordenador
	ld a,(0e461h)		;45f1   ; a donde mueve el ordenador
	call columna_y_fila		;45f4   ; columna y fila de llegada
	ld a,l			;45f7
	ld (0e45bh),a		;45f8   ; columna de llegada
	ld a,h			;45fb
	ld (0e45eh),a		;45fc   ; fila de llegada
	ld a,(0e462h)		;45ff   ; de donde mueve el ordenador
	cp 0c8h		;4602   ; 0xC8 y mas: sale de la mano
	jr c,L_4615		;4604
	ld a,0ffh		;4606   ; columna 255
	ld (0e45ch),a		;4608   ; columna de salida (0xFF, de la mano)
	ld a,(0e462h)		;460b   ; de donde mueve el ordenador
	sub 0c8h		;460e   ; la clase, al reves: 1 el peon, 7 la torre
	ld (0e45fh),a		;4610   ; fila de salida, o que pieza de la mano
	jr L_463B		;4613
L_4615:
	ld a,(0e462h)		;4615   ; de donde mueve el ordenador
	call columna_y_fila		;4618   ; columna y fila de salida
	ld a,l			;461b
	ld (0e45ch),a		;461c   ; columna de salida (0xFF, de la mano)
	ld a,h			;461f
	ld (0e45fh),a		;4620   ; fila de salida, o que pieza de la mano
	jr L_463B		;4623
L_4625:
	ld a,(0e126h)		;4625   ; la fase: 0, apertura
	or a			;4628
	call z,juega_de_libro		;4629   ; solo si sigue en la apertura
	ld a,(0e466h)		;462c   ; el libro de aperturas (0x63, se acabo)
	cp 063h		;462f   ; se acabo el libro
	jr nz,L_463B		;4631
	ld a,001h		;4633   ; pues se acabo la apertura
	ld (0e126h),a		;4635   ; la fase: 0, apertura
	jp L_455C		;4638   ; y a decidir otra vez
L_463B:
	call copia_a_pruebas		;463b   ; desde aqui, la jugada de verdad
	ld a,(0e461h)		;463e   ; a donde mueve el ordenador
	ld (0e472h),a		;4641   ; para deshacer: a donde movio el ordenador
	xor a			;4644
	ld (0e473h),a		;4645   ; para deshacer: que se comio el ordenador
	ld (0e474h),a		;4648   ; para deshacer: que pieza solto el ordenador
	ld a,(0e462h)		;464b   ; de donde mueve el ordenador
	cp 06dh		;464e   ; de la mano o del tablero?
	jr c,L_465B		;4650
	xor a			;4652
	ld (0e475h),a		;4653   ; para deshacer: de donde movio el ordenador
	ld (0e476h),a		;4656   ; para deshacer: que pieza movio el ordenador
	jr L_4667		;4659
L_465B:
	ld a,(0e462h)		;465b   ; de donde mueve el ordenador
	ld (0e475h),a		;465e   ; para deshacer: de donde movio el ordenador
	call casilla_ordenador		;4661   ; que pieza del ordenador hay ahi
	ld (0e476h),a		;4664   ; para deshacer: que pieza movio el ordenador
L_4667:
	ld a,(0e45ch)		;4667   ; columna de salida (0xFF, de la mano)
	cp 0ffh		;466a   ; de la mano?
	jr nz,L_46C7		;466c
	ld a,007h		;466e   ; clase = 7 menos la de 0xE45F
	ld hl,0e45fh		;4670   ; fila de salida, o que pieza de la mano
	sub (hl)			;4673
	call mano_ordenador		;4674   ; cuantas tiene en la mano el ordenador
	dec (hl)			;4677   ; la gasta
	push hl			;4678
	ld a,(hl)			;4679
	push af			;467a
	ld a,(0e45fh)		;467b   ; fila de salida, o que pieza de la mano
	ld h,a			;467e
	pop af			;467f
	call cuantas_ordenador		;4680   ; y pinta las que quedan
	pop hl			;4683
	ld a,(0e461h)		;4684   ; a donde mueve el ordenador
	call casilla_ordenador_ix		;4687   ; que pieza del ordenador hay ahi
	ld a,018h		;468a   ; 0x18 menos la clase: el numero de la pieza
	ld iy,0e45fh		;468c   ; fila de salida, o que pieza de la mano
	sub (iy+000h)		;4690
	ld (ix+000h),a		;4693   ; la pieza, en su casilla
	ld a,(hl)			;4696
	or a			;4697   ; le queda alguna igual?
	ld l,0ffh		;4698
	ld a,(0e45fh)		;469a   ; fila de salida, o que pieza de la mano
	ld h,a			;469d
	jr nz,L_46AB		;469e
	ld a,(0e45fh)		;46a0   ; fila de salida, o que pieza de la mano
	neg		;46a3   ; la que se sigue viendo en la mesa
	add a,018h		;46a5
	ld c,a			;46a7
	xor a			;46a8
	jr L_46B4		;46a9
L_46AB:
	ld c,000h		;46ab
	ld a,(0e45fh)		;46ad   ; fila de salida, o que pieza de la mano
	neg		;46b0
	add a,018h		;46b2
L_46B4:
	ld (0e481h),hl		;46b4   ; fila y columna de donde sale
	ld (0e483h),a		;46b7   ; lo que queda alli
	ld a,c			;46ba
	ld (0e487h),a		;46bb   ; la pieza como estaba
	ld a,(ix+000h)		;46be
	ld (0e474h),a		;46c1   ; para deshacer: que pieza solto el ordenador
	jp L_475D		;46c4
L_46C7:
	xor a			;46c7
	ld (0e46fh),a		;46c8   ; si se ha comido algo
	ld a,(0e461h)		;46cb   ; a donde mueve el ordenador
	call casilla_jugador_ix		;46ce   ; que pieza del jugador hay ahi
	cp 009h		;46d1   ; 9 o mas: era una promovida
	jr c,L_46DC		;46d3
	ld (0e473h),a		;46d5   ; para deshacer: que se comio el ordenador
	sub 009h		;46d8   ; vuelve a ser la pieza sin promocionar
	jr L_46E5		;46da
L_46DC:
	cp 002h		;46dc   ; 2 a 8: una sin promocionar
	jr c,L_46FC		;46de   ; menos: la casilla estaba vacia
	ld (0e473h),a		;46e0   ; para deshacer: que se comio el ordenador
	sub 002h		;46e3   ; la clase, de 0 a 6
L_46E5:
	ld (0e471h),a		;46e5   ; que clase de pieza se ha comido
	call mano_ordenador_iy		;46e8   ; cuantas tiene en la mano el ordenador
	inc (iy+000h)		;46eb   ; una mas en la mano del ordenador
	ld a,(iy+000h)		;46ee
	ld (0e479h),a		;46f1   ; cuantas hay ya en la mano
	xor a			;46f4
	ld (ix+000h),a		;46f5   ; y fuera del tablero del jugador
	inc a			;46f8
	ld (0e46fh),a		;46f9   ; si se ha comido algo
L_46FC:
	ld a,(0e461h)		;46fc   ; a donde mueve el ordenador
	call casilla_ordenador_ix		;46ff   ; que pieza del ordenador hay ahi
	ld a,(0e462h)		;4702   ; de donde mueve el ordenador
	call casilla_ordenador_iy		;4705   ; la pieza que se mueve
	ld a,(0e468h)		;4708   ; si promociona
	or a			;470b
	jr nz,L_4713		;470c
	ld a,(iy+000h)		;470e
	jr L_4718		;4711
L_4713:
	ld a,(iy+000h)		;4713
	add a,007h		;4716   ; promovida es la misma con 7 mas
L_4718:
	ld (ix+000h),a		;4718
	ld a,(0e45ch)		;471b   ; columna de salida (0xFF, de la mano)
	ld l,a			;471e
	ld a,(0e45fh)		;471f   ; fila de salida, o que pieza de la mano
	ld h,a			;4722
	ld (0e481h),hl		;4723   ; fila y columna de donde sale
	ld a,(iy+000h)		;4726
	ld (0e487h),a		;4729   ; la pieza como estaba
	xor a			;472c
	ld (0e483h),a		;472d   ; lo que queda alli
	ld (iy+000h),a		;4730   ; la casilla de salida, vacia
	ld a,(0e46fh)		;4733   ; si se ha comido algo
	cp 001h		;4736   ; si se ha comido algo
	jr nz,L_475D		;4738
	ld a,(0e471h)		;473a   ; que clase de pieza se ha comido
	neg		;473d
	add a,007h		;473f
	ld h,a			;4741
	ld a,(0e479h)		;4742   ; cuantas hay ya en la mano
	call cuantas_ordenador		;4745   ; el numero de las que tiene
	ld a,0ffh		;4748   ; columna 255: la mesa del ordenador
	ld l,a			;474a
	ld a,007h		;474b
	ld iy,0e471h		;474d   ; que clase de pieza se ha comido
	sub (iy+000h)		;4751
	ld h,a			;4754
	ld a,(0e471h)		;4755   ; que clase de pieza se ha comido
	add a,011h		;4758
	call pinta_pieza		;475a   ; y la pieza, en su sitio de la mesa
L_475D:
	ld a,(0e45bh)		;475d   ; columna de llegada
	ld l,a			;4760
	ld a,(0e45eh)		;4761   ; fila de llegada
	ld h,a			;4764
	ld a,(ix+000h)		;4765
	ld (0e484h),hl		;4768   ; fila y columna de llegada
	ld (0e486h),a		;476b   ; la pieza como queda
	ld a,(ix+000h)		;476e
	cp 010h		;4771   ; si es el rey
	jr nz,L_477B		;4773
	ld a,(0e461h)		;4775   ; a donde mueve el ordenador
	ld (0e10bh),a		;4778   ; donde esta ahora
L_477B:
	ld a,(0e469h)		;477b   ; jugadas hechas entre los dos (hasta 100)
	cp 064h		;477e   ; la cuenta se queda en 100
	jp nc,L_4787		;4780
	inc a			;4783
	ld (0e469h),a		;4784   ; jugadas hechas entre los dos (hasta 100)
L_4787:
	ld hl,(0e477h)		;4787   ; el numero de jugada que se ensenia
	inc hl			;478a
	ld (0e477h),hl		;478b   ; el numero de jugada que se ensenia
	ld ix,(0d002h)		;478e   ; donde acaba la lista de jugadas
	ld a,(0e462h)		;4792   ; de donde mueve el ordenador
	ld (ix+000h),a		;4795   ; a la lista: de donde
	ld a,(0e461h)		;4798   ; a donde mueve el ordenador
	ld (ix+001h),a		;479b   ; a donde
	ld a,(0e468h)		;479e   ; si promociona
	ld (ix+002h),a		;47a1   ; y si promociona
	inc ix		;47a4   ; tres bytes por jugada
	inc ix		;47a6
	inc ix		;47a8
	ld (0d002h),ix		;47aa   ; donde acaba la lista de jugadas
	call anima_ordenador		;47ae   ; la ensenia parpadeando
	di			;47b1   ; otra vez los ataques, con la jugada hecha
	call copia_a_pruebas		;47b2   ; tablero de pruebas = tablero de verdad
	call borra_ataques		;47b5   ; mapas de ataques, a cero
	call ataques_del_jugador		;47b8   ; a donde llega el jugador
	call ataques_del_ordenador		;47bb   ; a donde llega el ordenador
	call evalua		;47be   ; mide amenazas y peligros
	ei			;47c1
	ld a,(0e102h)		;47c2   ; AMENAZA: la pieza mas cara que puede comer despues
	cp 01fh		;47c5   ; si no amenaza al rey, le toca al jugador
	jp c,turno_jugador		;47c7
	ld a,(0e4bfh)		;47ca   ; 1 = es mate
	or a			;47cd   ; y si es mate, se acabo
	jp nz,fin_perdido		;47ce
	call sonido_jaque		;47d1   ; suena el aviso
	ld hl,01004h		;47d4   ; cuatro letras de 16 lineas
	ld (0e4f7h),hl		;47d7   ; ancho y alto del dibujo
	ld hl,01680h		;47da   ; donde
	ld de,0911eh		;47dd   ; el rotulo del jaque (0x911E)
	ld a,021h		;47e0   ; en verde
	call pinta_letras		;47e2   ; las letras
	jp turno_jugador		;47e5   ; le toca al jugador
resto_sonido:		; Nadie salta aqui: suena la melodia de 0x7618 y vuelve a la presentacion
	call resto_sonido_baja		;47e8   ; la melodia que no suena nunca
	jp presentacion_otra_vez		;47eb
devuelve_pieza:		; Si hay una pieza cogida, la mano la lleva a su sitio
	call lleva_la_mano		;47ee   ; la mano va hasta alli
	ld a,(0e442h)		;47f1   ; la columna de donde salio la pieza
	cp 00ah		;47f4   ; venia de la mesa?
	jr z,L_47FD		;47f6
L_47F8:
	xor a			;47f8
	ld (0e71ah),a		;47f9   ; la pieza que lleva la mano
	ret			;47fc
L_47FD:
	ld a,(0e71ah)		;47fd   ; la pieza que lleva la mano
	or a			;4800   ; y llevaba algo?
	jr z,L_47F8		;4801
	ld a,(0e445h)		;4803   ; la fila de donde salio la pieza
	ld e,a			;4806
	ld d,000h		;4807
	ld hl,0e430h		;4809
	add hl,de			;480c   ; una mas
	inc (hl)			;480d
	ld a,(hl)			;480e
	push af			;480f
	ld a,(0e445h)		;4810   ; la fila de donde salio la pieza
	ld h,a			;4813
	pop af			;4814
	call cuantas_jugador		;4815   ; y su numero
	jr L_47F8		;4818

; ----------------------------------------------------------------------
; ===== DESHACER =====
; ----------------------------------------------------------------------
deshacer:		; F1: quita las dos ultimas jugadas, la del ordenador y la del jugador
	call sonido_deshacer		;481a   ; el sonido de deshacer
	ld a,(0e71ah)		;481d   ; la pieza que lleva la mano
	or a			;4820   ; si llevaba una pieza cogida
	call nz,devuelve_pieza		;4821   ; suelta la pieza que tenia cogida
	ld a,(0e46ah)		;4824   ; para deshacer: a donde movio el jugador
	or a			;4827
	jp z,L_4A3D		;4828   ; no hay nada que deshacer: solo se puede una vez
	ld a,(0e475h)		;482b   ; para deshacer: de donde movio el ordenador
	call casilla_ordenador_ix		;482e   ; que pieza del ordenador hay ahi
	ld a,(0e472h)		;4831   ; primero, la del ordenador
	call casilla_ordenador_iy		;4834   ; que pieza del ordenador hay ahi
	xor a			;4837
	ld (iy+000h),a		;4838
	ld a,(0e473h)		;483b   ; para deshacer: que se comio el ordenador
	or a			;483e   ; se habia comido algo?
	jr nz,L_486C		;483f
	ld a,(0e474h)		;4841   ; para deshacer: que pieza solto el ordenador
	or a			;4844   ; o era de la mano?
	jp nz,L_48D1		;4845
	ld a,(0e476h)		;4848   ; ni una cosa ni otra: la pieza, donde estaba
	ld (ix+000h),a		;484b
	call copia_a_pruebas		;484e   ; tablero de pruebas = tablero de verdad
	ld a,(0e472h)		;4851   ; para deshacer: a donde movio el ordenador
	call columna_y_fila		;4854   ; saca su columna (L) y su fila (H)
	ld a,(iy+000h)		;4857
	call pinta_pieza		;485a   ; la pinta
	ld a,(0e475h)		;485d   ; para deshacer: de donde movio el ordenador
	call columna_y_fila		;4860   ; saca su columna (L) y su fila (H)
	ld a,(ix+000h)		;4863
	call pinta_pieza		;4866   ; la pinta
	jp L_4903		;4869
L_486C:
	ld a,(0e476h)		;486c   ; la pieza, donde estaba
	ld (ix+000h),a		;486f
	ld a,(0e472h)		;4872   ; para deshacer: a donde movio el ordenador
	call casilla_jugador		;4875   ; que pieza del jugador hay ahi
	ld a,(0e473h)		;4878   ; para deshacer: que se comio el ordenador
	ld (hl),a			;487b   ; la comida vuelve a su casilla
	cp 009h		;487c   ; era una promovida?
	jr c,L_4882		;487e
	sub 007h		;4880   ; su clase sin promocionar
L_4882:
	ld (0e47ah),a		;4882   ; que clase de pieza era
	sub 002h		;4885
	call mano_ordenador		;4887   ; cuantas tiene en la mano el ordenador
	dec (hl)			;488a   ; el ordenador la pierde
	push hl			;488b
	call copia_a_pruebas		;488c   ; tablero de pruebas = tablero de verdad
	pop hl			;488f
	ld a,(hl)			;4890
	push af			;4891
	ld a,(0e47ah)		;4892   ; que clase de pieza era
	neg		;4895
	add a,009h		;4897
	ld h,a			;4899
	pop af			;489a
	push af			;489b
	push hl			;489c
	call cuantas_ordenador		;489d   ; pinta las que quedan
	pop hl			;48a0
	ld l,0ffh		;48a1
	pop af			;48a3
	or a			;48a4   ; si no queda ninguna, borra la pieza de la mesa
	jr z,L_48AE		;48a5
	ld a,(0e47ah)		;48a7   ; que clase de pieza era
	add a,00fh		;48aa
	jr L_48AF		;48ac
L_48AE:
	xor a			;48ae
L_48AF:
	call pinta_pieza		;48af   ; la pinta
	ld a,(0e472h)		;48b2   ; para deshacer: a donde movio el ordenador
	call columna_y_fila		;48b5   ; saca su columna (L) y su fila (H)
	push hl			;48b8
	ld a,(0e472h)		;48b9   ; para deshacer: a donde movio el ordenador
	call casilla_jugador		;48bc   ; que pieza del jugador hay ahi
	pop hl			;48bf
	call pinta_pieza		;48c0   ; la pinta
	ld a,(0e475h)		;48c3   ; para deshacer: de donde movio el ordenador
	call columna_y_fila		;48c6   ; saca su columna (L) y su fila (H)
	ld a,(ix+000h)		;48c9
	call pinta_pieza		;48cc   ; la pinta
	jr L_4903		;48cf
L_48D1:
	ld a,(0e474h)		;48d1   ; para deshacer: que pieza solto el ordenador
	sub 011h		;48d4   ; su clase
	call mano_ordenador		;48d6   ; cuantas tiene en la mano el ordenador
	inc (hl)			;48d9   ; vuelve a la mano del ordenador
	push hl			;48da
	call copia_a_pruebas		;48db   ; tablero de pruebas = tablero de verdad
	pop hl			;48de
	ld a,(hl)			;48df
	push af			;48e0
	ld a,(0e474h)		;48e1   ; para deshacer: que pieza solto el ordenador
	neg		;48e4
	add a,018h		;48e6
	ld h,a			;48e8
	pop af			;48e9
	push hl			;48ea
	call cuantas_ordenador		;48eb   ; y el numero de las que quedan
	pop hl			;48ee
	ld l,0ffh		;48ef
	ld a,(0e474h)		;48f1   ; para deshacer: que pieza solto el ordenador
	call pinta_pieza		;48f4   ; la pinta
	ld a,(0e472h)		;48f7   ; para deshacer: a donde movio el ordenador
	call columna_y_fila		;48fa   ; saca su columna (L) y su fila (H)
	ld a,(iy+000h)		;48fd
	call pinta_pieza		;4900   ; la pinta
L_4903:
	ld a,(0e46ah)		;4903   ; ahora la del jugador
	call casilla_jugador_ix		;4906   ; que pieza del jugador hay ahi
	ld a,(0e46dh)		;4909   ; para deshacer: de donde movio el jugador
	call casilla_jugador_iy		;490c   ; que pieza del jugador hay ahi
	xor a			;490f
	ld (ix+000h),a		;4910   ; la casilla a la que fue, vacia
	ld a,(0e46bh)		;4913   ; para deshacer: que se comio el jugador
	or a			;4916   ; se habia comido algo?
	jr nz,L_4944		;4917
	ld a,(0e46ch)		;4919   ; para deshacer: que pieza solto el jugador
	or a			;491c   ; o era de la mano?
	jp nz,L_49A9		;491d
	ld a,(0e46eh)		;4920   ; para deshacer: que pieza movio el jugador
	ld (iy+000h),a		;4923   ; la pieza, donde estaba
	call copia_a_pruebas		;4926   ; tablero de pruebas = tablero de verdad
	ld a,(0e46ah)		;4929   ; para deshacer: a donde movio el jugador
	call columna_y_fila		;492c   ; saca su columna (L) y su fila (H)
	ld a,(ix+000h)		;492f
	call pinta_pieza		;4932   ; la pinta
	ld a,(0e46dh)		;4935   ; para deshacer: de donde movio el jugador
	call columna_y_fila		;4938   ; saca su columna (L) y su fila (H)
	ld a,(iy+000h)		;493b
	call pinta_pieza		;493e   ; la pinta
	jp L_49D8		;4941
L_4944:
	ld a,(0e46eh)		;4944   ; para deshacer: que pieza movio el jugador
	ld (iy+000h),a		;4947
	ld a,(0e46ah)		;494a   ; para deshacer: a donde movio el jugador
	call casilla_ordenador		;494d   ; que pieza del ordenador hay ahi
	ld a,(0e46bh)		;4950   ; para deshacer: que se comio el jugador
	ld (hl),a			;4953   ; la comida vuelve a su casilla
	ld a,(0e46bh)		;4954   ; para deshacer: que se comio el jugador
	sub 00fh		;4957   ; sin los 15 de las piezas del ordenador
	cp 009h		;4959   ; era una promovida?
	jr c,L_495F		;495b
	sub 007h		;495d   ; su clase sin promocionar
L_495F:
	ld (0e47ah),a		;495f   ; que clase de pieza era
	sub 002h		;4962
	call mano_jugador		;4964   ; cuantas tiene en la mano
	dec (hl)			;4967   ; el jugador la pierde
	push hl			;4968
	call copia_a_pruebas		;4969   ; tablero de pruebas = tablero de verdad
	pop hl			;496c
	ld a,(hl)			;496d
	push af			;496e
	ld a,(0e47ah)		;496f   ; que clase de pieza era
	inc a			;4972
	ld h,a			;4973
	pop af			;4974
	push af			;4975
	push hl			;4976
	call cuantas_jugador		;4977   ; pinta las que quedan
	pop hl			;497a
	ld l,00ah		;497b
	pop af			;497d
	or a			;497e   ; si no queda ninguna, borra la pieza de la mesa
	jr z,L_4986		;497f
	ld a,(0e47ah)		;4981   ; que clase de pieza era
	jr L_4987		;4984
L_4986:
	xor a			;4986
L_4987:
	call pinta_pieza		;4987   ; la pinta
	ld a,(0e46ah)		;498a   ; para deshacer: a donde movio el jugador
	call columna_y_fila		;498d   ; saca su columna (L) y su fila (H)
	push hl			;4990
	ld a,(0e46ah)		;4991   ; para deshacer: a donde movio el jugador
	call casilla_ordenador		;4994   ; que pieza del ordenador hay ahi
	pop hl			;4997
	call pinta_pieza		;4998   ; la pinta
	ld a,(0e46dh)		;499b   ; para deshacer: de donde movio el jugador
	call columna_y_fila		;499e   ; saca su columna (L) y su fila (H)
	ld a,(iy+000h)		;49a1
	call pinta_pieza		;49a4   ; la pinta
	jr L_49D8		;49a7
L_49A9:
	ld a,(0e46ch)		;49a9   ; para deshacer: que pieza solto el jugador
	sub 002h		;49ac   ; su clase
	call mano_jugador		;49ae   ; cuantas tiene en la mano
	inc (hl)			;49b1   ; vuelve a la mano del jugador
	push hl			;49b2
	call copia_a_pruebas		;49b3   ; tablero de pruebas = tablero de verdad
	pop hl			;49b6
	ld a,(hl)			;49b7
	push af			;49b8
	ld a,(0e46ch)		;49b9   ; para deshacer: que pieza solto el jugador
	inc a			;49bc
	ld h,a			;49bd
	pop af			;49be
	push hl			;49bf
	call cuantas_jugador		;49c0   ; y el numero de las que quedan
	pop hl			;49c3
	ld l,00ah		;49c4
	ld a,(0e46ch)		;49c6   ; para deshacer: que pieza solto el jugador
	call pinta_pieza		;49c9   ; la pinta
	ld a,(0e46ah)		;49cc   ; para deshacer: a donde movio el jugador
	call columna_y_fila		;49cf   ; saca su columna (L) y su fila (H)
	ld a,(ix+000h)		;49d2
	call pinta_pieza		;49d5   ; la pinta
L_49D8:
	ld a,(0e46eh)		;49d8   ; para deshacer: que pieza movio el jugador
	cp 001h		;49db   ; si lo que movio era el rey
	jr nz,L_49E5		;49dd
	ld a,(0e46dh)		;49df   ; para deshacer: de donde movio el jugador
	ld (0e10ah),a		;49e2   ; vuelve a estar aqui
L_49E5:
	ld a,(0e476h)		;49e5   ; para deshacer: que pieza movio el ordenador
	cp 010h		;49e8   ; y si era el del ordenador
	jr nz,L_49F2		;49ea
	ld a,(0e475h)		;49ec   ; para deshacer: de donde movio el ordenador
	ld (0e10bh),a		;49ef   ; tambien
L_49F2:
	ld hl,0e469h		;49f2   ; dos jugadas menos
	dec (hl)			;49f5
	dec (hl)			;49f6
	ld hl,(0e477h)		;49f7   ; el numero de jugada que se ensenia
	dec hl			;49fa
	dec hl			;49fb
	ld (0e477h),hl		;49fc   ; y el numero que se ve
	call copia_a_pruebas		;49ff   ; tablero de pruebas = tablero de verdad
	call borra_ataques		;4a02   ; mapas de ataques, a cero
	call ataques_del_jugador		;4a05   ; a donde llega el jugador
	call ataques_del_ordenador		;4a08   ; a donde llega el ordenador
	call copia_de_pruebas		;4a0b   ; tablero de verdad = tablero de pruebas
	xor a			;4a0e   ; ya no se puede deshacer otra vez
	ld (0e46ah),a		;4a0f   ; para deshacer: a donde movio el jugador
	ld (0e472h),a		;4a12   ; para deshacer: a donde movio el ordenador
	ld iy,0e469h		;4a15   ; las jugadas del libro que se hicieron despues de esta
	ld hl,0e4c5h		;4a19   ; las 40 marcas
	ld b,028h		;4a1c
L_4A1E:
	ld a,(iy+000h)		;4a1e
	cp (hl)			;4a21   ; llevan el numero de la jugada en que se hicieron
	jr nc,L_4A26		;4a22
	xor a			;4a24
	ld (hl),a			;4a25   ; se pueden volver a jugar
L_4A26:
	inc hl			;4a26
	djnz L_4A1E		;4a27
	ld ix,(0d002h)		;4a29   ; donde acaba la lista de jugadas
	dec ix		;4a2d   ; la lista pierde dos jugadas: seis bytes
	dec ix		;4a2f
	dec ix		;4a31
	dec ix		;4a33
	dec ix		;4a35
	dec ix		;4a37
	ld (0d002h),ix		;4a39   ; donde acaba la lista de jugadas
L_4A3D:
	ld hl,00505h		;4a3d   ; la mano, al centro
	ld (0e4fbh),hl		;4a40   ; fila y columna de la mano
	ld a,005h		;4a43
	ld (0e441h),a		;4a45   ; la columna donde esta la mano
	ld (0e444h),a		;4a48   ; la fila donde esta la mano
	ld hl,01680h		;4a4b   ; borra el rotulo del jaque
	xor a			;4a4e
	ld bc,00030h		;4a4f
	call 00056h		;4a52   ; BIOS FILVRM - Fills VRAM with value
	ld hl,01780h		;4a55
	xor a			;4a58
	ld bc,00030h		;4a59
	call 00056h		;4a5c   ; BIOS FILVRM - Fills VRAM with value
	call espera_soltar		;4a5f   ; hasta que suelte
	jp turno_jugador		;4a62
fin_ganado:		; El ordenador no tiene jugada que salve al rey: gana el jugador
	ld a,001h		;4a65
L_4A67:
	call fin_de_partida		;4a67   ; ensenia quien ha ganado
	ld a,(0e730h)		;4a6a   ; 0, partida; 1, demostracion; 2, repeticion
	cp 002h		;4a6d   ; si estaba repitiendo, otra vez el mismo tablero
	jp z,partida_nueva		;4a6f
	jp presentacion_otra_vez		;4a72   ; si no, a la presentacion
fin_perdido:		; El rey del jugador se puede comer, o es mate: gana el ordenador
	xor a			;4a75
	jr L_4A67		;4a76

; ----------------------------------------------------------------------
; ===== UTILES DEL TABLERO =====
; ----------------------------------------------------------------------
columna_y_fila:		; De casilla (A) a columna en L y fila en H: divide entre 11
	ld l,a			;4a78
	ld h,000h		;4a79
	ld c,00bh		;4a7b   ; el tablero tiene 11 casillas por fila, con el borde
	call divide		;4a7d   ; divide
	ret			;4a80
mano_jugador:		; HL y A: cuantas piezas de la clase A tiene en la mano el jugador
	ld e,a			;4a81
	ld d,000h		;4a82
	ld hl,0e241h		;4a84   ; las piezas en la mano del jugador
	add hl,de			;4a87
	ld a,(hl)			;4a88
	ret			;4a89
casilla_jugador:		; HL y A: que pieza suya hay en la casilla A
	ld e,a			;4a8a
	ld d,000h		;4a8b
	ld hl,0e14fh		;4a8d   ; el tablero del jugador
	add hl,de			;4a90
	ld a,(hl)			;4a91
	ret			;4a92
casilla_jugador_ix:		; Lo mismo, con IX
	ld e,a			;4a93
	ld d,000h		;4a94
	ld ix,0e14fh		;4a96   ; el tablero del jugador
	add ix,de		;4a9a
	ld a,(ix+000h)		;4a9c
	ret			;4a9f
mano_jugador_iy:		; Lo mismo que 0x4A81, con IY
	ld e,a			;4aa0
	ld d,000h		;4aa1
	ld iy,0e241h		;4aa3   ; las piezas en la mano del jugador
	add iy,de		;4aa7
	ld a,(iy+000h)		;4aa9
	ret			;4aac
casilla_ordenador_ix:		; IX y A: que pieza del ordenador hay en la casilla A
	ld e,a			;4aad
	ld d,000h		;4aae
	ld ix,0e1c8h		;4ab0   ; el tablero del ordenador
	add ix,de		;4ab4
	ld a,(ix+000h)		;4ab6
	ret			;4ab9
casilla_jugador_iy:		; Lo mismo que 0x4A8A, con IY
	ld e,a			;4aba
	ld d,000h		;4abb
	ld iy,0e14fh		;4abd   ; el tablero del jugador
	add iy,de		;4ac1
	ld a,(iy+000h)		;4ac3
	ret			;4ac6
casilla_ordenador:		; HL y A: que pieza del ordenador hay en la casilla A
	ld e,a			;4ac7
	ld d,000h		;4ac8
	ld hl,0e1c8h		;4aca   ; el tablero del ordenador
	add hl,de			;4acd
	ld a,(hl)			;4ace
	ret			;4acf
mano_ordenador:		; HL y A: cuantas de la clase A tiene en la mano el ordenador
	ld e,a			;4ad0
	ld d,000h		;4ad1
	ld hl,0e248h		;4ad3   ; las piezas en la mano del ordenador
	add hl,de			;4ad6
	ld a,(hl)			;4ad7
	ret			;4ad8
mano_ordenador_iy:		; Lo mismo, con IY
	ld e,a			;4ad9
	ld d,000h		;4ada
	ld iy,0e248h		;4adc   ; las piezas en la mano del ordenador
	add iy,de		;4ae0
	ld a,(iy+000h)		;4ae2
	ret			;4ae5
casilla_ordenador_iy:		; Lo mismo que 0x4AC7, con IY
	ld e,a			;4ae6
	ld d,000h		;4ae7
	ld iy,0e1c8h		;4ae9   ; el tablero del ordenador
	add iy,de		;4aed
	ld a,(iy+000h)		;4aef
	ret			;4af2
prueba_jugador:		; HL y A: pieza del jugador en la casilla A del tablero de pruebas
	ld e,a			;4af3
	ld d,000h		;4af4
	ld hl,0e24fh		;4af6   ; el tablero de pruebas del jugador
	add hl,de			;4af9
	ld a,(hl)			;4afa
	ret			;4afb
prueba_ordenador_ix:		; IX y A: pieza del ordenador en el tablero de pruebas
	ld e,a			;4afc
	ld d,000h		;4afd
	ld ix,0e341h		;4aff   ; el tablero de pruebas del ordenador
	add ix,de		;4b03
	ld a,(ix+000h)		;4b05
	ret			;4b08
valor_de_captura:		; A = lo que vale comerse la pieza A (tabla 0x8186)
	ld e,a			;4b09
	ld d,000h		;4b0a
	ld ix,08186h		;4b0c
	add ix,de		;4b10
	ld a,(ix+000h)		;4b12
	ret			;4b15
valor_del_jugador:		; A = valor de una pieza del jugador amenazada (tabla 0x8196)
	ld c,a			;4b16
	ld b,000h		;4b17
	ld hl,08196h		;4b19
	add hl,bc			;4b1c
	ld a,(hl)			;4b1d
	ret			;4b1e
valor_del_ordenador:		; A = valor de una pieza del ordenador amenazada (tabla 0x81B6)
	ld c,a			;4b1f
	ld b,000h		;4b20
	ld hl,081b6h		;4b22
	add hl,bc			;4b25
	ld a,(hl)			;4b26
	ret			;4b27
valor_del_atacante:		; A = lo que arriesga el jugador con la pieza que ataca (tabla 0x81A6)
	ld c,a			;4b28
	ld b,000h		;4b29
	ld hl,081a6h		;4b2b
	add hl,bc			;4b2e
	ld a,(hl)			;4b2f
	ret			;4b30
ataques_jugador:		; HL y A: cuantas piezas del jugador llegan a la casilla A
	ld e,a			;4b31
	ld d,000h		;4b32
	ld hl,0e2c8h		;4b34   ; cuantas piezas del jugador llegan a cada casilla
	add hl,de			;4b37
	ld a,(hl)			;4b38
	ret			;4b39
prueba_ordenador:		; HL y A: pieza del ordenador en el tablero de pruebas
	ld e,a			;4b3a
	ld d,000h		;4b3b
	ld hl,0e341h		;4b3d   ; el tablero de pruebas del ordenador
	add hl,de			;4b40
	ld a,(hl)			;4b41
	ret			;4b42
ataques_ordenador:		; HL y A: cuantas piezas del ordenador llegan a la casilla A
	ld e,a			;4b43
	ld d,000h		;4b44
	ld hl,0e3bah		;4b46   ; cuantas piezas del ordenador llegan a cada casilla
	add hl,de			;4b49
	ld a,(hl)			;4b4a
	ret			;4b4b

; ----------------------------------------------------------------------
; ===== PREPARAR LA PARTIDA =====
; ----------------------------------------------------------------------
monta_tablero:		; Coloca las 40 piezas y quita las de la ventaja
	ld hl,0e14fh		;4b4c   ; el tablero del jugador
	ld de,0e150h		;4b4f
	ld bc,00100h		;4b52   ; los dos tableros y las manos, a cero
	xor a			;4b55
	ld (hl),a			;4b56
	ldir		;4b57
	ld hl,0e14fh		;4b59   ; el tablero del jugador
	ld de,0e150h		;4b5c
	ld bc,0000bh		;4b5f   ; once casillas de borde
	ld a,063h		;4b62   ; 0x63: fuera del tablero
	ld (hl),a			;4b64
	ldir		;4b65
	ld hl,0e159h		;4b67   ; el borde de cada fila, repetido
	ld de,0e164h		;4b6a
	ld bc,0004fh		;4b6d
	ldir		;4b70
	ld hl,0e14fh		;4b72   ; y la fila de borde de abajo
	ld de,0e1bch		;4b75
	ld bc,0000ch		;4b78
	ldir		;4b7b
	ld hl,0e14fh		;4b7d   ; el del ordenador, igual
	ld de,0e1c8h		;4b80   ; el tablero del ordenador
	ld bc,00079h		;4b83
	ldir		;4b86
	ld hl,072b3h		;4b88   ; las tres filas del jugador
	ld de,0e19dh		;4b8b
	ld bc,0001fh		;4b8e
	ldir		;4b91
	ld hl,07294h		;4b93   ; y las del ordenador
	ld de,0e1d4h		;4b96
	ld bc,0001fh		;4b99
	ldir		;4b9c
	xor a			;4b9e
	ld (0e126h),a		;4b9f   ; la fase: 0, apertura
	ld (0e470h),a		;4ba2   ; jugadas con contacto; a la quinta se acaba la apertura
	ld ix,0e14fh		;4ba5   ; las ventajas quitan piezas del tablero del jugador (IX)
	ld iy,0e1c8h		;4ba9   ; o del ordenador (IY)
	xor a			;4bad
	ld (0e466h),a		;4bae   ; el libro de aperturas (0x63, se acabo)
	ld a,(0e465h)		;4bb1   ; la opcion elegida, de 1 a 10
	dec a			;4bb4   ; opcion 1: iguales, empieza el jugador
	jp z,L_4C54		;4bb5
	dec a			;4bb8   ; 2: el jugador, sin alfil
	jr z,L_4BD8		;4bb9
	dec a			;4bbb   ; 3: sin torre
	jr z,L_4BE3		;4bbc
	dec a			;4bbe   ; 4: sin torre ni alfil
	jr z,L_4BEE		;4bbf
	dec a			;4bc1   ; 5: tampoco lanzas ni caballos
	jp z,L_4BFC		;4bc2
	dec a			;4bc5   ; 6: iguales, empieza el ordenador
	jp z,L_4C54		;4bc6
	dec a			;4bc9   ; 7: el ordenador, sin alfil
	jr z,L_4C16		;4bca
	dec a			;4bcc   ; 8: sin torre
	jr z,L_4C21		;4bcd
	dec a			;4bcf   ; 9: sin torre ni alfil
	jr z,L_4C2C		;4bd0
	dec a			;4bd2   ; 10: tampoco lanzas ni caballos
	jr z,L_4C3A		;4bd3
	jp L_4C54		;4bd5
L_4BD8:
	ld a,003h		;4bd8   ; su libro de aperturas
	ld (0e466h),a		;4bda   ; el libro de aperturas (0x63, se acabo)
	xor a			;4bdd
	ld (ix+05ah),a		;4bde   ; fuera el alfil
	jr L_4C54		;4be1
L_4BE3:
	ld a,004h		;4be3   ; su libro
	ld (0e466h),a		;4be5   ; el libro de aperturas (0x63, se acabo)
	xor a			;4be8
	ld (ix+060h),a		;4be9   ; fuera la torre
	jr L_4C54		;4bec
L_4BEE:
	ld a,005h		;4bee   ; su libro
	ld (0e466h),a		;4bf0   ; el libro de aperturas (0x63, se acabo)
	xor a			;4bf3
	ld (ix+05ah),a		;4bf4   ; fuera el alfil
	ld (ix+060h),a		;4bf7   ; y la torre
	jr L_4C54		;4bfa
L_4BFC:
	ld a,00bh		;4bfc   ; su libro
	ld (0e466h),a		;4bfe   ; el libro de aperturas (0x63, se acabo)
	xor a			;4c01
	ld (ix+064h),a		;4c02   ; una lanza
	ld (ix+065h),a		;4c05   ; un caballo
	ld (ix+06bh),a		;4c08   ; el otro caballo
	ld (ix+06ch),a		;4c0b   ; la otra lanza
	ld (ix+05ah),a		;4c0e   ; el alfil
	ld (ix+060h),a		;4c11   ; y la torre
	jr L_4C54		;4c14
L_4C16:
	ld a,006h		;4c16   ; su libro
	ld (0e466h),a		;4c18   ; el libro de aperturas (0x63, se acabo)
	xor a			;4c1b
	ld (iy+01eh),a		;4c1c   ; fuera el alfil
	jr L_4C54		;4c1f
L_4C21:
	ld a,007h		;4c21   ; su libro
	ld (0e466h),a		;4c23   ; el libro de aperturas (0x63, se acabo)
	xor a			;4c26
	ld (iy+018h),a		;4c27   ; fuera la torre
	jr L_4C54		;4c2a
L_4C2C:
	ld a,008h		;4c2c   ; su libro
	ld (0e466h),a		;4c2e   ; el libro de aperturas (0x63, se acabo)
	xor a			;4c31
	ld (iy+018h),a		;4c32   ; fuera la torre
	ld (iy+01eh),a		;4c35   ; y el alfil
	jr L_4C54		;4c38
L_4C3A:
	ld a,00ch		;4c3a   ; su libro
	ld (0e466h),a		;4c3c   ; el libro de aperturas (0x63, se acabo)
	xor a			;4c3f
	ld (iy+00ch),a		;4c40   ; una lanza
	ld (iy+00dh),a		;4c43   ; un caballo
	ld (iy+013h),a		;4c46   ; el otro caballo
	ld (iy+014h),a		;4c49   ; la otra lanza
	ld (iy+018h),a		;4c4c   ; la torre
	ld (iy+01eh),a		;4c4f   ; y el alfil
	jr L_4C54		;4c52
L_4C54:
	ld a,068h		;4c54   ; el rey del jugador, en la casilla 104
	ld (0e10ah),a		;4c56   ; la casilla del rey del jugador
	ld a,010h		;4c59   ; y el otro, en la 16
	ld (0e10bh),a		;4c5b   ; la casilla del rey del ordenador
	call elige_apertura		;4c5e   ; con que libro empieza
	call abre_libro		;4c61   ; abre ese libro
	ret			;4c64
elige_apertura:		; Sin ventaja, sortea uno de tres libros de aperturas (0, 9 o 10)
	ld a,(0e730h)		;4c65   ; 0, partida; 1, demostracion; 2, repeticion
	cp 002h		;4c68   ; en la repeticion no se sortea
	jr z,L_4C88		;4c6a
	ld a,(0e466h)		;4c6c   ; el libro de aperturas (0x63, se acabo)
	or a			;4c6f
	ret nz			;4c70   ; con ventaja, el libro ya esta decidido
	call azar		;4c71   ; el unico azar de todo el juego
	ld l,a			;4c74
	ld h,000h		;4c75
	ld c,003h		;4c77   ; resto de dividir entre tres
	call divide		;4c79   ; divide
	ld a,l			;4c7c
	or a			;4c7d   ; 0: el libro 0
	jr z,L_4C8F		;4c7e
	cp 001h		;4c80   ; 1: el libro 9
	jr z,L_4C8D		;4c82
	ld a,00ah		;4c84   ; 2: el libro 10
	jr L_4C8F		;4c86
L_4C88:
	ld a,(0d001h)		;4c88   ; el que se grabo con la partida
	jr L_4C8F		;4c8b
L_4C8D:
	ld a,009h		;4c8d
L_4C8F:
	ld (0e466h),a		;4c8f   ; el libro de aperturas (0x63, se acabo)
	ret			;4c92

; ----------------------------------------------------------------------
; ===== PINTAR EL TABLERO =====
; ----------------------------------------------------------------------
pinta_tablero:		; Borra la pantalla y pinta el tablero, las mesas y las piezas
	call 00041h		;4c93   ; BIOS DISSCR - Inhibits the screen display
	ld hl,00000h		;4c96   ; los dibujos de toda la pantalla, a cero
	ld bc,01800h		;4c99
	xor a			;4c9c
	call 00056h		;4c9d   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02000h		;4ca0   ; y los colores
	ld bc,01800h		;4ca3
	xor a			;4ca6
	call 00056h		;4ca7   ; BIOS FILVRM - Fills VRAM with value
	ld ix,08cb7h		;4caa   ; la orilla de arriba del tablero
	ld hl,00002h		;4cae
	ld bc,00118h		;4cb1
	call pinta_mapa		;4cb4   ; y lo pinta
	ld ix,08ccfh		;4cb7   ; las cinco filas de abajo: canto, sombra, "SYSTEM SOFT" y los rotulos
	ld hl,01302h		;4cbb
	ld bc,0051dh		;4cbe
	call pinta_mapa		;4cc1   ; y lo pinta
	ld hl,00102h		;4cc4   ; la mesa del ordenador
	ld bc,00e04h		;4cc7
	ld a,060h		;4cca
	call rellena_baldosa		;4ccc   ; lo rellena
	ld hl,0051bh		;4ccf   ; la mesa del jugador
	ld bc,00e04h		;4cd2
	ld a,060h		;4cd5
	call rellena_baldosa		;4cd7   ; lo rellena
	ld hl,00f02h		;4cda   ; el canto de la mesa del ordenador
	ld bc,00104h		;4cdd
	ld a,061h		;4ce0
	call rellena_baldosa		;4ce2   ; lo rellena
	ld hl,00106h		;4ce5   ; la sombra de la mesa del ordenador
	ld bc,00f01h		;4ce8
	ld a,062h		;4ceb
	call rellena_baldosa		;4ced   ; lo rellena
	ld hl,0051fh		;4cf0   ; la sombra de la del jugador
	ld bc,00f01h		;4cf3
	ld a,062h		;4cf6
	call rellena_baldosa		;4cf8   ; lo rellena
	ld ix,08ca3h		;4cfb   ; el logotipo de PONYCA
	ld hl,0001ah		;4cff
	ld bc,00405h		;4d02
	call pinta_mapa		;4d05   ; y lo pinta
	call copia_a_pruebas		;4d08   ; tablero de pruebas = tablero de verdad
	ld ix,0e25bh		;4d0b   ; la casilla 12, la primera de verdad
	ld iy,0e34dh		;4d0f
	ld hl,00101h		;4d13   ; fila 1, columna 1
	ld b,009h		;4d16   ; nueve filas
L_4D18:
	push bc			;4d18
	ld b,009h		;4d19   ; de nueve casillas
L_4D1B:
	push bc			;4d1b
	push hl			;4d1c
	push ix		;4d1d
	push iy		;4d1f
	ld a,(ix+000h)		;4d21
	or (iy+000h)		;4d24   ; la pieza, sea de quien sea
	call pinta_pieza		;4d27   ; la pinta
	pop iy		;4d2a
	pop ix		;4d2c
	pop hl			;4d2e
	pop bc			;4d2f
	inc l			;4d30
	inc ix		;4d31
	inc iy		;4d33
	djnz L_4D1B		;4d35
	pop bc			;4d37
	ld a,001h		;4d38
	ld l,a			;4d3a
	inc h			;4d3b
	inc ix		;4d3c   ; otra fila
	inc ix		;4d3e
	inc iy		;4d40
	inc iy		;4d42
	djnz L_4D18		;4d44
	ld a,(0e730h)		;4d46   ; 0, partida; 1, demostracion; 2, repeticion
	cp 002h		;4d49   ; si es la repeticion
	call z,rotulo_repeticion		;4d4b   ; con su rotulo
	call 00044h		;4d4e   ; BIOS ENASCR - Displays the screen
	ret			;4d51
rotulo_repeticion:		; El rotulo de la repeticion
	ld ix,0584eh		;4d52   ; dos filas de once baldosas
	ld hl,01608h		;4d56
	ld bc,0020bh		;4d59
	call pinta_rotulo_rep		;4d5c   ; el rotulo
	ret			;4d5f
pinta_mapa:		; Un rectangulo de baldosas: IX el mapa, H y L fila y columna, B y C alto y ancho
	push bc			;4d60
	push hl			;4d61
	ld b,c			;4d62
L_4D63:
	push bc			;4d63
	push ix		;4d64
	push hl			;4d66
	ld a,(ix+000h)		;4d67
	call pinta_baldosa		;4d6a   ; una baldosa
	pop hl			;4d6d
	pop ix		;4d6e
	pop bc			;4d70
	inc l			;4d71
	inc ix		;4d72
	djnz L_4D63		;4d74
	pop hl			;4d76
	pop bc			;4d77
	inc h			;4d78
	djnz pinta_mapa		;4d79
	ret			;4d7b
rellena_baldosa:		; Un rectangulo con la misma baldosa (A)
	push bc			;4d7c
	push hl			;4d7d
	ld b,c			;4d7e
L_4D7F:
	push bc			;4d7f
	push hl			;4d80
	push af			;4d81
	call pinta_baldosa		;4d82   ; una baldosa
	pop af			;4d85
	pop hl			;4d86
	pop bc			;4d87
	inc l			;4d88
	djnz L_4D7F		;4d89
	pop hl			;4d8b
	pop bc			;4d8c
	inc h			;4d8d
	djnz rellena_baldosa		;4d8e
	ret			;4d90

; ----------------------------------------------------------------------
; ===== LA MANO DEL JUGADOR =====
; ----------------------------------------------------------------------
mueve_mano:		; La mano por el tablero hasta que se pulsa. Devuelve fila en L y columna en H; columna 10, la mesa o una orden
	ld a,(0e730h)		;4d91   ; 0, partida; 1, demostracion; 2, repeticion
	cp 002h		;4d94   ; en la repeticion no se mueve la mano
	jp z,L_4E57		;4d96
	xor a			;4d99
	ld (0e71bh),a		;4d9a   ; la ultima direccion
	ld hl,(0e4fbh)		;4d9d   ; fila y columna de la mano
	ld a,(0e71ah)		;4da0   ; la pieza que lleva la mano
	call pon_mano		;4da3   ; la mano, a su nueva casilla
L_4DA6:
	call lee_ordenes		;4da6   ; que tecla de ordenes hay apretada
	cp 001h		;4da9   ; F1: deshacer
	jp z,L_4E43		;4dab
	cp 003h		;4dae   ; F3: grabar en cinta
	jp z,L_4E47		;4db0
	cp 004h		;4db3   ; F4: cargar de la cinta
	jp z,L_4E4D		;4db5
	cp 002h		;4db8   ; F5: repetir la partida
	jp z,L_4E50		;4dba
	call lee_boton		;4dbd   ; algun boton?
	or a			;4dc0
	jr nz,L_4DDF		;4dc1   ; boton: ha elegido esta casilla
	call lee_palanca		;4dc3   ; hacia donde empuja
	ld hl,0e71bh		;4dc6   ; la ultima direccion
	cp (hl)			;4dc9   ; mientras no cambie la direccion no se mueve: hay que soltar
	jr z,L_4DA6		;4dca
	ld (hl),a			;4dcc
	cp 001h		;4dcd   ; arriba
	jr z,L_4DE3		;4dcf
	cp 003h		;4dd1   ; derecha
	jr z,L_4E05		;4dd3
	cp 005h		;4dd5   ; abajo
	jr z,L_4DF6		;4dd7
	cp 007h		;4dd9   ; izquierda; las diagonales no hacen nada
	jr z,L_4E18		;4ddb
	jr L_4DA6		;4ddd
L_4DDF:
	ld hl,(0e4fbh)		;4ddf   ; fila y columna de la mano
	ret			;4de2
L_4DE3:
	ld hl,(0e4fbh)		;4de3   ; fila y columna de la mano
	ld a,l			;4de6
	cp 002h		;4de7   ; ya esta en la fila 1
	jp c,L_4DA6		;4de9
	cp 003h		;4dec   ; en la mesa no se pasa de la fila 3
	jr z,L_4E2F		;4dee
L_4DF0:
	call repone_casilla		;4df0   ; repone la casilla que deja
	dec l			;4df3   ; una fila menos
	jr L_4E37		;4df4
L_4DF6:
	ld hl,(0e4fbh)		;4df6   ; fila y columna de la mano
	ld a,l			;4df9
	cp 009h		;4dfa   ; ya esta en la 9
	jp nc,L_4DA6		;4dfc
	call repone_casilla		;4dff   ; repone la casilla que deja
	inc l			;4e02   ; una fila mas
	jr L_4E37		;4e03
L_4E05:
	ld hl,(0e4fbh)		;4e05   ; fila y columna de la mano
	ld a,h			;4e08
	cp 00ah		;4e09   ; ya esta en la mesa
	jp nc,L_4DA6		;4e0b
	cp 009h		;4e0e   ; del tablero a la mesa
	jr z,L_4E27		;4e10
L_4E12:
	call repone_casilla		;4e12   ; repone la casilla que deja
	inc h			;4e15   ; una columna mas
	jr L_4E37		;4e16
L_4E18:
	ld hl,(0e4fbh)		;4e18   ; fila y columna de la mano
	ld a,h			;4e1b
	cp 002h		;4e1c   ; ya esta en la columna 1
	jp c,L_4DA6		;4e1e
	call repone_casilla		;4e21   ; repone la casilla que deja
	dec h			;4e24   ; una columna menos
	jr L_4E37		;4e25
L_4E27:
	ld a,l			;4e27
	cp 003h		;4e28   ; la mesa empieza en la fila 3
	jr nc,L_4E12		;4e2a
	jp L_4DA6		;4e2c
L_4E2F:
	ld a,h			;4e2f
	cp 00ah		;4e30   ; en la mesa
	jr nz,L_4DF0		;4e32
	jp L_4DA6		;4e34
L_4E37:
	ld (0e4fbh),hl		;4e37   ; fila y columna de la mano
	ld a,(0e71ah)		;4e3a   ; la pieza que lleva la mano
	call pon_mano		;4e3d   ; la mano, a su nueva casilla
	jp L_4DA6		;4e40
L_4E43:
	ld hl,00a02h		;4e43   ; fila 2 de la mesa: quiere decir deshacer
	ret			;4e46
L_4E47:
	call graba_cinta		;4e47   ; a la cinta
	jp L_4DA6		;4e4a
L_4E4D:
	call carga_cinta		;4e4d   ; de la cinta
L_4E50:
	call empieza_repeticion		;4e50   ; en modo repeticion
	ld hl,00a01h		;4e53   ; fila 1 de la mesa: quiere decir repetir
	ret			;4e56
L_4E57:
	ld hl,(0d002h)		;4e57   ; en la repeticion
	ld a,(0e734h)		;4e5a   ; donde acaba lo grabado
	cp l			;4e5d   ; queda algo grabado?
	jr nz,L_4E8E		;4e5e
	ld a,(0e735h)		;4e60   ; donde acaba lo grabado, la mitad alta
	cp h			;4e63
	jr nz,L_4E8E		;4e64
L_4E66:
	xor a			;4e66   ; no: se acaba y sigue jugando el que mira
	ld (0e730h),a		;4e67   ; 0, partida; 1, demostracion; 2, repeticion
	ld hl,01680h		;4e6a   ; borra el rotulo del jaque
	xor a			;4e6d
	ld bc,00030h		;4e6e
	call 00056h		;4e71   ; BIOS FILVRM - Fills VRAM with value
	ld hl,01780h		;4e74
	xor a			;4e77
	ld bc,00030h		;4e78
	call 00056h		;4e7b   ; BIOS FILVRM - Fills VRAM with value
	ld ix,058a6h		;4e7e   ; y el de la repeticion
	ld hl,01608h		;4e82
	ld bc,0020bh		;4e85
	call pinta_mapa		;4e88   ; y lo pinta
	jp mueve_mano		;4e8b
L_4E8E:
	ld a,(0e736h)		;4e8e   ; 1 = repeticion seguida, sin esperar
	or a			;4e91   ; seguida, sin esperar?
	jr nz,L_4EAE		;4e92
	ld a,(0e737h)		;4e94   ; 1 = la jugada ya esta empezada
	or a			;4e97   ; o ya habia empezado esta jugada?
	jr nz,L_4EAE		;4e98
	call lee_ordenes		;4e9a   ; que tecla de ordenes hay apretada
	cp 005h		;4e9d   ; boton: una jugada
	jr z,L_4EAE		;4e9f
	cp 006h		;4ea1   ; RETURN: deja de repetir y se sigue jugando desde aqui
	jr z,L_4E66		;4ea3
	cp 007h		;4ea5   ; ESC: todas seguidas
	jr nz,L_4E8E		;4ea7
	ld a,001h		;4ea9
	ld (0e736h),a		;4eab   ; 1 = repeticion seguida, sin esperar
L_4EAE:
	ld a,001h		;4eae   ; coge y suelta son dos pasos de la misma jugada
	ld (0e737h),a		;4eb0   ; 1 = la jugada ya esta empezada
	ld hl,(0d002h)		;4eb3   ; la jugada grabada
	ld a,(0e71ah)		;4eb6   ; la pieza que lleva la mano
	or a			;4eb9
	jr z,L_4EBD		;4eba
	inc hl			;4ebc   ; lleva la pieza: ahora toca el destino
L_4EBD:
	ld a,(hl)			;4ebd
	cp 0c8h		;4ebe   ; de la mano?
	jr c,L_4ECF		;4ec0
	ld h,00ah		;4ec2   ; columna 10
	sub 0d2h		;4ec4   ; y la fila de esa pieza
	ld l,a			;4ec6
	push hl			;4ec7
	ld a,00ah		;4ec8
	call espera		;4eca   ; un momento
	pop hl			;4ecd
	ret			;4ece
L_4ECF:
	call columna_y_fila		;4ecf   ; saca su columna (L) y su fila (H)
	ld a,h			;4ed2
	ld h,l			;4ed3
	ld l,a			;4ed4   ; fila en L, columna en H
	push hl			;4ed5
	ld a,014h		;4ed6
	call espera		;4ed8   ; un momento
	pop hl			;4edb
	ret			;4edc
lee_palanca:		; Direccion de los mandos 2 y 1 y del teclado
	ld b,003h		;4edd   ; mandos 2 y 1, y el teclado
L_4EDF:
	push bc			;4edf
	ld a,b			;4ee0
	dec a			;4ee1
	call 000d5h		;4ee2   ; BIOS GTSTCK - Returns the joystick status
	pop bc			;4ee5
	or a			;4ee6
	ret nz			;4ee7   ; el primero que diga algo
	djnz L_4EDF		;4ee8
	ret			;4eea
lee_boton:		; Cualquiera de los cuatro botones o la barra
	ld b,005h		;4eeb   ; cuatro botones y la barra
L_4EED:
	push bc			;4eed
	ld a,b			;4eee
	dec a			;4eef
	call 000d8h		;4ef0   ; BIOS GTTRIG - Returns current trigger status
	pop bc			;4ef3
	or a			;4ef4
	ret nz			;4ef5
	djnz L_4EED		;4ef6
	ret			;4ef8
lee_ordenes:		; F1 1, F5 2, F3 3, F4 4, boton 5, RETURN 6, ESC 7; 0, nada
	ld a,006h		;4ef9   ; fila 6 del teclado
	call 00141h		;4efb   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 5,a		;4efe   ; F1
	jr z,L_4F23		;4f00
	bit 7,a		;4f02   ; F3
	jr z,L_4F29		;4f04
	ld a,007h		;4f06   ; fila 7
	call 00141h		;4f08   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 0,a		;4f0b   ; F4
	jr z,L_4F2C		;4f0d
	bit 1,a		;4f0f   ; F5
	jr z,L_4F26		;4f11
	bit 2,a		;4f13   ; ESC
	jr z,L_4F35		;4f15
	bit 7,a		;4f17   ; RETURN
	jr z,L_4F32		;4f19
	call lee_boton		;4f1b   ; algun boton?
	or a			;4f1e
	jr nz,L_4F2F		;4f1f
	xor a			;4f21
	ret			;4f22
L_4F23:
	ld a,001h		;4f23
	ret			;4f25
L_4F26:
	ld a,002h		;4f26
	ret			;4f28
L_4F29:
	ld a,003h		;4f29
	ret			;4f2b
L_4F2C:
	ld a,004h		;4f2c
	ret			;4f2e
L_4F2F:
	ld a,005h		;4f2f
	ret			;4f31
L_4F32:
	ld a,006h		;4f32
	ret			;4f34
L_4F35:
	ld a,007h		;4f35
	ret			;4f37
espera_soltar:		; Hasta que no haya nada apretado
	call lee_boton		;4f38   ; algun boton?
	or a			;4f3b
	jr nz,espera_soltar		;4f3c
	call lee_palanca		;4f3e   ; hacia donde empuja
	or a			;4f41
	jr nz,espera_soltar		;4f42
	ret			;4f44
pon_mano:		; Los tres sprites de la mano sobre la fila L y la columna H, con la pieza cogida debajo
	ld a,h			;4f45
	sla a		;4f46   ; dieciseis puntos por columna
	sla a		;4f48
	sla a		;4f4a
	sla a		;4f4c
	add a,02ch		;4f4e   ; mas 44
	cp 0cch		;4f50   ; en la columna 10
	jr nz,L_4F56		;4f52
	add a,010h		;4f54   ; dieciseis mas: la mesa esta separada
L_4F56:
	ld d,a			;4f56
	ld a,l			;4f57
	sla a		;4f58   ; dieciseis puntos por fila
	sla a		;4f5a
	sla a		;4f5c
	sla a		;4f5e
	sub 004h		;4f60   ; menos 4
	ld e,a			;4f62
	ld hl,03b00h		;4f63
	call 0004dh		;4f66   ; BIOS WRTVRM - Writes data in VRAM
	ld a,e			;4f69
	ld hl,03b08h		;4f6a
	call 0004dh		;4f6d   ; BIOS WRTVRM - Writes data in VRAM
	ld a,d			;4f70
	ld hl,03b01h		;4f71
	call 0004dh		;4f74   ; BIOS WRTVRM - Writes data in VRAM
	ld a,d			;4f77
	ld hl,03b09h		;4f78
	call 0004dh		;4f7b   ; BIOS WRTVRM - Writes data in VRAM
	ld a,e			;4f7e   ; el segundo sprite, debajo
	add a,010h		;4f7f
	ld hl,03b04h		;4f81
	call 0004dh		;4f84   ; BIOS WRTVRM - Writes data in VRAM
	ld a,d			;4f87
	ld hl,03b05h		;4f88
	call 0004dh		;4f8b   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0e730h)		;4f8e   ; 0, partida; 1, demostracion; 2, repeticion
	cp 001h		;4f91
	jr z,L_4F9A		;4f93
	ld a,(0e71ah)		;4f95   ; la pieza que lleva la mano
	or a			;4f98
	ret z			;4f99   ; no lleva nada: ya esta
L_4F9A:
	ld a,(0e4fbh)		;4f9a   ; fila y columna de la mano
	ld h,a			;4f9d
	ld a,(0e4fch)		;4f9e   ; la columna de la mano
	ld l,a			;4fa1
	ld a,(0e71ah)		;4fa2   ; la pieza que lleva la mano
	call pinta_pieza		;4fa5   ; la pieza que lleva, en la casilla de la mano
	ret			;4fa8
repone_casilla:		; Vuelve a pintar lo que habia en la casilla que deja la mano con una pieza
	ld a,(0e730h)		;4fa9   ; 0, partida; 1, demostracion; 2, repeticion
	or a			;4fac
	jr nz,L_4FB4		;4fad
	ld a,(0e71ah)		;4faf   ; la pieza que lleva la mano
	or a			;4fb2
	ret z			;4fb3
L_4FB4:
	ld de,(0e4fbh)		;4fb4   ; fila y columna de la mano
	ld a,d			;4fb8
	cp 00ah		;4fb9   ; en la mesa
	jr z,L_4FDB		;4fbb
	call casilla_de		;4fbd   ; el numero de casilla
	push af			;4fc0
	call prueba_jugador		;4fc1   ; pieza del jugador en el tablero de pruebas
	ld b,a			;4fc4
	pop af			;4fc5
	call prueba_ordenador		;4fc6   ; pieza del ordenador en el tablero de pruebas
	or b			;4fc9   ; la pieza que hubiera, de quien fuera
L_4FCA:
	push af			;4fca
	ld a,(0e4fbh)		;4fcb   ; fila y columna de la mano
	ld h,a			;4fce
	ld a,(0e4fch)		;4fcf   ; la columna de la mano
	ld l,a			;4fd2
	pop af			;4fd3
	call pinta_pieza		;4fd4   ; la pinta
	ld hl,(0e4fbh)		;4fd7   ; fila y columna de la mano
	ret			;4fda
L_4FDB:
	ld d,000h		;4fdb
	ld hl,0e430h		;4fdd   ; 0xE430 + fila: cuantas hay
	add hl,de			;4fe0
	ld a,(hl)			;4fe1
	or a			;4fe2
	jr z,L_4FE9		;4fe3
	ld a,e			;4fe5   ; el numero de la pieza
	dec a			;4fe6
	jr L_4FCA		;4fe7
L_4FE9:
	xor a			;4fe9
	jr L_4FCA		;4fea
lleva_la_mano:		; La mano va sola, casilla a casilla, hasta 0xE445 y 0xE442
	ld a,(0e730h)		;4fec   ; 0, partida; 1, demostracion; 2, repeticion
	or a			;4fef
	jr nz,L_4FF7		;4ff0
	ld a,(0e71ah)		;4ff2   ; la pieza que lleva la mano
	or a			;4ff5
	ret z			;4ff6
L_4FF7:
	ld hl,0e4fbh		;4ff7   ; primero, la fila
	ld a,(0e445h)		;4ffa   ; la fila de donde salio la pieza
	cp (hl)			;4ffd
	jr z,L_5036		;4ffe
	jr c,L_501C		;5000
	sub (hl)			;5002
	ld b,a			;5003
L_5004:
	push bc			;5004
	call repone_casilla		;5005   ; repone la casilla que deja
	inc l			;5008   ; una fila mas
	ld (0e4fbh),hl		;5009   ; fila y columna de la mano
	ld a,(0e71ah)		;500c   ; la pieza que lleva la mano
	call pon_mano		;500f   ; la mano, a su nueva casilla
	ld a,002h		;5012   ; dos ratos por casilla
	call espera		;5014   ; un momento
	pop bc			;5017
	djnz L_5004		;5018
	jr L_5036		;501a
L_501C:
	sub (hl)			;501c
	neg		;501d
	ld b,a			;501f
L_5020:
	push bc			;5020
	call repone_casilla		;5021   ; repone la casilla que deja
	dec l			;5024   ; una fila menos
	ld (0e4fbh),hl		;5025   ; fila y columna de la mano
	ld a,(0e71ah)		;5028   ; la pieza que lleva la mano
	call pon_mano		;502b   ; la mano, a su nueva casilla
	ld a,002h		;502e
	call espera		;5030   ; un momento
	pop bc			;5033
	djnz L_5020		;5034
L_5036:
	ld hl,0e4fch		;5036   ; la columna de la mano
	ld a,(0e442h)		;5039   ; luego, la columna
	cp (hl)			;503c
	ret z			;503d
	jr c,L_5059		;503e
	sub (hl)			;5040
	ld b,a			;5041
L_5042:
	push bc			;5042
	call repone_casilla		;5043   ; repone la casilla que deja
	inc h			;5046   ; una columna mas
	ld (0e4fbh),hl		;5047   ; fila y columna de la mano
	ld a,(0e71ah)		;504a   ; la pieza que lleva la mano
	call pon_mano		;504d   ; la mano, a su nueva casilla
	ld a,002h		;5050
	call espera		;5052   ; un momento
	pop bc			;5055
	djnz L_5042		;5056
	ret			;5058
L_5059:
	sub (hl)			;5059
	neg		;505a
	ld b,a			;505c
L_505D:
	push bc			;505d
	call repone_casilla		;505e   ; repone la casilla que deja
	dec h			;5061   ; una columna menos
	ld (0e4fbh),hl		;5062   ; fila y columna de la mano
	ld a,(0e71ah)		;5065   ; la pieza que lleva la mano
	call pon_mano		;5068   ; la mano, a su nueva casilla
	ld a,002h		;506b
	call espera		;506d   ; un momento
	pop bc			;5070
	djnz L_505D		;5071
	ret			;5073

; ----------------------------------------------------------------------
; ===== PINTAR PIEZAS Y NUMEROS =====
; Cada pieza son tres columnas de dos baldosas; la primera y la ultima las comparte con sus vecinas, asi que dependen de lo que haya al lado.
; ----------------------------------------------------------------------
pinta_pieza:		; La pieza A en la fila H y la columna L (10, mesa del jugador; 255, la del ordenador), con sus juntas
	push ix		;5074
	ld (0e71ch),a		;5076   ; la pieza que se pinta
	ld (0e71dh),hl		;5079   ; su columna
	ld a,l			;507c
	cp 0ffh		;507d   ; 255: la mesa del ordenador
	jr nz,L_50A8		;507f
	ld a,(0e71ch)		;5081   ; la pieza que se pinta
	or a			;5084
	jr z,L_509A		;5085
	ld a,018h		;5087   ; el numero de pieza que toca en esa fila
	sub h			;5089
	ld (0e720h),a		;508a   ; la pieza del centro
	ld a,01fh		;508d   ; las juntas de esa mesa
	ld (0e71fh),a		;508f   ; la junta de la izquierda
	ld a,020h		;5092
	ld (0e721h),a		;5094   ; la junta de la derecha
	jp L_523C		;5097
L_509A:
	ld a,030h		;509a   ; nada: la mesa lisa
	ld (0e71fh),a		;509c   ; la junta de la izquierda
	ld (0e720h),a		;509f   ; la pieza del centro
	ld (0e721h),a		;50a2   ; la junta de la derecha
	jp L_523C		;50a5
L_50A8:
	cp 00ah		;50a8   ; 10: la mesa del jugador
	jr nz,L_50C4		;50aa
	ld a,(0e71ch)		;50ac   ; la pieza que se pinta
	or a			;50af
	jr z,L_509A		;50b0
	ld a,h			;50b2
	dec a			;50b3
	ld (0e720h),a		;50b4   ; la pieza del centro
	ld a,031h		;50b7   ; las juntas de esa mesa
	ld (0e71fh),a		;50b9   ; la junta de la izquierda
	ld a,032h		;50bc
	ld (0e721h),a		;50be   ; la junta de la derecha
	jp L_523C		;50c1
L_50C4:
	ld a,(0e71dh)		;50c4   ; una casilla del tablero: las juntas dependen de las vecinas
	ld d,a			;50c7
	ld a,(0e71eh)		;50c8   ; su fila
	ld e,a			;50cb
	call casilla_de		;50cc   ; el numero de casilla
	dec a			;50cf   ; la casilla de la izquierda
	push af			;50d0
	call prueba_jugador		;50d1   ; pieza del jugador en el tablero de pruebas
	ld b,a			;50d4
	pop af			;50d5
	call prueba_ordenador		;50d6   ; pieza del ordenador en el tablero de pruebas
	or b			;50d9   ; lo que haya, de quien sea
	ld (0e722h),a		;50da   ; la vecina de la izquierda
	ld a,(0e71ch)		;50dd   ; la pieza que se pinta
	ld (0e723h),a		;50e0   ; la de en medio
	ld a,(0e71dh)		;50e3   ; su columna
	ld d,a			;50e6
	ld a,(0e71eh)		;50e7   ; su fila
	ld e,a			;50ea
	call casilla_de		;50eb   ; el numero de casilla
	inc a			;50ee   ; la casilla de la derecha
	push af			;50ef
	call prueba_jugador		;50f0   ; pieza del jugador en el tablero de pruebas
	ld b,a			;50f3
	pop af			;50f4
	call prueba_ordenador		;50f5   ; pieza del ordenador en el tablero de pruebas
	or b			;50f8   ; lo que haya, de quien sea
	ld (0e724h),a		;50f9   ; la vecina de la derecha
	ld a,(0e71ch)		;50fc   ; la pieza que se pinta
	ld (0e720h),a		;50ff   ; la pieza del centro
	ld a,(0e71dh)		;5102   ; su columna
	cp 001h		;5105   ; en la columna 1, el borde del tablero
	jr nz,L_512B		;5107
	ld a,(0e71ch)		;5109   ; la pieza que se pinta
	or a			;510c
	jr nz,L_5117		;510d
	ld a,02dh		;510f   ; vacia
	ld (0e71fh),a		;5111   ; la junta de la izquierda
	jp L_519B		;5114
L_5117:
	cp 010h		;5117   ; del jugador?
	jr nc,L_5123		;5119
	ld a,021h		;511b   ; del jugador
	ld (0e71fh),a		;511d   ; la junta de la izquierda
	jp L_519B		;5120
L_5123:
	ld a,022h		;5123   ; del ordenador
	ld (0e71fh),a		;5125   ; la junta de la izquierda
	jp L_519B		;5128
L_512B:
	ld a,(0e723h)		;512b   ; la de en medio
	or a			;512e
	jr nz,L_5153		;512f
	ld a,(0e722h)		;5131   ; la vecina de la izquierda
	or a			;5134
	jr nz,L_513F		;5135
	ld a,02fh		;5137   ; vacia al lado de vacia
	ld (0e71fh),a		;5139   ; la junta de la izquierda
	jp L_519B		;513c
L_513F:
	cp 010h		;513f
	jr nc,L_514B		;5141
	ld a,027h		;5143   ; vacia, con una del jugador a la izquierda
	ld (0e71fh),a		;5145   ; la junta de la izquierda
	jp L_519B		;5148
L_514B:
	ld a,028h		;514b   ; vacia, con una del ordenador
	ld (0e71fh),a		;514d   ; la junta de la izquierda
	jp L_519B		;5150
L_5153:
	cp 010h		;5153
	jr nc,L_5179		;5155
	ld a,(0e722h)		;5157   ; la vecina de la izquierda
	or a			;515a
	jr nz,L_5165		;515b
	ld a,025h		;515d   ; del jugador, con la izquierda vacia
	ld (0e71fh),a		;515f   ; la junta de la izquierda
	jp L_519B		;5162
L_5165:
	cp 010h		;5165
	jr nc,L_5171		;5167
	ld a,029h		;5169   ; las dos del jugador
	ld (0e71fh),a		;516b   ; la junta de la izquierda
	jp L_519B		;516e
L_5171:
	ld a,02ah		;5171   ; del jugador, con una del ordenador a la izquierda
	ld (0e71fh),a		;5173   ; la junta de la izquierda
	jp L_519B		;5176
L_5179:
	ld a,(0e722h)		;5179   ; la vecina de la izquierda
	or a			;517c
	jr nz,L_5187		;517d
	ld a,026h		;517f   ; del ordenador, con la izquierda vacia
	ld (0e71fh),a		;5181   ; la junta de la izquierda
	jp L_519B		;5184
L_5187:
	cp 010h		;5187
	jr nc,L_5193		;5189
	ld a,02bh		;518b   ; del ordenador, con una del jugador a la izquierda
	ld (0e71fh),a		;518d   ; la junta de la izquierda
	jp L_519B		;5190
L_5193:
	ld a,02ch		;5193   ; las dos del ordenador
	ld (0e71fh),a		;5195   ; la junta de la izquierda
	jp L_519B		;5198
L_519B:
	ld a,(0e71dh)		;519b   ; su columna
	cp 009h		;519e   ; en la columna 9, el otro borde
	jr nz,L_51C4		;51a0
	ld a,(0e71ch)		;51a2   ; la pieza que se pinta
	or a			;51a5
	jr nz,L_51B0		;51a6
	ld a,02eh		;51a8   ; vacia
	ld (0e721h),a		;51aa   ; la junta de la derecha
	jp L_523C		;51ad
L_51B0:
	cp 010h		;51b0
	jr nc,L_51BC		;51b2
	ld a,023h		;51b4   ; del jugador
	ld (0e721h),a		;51b6   ; la junta de la derecha
	jp L_523C		;51b9
L_51BC:
	ld a,024h		;51bc   ; del ordenador
	ld (0e721h),a		;51be   ; la junta de la derecha
	jp L_523C		;51c1
L_51C4:
	ld a,(0e723h)		;51c4   ; la de en medio
	or a			;51c7
	jr nz,L_51EC		;51c8
	ld a,(0e724h)		;51ca   ; la vecina de la derecha
	or a			;51cd
	jr nz,L_51D8		;51ce
	ld a,02fh		;51d0   ; vacia al lado de vacia
	ld (0e721h),a		;51d2   ; la junta de la derecha
	jp L_523C		;51d5
L_51D8:
	cp 010h		;51d8
	jr nc,L_51E4		;51da
	ld a,025h		;51dc   ; vacia, con una del jugador a la derecha
	ld (0e721h),a		;51de   ; la junta de la derecha
	jp L_523C		;51e1
L_51E4:
	ld a,026h		;51e4   ; vacia, con una del ordenador
	ld (0e721h),a		;51e6   ; la junta de la derecha
	jp L_523C		;51e9
L_51EC:
	cp 010h		;51ec
	jr nc,L_5212		;51ee
	ld a,(0e724h)		;51f0   ; la vecina de la derecha
	or a			;51f3
	jr nz,L_51FE		;51f4
	ld a,027h		;51f6   ; del jugador, con la derecha vacia
	ld (0e721h),a		;51f8   ; la junta de la derecha
	jp L_523C		;51fb
L_51FE:
	cp 010h		;51fe
	jr nc,L_520A		;5200
	ld a,029h		;5202   ; las dos del jugador
	ld (0e721h),a		;5204   ; la junta de la derecha
	jp L_523C		;5207
L_520A:
	ld a,02bh		;520a   ; del jugador, con una del ordenador a la derecha
	ld (0e721h),a		;520c   ; la junta de la derecha
	jp L_523C		;520f
L_5212:
	ld a,(0e724h)		;5212   ; la vecina de la derecha
	or a			;5215
	jr nz,L_5220		;5216
	ld a,028h		;5218   ; del ordenador, con la derecha vacia
	ld (0e721h),a		;521a   ; la junta de la derecha
	jp L_523C		;521d
L_5220:
	cp 010h		;5220
	jr nc,L_522C		;5222
	ld a,02ah		;5224   ; del ordenador, con una del jugador a la derecha
	ld (0e721h),a		;5226   ; la junta de la derecha
	jp L_523C		;5229
L_522C:
	ld a,02ch		;522c   ; las dos del ordenador
	ld (0e721h),a		;522e   ; la junta de la derecha
	jp L_523C		;5231
L_5234:
	ld l,004h		;5234   ; columna 4 de la pantalla
	jr L_524C		;5236
L_5238:
	ld l,01ch		;5238   ; columna 28
	jr L_524C		;523a
L_523C:
	ld a,(0e71dh)		;523c   ; su columna
	cp 0ffh		;523f
	jr z,L_5234		;5241
	cp 00ah		;5243
	jr z,L_5238		;5245
	sla a		;5247   ; dos baldosas por casilla
	add a,006h		;5249
	ld l,a			;524b
L_524C:
	ld a,(0e71eh)		;524c   ; su fila
	sla a		;524f   ; dos filas por casilla
	dec a			;5251
	ld h,a			;5252
	push hl			;5253
	dec l			;5254
	ld ix,08ef8h		;5255   ; pares de baldosas: la de arriba y la de abajo
	ld a,(0e71fh)		;5259   ; la junta de la izquierda
	sla a		;525c
	ld e,a			;525e
	ld d,000h		;525f
	add ix,de		;5261
	ld a,(ix+000h)		;5263
	push ix		;5266
	call pinta_baldosa		;5268   ; una baldosa
	pop ix		;526b
	pop hl			;526d
	push hl			;526e
	dec l			;526f
	inc h			;5270
	ld a,(ix+001h)		;5271
	call pinta_baldosa		;5274   ; debajo
	pop hl			;5277
	push hl			;5278
	ld ix,08ef8h		;5279
	ld a,(0e720h)		;527d   ; la pieza del centro
	sla a		;5280
	ld e,a			;5282
	ld d,000h		;5283
	add ix,de		;5285
	ld a,(ix+000h)		;5287
	push ix		;528a
	call pinta_baldosa		;528c   ; una baldosa
	pop ix		;528f
	pop hl			;5291
	push hl			;5292
	inc h			;5293
	ld a,(ix+001h)		;5294
	call pinta_baldosa		;5297   ; debajo
	pop hl			;529a
	push hl			;529b
	inc l			;529c
	ld ix,08ef8h		;529d
	ld a,(0e721h)		;52a1   ; la junta de la derecha
	sla a		;52a4
	ld e,a			;52a6
	ld d,000h		;52a7
	add ix,de		;52a9
	ld a,(ix+000h)		;52ab
	push ix		;52ae
	call pinta_baldosa		;52b0   ; una baldosa
	pop ix		;52b3
	pop hl			;52b5
	inc l			;52b6
	inc h			;52b7
	ld a,(ix+001h)		;52b8
	call pinta_baldosa		;52bb   ; debajo
	pop ix		;52be
	ret			;52c0
pinta_baldosa:		; La baldosa A (dibujo 0x8246, colores 0x8B07) en la fila H y la columna L
	push af			;52c1
	sla l		;52c2   ; columna por ocho
	sla l		;52c4
	sla l		;52c6
	push hl			;52c8
	ld e,a			;52c9
	ld h,008h		;52ca   ; ocho bytes por dibujo
	call multiplica		;52cc   ; por
	ld bc,08246h		;52cf
	add hl,bc			;52d2
	pop de			;52d3
	push de			;52d4
	ld bc,00008h		;52d5
	call 0005ch		;52d8   ; BIOS LDIRVM - Block transfers to VRAM from memory | el dibujo
	pop de			;52db
	pop af			;52dc
	push de			;52dd
	ld h,000h		;52de
	ld l,a			;52e0
	ld bc,08a0eh		;52e1   ; que colores lleva
	add hl,bc			;52e4
	ld e,(hl)			;52e5
	ld h,008h		;52e6
	call multiplica		;52e8   ; ocho bytes por juego de colores
	ld bc,08b07h		;52eb
	add hl,bc			;52ee
	pop de			;52ef
	ex de,hl			;52f0
	ld bc,02000h		;52f1   ; la tabla de colores
	add hl,bc			;52f4
	ex de,hl			;52f5
	ld bc,00008h		;52f6
	call 0005ch		;52f9   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;52fc
pinta_contador:		; El numero de jugada (HL), en tres cifras
	ld c,064h		;52fd   ; entre cien
	call divide		;52ff   ; divide
	push hl			;5302
	ld h,000h		;5303
	ld c,00ah		;5305   ; el resto, entre diez
	call divide		;5307   ; divide
	push hl			;530a
	ld de,01620h		;530b   ; las unidades
	ld a,l			;530e
	call pinta_cifra		;530f   ; una cifra
	ld de,01618h		;5312   ; las decenas
	pop af			;5315
	call pinta_cifra		;5316   ; una cifra
	ld de,01610h		;5319   ; las centenas
	pop af			;531c
	call pinta_cifra		;531d   ; una cifra
	ld hl,03610h		;5320
	ld a,0e1h		;5323   ; gris sobre negro
	ld bc,00018h		;5325
	call 00056h		;5328   ; BIOS FILVRM - Fills VRAM with value
	ld hl,03710h		;532b
	ld a,0e1h		;532e
	ld bc,00018h		;5330
	call 00056h		;5333   ; BIOS FILVRM - Fills VRAM with value
	ret			;5336
pinta_cifra:		; La cifra A en DE
	push de			;5337
	sla a		;5338   ; dieciseis bytes por cifra
	sla a		;533a
	sla a		;533c
	sla a		;533e
	ld b,000h		;5340
	ld c,a			;5342
	ld hl,0907eh		;5343
	add hl,bc			;5346
	push hl			;5347
	ld bc,00008h		;5348
	call 0005ch		;534b   ; BIOS LDIRVM - Block transfers to VRAM from memory | la mitad de arriba
	pop hl			;534e
	pop de			;534f
	ld bc,00008h		;5350
	add hl,bc			;5353
	inc d			;5354
	call 0005ch		;5355   ; BIOS LDIRVM - Block transfers to VRAM from memory | y la de abajo
	ret			;5358
pregunta_promocion:		; La ventana "promociona / no promociona"
	ld a,(0e730h)		;5359   ; 0, partida; 1, demostracion; 2, repeticion
	cp 002h		;535c   ; en la repeticion no se pregunta
	jp z,promocion_grabada		;535e
	call espera_soltar		;5361   ; hasta que suelte
	ld a,0d1h		;5364   ; la mano, fuera
	ld hl,03b00h		;5366
	call 0004dh		;5369   ; BIOS WRTVRM - Writes data in VRAM
	ld a,0d1h		;536c
	ld hl,03b04h		;536e
	call 0004dh		;5371   ; BIOS WRTVRM - Writes data in VRAM
	ld a,0d1h		;5374
	ld hl,03b08h		;5376
	call 0004dh		;5379   ; BIOS WRTVRM - Writes data in VRAM
	ld a,001h		;537c   ; de entrada, si
	ld (0e467h),a		;537e   ; si promociona
	ld ix,08c8fh		;5381   ; la ventana (0x8C8F): 5 x 4 baldosas
	ld hl,01102h		;5385
	ld bc,00405h		;5388
	call pinta_mapa		;538b   ; y lo pinta
	ld hl,03b50h		;538e   ; el sprite 20, la flecha
	ld a,088h		;5391   ; en la linea de "si"
	call 0004dh		;5393   ; BIOS WRTVRM - Writes data in VRAM
L_5396:
	ld a,(0e488h)		;5396   ; si hay algo sonando
	or a			;5399   ; que haya siempre algo sonando
	call z,sonido_espera		;539a   ; el pip de la espera
	call lee_boton		;539d   ; algun boton?
	jr nz,L_53AF		;53a0   ; el boton confirma
	call lee_palanca		;53a2   ; hacia donde empuja
	cp 001h		;53a5   ; arriba
	jr z,L_53C3		;53a7
	cp 005h		;53a9   ; abajo
	jr z,L_53D2		;53ab
	jr L_5396		;53ad
L_53AF:
	ld hl,01102h		;53af   ; borra la ventana
	ld bc,00405h		;53b2
	ld a,063h		;53b5   ; con la baldosa vacia
	call rellena_baldosa		;53b7   ; lo rellena
	ld hl,03b50h		;53ba
	ld a,0d1h		;53bd   ; y la flecha, fuera
	call 0004dh		;53bf   ; BIOS WRTVRM - Writes data in VRAM
	ret			;53c2
L_53C3:
	ld a,001h		;53c3   ; promociona
	ld (0e467h),a		;53c5   ; si promociona
	ld hl,03b50h		;53c8
	ld a,088h		;53cb   ; la flecha, arriba
	call 0004dh		;53cd   ; BIOS WRTVRM - Writes data in VRAM
	jr L_5396		;53d0
L_53D2:
	xor a			;53d2   ; no promociona
	ld (0e467h),a		;53d3   ; si promociona
	ld hl,03b50h		;53d6
	ld a,098h		;53d9   ; la flecha, abajo
	call 0004dh		;53db   ; BIOS WRTVRM - Writes data in VRAM
	jr L_5396		;53de
ret_suelto:		; Un ret al que no llega nadie
	ret			;53e0
promocion_grabada:		; En la repeticion, la respuesta esta en la lista
	ld hl,(0d002h)		;53e1   ; donde acaba la lista de jugadas
	inc hl			;53e4   ; el tercer byte de la jugada
	inc hl			;53e5
	ld a,(hl)			;53e6
	ld (0e467h),a		;53e7   ; si promociona
	ret			;53ea
cuantas_jugador:		; El numero de piezas iguales (A) en la fila H de la mesa del jugador
	ld l,0f0h		;53eb   ; la columna 30 de la pantalla
	cp 002h		;53ed   ; con una o ninguna no se pone numero
	jr c,L_5431		;53ef
	call prepara_numero		;53f1   ; donde va
	ld hl,08f5eh		;53f4   ; las cifras del jugador, del 2 al 10
L_53F7:
	add hl,bc			;53f7
	ld bc,00008h		;53f8
	push hl			;53fb
	push de			;53fc
	call 0005ch		;53fd   ; BIOS LDIRVM - Block transfers to VRAM from memory | la mitad de arriba
	pop de			;5400
	pop hl			;5401
	ld bc,00008h		;5402
	add hl,bc			;5405
	inc d			;5406
	call 0005ch		;5407   ; BIOS LDIRVM - Block transfers to VRAM from memory | y la de abajo
	ret			;540a
cuantas_ordenador:		; Lo mismo en la mesa del ordenador, con las cifras del reves
	ld l,010h		;540b   ; la columna 2
	cp 002h		;540d
	jr c,L_5431		;540f
	call prepara_numero		;5411   ; donde va
	ld hl,08feeh		;5414   ; las del ordenador, del reves
	jr L_53F7		;5417
prepara_numero:		; A la direccion de pantalla y al dibujo de la cifra; de diez no pasa
	sla h		;5419   ; dos filas por pieza
	dec h			;541b
	ex de,hl			;541c
	cp 00bh		;541d   ; diez como mucho
	jr c,L_5423		;541f
	ld a,00ah		;5421
L_5423:
	dec a			;5423   ; el primer dibujo es el 2
	dec a			;5424
	sla a		;5425   ; dieciseis bytes por cifra
	sla a		;5427
	sla a		;5429
	sla a		;542b
	ld c,a			;542d
	ld b,000h		;542e
	ret			;5430
L_5431:
	sla h		;5431
	dec h			;5433
	ld a,0ffh		;5434   ; todo blanco: el fondo de la mesa, sin numero
	ld bc,00008h		;5436
	call 00056h		;5439   ; BIOS FILVRM - Fills VRAM with value
	ld a,0ffh		;543c
	inc h			;543e
	ld bc,00008h		;543f
	call 00056h		;5442   ; BIOS FILVRM - Fills VRAM with value
	ret			;5445

; ----------------------------------------------------------------------
; ===== LA DEMOSTRACION =====
; ----------------------------------------------------------------------
demostracion:		; La partida de muestra: 19 vueltas de dos jugadas (0x5528)
	xor a			;5446
	ld (0e733h),a		;5447   ; si alguien toca algo, se deja
	ld b,013h		;544a   ; diecinueve vueltas
	ld ix,05528h		;544c   ; diez bytes cada una
L_5450:
	push bc			;5450
	push ix		;5451
	ld hl,(0e477h)		;5453   ; el numero de jugada que se ensenia
	call pinta_contador		;5456   ; el numero de jugada
	ld hl,01003h		;5459
	ld (0e4f7h),hl		;545c   ; ancho y alto del dibujo
	ld hl,01640h		;545f   ; el turno, abajo
	ld de,086ceh		;5462
	ld a,091h		;5465
	call pinta_letras		;5467   ; las letras
	ld a,00ah		;546a
	call espera		;546c   ; un momento
	pop ix		;546f
	push ix		;5471
	ld a,(ix+000h)		;5473   ; la pieza que mueve el jugador
	ld (0e71ah),a		;5476   ; la pieza que lleva la mano
	ld a,(ix+001h)		;5479   ; de que columna
	ld (0e442h),a		;547c   ; la columna de donde salio la pieza
	ld a,(ix+002h)		;547f   ; de que fila
	ld (0e445h),a		;5482   ; la fila de donde salio la pieza
	ld a,(ix+003h)		;5485   ; a que columna
	ld (0e441h),a		;5488   ; la columna donde esta la mano
	ld a,(ix+004h)		;548b   ; y a que fila
	ld (0e444h),a		;548e   ; la fila donde esta la mano
	call jugada_de_muestra		;5491   ; la jugada de abajo
	ld a,(0e733h)		;5494   ; han tocado algo
	or a			;5497   ; han tocado: fuera
	jp nz,L_5524		;5498
	ld a,014h		;549b
	call espera		;549d   ; un momento
	ld hl,(0e477h)		;54a0   ; el numero de jugada que se ensenia
	inc hl			;54a3
	ld (0e477h),hl		;54a4   ; el numero de jugada que se ensenia
	call pinta_contador		;54a7   ; el numero de jugada
	ld hl,01003h		;54aa
	ld (0e4f7h),hl		;54ad   ; el turno, arriba
	ld hl,01640h		;54b0
	ld de,0867eh		;54b3
	ld a,071h		;54b6
	call pinta_letras		;54b8   ; las letras
	ld a,00ah		;54bb
	call espera		;54bd   ; un momento
	pop ix		;54c0
	push ix		;54c2
	ld a,(ix+005h)		;54c4   ; la pieza del ordenador
	ld (0e486h),a		;54c7   ; la pieza como queda
	ld (0e487h),a		;54ca   ; la pieza como estaba
	xor a			;54cd
	ld (0e483h),a		;54ce   ; lo que queda alli
	ld a,(ix+006h)		;54d1   ; de que columna
	ld (0e481h),a		;54d4   ; fila y columna de donde sale
	ld (0e45ch),a		;54d7   ; columna de salida (0xFF, de la mano)
	ld a,(ix+007h)		;54da   ; de que fila
	ld (0e482h),a		;54dd   ; la columna de donde sale
	ld (0e45fh),a		;54e0   ; fila de salida, o que pieza de la mano
	ld a,(ix+008h)		;54e3   ; a que columna
	ld (0e484h),a		;54e6   ; fila y columna de llegada
	ld a,(ix+009h)		;54e9   ; y a que fila
	ld (0e485h),a		;54ec   ; la columna de llegada
	call anima_ordenador		;54ef   ; la ensenia parpadeando
	ld a,(0e733h)		;54f2   ; han tocado algo
	or a			;54f5   ; han tocado: fuera
	jp nz,L_5524		;54f6
	ld a,(0e484h)		;54f9   ; fila y columna de llegada
	ld d,a			;54fc
	ld a,(0e485h)		;54fd   ; la columna de llegada
	ld e,a			;5500
	call casilla_de		;5501   ; el numero de casilla
	call prueba_ordenador		;5504   ; pieza del ordenador en el tablero de pruebas
	ld a,(0e486h)		;5507   ; la pieza como queda
	ld (hl),a			;550a   ; la pieza, en su sitio del tablero de pruebas
	ld hl,(0e477h)		;550b   ; el numero de jugada que se ensenia
	inc hl			;550e
	ld (0e477h),hl		;550f   ; el numero de jugada que se ensenia
	pop ix		;5512
	ld bc,0000ah		;5514   ; la vuelta siguiente
	add ix,bc		;5517
	pop bc			;5519
	dec b			;551a
	jp nz,L_5450		;551b
	ld a,014h		;551e   ; al final, casi un segundo quieta
	call espera		;5520   ; un momento
	ret			;5523
L_5524:
	pop ix		;5524
	pop bc			;5526
	ret			;5527

; ----------------------------------------------------------------------
; DATOS jugadas_demostracion: 19 vueltas de dos jugadas: pieza, columna y fila
;   de salida, columna y fila de llegada. No juega el ordenador: es una
;   partida escrita
;   0x5528..0x55e6  (190 bytes)
DATA_jugadas_demostracion:
	defb 008h,003h,007h,003h,006h	; 5528
	defb 017h,002h,003h,002h,004h	; 552d
	defb 005h,003h,009h,004h,008h	; 5532
	defb 017h,007h,003h,007h,004h	; 5537
	defb 005h,004h,008h,003h,007h	; 553c
	defb 014h,003h,001h,004h,002h	; 5541
	defb 005h,007h,009h,006h,008h	; 5546
	defb 014h,007h,001h,006h,002h	; 554b
	defb 004h,004h,009h,003h,008h	; 5550
	defb 017h,005h,003h,005h,004h	; 5555
	defb 008h,005h,007h,005h,006h	; 555a
	defb 013h,006h,001h,007h,002h	; 555f
	defb 001h,005h,009h,004h,009h	; 5564
	defb 010h,005h,001h,006h,001h	; 5569
	defb 004h,006h,009h,005h,008h	; 556e
	defb 017h,003h,003h,003h,004h	; 5573
	defb 008h,008h,007h,008h,006h	; 5578
	defb 013h,004h,001h,005h,002h	; 557d
	defb 008h,007h,007h,007h,006h	; 5582
	defb 014h,006h,002h,007h,003h	; 5587
	defb 008h,004h,007h,004h,006h	; 558c
	defb 017h,006h,003h,006h,004h	; 5591
	defb 003h,002h,008h,003h,009h	; 5596
	defb 012h,008h,002h,007h,001h	; 559b
	defb 004h,005h,008h,004h,007h	; 55a0
	defb 013h,005h,002h,006h,003h	; 55a5
	defb 005h,006h,008h,007h,007h	; 55aa
	defb 012h,007h,001h,004h,004h	; 55af
	defb 003h,003h,009h,004h,008h	; 55b4
	defb 010h,006h,001h,007h,001h	; 55b9
	defb 001h,004h,009h,003h,009h	; 55be
	defb 010h,007h,001h,008h,002h	; 55c3
	defb 001h,003h,009h,002h,008h	; 55c8
	defb 017h,002h,004h,002h,005h	; 55cd
	defb 008h,009h,007h,009h,006h	; 55d2
	defb 014h,004h,002h,003h,003h	; 55d7
	defb 005h,007h,007h,006h,006h	; 55dc
	defb 017h,003h,004h,003h,005h	; 55e1

; ======================================================================
; CODIGO 0x55e6..0x584e  (616 bytes)
; ======================================================================


jugada_de_muestra:		; Mueve la mano del jugador en la demostracion
	ld hl,08d60h		;55e6   ; la mano abierta
	ld de,01800h		;55e9
	ld bc,00060h		;55ec
	call 0005ch		;55ef   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld a,(0e71ah)		;55f2   ; la pieza que lleva la mano
	push af			;55f5
	xor a			;55f6
	ld (0e71ah),a		;55f7   ; la pieza que lleva la mano
	call lleva_la_mano		;55fa   ; hasta la pieza
	call sonido_coger		;55fd   ; el sonido de coger
	ld a,(0e442h)		;5600   ; la columna de donde salio la pieza
	ld d,a			;5603
	ld a,(0e445h)		;5604   ; la fila de donde salio la pieza
	ld e,a			;5607
	call casilla_de		;5608   ; el numero de casilla
	call prueba_jugador		;560b   ; pieza del jugador en el tablero de pruebas
	xor a			;560e
	ld (hl),a			;560f   ; fuera del tablero de pruebas
	ld a,00ah		;5610
	call espera		;5612   ; un momento
	ld hl,08e00h		;5615   ; la mano que lleva algo
	ld de,01800h		;5618
	ld bc,00060h		;561b
	call 0005ch		;561e   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop af			;5621
	ld (0e71ah),a		;5622   ; la pieza que lleva la mano
	ld a,(0e441h)		;5625   ; la columna donde esta la mano
	ld (0e442h),a		;5628   ; la columna de donde salio la pieza
	ld a,(0e444h)		;562b   ; la fila donde esta la mano
	ld (0e445h),a		;562e   ; la fila de donde salio la pieza
	call lleva_la_mano		;5631   ; hasta el destino
	call golpe_de_pieza		;5634   ; el golpe de la pieza
	ld a,(0e441h)		;5637   ; la columna donde esta la mano
	ld d,a			;563a
	ld a,(0e445h)		;563b   ; la fila de donde salio la pieza
	ld e,a			;563e
	call casilla_de		;563f   ; el numero de casilla
	call prueba_jugador		;5642   ; pieza del jugador en el tablero de pruebas
	ld a,(0e71ah)		;5645   ; la pieza que lleva la mano
	ld (hl),a			;5648   ; la pieza, en su sitio
	ld a,00ah		;5649
	call espera		;564b   ; un momento
	ld a,0d1h		;564e   ; la mano, fuera
	ld hl,03b00h		;5650
	call 0004dh		;5653   ; BIOS WRTVRM - Writes data in VRAM
	ld a,0d1h		;5656
	ld hl,03b04h		;5658
	call 0004dh		;565b   ; BIOS WRTVRM - Writes data in VRAM
	ld a,0d1h		;565e
	ld hl,03b08h		;5660
	call 0004dh		;5663   ; BIOS WRTVRM - Writes data in VRAM
	ret			;5666
anima_ordenador:		; La jugada del ordenador: parpadea tres veces donde estaba y tres donde llega
	call sonido_coger		;5667   ; el sonido de coger
	ld b,003h		;566a   ; tres veces
L_566C:
	push bc			;566c
	ld a,(0e487h)		;566d   ; la pieza como estaba
	ld hl,(0e481h)		;5670   ; fila y columna de donde sale
	call pinta_pieza		;5673   ; se ve
	ld a,004h		;5676
	call espera		;5678   ; un momento
	ld a,(0e483h)		;567b   ; lo que queda alli
	ld hl,(0e481h)		;567e   ; fila y columna de donde sale
	call pinta_pieza		;5681   ; y no se ve
	ld a,003h		;5684
	call espera		;5686   ; un momento
	pop bc			;5689
	djnz L_566C		;568a
	xor a			;568c
	ld (0e49ch),a		;568d   ; (no se vuelve a mirar)
	ld a,002h		;5690
	call espera		;5692   ; un momento
	ld a,(0e45ch)		;5695   ; columna de salida (0xFF, de la mano)
	cp 0ffh		;5698   ; si sale de la mano no hay casilla que vaciar
	jr z,L_56AE		;569a
	ld d,a			;569c
	ld a,(0e45fh)		;569d   ; fila de salida, o que pieza de la mano
	ld e,a			;56a0
	call casilla_de		;56a1   ; el numero de casilla
	call prueba_ordenador		;56a4   ; pieza del ordenador en el tablero de pruebas
	ld (0e71ah),a		;56a7   ; la pieza que lleva la mano
	xor a			;56aa
	ld (hl),a			;56ab   ; fuera del tablero de pruebas
	jr L_56C0		;56ac
L_56AE:
	ld a,(0e45fh)		;56ae   ; fila de salida, o que pieza de la mano
	sub 018h		;56b1   ; el numero de pieza
	neg		;56b3
	ld (0e71ah),a		;56b5   ; la pieza que lleva la mano
	ld e,a			;56b8
	ld d,000h		;56b9
	ld hl,0e429h		;56bb   ; 0xE429 + numero: la mano del ordenador
	add hl,de			;56be   ; una menos
	dec (hl)			;56bf
L_56C0:
	call golpe_de_pieza		;56c0   ; el golpe de la pieza
	ld b,003h		;56c3   ; tres veces en el destino
L_56C5:
	push bc			;56c5
	ld a,(0e486h)		;56c6   ; la pieza como queda
	ld hl,(0e484h)		;56c9   ; fila y columna de llegada
	call pinta_pieza		;56cc   ; se ve
	ld a,004h		;56cf
	call espera		;56d1   ; un momento
	xor a			;56d4
	ld hl,(0e484h)		;56d5   ; fila y columna de llegada
	call pinta_pieza		;56d8   ; y no se ve
	ld a,003h		;56db
	call espera		;56dd   ; un momento
	pop bc			;56e0
	djnz L_56C5		;56e1
	ld a,(0e486h)		;56e3   ; la pieza como queda
	ld hl,(0e484h)		;56e6   ; fila y columna de llegada
	call pinta_pieza		;56e9   ; al final se queda
	xor a			;56ec
	ld (0e49ch),a		;56ed   ; (no se vuelve a mirar)
	ret			;56f0

; ----------------------------------------------------------------------
; ===== CINTA Y REPETICION =====
; ----------------------------------------------------------------------
espera:		; A veces 5000 vueltas de reloj
	push af			;56f1
	ld bc,01388h		;56f2   ; 5000 vueltas: cuatro centesimas de segundo
L_56F5:
	dec bc			;56f5
	ld a,b			;56f6
	or c			;56f7
	jr nz,L_56F5		;56f8
	pop af			;56fa
	dec a			;56fb
	jr nz,espera		;56fc
	ret			;56fe
multiplica:		; HL = H x E
	ld d,000h		;56ff
	ld l,d			;5701
	ld b,008h		;5702   ; ocho bits
L_5704:
	add hl,hl			;5704
	jr nc,L_5708		;5705
	add hl,de			;5707
L_5708:
	djnz L_5704		;5708
	ret			;570a
carga_cinta:		; F4: carga una partida de la cinta
	push af			;570b   ; guarda todo: se llama desde la mitad de la partida
	push bc			;570c
	push de			;570d
	push hl			;570e
	push ix		;570f
	push iy		;5711
	ld ix,05864h		;5713   ; "LOADING!"
	ld hl,01608h		;5717
	ld bc,0020bh		;571a
	call pinta_mapa		;571d   ; y lo pinta
L_5720:
	call 000e1h		;5720   ; BIOS TAPION - Reads the header block after turning the cassette motor on | arranca la cinta y busca la cabecera
	jp c,error_de_cinta		;5723
	call 000e4h		;5726   ; BIOS TAPIN - Reads data from the tape
	jp c,error_de_cinta		;5729
	cp 0abh		;572c   ; el primer byte tiene que ser 0xAB
	jr nz,L_5720		;572e   ; si no lo es, busca otra cabecera
	call 000e4h		;5730   ; BIOS TAPIN - Reads data from the tape
	jp c,error_de_cinta		;5733
	ld (0d000h),a		;5736   ; los cuatro de delante: opcion
	call 000e4h		;5739   ; BIOS TAPIN - Reads data from the tape
	jp c,error_de_cinta		;573c
	ld (0d001h),a		;573f   ; libro
	call 000e4h		;5742   ; BIOS TAPIN - Reads data from the tape
	jp c,error_de_cinta		;5745
	ld (0d002h),a		;5748   ; y donde acaba la lista
	call 000e4h		;574b   ; BIOS TAPIN - Reads data from the tape
	jp c,error_de_cinta		;574e
	ld (0d003h),a		;5751   ; la mitad alta de donde acaba la lista
	and 0f0h		;5754
	cp 0d0h		;5756   ; tiene que estar entre 0xD000 y 0xDFFF: es lo unico que comprueba
	jp nz,error_de_cinta		;5758
	ld hl,0d004h		;575b   ; las jugadas
L_575E:
	ld a,(0d002h)		;575e   ; donde acaba la lista de jugadas
	cp l			;5761   ; hasta donde diga
	jr nz,L_576A		;5762
	ld a,(0d003h)		;5764   ; la mitad alta de donde acaba la lista
	cp h			;5767
	jr z,L_5776		;5768
L_576A:
	push hl			;576a
	call 000e4h		;576b   ; BIOS TAPIN - Reads data from the tape
	pop hl			;576e
	jp c,error_de_cinta		;576f
	ld (hl),a			;5772   ; a la memoria
	inc hl			;5773
	jr L_575E		;5774
L_5776:
	call 000e7h		;5776   ; BIOS TAPIOF - Stops reading from the tape
	xor a			;5779
	call 000f3h		;577a   ; BIOS STMOTR - Sets the cassette motor action
	ld ix,058a6h		;577d   ; borra el letrero
	ld hl,01608h		;5781
	ld bc,0020bh		;5784
	call pinta_mapa		;5787   ; y lo pinta
	pop iy		;578a
	pop ix		;578c
	pop hl			;578e
	pop de			;578f
	pop bc			;5790
	pop af			;5791
	ret			;5792
graba_cinta:		; F3: graba la partida en la cinta
	push af			;5793
	push bc			;5794
	push de			;5795
	push hl			;5796
	push ix		;5797
	push iy		;5799
	ld ix,0587ah		;579b   ; "SAVING!"
	ld hl,01608h		;579f
	ld bc,0020bh		;57a2
	call pinta_mapa		;57a5   ; y lo pinta
	ld a,(0d003h)		;57a8   ; si la lista no acaba entre 0xD000 y 0xDFFF, no la graba
	and 0f0h		;57ab
	cp 0d0h		;57ad
	jp nz,error_de_cinta		;57af
	xor a			;57b2   ; cabecera corta
	call 000eah		;57b3   ; BIOS TAPOON - Turns on the cassette motor and writes the header
	jp c,error_de_cinta		;57b6
	ld a,0abh		;57b9   ; la marca, 0xAB
	call 000edh		;57bb   ; BIOS TAPOUT - Writes data on the tape
	jp c,error_de_cinta		;57be
	ld hl,0d000h		;57c1   ; desde el primer byte
L_57C4:
	push hl			;57c4
	ld a,(hl)			;57c5
	call 000edh		;57c6   ; BIOS TAPOUT - Writes data on the tape
	pop hl			;57c9
	jp c,error_de_cinta		;57ca
	inc hl			;57cd
	ld a,(0d002h)		;57ce   ; hasta donde acaba la lista
	cp l			;57d1
	jr nz,L_57C4		;57d2
	ld a,(0d003h)		;57d4   ; la mitad alta de donde acaba la lista
	cp h			;57d7
	jr nz,L_57C4		;57d8
	call 000f0h		;57da   ; BIOS TAPOOF - Stops writing on the tape
	xor a			;57dd
	call 000f3h		;57de   ; BIOS STMOTR - Sets the cassette motor action
	ld ix,058a6h		;57e1   ; borra el letrero
	ld hl,01608h		;57e5
	ld bc,0020bh		;57e8
	call pinta_mapa		;57eb   ; y lo pinta
	pop iy		;57ee
	pop ix		;57f0
	pop hl			;57f2
	pop de			;57f3
	pop bc			;57f4
	pop af			;57f5
	ret			;57f6
error_de_cinta:		; "TAPE ERRO!" y espera un boton
	xor a			;57f7
	call 000f3h		;57f8   ; BIOS STMOTR - Sets the cassette motor action
	ld ix,05890h		;57fb   ; "TAPE ERRO!"
	ld hl,01608h		;57ff
	ld bc,0020bh		;5802
	call pinta_mapa		;5805   ; y lo pinta
L_5808:
	ld a,(0e488h)		;5808   ; si hay algo sonando
	or a			;580b
	call z,sonido_espera		;580c   ; que haya siempre algo sonando
	call lee_boton		;580f   ; algun boton?
	or a			;5812
	jr z,L_5808		;5813   ; hasta que se pulse
	ld ix,058a6h		;5815   ; borra el letrero
	ld hl,01608h		;5819
	ld bc,0020bh		;581c
	call pinta_mapa		;581f   ; y lo pinta
	pop iy		;5822
	pop ix		;5824
	pop hl			;5826
	pop de			;5827
	pop bc			;5828
	pop af			;5829
	ret			;582a
empieza_repeticion:		; F5: vuelve a jugar desde el principio la lista de 0xD000
	ld ix,0584eh		;582b   ; el rotulo de la repeticion
	ld hl,01608h		;582f
	ld bc,0020bh		;5832
	call pinta_rotulo_rep		;5835   ; el rotulo
	ld a,002h		;5838   ; en modo 2
	ld (0e730h),a		;583a   ; 0, partida; 1, demostracion; 2, repeticion
	ld a,(0d000h)		;583d   ; con la opcion que se jugo
	ld (0e465h),a		;5840   ; la opcion elegida, de 1 a 10
	ld hl,(0d002h)		;5843   ; donde acaba lo grabado
	ld (0e734h),hl		;5846   ; donde acaba lo grabado
	xor a			;5849
	ld (0e736h),a		;584a   ; 1 = repeticion seguida, sin esperar
	ret			;584d

; ----------------------------------------------------------------------
; DATOS rotulo_repeticion_mapa: Dos filas de once baldosas de 0x5914: "saigen
;   moodo" (再現モード), modo repeticion
;   0x584e..0x5864  (22 bytes)
DATA_rotulo_repeticion_mapa:
	defb 001h,003h,005h,007h,009h,000h,000h,000h,000h,000h,000h	; 584e  ...........
	defb 002h,004h,006h,008h,00ah,000h,000h,000h,000h,000h,000h	; 5859  ...........

; ----------------------------------------------------------------------
; DATOS texto_loading: Dos filas de once: "LOADING!"
;   0x5864..0x587a  (22 bytes)
DATA_texto_loading:
	defb 0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah	; 5864  ...........
	defb 0f8h,0a1h,0f4h,0a8h,0b0h,0a7h,0b1h,0f6h,0aah,0aah,0aah	; 586f  ...........

; ----------------------------------------------------------------------
; DATOS texto_saving: "SAVING!"
;   0x587a..0x5890  (22 bytes)
DATA_texto_saving:
	defb 0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah	; 587a  ...........
	defb 09ch,0f4h,0f7h,0b0h,0a7h,0b1h,0f6h,0aah,0aah,0aah,0aah	; 5885  ...........

; ----------------------------------------------------------------------
; DATOS texto_tape_error: "TAPE ERRO!": le falta una R
;   0x5890..0x58a6  (22 bytes)
DATA_texto_tape_error:
	defb 0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah	; 5890  ...........
	defb 09eh,0f4h,0a5h,09fh,0aah,09fh,0a6h,0a6h,0a1h,0f6h,0aah	; 589b  ...........

; ----------------------------------------------------------------------
; DATOS rotulo_turno: "no teban", el turno de; va detras de "anata" o "COM"
;   0x58a6..0x58bc  (22 bytes)
DATA_rotulo_turno:
	defb 091h,093h,095h,08dh,083h,08fh,0aah,0aah,0aah,0aah,0aah	; 58a6  ...........
	defb 092h,094h,096h,08eh,084h,090h,0aah,0aah,0aah,0aah,0aah	; 58b1  ...........

; ======================================================================
; CODIGO 0x58bc..0x5914  (88 bytes)
; ======================================================================


pinta_rotulo_rep:		; Como 0x4D60, con las once baldosas de 0x5914
	push bc			;58bc
	push hl			;58bd
	ld b,c			;58be
L_58BF:
	push bc			;58bf
	push ix		;58c0
	push hl			;58c2
	ld a,(ix+000h)		;58c3
	call pinta_baldosa_rep		;58c6   ; una baldosa
	pop hl			;58c9
	pop ix		;58ca
	pop bc			;58cc
	inc l			;58cd
	inc ix		;58ce
	djnz L_58BF		;58d0
	pop hl			;58d2
	pop bc			;58d3
	inc h			;58d4
	djnz pinta_rotulo_rep		;58d5
	ret			;58d7
pinta_baldosa_rep:		; Una de las once baldosas de 0x5914
	push af			;58d8
	sla l		;58d9
	sla l		;58db
	sla l		;58dd
	push hl			;58df
	ld e,a			;58e0
	ld h,008h		;58e1   ; ocho bytes por dibujo
	call multiplica		;58e3   ; por
	ld bc,05914h		;58e6
	add hl,bc			;58e9
	pop de			;58ea
	push de			;58eb
	ld bc,00008h		;58ec
	call 0005ch		;58ef   ; BIOS LDIRVM - Block transfers to VRAM from memory | el dibujo
	pop de			;58f2
	pop af			;58f3
	push de			;58f4
	ld h,000h		;58f5
	ld l,a			;58f7
	ld bc,0596ch		;58f8   ; que colores lleva
	add hl,bc			;58fb
	ld e,(hl)			;58fc
	ld h,008h		;58fd
	call multiplica		;58ff   ; por
	ld bc,05977h		;5902
	add hl,bc			;5905
	pop de			;5906
	ex de,hl			;5907
	ld bc,02000h		;5908   ; la tabla de colores
	add hl,bc			;590b
	ex de,hl			;590c
	ld bc,00008h		;590d
	call 0005ch		;5910   ; BIOS LDIRVM - Block transfers to VRAM from memory | los colores
	ret			;5913

; ----------------------------------------------------------------------
; DATOS dibujos_repeticion: Once baldosas de 8 x 8
;   0x5914..0x596c  (88 bytes)
DATA_dibujos_repeticion:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 5914  ........
	defb 000h,07eh,018h,018h,018h,07eh,05ah,05ah	; 591c  .~...~ZZ
	defb 07eh,05ah,05ah,0ffh,042h,042h,042h,000h	; 5924  ~ZZ.BBB.
	defb 000h,0efh,049h,049h,04fh,049h,04fh,0e9h	; 592c  ..IIOIO.
	defb 04fh,046h,06eh,06ah,0cah,0d2h,093h,000h	; 5934  OFnj....
	defb 000h,07eh,07eh,018h,018h,018h,07eh,07eh	; 593c  .~~...~~
	defb 018h,018h,018h,018h,019h,01fh,00fh,000h	; 5944  ........
	defb 000h,000h,000h,000h,000h,000h,000h,07eh	; 594c  .......~
	defb 07eh,000h,000h,000h,000h,000h,000h,000h	; 5954  ~.......
	defb 000h,0c1h,0c5h,0c5h,0e4h,0f0h,0f8h,0dch	; 595c  ........
	defb 0cch,0c4h,0c0h,0c0h,0c0h,0c0h,0c0h,000h	; 5964  ........

; ----------------------------------------------------------------------
; DATOS colores_de_repeticion: Que juego de colores lleva cada una
;   0x596c..0x5977  (11 bytes)
DATA_colores_de_repeticion:
	defb 000h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; 596c  ...........

; ----------------------------------------------------------------------
; DATOS colores_repeticion: Dos juegos de ocho colores
;   0x5977..0x5987  (16 bytes)
DATA_colores_repeticion:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 5977  ........
	defb 071h,071h,071h,071h,071h,071h,071h,071h	; 597f  qqqqqqqq

; ======================================================================
; CODIGO 0x5987..0x5b3a  (435 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL TABLERO DE PRUEBAS Y LOS MAPAS DE ATAQUES =====
; ----------------------------------------------------------------------
copia_a_pruebas:		; El tablero de verdad y las manos, al tablero de pruebas
	ld hl,0e14fh		;5987   ; el del jugador
	ld de,0e24fh		;598a   ; el tablero de pruebas del jugador
	ld bc,00079h		;598d
	ldir		;5990
	ld hl,0e1c8h		;5992   ; el del ordenador
	ld de,0e341h		;5995   ; el tablero de pruebas del ordenador
	ld bc,00079h		;5998
	ldir		;599b
	ld hl,0e241h		;599d   ; y las dos manos
	ld de,0e433h		;59a0   ; las manos de prueba
	ld bc,0000eh		;59a3
	ldir		;59a6
	ret			;59a8
copia_de_pruebas:		; El tablero de pruebas, al de verdad
	ld hl,0e24fh		;59a9   ; el del jugador
	ld de,0e14fh		;59ac   ; el tablero del jugador
	ld bc,00079h		;59af
	ldir		;59b2
	ld hl,0e341h		;59b4   ; el del ordenador
	ld de,0e1c8h		;59b7   ; el tablero del ordenador
	ld bc,00079h		;59ba
	ldir		;59bd
	ld hl,0e433h		;59bf   ; y las dos manos
	ld de,0e241h		;59c2   ; las piezas en la mano del jugador
	ld bc,0000eh		;59c5
	ldir		;59c8
	ret			;59ca
borra_ataques:		; Pone a cero los mapas de ataques
	ld hl,0e2c8h		;59cb   ; cuantos ataques, del jugador
	ld de,0e000h		;59ce   ; la pieza mas barata del jugador que llega a cada casilla
	ld ix,0e3bah		;59d1   ; y del ordenador
	ld iy,0e079h		;59d5   ; la mas barata que ataca, del ordenador
	ld b,079h		;59d9   ; las 121 casillas
L_59DB:
	xor a			;59db
	ld (hl),a			;59dc
	ld (ix+000h),a		;59dd
	ld a,063h		;59e0   ; 0x63: no ataca ninguna
	ld (de),a			;59e2
	ld (iy+000h),a		;59e3
	inc hl			;59e6
	inc de			;59e7
	inc ix		;59e8
	inc iy		;59ea
	djnz L_59DB		;59ec
	ret			;59ee
ataques_del_jugador:		; Cuenta a que casillas llegan las piezas del jugador
	ld a,00bh		;59ef   ; la primera casilla es la 12
	ld (0e0f2h),a		;59f1   ; la casilla que se mira
siguiente_del_jugador:		; La siguiente casilla con pieza suya
	ld a,(0e0f2h)		;59f4   ; la casilla que se mira
	inc a			;59f7
	cp 06dh		;59f8   ; de la 12 a la 108
	ret nc			;59fa
	ld (0e0f2h),a		;59fb   ; la casilla que se mira
	call prueba_jugador		;59fe   ; pieza del jugador en el tablero de pruebas
	ld (0e0f3h),a		;5a01   ; la pieza que ataca
	cp 001h		;5a04   ; vacia
	jr c,siguiente_del_jugador		;5a06
	cp 010h		;5a08   ; borde
	jr nc,siguiente_del_jugador		;5a0a
	sla a		;5a0c   ; dos bytes por pieza
	ld c,a			;5a0e
	ld b,000h		;5a0f
	ld ix,08166h		;5a11   ; su lista de pasos
	add ix,bc		;5a15
	ld e,(ix+000h)		;5a17
	ld d,(ix+001h)		;5a1a
	ld (0e0f6h),de		;5a1d   ; por donde va la lista de pasos
	ld ix,05b6eh		;5a21   ; su rutina
	add ix,bc		;5a25
	ld l,(ix+000h)		;5a27
	ld h,(ix+001h)		;5a2a
	ld (0e0f4h),hl		;5a2d   ; su rutina, tambien en memoria
	jp (hl)			;5a30   ; a su rutina
ataca_por_pasos:		; Piezas que dan un paso: la lista de 0x8166
	ld b,009h		;5a31   ; nueve como mucho
L_5A33:
	push bc			;5a33
	ld hl,(0e0f6h)		;5a34   ; por donde va la lista de pasos
	ld a,(hl)			;5a37
	inc hl			;5a38
	ld (0e0f6h),hl		;5a39   ; por donde va la lista de pasos
	or a			;5a3c   ; un cero acaba la lista
	jr nz,L_5A42		;5a3d
	pop bc			;5a3f
	jr siguiente_del_jugador		;5a40
L_5A42:
	ld hl,0e0f2h		;5a42   ; la casilla que se mira
	add a,(hl)			;5a45   ; la casilla a la que llega
	or a			;5a46
	jr c,L_5A50		;5a47   ; se sale por arriba
	cp 079h		;5a49   ; o por abajo
	jr nc,L_5A50		;5a4b
	call apunta_ataque_jugador		;5a4d   ; apunta que llega
L_5A50:
	pop bc			;5a50
	djnz L_5A33		;5a51
	jp siguiente_del_jugador		;5a53
apunta_ataque_jugador:		; Una pieza mas llega a la casilla A; guarda la que menos vale
	call ataques_jugador		;5a56   ; cuantas del jugador llegan ahi
	inc (hl)			;5a59   ; una mas
	ld hl,0e000h		;5a5a   ; la pieza mas barata del jugador que llega a cada casilla
	add hl,de			;5a5d
	push de			;5a5e
	ld a,(hl)			;5a5f
	cp 063h		;5a60   ; es la primera que llega
	jr z,L_5A67		;5a62
	call valor_de_captura		;5a64   ; lo que vale la que habia
L_5A67:
	ld c,a			;5a67
	ld a,(0e0f3h)		;5a68   ; la pieza que ataca
	call valor_de_captura		;5a6b   ; lo que vale esta
	pop de			;5a6e
	cp c			;5a6f   ; se queda la mas barata
	ret nc			;5a70
	ld a,(0e0f3h)		;5a71   ; la pieza que ataca
	ld (hl),a			;5a74
	ret			;5a75
ataca_lanza:		; La lanza: una linea hacia delante
	ld a,0f5h		;5a76   ; -11: una fila hacia arriba
	ld (0e0ffh),a		;5a78   ; el paso de la linea
	call ataca_en_linea		;5a7b   ; recorre la linea
	jp siguiente_del_jugador		;5a7e
ataca_en_linea:		; Hasta ocho casillas en una direccion, o hasta tropezar
	ld b,008h		;5a81   ; ocho casillas como mucho
	ld a,(0e0f2h)		;5a83   ; la casilla que se mira
	ld (0e0feh),a		;5a86   ; la casilla de la linea
L_5A89:
	push bc			;5a89
	ld ix,0e0feh		;5a8a   ; la casilla de la linea
	ld a,(ix+000h)		;5a8e
	add a,(ix+001h)		;5a91   ; un paso mas
	ld (ix+000h),a		;5a94
	call apunta_ataque_jugador		;5a97   ; apunta que llega
	ld hl,0e24fh		;5a9a   ; el tablero de pruebas del jugador
	add hl,de			;5a9d
	ld a,(hl)			;5a9e
	or a			;5a9f   ; tropieza con una suya
	jr nz,L_5AB0		;5aa0
	ld hl,0e341h		;5aa2   ; el tablero de pruebas del ordenador
	add hl,de			;5aa5
	ld a,(hl)			;5aa6
	or a			;5aa7   ; tropieza con una del ordenador
	jr nz,L_5AAE		;5aa8
	pop bc			;5aaa
	djnz L_5A89		;5aab
	ret			;5aad
L_5AAE:
	pop bc			;5aae
	ret			;5aaf
L_5AB0:
	cp 063h		;5ab0   ; borde: se acabo
	jr z,L_5AAE		;5ab2
	ld c,a			;5ab4
	ld a,(0e0ffh)		;5ab5   ; el paso de la linea
	cp 0f4h		;5ab8   ; -12: diagonal
	jr z,L_5ADA		;5aba
	cp 0f6h		;5abc   ; -10: diagonal
	jr z,L_5ADA		;5abe
	cp 00ah		;5ac0   ; 10: diagonal, hacia abajo
	jr z,L_5AF7		;5ac2
	cp 00ch		;5ac4   ; 12: diagonal, hacia abajo
	jr z,L_5AF7		;5ac6
	cp 0f5h		;5ac8   ; -11: arriba
	jr z,L_5B0A		;5aca
	cp 0ffh		;5acc   ; -1: de lado
	jr z,L_5B19		;5ace
	cp 001h		;5ad0   ; 1: de lado
	jr z,L_5B19		;5ad2
	cp 00bh		;5ad4   ; 11: abajo
	jr z,L_5B19		;5ad6
	jr L_5AAE		;5ad8
L_5ADA:
	ld a,c			;5ada   ; diagonal hacia arriba: que haya detras una que empuje
	cp 003h		;5adb   ; ni rey ni torre
	jr c,L_5AAE		;5add
	cp 009h		;5adf   ; las promovidas y el dragon, si
	jr nc,L_5AE7		;5ae1
	cp 006h		;5ae3   ; ni caballo, lanza o peon
	jr nc,L_5AAE		;5ae5
L_5AE7:
	ld a,(0e0feh)		;5ae7   ; la casilla de detras cuenta como atacada una vez mas
	ld ix,0e0ffh		;5aea   ; el paso de la linea
	add a,(ix+000h)		;5aee
	call ataques_jugador		;5af1   ; cuantas del jugador llegan ahi
	inc (hl)			;5af4
	jr L_5AAE		;5af5
L_5AF7:
	ld a,c			;5af7   ; diagonal hacia abajo: alfil, plata o los dos dragones
	cp 003h		;5af8
	jr z,L_5AE7		;5afa
	cp 005h		;5afc
	jr z,L_5AE7		;5afe
	cp 009h		;5b00
	jr z,L_5AE7		;5b02
	cp 00ah		;5b04
	jr z,L_5AE7		;5b06
	jr L_5AAE		;5b08
L_5B0A:
	ld a,c			;5b0a
	cp 003h		;5b0b   ; hacia arriba, el alfil no empuja
	jr z,L_5AAE		;5b0d
	cp 001h		;5b0f   ; ni el rey
	jr z,L_5AAE		;5b11
	cp 006h		;5b13   ; ni el caballo
	jr z,L_5AAE		;5b15
	jr L_5AE7		;5b17
L_5B19:
	ld a,c			;5b19   ; de lado o hacia abajo: torre, oro y promovidas
	cp 009h		;5b1a
	jr nc,L_5AE7		;5b1c
	cp 002h		;5b1e
	jr z,L_5AE7		;5b20
	cp 004h		;5b22
	jr z,L_5AE7		;5b24
	jr L_5AAE		;5b26
cuatro_lineas:		; Las cuatro direcciones que hay en IY
	ld b,004h		;5b28   ; cuatro direcciones
L_5B2A:
	push bc			;5b2a
	ld a,(iy+000h)		;5b2b
	ld (0e0ffh),a		;5b2e   ; el paso de la linea
	call ataca_en_linea		;5b31   ; recorre la linea
	inc iy		;5b34
	pop bc			;5b36
	djnz L_5B2A		;5b37
	ret			;5b39

; ----------------------------------------------------------------------
; DATOS direcciones_ataque: Las cuatro rectas (-11, 11, -1, 1) y las cuatro
;   diagonales (-12, -10, 10, 12)
;   0x5b3a..0x5b42  (8 bytes)
DATA_direcciones_ataque:
	defb 0f5h,00bh,0ffh,001h	; 5b3a
	defb 0f4h,0f6h,00ah,00ch	; 5b3e

; ======================================================================
; CODIGO 0x5b42..0x5b6e  (44 bytes)
; ======================================================================


ataca_torre:
	ld iy,05b3ah		;5b42   ; las cuatro rectas
	call cuatro_lineas		;5b46   ; las cuatro lineas
	jp siguiente_del_jugador		;5b49
ataca_alfil:
	ld iy,05b3eh		;5b4c   ; las cuatro diagonales
	call cuatro_lineas		;5b50   ; las cuatro lineas
	jp siguiente_del_jugador		;5b53
ataca_dragon:		; La torre promovida: sus lineas y los pasos
	push de			;5b56
	ld iy,05b3ah		;5b57   ; las cuatro rectas
	call cuatro_lineas		;5b5b   ; las cuatro lineas
	pop de			;5b5e
	jp ataca_por_pasos		;5b5f   ; y los pasos en diagonal
ataca_caballo_dragon:		; El alfil promovido: sus lineas y los pasos
	push de			;5b62
	ld iy,05b3eh		;5b63   ; las cuatro diagonales
	call cuatro_lineas		;5b67   ; las cuatro lineas
	pop de			;5b6a
	jp ataca_por_pasos		;5b6b   ; y los pasos rectos

; ----------------------------------------------------------------------
; DATOS rutinas_ataque_jugador: La rutina de cada pieza, de 0 a 15
;   0x5b6e..0x5b8e  (32 bytes)
DATA_rutinas_ataque_jugador:
	defw 059f4h,05a31h,05b42h,05b4ch,05a31h,05a31h,05a31h,05a76h	; 5b6e
	defw 05a31h,05b56h,05b62h,059f4h,05a31h,05a31h,05a31h,05a31h	; 5b7e

; ======================================================================
; CODIGO 0x5b8e..0x5d0d  (383 bytes)
; ======================================================================


ataques_del_ordenador:		; Cuenta a que casillas llegan las piezas del ordenador
	ld a,00bh		;5b8e   ; la primera casilla es la 12
	ld (0e0f8h),a		;5b90   ; la casilla que se mira
siguiente_del_ordenador:		; La siguiente casilla con pieza suya
	ld a,(0e0f8h)		;5b93   ; la casilla que se mira
	inc a			;5b96
	cp 06dh		;5b97   ; de la 12 a la 108
	ret nc			;5b99
	ld (0e0f8h),a		;5b9a   ; la casilla que se mira
	call prueba_ordenador		;5b9d   ; pieza del ordenador en el tablero de pruebas
	ld (0e0f9h),a		;5ba0   ; la pieza que ataca
	cp 010h		;5ba3   ; vacia, o del borde
	jr c,siguiente_del_ordenador		;5ba5
	sub 00fh		;5ba7   ; el numero de pieza, de 1 a 15
	cp 010h		;5ba9
	jr nc,siguiente_del_ordenador		;5bab
	sla a		;5bad   ; dos bytes por pieza
	ld c,a			;5baf
	ld b,000h		;5bb0
	ld ix,08166h		;5bb2   ; la misma lista de pasos
	add ix,bc		;5bb6
	ld e,(ix+000h)		;5bb8
	ld d,(ix+001h)		;5bbb
	ld (0e0fch),de		;5bbe   ; por donde va la lista de pasos
	ld ix,05d0dh		;5bc2   ; su rutina
	add ix,bc		;5bc6
	ld l,(ix+000h)		;5bc8
	ld h,(ix+001h)		;5bcb
	ld (0e0fah),hl		;5bce   ; su rutina, tambien en memoria
	jp (hl)			;5bd1   ; a su rutina
com_por_pasos:		; Piezas que dan un paso, con los pasos del reves
	ld b,009h		;5bd2   ; nueve como mucho
L_5BD4:
	push bc			;5bd4
	ld hl,(0e0fch)		;5bd5   ; por donde va la lista de pasos
	ld a,(hl)			;5bd8
	inc hl			;5bd9
	ld (0e0fch),hl		;5bda   ; por donde va la lista de pasos
	or a			;5bdd   ; un cero acaba la lista
	jr nz,L_5BE3		;5bde
	pop bc			;5be0
	jr siguiente_del_ordenador		;5be1
L_5BE3:
	neg		;5be3   ; los mismos pasos, del reves
	ld hl,0e0f8h		;5be5   ; la casilla que se mira
	add a,(hl)			;5be8
	or a			;5be9
	jr c,L_5BF3		;5bea   ; se sale
	cp 079h		;5bec   ; se sale
	jr nc,L_5BF3		;5bee
	call apunta_ataque_ordenador		;5bf0   ; apunta que llega
L_5BF3:
	pop bc			;5bf3
	djnz L_5BD4		;5bf4
	jp siguiente_del_ordenador		;5bf6
apunta_ataque_ordenador:		; Una pieza mas llega a la casilla A; guarda la que menos vale
	call ataques_ordenador		;5bf9   ; cuantas del ordenador llegan ahi
	inc (hl)			;5bfc   ; una mas
	ld hl,0e079h		;5bfd   ; la pieza mas barata del ordenador que llega a cada casilla
	add hl,de			;5c00
	push de			;5c01
	ld a,(hl)			;5c02
	cp 063h		;5c03   ; es la primera que llega
	jr z,L_5C0C		;5c05
	sub 00fh		;5c07
	call valor_de_captura		;5c09   ; lo que vale la que habia
L_5C0C:
	ld c,a			;5c0c
	ld a,(0e0f9h)		;5c0d   ; la pieza que ataca
	sub 00fh		;5c10
	call valor_de_captura		;5c12   ; lo que vale esta
	pop de			;5c15
	cp c			;5c16   ; se queda la mas barata
	ret nc			;5c17
	ld a,(0e0f9h)		;5c18   ; la pieza que ataca
	ld (hl),a			;5c1b
	ret			;5c1c
com_lanza:		; La lanza: una linea hacia abajo
	ld a,00bh		;5c1d   ; 11: una fila hacia abajo
	ld (0e101h),a		;5c1f   ; el paso de la linea
	call com_en_linea		;5c22   ; recorre la linea
	jp siguiente_del_ordenador		;5c25
com_en_linea:		; Hasta ocho casillas en una direccion, o hasta tropezar
	ld b,008h		;5c28   ; ocho casillas como mucho
	ld a,(0e0f8h)		;5c2a   ; la casilla que se mira
	ld (0e100h),a		;5c2d   ; la casilla de la linea
L_5C30:
	push bc			;5c30
	ld ix,0e100h		;5c31   ; la casilla de la linea
	ld a,(ix+000h)		;5c35
	add a,(ix+001h)		;5c38   ; un paso mas
	ld (ix+000h),a		;5c3b
	call apunta_ataque_ordenador		;5c3e   ; apunta que llega
	ld hl,0e24fh		;5c41   ; el tablero de pruebas del jugador
	add hl,de			;5c44
	ld a,(hl)			;5c45
	or a			;5c46   ; tropieza con una del jugador: ahi se para
	jr nz,L_5C55		;5c47
	ld hl,0e341h		;5c49   ; el tablero de pruebas del ordenador
	add hl,de			;5c4c
	ld a,(hl)			;5c4d
	or a			;5c4e   ; tropieza con una suya
	jr nz,L_5C57		;5c4f
	pop bc			;5c51
	djnz L_5C30		;5c52
	ret			;5c54
L_5C55:
	pop bc			;5c55
	ret			;5c56
L_5C57:
	cp 063h		;5c57   ; borde
	jr z,L_5C55		;5c59
	ld c,a			;5c5b
	ld a,(0e101h)		;5c5c   ; el paso de la linea
	cp 00ah		;5c5f   ; 10: diagonal hacia abajo
	jr z,L_5C81		;5c61
	cp 00ch		;5c63   ; 12: diagonal hacia abajo
	jr z,L_5C81		;5c65
	cp 0f4h		;5c67   ; -12: diagonal hacia arriba
	jr z,L_5C9E		;5c69
	cp 0f6h		;5c6b   ; -10: diagonal hacia arriba
	jr z,L_5C9E		;5c6d
	cp 00bh		;5c6f   ; 11: abajo
	jr z,L_5CB1		;5c71
	cp 0f5h		;5c73   ; -11: arriba
	jr z,L_5CC0		;5c75
	cp 0ffh		;5c77   ; -1: de lado
	jr z,L_5CC0		;5c79
	cp 001h		;5c7b   ; 1: de lado
	jr z,L_5CC0		;5c7d
	jr L_5C55		;5c7f
L_5C81:
	ld a,c			;5c81   ; diagonal hacia abajo: alfil, oro, plata y promovidas
	cp 012h		;5c82
	jr c,L_5C55		;5c84
	cp 018h		;5c86
	jr nc,L_5C8E		;5c88
	cp 015h		;5c8a
	jr nc,L_5C55		;5c8c
L_5C8E:
	ld a,(0e100h)		;5c8e   ; la casilla de detras cuenta como atacada una vez mas
	ld ix,0e101h		;5c91   ; el paso de la linea
	add a,(ix+000h)		;5c95
	call ataques_ordenador		;5c98   ; cuantas del ordenador llegan ahi
	inc (hl)			;5c9b
	jr L_5C55		;5c9c
L_5C9E:
	ld a,c			;5c9e   ; diagonal hacia arriba: alfil, plata y dragones
	cp 012h		;5c9f
	jr z,L_5C8E		;5ca1
	cp 014h		;5ca3
	jr z,L_5C8E		;5ca5
	cp 018h		;5ca7
	jr z,L_5C8E		;5ca9
	cp 019h		;5cab
	jr z,L_5C8E		;5cad
	jr L_5C55		;5caf
L_5CB1:
	ld a,c			;5cb1   ; hacia abajo: todas menos el alfil, el rey y el caballo
	cp 012h		;5cb2
	jr z,L_5C55		;5cb4
	cp 010h		;5cb6
	jr z,L_5C55		;5cb8
	cp 015h		;5cba
	jr z,L_5C55		;5cbc
	jr L_5C8E		;5cbe
L_5CC0:
	ld a,c			;5cc0   ; de lado o hacia arriba: torre, oro y promovidas
	cp 018h		;5cc1
	jr nc,L_5C8E		;5cc3
	cp 011h		;5cc5
	jr z,L_5C8E		;5cc7
	cp 013h		;5cc9
	jr z,L_5C8E		;5ccb
	jr L_5C55		;5ccd
com_cuatro_lineas:		; Las cuatro direcciones que hay en IY
	ld b,004h		;5ccf   ; cuatro direcciones
L_5CD1:
	push bc			;5cd1
	ld a,(iy+000h)		;5cd2
	ld (0e101h),a		;5cd5   ; el paso de la linea
	call com_en_linea		;5cd8   ; recorre la linea
	inc iy		;5cdb
	pop bc			;5cdd
	djnz L_5CD1		;5cde
	ret			;5ce0
com_torre:
	ld iy,05b3ah		;5ce1   ; las cuatro rectas
	call com_cuatro_lineas		;5ce5   ; las cuatro lineas
	jp siguiente_del_ordenador		;5ce8
com_alfil:
	ld iy,05b3eh		;5ceb   ; las cuatro diagonales
	call com_cuatro_lineas		;5cef   ; las cuatro lineas
	jp siguiente_del_ordenador		;5cf2
com_dragon:
	push de			;5cf5
	ld iy,05b3ah		;5cf6   ; las cuatro rectas
	call com_cuatro_lineas		;5cfa   ; las cuatro lineas
	pop de			;5cfd
	jp com_por_pasos		;5cfe   ; y los pasos en diagonal
com_caballo_dragon:
	push de			;5d01
	ld iy,05b3eh		;5d02   ; las cuatro diagonales
	call com_cuatro_lineas		;5d06   ; las cuatro lineas
	pop de			;5d09
	jp com_por_pasos		;5d0a   ; y los pasos rectos

; ----------------------------------------------------------------------
; DATOS rutinas_ataque_ordenador: La rutina de cada pieza, de 0 a 15
;   0x5d0d..0x5d2d  (32 bytes)
DATA_rutinas_ataque_ordenador:
	defw 05b93h,05bd2h,05ce1h,05cebh,05bd2h,05bd2h,05bd2h,05c1dh	; 5d0d
	defw 05bd2h,05cf5h,05d01h,05b93h,05bd2h,05bd2h,05bd2h,05bd2h	; 5d1d

; ======================================================================
; CODIGO 0x5d2d..0x62c1  (1428 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA EVALUACION =====
; No suma material: mira que piezas del jugador se podria comer el ordenador en la jugada siguiente (AMENAZA) y cuales le comeria el jugador (PELIGRO), con los mapas de ataques.
; ----------------------------------------------------------------------
evalua:		; Con los ataques ya contados: que amenaza el ordenador y que le amenazan
	xor a			;5d2d   ; todo a cero
	ld (0e102h),a		;5d2e   ; AMENAZA: la pieza mas cara que puede comer despues
	ld (0e104h),a		;5d31   ; PELIGRO: la pieza mas cara que le pueden comer
	ld (0e139h),a		;5d34   ; piezas promovidas del ordenador
	ld (0e13ah),a		;5d37   ; pasos del destino al rey del jugador
	ld (0e10ch),a		;5d3a   ; se mete donde se lo comen
	ld (0e11dh),a		;5d3d   ; (no se vuelve a mirar)
	ld (0e14ah),a		;5d40   ; AMENAZAS: la suma de lo que puede comer
	ld (0e4c2h),a		;5d43   ; PERDIDA: la suma de lo que le pueden comer
	ld (0e4c0h),a		;5d46   ; amenaza a la pieza que acaba de mover el jugador
	ld (0e4c1h),a		;5d49   ; un peon o una lanza le va a entrar
	ld (0e13eh),a		;5d4c   ; pasos de su rey a la pieza que mueve
	ld (0e13dh),a		;5d4f   ; piezas propias que nadie defiende
	ld (0e13bh),a		;5d52   ; ataques propios cerca de su rey
	ld (0e13ch),a		;5d55   ; ataques del jugador cerca del rey del ordenador
	ld (0e13fh),a		;5d58   ; ataques propios cerca del rey del jugador
	ld (0e712h),a		;5d5b   ; casillas junto a su rey que no domina
	ld (0e714h),a		;5d5e   ; piezas promovidas del jugador
	ld (0e716h),a		;5d61   ; ataques del jugador pegados al rey del ordenador
	ld (0e718h),a		;5d64   ; 1 = le comen una defendida, pero sale perdiendo
	ld a,063h		;5d67   ; 0x63: ninguna casilla
	ld (0e103h),a		;5d69   ; donde esta esa pieza
	ld (0e105h),a		;5d6c   ; donde esta esa pieza
	ld a,(0e10ah)		;5d6f   ; el rey del jugador
	call columna_y_fila		;5d72   ; saca su columna (L) y su fila (H)
	ld a,h			;5d75
	ld (0e10dh),a		;5d76   ; columna y fila del rey del jugador
	ld a,l			;5d79
	ld (0e10eh),a		;5d7a   ; la columna del rey del jugador
	ld a,(0e10bh)		;5d7d   ; el rey del ordenador
	call columna_y_fila		;5d80   ; saca su columna (L) y su fila (H)
	ld a,h			;5d83
	ld (0e148h),a		;5d84   ; columna y fila del rey del ordenador
	ld a,l			;5d87
	ld (0e149h),a		;5d88   ; la columna del rey del ordenador
	ld bc,(0e10dh)		;5d8b   ; columna y fila del rey del jugador
	ld a,(0e106h)		;5d8f   ; de la casilla de llegada al rey del jugador
	call distancia		;5d92   ; a cuantos pasos de rey
	ld (0e13ah),a		;5d95   ; pasos del destino al rey del jugador
	ld bc,(0e148h)		;5d98   ; columna y fila del rey del ordenador
	ld a,(0e107h)		;5d9c   ; de donde sale (0xC9 a 0xCF, soltar)
	cp 0c8h		;5d9f   ; si la pieza sale de la mano
	jr c,L_5DA6		;5da1
	ld a,(0e106h)		;5da3   ; cuenta la casilla de llegada
L_5DA6:
	call distancia		;5da6   ; a cuantos pasos de rey
	ld (0e13eh),a		;5da9   ; pasos de su rey a la pieza que mueve
	ld de,0000ch		;5dac   ; la primera casilla es la 12
	ld b,061h		;5daf   ; y son 97
L_5DB1:
	push bc			;5db1
	ld hl,0e24fh		;5db2   ; el tablero de pruebas del jugador
	add hl,de			;5db5
	ld a,(hl)			;5db6
	cp 063h		;5db7   ; borde
	jr z,L_5E19		;5db9
	push af			;5dbb
	push de			;5dbc
	ld bc,(0e148h)		;5dbd   ; columna y fila del rey del ordenador
	ld a,e			;5dc1
	call distancia		;5dc2   ; a cuantos pasos de rey
	pop de			;5dc5
	cp 003h		;5dc6   ; a uno o dos pasos del rey del ordenador
	jr nc,L_5DFB		;5dc8
	push af			;5dca
	ld hl,0e3bah		;5dcb   ; cuantas piezas del ordenador llegan a cada casilla
	add hl,de			;5dce
	ld a,(hl)			;5dcf
	ld hl,0e13bh		;5dd0   ; ataques propios cerca de su rey
	add a,(hl)			;5dd3   ; cuantas suyas llegan alli
	ld (hl),a			;5dd4
	ld hl,0e2c8h		;5dd5   ; cuantas piezas del jugador llegan a cada casilla
	add hl,de			;5dd8
	ld a,(hl)			;5dd9
	ld hl,0e13ch		;5dda   ; ataques del jugador cerca del rey del ordenador
	add a,(hl)			;5ddd   ; y cuantas del jugador
	ld (hl),a			;5dde
	pop af			;5ddf
	cp 001h		;5de0   ; pegada al rey
	jr nz,L_5DFB		;5de2
	ld hl,0e2c8h		;5de4   ; cuantas piezas del jugador llegan a cada casilla
	add hl,de			;5de7
	ld a,(hl)			;5de8
	ld b,a			;5de9
	ld hl,0e716h		;5dea   ; ataques del jugador pegados al rey del ordenador
	add a,(hl)			;5ded   ; ataques del jugador
	ld (hl),a			;5dee
	ld hl,0e3bah		;5def   ; cuantas piezas del ordenador llegan a cada casilla
	add hl,de			;5df2
	ld a,b			;5df3   ; si el jugador llega con tantas o mas
	cp (hl)			;5df4
	jr c,L_5DFB		;5df5
	ld hl,0e712h		;5df7   ; casillas junto a su rey que no domina
	inc (hl)			;5dfa   ; una casilla que no domina
L_5DFB:
	push de			;5dfb
	ld bc,(0e10dh)		;5dfc   ; columna y fila del rey del jugador
	ld a,e			;5e00
	call distancia		;5e01   ; a cuantos pasos de rey
	pop de			;5e04
	cp 003h		;5e05   ; a uno o dos pasos del rey del jugador
	jr nc,L_5E13		;5e07
	ld hl,0e3bah		;5e09   ; cuantas piezas del ordenador llegan a cada casilla
	add hl,de			;5e0c
	ld a,(hl)			;5e0d
	ld hl,0e13fh		;5e0e   ; ataques propios cerca del rey del jugador
	add a,(hl)			;5e11   ; cuantas suyas llegan alli
	ld (hl),a			;5e12
L_5E13:
	pop af			;5e13
	or a			;5e14   ; vacia, o del ordenador
	jr z,L_5E85		;5e15
	jr L_5E1E		;5e17
L_5E19:
	inc de			;5e19
	pop bc			;5e1a
	djnz L_5DB1		;5e1b
	ret			;5e1d
L_5E1E:
	cp 007h		;5e1e   ; una lanza o un peon del jugador
	jr c,L_5E3F		;5e20
	cp 009h		;5e22
	jr nc,L_5E3F		;5e24
	ld a,e			;5e26
	cp 037h		;5e27   ; en las cuatro primeras filas
	jr nc,L_5E3F		;5e29
	ld hl,0e2bdh		;5e2b   ; quien llega a la casilla de delante: el jugador
	add hl,de			;5e2e
	ld a,(hl)			;5e2f
	push af			;5e30
	ld hl,0e3afh		;5e31   ; y el ordenador
	add hl,de			;5e34
	pop bc			;5e35
	ld a,(hl)			;5e36
	cp b			;5e37
	jr nc,L_5E3F		;5e38   ; el ordenador llega con tantas: no entra
	ld a,001h		;5e3a   ; le va a entrar
	ld (0e4c1h),a		;5e3c   ; un peon o una lanza le va a entrar
L_5E3F:
	ld hl,0e24fh		;5e3f   ; el tablero de pruebas del jugador
	add hl,de			;5e42
	ld a,(hl)			;5e43
	cp 009h		;5e44   ; una promovida del jugador
	jr c,L_5E50		;5e46
	cp 010h		;5e48
	jr nc,L_5E50		;5e4a
	ld hl,0e714h		;5e4c   ; piezas promovidas del jugador
	inc (hl)			;5e4f
L_5E50:
	ld hl,0e3bah		;5e50   ; cuantas del ordenador llegan
	add hl,de			;5e53
	ld a,(hl)			;5e54
	or a			;5e55
	jr z,L_5E19		;5e56   ; ninguna: no peligra
	ld hl,0e2c8h		;5e58   ; cuantas del jugador la defienden
	add hl,de			;5e5b
	ld a,(hl)			;5e5c
	or a			;5e5d
	jr z,L_5E80		;5e5e   ; ninguna: se la come gratis
	ld hl,0e24fh		;5e60   ; el tablero de pruebas del jugador
	add hl,de			;5e63
	ld a,(hl)			;5e64
	call valor_del_jugador		;5e65   ; lo que vale
	push af			;5e68
	ld hl,0e079h		;5e69   ; la pieza mas barata del ordenador que llega a cada casilla
	add hl,de			;5e6c
	ld a,(hl)			;5e6d
	sub 00fh		;5e6e
	call valor_del_jugador		;5e70   ; lo que vale la mas barata que la ataca
	ld c,a			;5e73
	pop af			;5e74
	cp c			;5e75
	jr c,L_5E19		;5e76   ; vale menos que la que ataca: no compensa
	jr nz,L_5E80		;5e78   ; vale mas: compensa
	ld a,(0e126h)		;5e7a   ; la fase: 0, apertura
	or a			;5e7d
	jr z,L_5E19		;5e7e   ; a igual valor, solo cambia fuera de la apertura
L_5E80:
	call amenaza		;5e80   ; se la puede comer
	jr L_5E19		;5e83
L_5E85:
	ld hl,0e341h		;5e85   ; no es del jugador: que hay del ordenador
	add hl,de			;5e88
	ld a,(hl)			;5e89
	ld (0e10fh),a		;5e8a   ; la pieza que se mira
	or a			;5e8d
	jr z,L_5E19		;5e8e
	cp 011h		;5e90   ; torre, alfil, oro, plata o promovida
	jr c,L_5EA8		;5e92
	cp 015h		;5e94
	jr c,L_5E9C		;5e96
	cp 018h		;5e98
	jr c,L_5EA8		;5e9a
L_5E9C:
	ld hl,0e3bah		;5e9c   ; cuantas suyas la defienden
	add hl,de			;5e9f
	ld a,(hl)			;5ea0
	or a			;5ea1
	jr nz,L_5EA8		;5ea2
	ld hl,0e13dh		;5ea4   ; una suelta mas
	inc (hl)			;5ea7
L_5EA8:
	ld a,(0e10fh)		;5ea8   ; la pieza que se mira
	cp 018h		;5eab
	jr c,L_5EB7		;5ead
	cp 01fh		;5eaf
	jr nc,L_5EB7		;5eb1
	ld hl,0e139h		;5eb3   ; una promovida mas
	inc (hl)			;5eb6
L_5EB7:
	ld hl,0e2c8h		;5eb7   ; cuantas del jugador llegan
	add hl,de			;5eba
	ld a,(hl)			;5ebb
	ld (0e14dh),a		;5ebc   ; cuantas del jugador la atacan
	or a			;5ebf
	jp z,L_5E19		;5ec0   ; ninguna
	ld a,(0e10fh)		;5ec3   ; la pieza que se mira
	cp 010h		;5ec6   ; el rey: esta en jaque
	jr z,L_5F00		;5ec8
	ld hl,0e3bah		;5eca   ; cuantas suyas la defienden
	add hl,de			;5ecd
	ld a,(hl)			;5ece
	ld (0e14eh),a		;5ecf   ; cuantas la defienden
	or a			;5ed2
	jr z,L_5F00		;5ed3   ; ninguna: se la comen gratis
	ld hl,0e14dh		;5ed5   ; cuantas del jugador la atacan
	cp (hl)			;5ed8   ; menos defensores que atacantes
	jr c,L_5F0D		;5ed9
	ld hl,0e341h		;5edb   ; el tablero de pruebas del ordenador
	add hl,de			;5ede
	ld a,(hl)			;5edf   ; lo que vale
	sub 00fh		;5ee0
	call valor_del_ordenador		;5ee2   ; su valor
	push af			;5ee5
	ld hl,0e000h		;5ee6   ; la pieza mas barata del jugador que llega a cada casilla
	add hl,de			;5ee9
	ld a,(hl)			;5eea   ; lo que arriesga el jugador
	call valor_del_atacante		;5eeb   ; el valor de la que ataca
	ld c,a			;5eee
	pop af			;5eef
	cp c			;5ef0
	jp c,L_5E19		;5ef1   ; vale menos que la que ataca: no se la comera
	jr nz,L_5F06		;5ef4   ; vale mas
	ld hl,0e14dh		;5ef6   ; cuantas del jugador la atacan
	ld a,(0e14eh)		;5ef9   ; cuantas la defienden
	cp (hl)			;5efc
	jp nc,L_5E19		;5efd   ; la defienden tantas como la atacan: aguanta
L_5F00:
	call peligro		;5f00   ; cuenta como peligro
	jp L_5E19		;5f03
L_5F06:
	ld a,001h		;5f06   ; pierde con el cambio: cuenta un punto menos (no se vuelve a poner a cero hasta la siguiente evaluacion)
	ld (0e718h),a		;5f08   ; 1 = le comen una defendida, pero sale perdiendo
	jr L_5F00		;5f0b
L_5F0D:
	ld hl,0e341h		;5f0d   ; lo que vale la atacada
	add hl,de			;5f10
	ld a,(hl)			;5f11
	sub 00fh		;5f12
	call valor_del_ordenador		;5f14   ; su valor
	push af			;5f17
	ld hl,0e079h		;5f18   ; mas lo que vale la mas barata que la defiende
	add hl,de			;5f1b
	ld a,(hl)			;5f1c
	sub 00fh		;5f1d
	call valor_del_ordenador		;5f1f   ; su valor
	pop bc			;5f22
	add a,b			;5f23   ; las dos juntas
	push af			;5f24
	ld hl,0e000h		;5f25   ; contra la que ataca
	add hl,de			;5f28
	ld a,(hl)			;5f29
	call valor_del_atacante		;5f2a   ; el valor de la que ataca
	ld b,a			;5f2d
	pop af			;5f2e
	cp b			;5f2f
	jp c,L_5E19		;5f30   ; el jugador no gana con el cambio
	jr L_5F00		;5f33
amenaza:		; La pieza del jugador en DE se puede comer con ventaja
	ld hl,0e24fh		;5f35   ; el tablero de pruebas del jugador
	add hl,de			;5f38
	ld a,(hl)			;5f39
	call valor_del_jugador		;5f3a   ; su valor
	ld c,a			;5f3d
	cp 02dh		;5f3e   ; 45 o mas: no es una pieza
	jr nc,L_5F66		;5f40
	ld hl,0e14ah		;5f42   ; al total de amenazas
	add a,(hl)			;5f45
	ld (hl),a			;5f46
	ld a,(0e4c0h)		;5f47   ; amenaza a la pieza que acaba de mover el jugador
	or a			;5f4a   ; solo la primera
	jr nz,L_5F58		;5f4b
	ld a,(0e447h)		;5f4d   ; la casilla de llegada
	cp e			;5f50   ; es la que acaba de mover el jugador
	jr nz,L_5F58		;5f51
	ld a,001h		;5f53
	ld (0e4c0h),a		;5f55   ; amenaza a la pieza que acaba de mover el jugador
L_5F58:
	ld a,(0e102h)		;5f58   ; AMENAZA: la pieza mas cara que puede comer despues
	cp c			;5f5b   ; y la mas cara
	jr nc,L_5F66		;5f5c
	ld a,c			;5f5e
	ld (0e102h),a		;5f5f   ; AMENAZA: la pieza mas cara que puede comer despues
	ld a,e			;5f62
	ld (0e103h),a		;5f63   ; donde esta esa pieza
L_5F66:
	ret			;5f66
peligro:		; La pieza del ordenador en DE se la pueden comer
	ld hl,0e341h		;5f67   ; el tablero de pruebas del ordenador
	add hl,de			;5f6a
	ld a,(hl)			;5f6b
	ld c,a			;5f6c
	ld a,(0e106h)		;5f6d   ; a donde va
	cp e			;5f70   ; es la que acaba de mover el ordenador
	jr nz,L_5F7E		;5f71
	ld a,(0e108h)		;5f73   ; CAPTURA: lo que se come ahora
	or a			;5f76   ; y no se ha comido nada
	jr nz,L_5F7E		;5f77
	ld a,001h		;5f79   ; se mete donde se la comen
	ld (0e10ch),a		;5f7b   ; se mete donde se lo comen
L_5F7E:
	ld a,c			;5f7e
	sub 00fh		;5f7f
	call valor_del_ordenador		;5f81   ; su valor
	ld c,a			;5f84
	cp 02dh		;5f85   ; 45 o mas: no es una pieza
	jr nc,L_5F9C		;5f87
	ld hl,0e4c2h		;5f89   ; al total de perdidas
	add a,(hl)			;5f8c
	ld (hl),a			;5f8d
	ld a,(0e104h)		;5f8e   ; PELIGRO: la pieza mas cara que le pueden comer
	cp c			;5f91   ; y la mas cara
	jr nc,L_5F9C		;5f92
	ld a,c			;5f94
	ld (0e104h),a		;5f95   ; PELIGRO: la pieza mas cara que le pueden comer
	ld a,e			;5f98
	ld (0e105h),a		;5f99   ; donde esta esa pieza
L_5F9C:
	ld a,(0e718h)		;5f9c   ; 1 = le comen una defendida, pero sale perdiendo
	or a			;5f9f   ; un punto menos si era un cambio
	jr z,L_5FAA		;5fa0
	ld hl,0e104h		;5fa2   ; PELIGRO: la pieza mas cara que le pueden comer
	dec (hl)			;5fa5
	ld hl,0e4c2h		;5fa6   ; PERDIDA: la suma de lo que le pueden comer
	dec (hl)			;5fa9
L_5FAA:
	ret			;5faa
distancia:		; Pasos de rey entre la casilla A y la columna B, fila C
	push bc			;5fab
	call columna_y_fila		;5fac   ; saca su columna (L) y su fila (H)
	pop bc			;5faf
	ld d,h			;5fb0
	ld e,l			;5fb1
	ld a,d			;5fb2   ; diferencia de una
	sub c			;5fb3
	or a			;5fb4
	jp p,L_5FBA		;5fb5
	neg		;5fb8   ; sin signo
L_5FBA:
	ld d,a			;5fba
	ld a,e			;5fbb   ; diferencia de la otra
	sub b			;5fbc
	or a			;5fbd
	jp p,L_5FC3		;5fbe
	neg		;5fc1   ; sin signo
L_5FC3:
	cp d			;5fc3   ; la mayor de las dos
	ret nc			;5fc4
	ld a,d			;5fc5
	ret			;5fc6
divide:		; HL / C: cociente en H, resto en L
	push bc			;5fc7
	ld b,008h		;5fc8   ; ocho bits de cociente
	xor a			;5fca
L_5FCB:
	adc hl,hl		;5fcb
	ld a,h			;5fcd
	jr c,L_5FD3		;5fce
	cp c			;5fd0
	jr c,L_5FD6		;5fd1
L_5FD3:
	sub c			;5fd3
	ld h,a			;5fd4
	xor a			;5fd5
L_5FD6:
	ccf			;5fd6
	djnz L_5FCB		;5fd7
	rl l		;5fd9   ; el ultimo bit
	ld a,h			;5fdb
	ld h,l			;5fdc   ; cociente en H
	ld l,a			;5fdd   ; y resto en L
	pop bc			;5fde
	ret			;5fdf

; ----------------------------------------------------------------------
; ===== PENSAR =====
; Una sola jugada: la hace, cuenta los ataques, la puntua y la deshace. No prueba las respuestas del jugador, salvo si da jaque de cerca: entonces busca si es mate.
; ----------------------------------------------------------------------
piensa:		; Prueba todas las jugadas del ordenador y deja la mejor en 0xE114
	call evalua		;5fe0   ; como estan las cosas antes de mover
	call columnas_con_peon		;5fe3   ; en que columnas hay peon suyo
	call columnas_con_peon_2		;5fe6   ; y otra copia
	xor a			;5fe9   ; la mano del ordenador
	call mano_ordenador_iy		;5fea   ; cuantas tiene en la mano el ordenador
	add a,(iy+001h)		;5fed   ; torres y alfiles
	ld hl,0e139h		;5ff0   ; piezas promovidas del ordenador
	add a,(hl)			;5ff3   ; mas las promovidas del tablero
	ld (0e711h),a		;5ff4   ; torres, alfiles y promovidas que tiene para atacar
	sla a		;5ff7   ; ocho puntos por cada una
	sla a		;5ff9
	sla a		;5ffb
	ld b,a			;5ffd
	ld a,(iy+002h)		;5ffe   ; oros
	add a,(iy+003h)		;6001   ; y platas
	sla a		;6004   ; cuatro puntos
	sla a		;6006
	add a,b			;6008
	ld b,a			;6009
	ld a,(iy+004h)		;600a   ; caballos
	add a,(iy+005h)		;600d   ; y lanzas
	sla a		;6010   ; dos puntos
	add a,b			;6012
	add a,(iy+006h)		;6013   ; los peones, uno
	push af			;6016
	ld a,(0e469h)		;6017   ; jugadas hechas entre los dos (hasta 100)
	call columna_y_fila		;601a   ; las jugadas entre once
	ld a,h			;601d   ; a partir de la 77
	cp 007h		;601e
	jr c,L_6024		;6020
	sla h		;6022   ; el doble
L_6024:
	pop af			;6024
	push af			;6025   ; la fuerza del ordenador
	add a,h			;6026
	ld (0e4f6h),a		;6027   ; FUERZA DE ATAQUE del ordenador: mano, promovidas y jugadas
	xor a			;602a   ; la mano del jugador, igual
	call mano_jugador_iy		;602b   ; cuantas tiene en la mano
	add a,(iy+001h)		;602e
	ld hl,0e714h		;6031   ; con sus promovidas
	add a,(hl)			;6034
	sla a		;6035
	sla a		;6037
	sla a		;6039
	ld b,a			;603b
	ld a,(iy+002h)		;603c   ; oros
	add a,(iy+003h)		;603f   ; y platas
	sla a		;6042
	sla a		;6044
	add a,b			;6046
	ld b,a			;6047
	ld a,(iy+004h)		;6048   ; caballos
	add a,(iy+005h)		;604b   ; y lanzas
	sla a		;604e
	add a,b			;6050
	add a,(iy+006h)		;6051   ; y peones
	pop bc			;6054
	add a,b			;6055   ; las dos fuerzas sumadas
	ld (0e710h),a		;6056   ; la fuerza de los dos juntos
	ld a,(0e102h)		;6059   ; se guardan amenaza y peligro de ahora
	ld (0e110h),a		;605c   ; la amenaza que ya habia antes de mover
	ld a,(0e104h)		;605f   ; PELIGRO: la pieza mas cara que le pueden comer
	ld (0e112h),a		;6062   ; el peligro que ya habia antes de mover
	ld a,(0e14ah)		;6065   ; AMENAZAS: la suma de lo que puede comer
	ld (0e14bh),a		;6068   ; las amenazas de antes de mover
	ld a,(0e4c2h)		;606b   ; PERDIDA: la suma de lo que le pueden comer
	ld (0e4c3h),a		;606e   ; la perdida de antes de mover
	ld hl,0e4c0h		;6071   ; la pieza que acaba de mover el jugador (se borra en cada evaluacion, asi que nunca llega a 2)
	inc (hl)			;6074
	xor a			;6075   ; la mejor jugada empieza vacia
	ld (0e116h),a		;6076   ; la amenaza de la mejor
	ld (0e11ah),a		;6079   ; la captura de la mejor
	ld (0e140h),a		;607c   ; lo mismo de la mejor: promovidas
	ld (0e4f1h),a		;607f   ; (no se vuelve a mirar)
	ld (0e11ch),a		;6082   ; si la mejor promociona
	ld (0e14ch),a		;6085   ; las amenazas de la mejor
	ld (0e145h),a		;6088   ; lo mismo de la mejor: distancia a su rey
	ld (0e142h),a		;608b   ; lo mismo de la mejor: ataques cerca de su rey
	ld (0e146h),a		;608e   ; lo mismo de la mejor: ataques al rey
	ld a,063h		;6091   ; y con 99 de peligro y de perdida
	ld (0e117h),a		;6093   ; donde amenaza la mejor
	ld (0e118h),a		;6096   ; el peligro de la mejor
	ld (0e119h),a		;6099   ; donde peligra la mejor
	ld (0e141h),a		;609c   ; lo mismo de la mejor: cercania al rey
	ld (0e144h),a		;609f   ; lo mismo de la mejor: piezas sueltas
	ld (0e143h),a		;60a2   ; lo mismo de la mejor: ataques del jugador
	ld (0e4c4h),a		;60a5   ; la perdida de la mejor
	ld a,(0e110h)		;60a8   ; la amenaza que ya habia antes de mover
	cp 01eh		;60ab   ; si ya puede comerse el rey no hay que pensar
	ret nc			;60ad
	ld de,0000ch		;60ae   ; desde la casilla 12
	ld (0e11eh),de		;60b1   ; la casilla que se mira
	ld b,061h		;60b5   ; las 97
	ld a,001h		;60b7   ; columna 1
	ld (0e134h),a		;60b9   ; la columna por la que va
L_60BC:
	ld c,000h		;60bc   ; B, las que quedan
	ld (0e4f2h),bc		;60be   ; los contadores del recorrido
	ld hl,0e341h		;60c2   ; el tablero de pruebas del ordenador
	ld de,(0e11eh)		;60c5   ; la casilla que se mira
	add hl,de			;60c9
	ld a,(hl)			;60ca
	cp 063h		;60cb   ; borde
	jr z,siguiente_casilla		;60cd
	or a			;60cf   ; hay pieza suya: a moverla
	jr nz,L_60F8		;60d0
	jp prueba_soltar		;60d2   ; vacia: a soltar
siguiente_casilla:		; La siguiente casilla del tablero
	ld a,(0e4bfh)		;60d5   ; 1 = es mate
	or a			;60d8   ; ha encontrado mate: no busca mas
	ret nz			;60d9
	ld de,(0e11eh)		;60da   ; la casilla que se mira
	inc de			;60de
	ld (0e11eh),de		;60df   ; la casilla que se mira
	ld bc,(0e4f2h)		;60e3   ; los contadores del recorrido
	ld a,(0e134h)		;60e7   ; la columna por la que va
	inc a			;60ea
	cp 00bh		;60eb   ; once columnas, con el borde
	jr z,L_60F5		;60ed
L_60EF:
	ld (0e134h),a		;60ef   ; la columna por la que va
	djnz L_60BC		;60f2
	ret			;60f4
L_60F5:
	xor a			;60f5
	jr L_60EF		;60f6
L_60F8:
	ld (0e122h),a		;60f8   ; la pieza
	sub 00fh		;60fb   ; de 1 a 15
	sla a		;60fd   ; dos bytes por pieza
	ld c,a			;60ff
	ld b,000h		;6100
	ld ix,08166h		;6102   ; su lista de pasos
	add ix,bc		;6106
	ld l,(ix+000h)		;6108
	ld h,(ix+001h)		;610b
	ld (0e120h),hl		;610e   ; por donde va la lista de pasos
	ld ix,06355h		;6111   ; su rutina
	add ix,bc		;6115
	ld l,(ix+000h)		;6117
	ld h,(ix+001h)		;611a
	jp (hl)			;611d   ; a su rutina
prueba_pasos:		; Jugadas de una pieza que da un paso
	ld b,009h		;611e   ; nueve como mucho
L_6120:
	push bc			;6120
	ld hl,(0e120h)		;6121   ; por donde va la lista de pasos
	ld a,(hl)			;6124
	inc hl			;6125
	ld (0e120h),hl		;6126   ; por donde va la lista de pasos
	or a			;6129   ; un cero acaba la lista
	jr nz,L_612F		;612a
	pop bc			;612c
	jr siguiente_casilla		;612d
L_612F:
	neg		;612f   ; los pasos, del reves
	ld hl,0e11eh		;6131   ; la casilla que se mira
	add a,(hl)			;6134
	cp 00ch		;6135   ; fuera por arriba
	jr c,L_614F		;6137
	cp 06dh		;6139   ; fuera por abajo
	jr nc,L_614F		;613b
	call prueba_ordenador		;613d   ; pieza del ordenador en el tablero de pruebas
	ld (0e4f4h),de		;6140   ; (no se vuelve a mirar)
	or a			;6144   ; hay una suya: no puede
	jr nz,L_614F		;6145
	ld hl,0e24fh		;6147   ; el tablero de pruebas del jugador
	add hl,de			;614a
	ld a,(hl)			;614b   ; lo que haya del jugador, a comer
	call prueba_jugada		;614c   ; la prueba
L_614F:
	pop bc			;614f
	ld a,(0e4bfh)		;6150   ; 1 = es mate
	or a			;6153   ; mate: no hace falta mas
	jp nz,siguiente_casilla		;6154
	djnz L_6120		;6157
	jp siguiente_casilla		;6159
prueba_jugada:		; De la casilla 0xE11E a la DE: la hace en el tablero de pruebas, la puntua y la deshace
	or a			;615c
	jr z,L_6164		;615d   ; vacia: captura 0
	push de			;615f
	call valor_de_captura		;6160   ; lo que vale lo que se come
	pop de			;6163
L_6164:
	ld (0e108h),a		;6164   ; CAPTURA: lo que se come ahora
	ld a,e			;6167
	ld (0e106h),a		;6168   ; a donde va
	ld a,(0e11eh)		;616b   ; la casilla que se mira
	ld (0e107h),a		;616e   ; de donde sale (0xC9 a 0xCF, soltar)
	call haz_en_pruebas		;6171   ; la hace en el tablero de pruebas
	call borra_ataques		;6174   ; y ahora, como queda el tablero
	call ataques_del_jugador		;6177   ; a donde llega el jugador
	call ataques_del_ordenador		;617a   ; a donde llega el ordenador
	call evalua		;617d   ; mide amenazas y peligros
	call compara		;6180   ; la puntua
	call copia_a_pruebas		;6183   ; se deshace
	ret			;6186
haz_en_pruebas:		; Mueve la pieza; si puede promocionar, promociona siempre
	ld a,(0e107h)		;6187   ; de donde sale (0xC9 a 0xCF, soltar)
	call prueba_ordenador		;618a   ; pieza del ordenador en el tablero de pruebas
	xor a			;618d   ; la casilla de salida, vacia
	ld (hl),a			;618e
	ld a,(0e106h)		;618f   ; a donde va
	call prueba_jugador		;6192   ; pieza del jugador en el tablero de pruebas
	xor a			;6195   ; lo comido, fuera
	ld (hl),a			;6196
	ld (0e109h),a		;6197   ; sin promocionar
	ld a,(0e122h)		;619a   ; la pieza que se prueba
	cp 011h		;619d   ; el rey no promociona
	jr c,L_61A9		;619f
	cp 013h		;61a1   ; el oro tampoco
	jr z,L_61A9		;61a3
	cp 018h		;61a5   ; ni las que ya lo estan
	jr c,L_61B4		;61a7
L_61A9:
	ld a,(0e106h)		;61a9   ; tal cual
	call prueba_ordenador		;61ac   ; pieza del ordenador en el tablero de pruebas
	ld a,(0e122h)		;61af   ; la pieza que se prueba
	ld (hl),a			;61b2
	ret			;61b3
L_61B4:
	ld a,(0e106h)		;61b4   ; a donde va
	cp 04eh		;61b7   ; llega a las tres ultimas filas
	jr nc,L_61C2		;61b9
	ld a,(0e107h)		;61bb   ; de donde sale (0xC9 a 0xCF, soltar)
	cp 04eh		;61be   ; o sale de ellas
	jr c,L_61A9		;61c0
L_61C2:
	ld a,001h		;61c2   ; promociona, sin preguntarse si conviene
	ld (0e109h),a		;61c4   ; si promociona
	ld a,(0e106h)		;61c7   ; a donde va
	call prueba_ordenador		;61ca   ; pieza del ordenador en el tablero de pruebas
	ld a,(0e122h)		;61cd   ; la pieza que se prueba
	add a,007h		;61d0   ; promovida es la misma con 7 mas
	ld (hl),a			;61d2
	ld a,(0e122h)		;61d3   ; la pieza que se prueba
	cp 013h		;61d6   ; torre o alfil
	ret nc			;61d8
	ld a,001h		;61d9
	ld (0e4f1h),a		;61db   ; (no se vuelve a mirar)
	ret			;61de
prueba_cuatro_lineas:
	ld b,004h		;61df   ; cuatro direcciones
L_61E1:
	push bc			;61e1
	push hl			;61e2
	ld a,(hl)			;61e3
	ld (0e125h),a		;61e4   ; el paso de la linea
	call prueba_linea		;61e7   ; recorre la linea
	pop hl			;61ea
	pop bc			;61eb
	inc hl			;61ec
	ld a,(0e4bfh)		;61ed   ; 1 = es mate
	or a			;61f0   ; mate
	ret nz			;61f1
	djnz L_61E1		;61f2
	ret			;61f4
prueba_torre:
	ld hl,06ad6h		;61f5   ; las cuatro rectas
	call prueba_cuatro_lineas		;61f8   ; las cuatro lineas
	jp siguiente_casilla		;61fb
prueba_alfil:
	ld hl,06adah		;61fe   ; las cuatro diagonales
	call prueba_cuatro_lineas		;6201   ; las cuatro lineas
	jp siguiente_casilla		;6204
prueba_lanza:
	ld a,00bh		;6207   ; 11: hacia abajo
	ld (0e125h),a		;6209   ; el paso de la linea
	call prueba_linea		;620c   ; recorre la linea
	jp siguiente_casilla		;620f
prueba_dragon:
	ld hl,06ad6h		;6212   ; las cuatro rectas
	call prueba_cuatro_lineas		;6215   ; las cuatro lineas
	ld a,(0e4bfh)		;6218   ; 1 = es mate
	or a			;621b
	jp nz,siguiente_casilla		;621c
	jp prueba_pasos		;621f   ; y los pasos en diagonal
prueba_caballo_dragon:
	ld hl,06adah		;6222   ; las cuatro diagonales
	call prueba_cuatro_lineas		;6225   ; las cuatro lineas
	ld a,(0e4bfh)		;6228   ; 1 = es mate
	or a			;622b
	jp nz,siguiente_casilla		;622c
	jp prueba_pasos		;622f   ; y los pasos rectos
prueba_linea:
	ld b,008h		;6232   ; ocho casillas como mucho
	ld a,(0e11eh)		;6234   ; la casilla que se mira
	ld (0e124h),a		;6237   ; la casilla de la linea
L_623A:
	push bc			;623a
	ld ix,0e124h		;623b   ; la casilla de la linea
	ld a,(ix+000h)		;623f
	add a,(ix+001h)		;6242   ; un paso mas
	ld (ix+000h),a		;6245
	call prueba_ordenador		;6248   ; pieza del ordenador en el tablero de pruebas
	or a			;624b
	jr nz,L_6268		;624c   ; una suya: se acabo la linea
	ld hl,0e24fh		;624e   ; el tablero de pruebas del jugador
	add hl,de			;6251
	ld a,(hl)			;6252   ; lo que haya del jugador
	ld (0e147h),a		;6253   ; lo que hay en esa casilla
	call prueba_jugada		;6256   ; la prueba
	ld a,(0e147h)		;6259   ; lo que hay en esa casilla
	or a			;625c
	jr nz,L_6268		;625d   ; se ha comido algo: se acabo la linea
	pop bc			;625f
	ld a,(0e4bfh)		;6260   ; 1 = es mate
	or a			;6263   ; mate
	ret nz			;6264
	djnz L_623A		;6265
	ret			;6267
L_6268:
	pop bc			;6268
	ret			;6269
prueba_soltar:		; La casilla esta vacia: prueba a soltar cada pieza de la mano
	ld de,(0e11eh)		;626a   ; la casilla que se mira
	ld hl,0e24fh		;626e   ; el tablero de pruebas del jugador
	add hl,de			;6271
	ld a,(hl)			;6272
	or a			;6273   ; hay una del jugador
	jp nz,siguiente_casilla		;6274
	ld b,007h		;6277   ; siete clases: del peon a la torre
L_6279:
	ld hl,0e439h		;6279
	ld e,b			;627c
	ld d,000h		;627d
	add hl,de			;627f
	ld a,(hl)			;6280
	or a			;6281   ; no tiene
	jr z,L_62BC		;6282
	ld a,(0e11eh)		;6284   ; la casilla que se mira
	ld hl,062c0h		;6287   ; hasta que casilla se puede soltar (0x62C0 + clase)
	ld e,b			;628a
	ld d,000h		;628b
	add hl,de			;628d
	cp (hl)			;628e   ; la lanza y el peon, no en la ultima fila; el caballo, no en las dos ultimas
	jr nc,L_62BC		;628f
	ld a,b			;6291
	cp 007h		;6292   ; 7: el peon
	jr nz,L_62A4		;6294
	ld hl,0e129h		;6296   ; hay otro suyo en la columna?
	ld a,(0e134h)		;6299   ; la columna por la que va
	ld e,a			;629c
	ld d,000h		;629d
	add hl,de			;629f
	ld a,(hl)			;62a0
	or a			;62a1
	jr nz,L_62BC		;62a2   ; dos peones en columna: prohibido
L_62A4:
	ld a,0d0h		;62a4   ; 0xC9 el peon ... 0xCF la torre
	sub b			;62a6
	ld (0e107h),a		;62a7   ; de donde sale (0xC9 a 0xCF, soltar)
	ld a,010h		;62aa   ; el numero de pieza
	add a,b			;62ac
	ld (0e122h),a		;62ad   ; la pieza que se prueba
	push bc			;62b0
	call prueba_suelta		;62b1   ; la prueba
	pop bc			;62b4
	ld a,(0e4bfh)		;62b5   ; 1 = es mate
	or a			;62b8   ; mate
	jp nz,siguiente_casilla		;62b9
L_62BC:
	djnz L_6279		;62bc
	jp siguiente_casilla		;62be

; ----------------------------------------------------------------------
; DATOS hasta_donde_soltar: Primera casilla prohibida al soltar torre, alfil,
;   oro, plata (0x6D), caballo (0x57), lanza y peon (0x62)
;   0x62c1..0x62c8  (7 bytes)
DATA_hasta_donde_soltar:
	defb 06dh,06dh,06dh,06dh,057h,062h,062h	; 62c1

; ======================================================================
; CODIGO 0x62c8..0x6355  (141 bytes)
; ======================================================================


columnas_con_peon:		; Marca en 0xE129 las columnas donde el ordenador ya tiene un peon
	ld b,00bh		;62c8
	xor a			;62ca
	ld hl,0e129h		;62cb   ; columnas con peon del ordenador
L_62CE:
	ld (hl),a			;62ce
	inc hl			;62cf
	djnz L_62CE		;62d0
	ld b,009h		;62d2   ; nueve columnas
	ld ix,0e129h		;62d4   ; columnas con peon del ordenador
	inc ix		;62d8
	ld hl,0e34dh		;62da   ; la primera fila
	ld de,0000bh		;62dd   ; de fila en fila
L_62E0:
	push bc			;62e0
	ld b,009h		;62e1   ; nueve casillas
	push hl			;62e3
L_62E4:
	ld a,(hl)			;62e4
	cp 017h		;62e5   ; un peon sin promocionar
	jr z,L_62F4		;62e7
	add hl,de			;62e9
	djnz L_62E4		;62ea
L_62EC:
	pop hl			;62ec
	inc hl			;62ed
	inc ix		;62ee
	pop bc			;62f0
	djnz L_62E0		;62f1
	ret			;62f3
L_62F4:
	ld a,0ffh		;62f4   ; columna ocupada
	ld (ix+000h),a		;62f6
	jr L_62EC		;62f9
columnas_con_peon_2:		; Lo mismo otra vez, en 0xE725
	ld b,00bh		;62fb
	xor a			;62fd
	ld hl,0e725h		;62fe   ; otra copia, columna por columna
L_6301:
	ld (hl),a			;6301
	inc hl			;6302
	djnz L_6301		;6303
	ld b,009h		;6305
	ld ix,0e725h		;6307   ; columnas con peon del ordenador, otra vez
	inc ix		;630b
	ld hl,0e34dh		;630d   ; la primera fila
	ld de,0000bh		;6310
L_6313:
	push bc			;6313
	ld b,009h		;6314
	push hl			;6316
L_6317:
	ld a,(hl)			;6317
	cp 017h		;6318   ; un peon sin promocionar
	jr z,L_6327		;631a
	add hl,de			;631c
	djnz L_6317		;631d
L_631F:
	pop hl			;631f
	inc hl			;6320
	inc ix		;6321
	pop bc			;6323
	djnz L_6313		;6324
	ret			;6326
L_6327:
	ld a,0ffh		;6327   ; columna ocupada
	ld (ix+000h),a		;6329
	jr L_631F		;632c
prueba_suelta:		; Suelta la pieza 0xE122 en la casilla y la puntua
	xor a			;632e   ; sin captura
	ld (0e108h),a		;632f   ; CAPTURA: lo que se come ahora
	ld (0e109h),a		;6332   ; y sin promocion
	ld a,(0e11eh)		;6335   ; la casilla que se mira
	ld (0e106h),a		;6338   ; a donde va
	call prueba_ordenador		;633b   ; pieza del ordenador en el tablero de pruebas
	ld a,(0e122h)		;633e   ; la pieza que se prueba
	ld (hl),a			;6341   ; la pieza, en la casilla
	call borra_ataques		;6342   ; mapas de ataques, a cero
	call ataques_del_jugador		;6345   ; a donde llega el jugador
	call ataques_del_ordenador		;6348   ; a donde llega el ordenador
	call evalua		;634b   ; mide amenazas y peligros
	call compara		;634e   ; la puntua
	call copia_a_pruebas		;6351   ; y fuera otra vez
	ret			;6354

; ----------------------------------------------------------------------
; DATOS rutinas_prueba: La rutina de cada pieza, de 0 a 15
;   0x6355..0x6375  (32 bytes)
DATA_rutinas_prueba:
	defw 060d5h,0611eh,061f5h,061feh,0611eh,0611eh,0611eh,06207h	; 6355
	defw 0611eh,06212h,06222h,060d5h,0611eh,0611eh,0611eh,0611eh	; 6365

; ======================================================================
; CODIGO 0x6375..0x69a3  (1582 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== COMPARAR JUGADAS =====
; La nota son tres numeros: CAPTURA (lo que come ahora), PERDIDA (la suma de lo que le pueden comer) y AMENAZAS (la suma de lo que podria comer despues). Antes de comparar los corrige una lista de reglas.
; ----------------------------------------------------------------------
compara:		; Corrige la nota de la jugada y la compara con la mejor
	ld a,(0e104h)		;6375   ; PELIGRO: la pieza mas cara que le pueden comer
	cp 01eh		;6378   ; deja al rey en jaque?
	jr nc,L_639F		;637a
	ld a,(0e102h)		;637c   ; AMENAZA: la pieza mas cara que puede comer despues
	cp 01eh		;637f   ; da jaque?
	jr c,L_639F		;6381
	ld a,(0e13ah)		;6383   ; pasos del destino al rey del jugador
	cp 003h		;6386   ; de cerca, a uno o dos pasos
	jr nc,L_639F		;6388
	call es_mate		;638a   ; es mate?
	ld a,(0e4bfh)		;638d   ; 1 = es mate
	or a			;6390   ; es mate?
	jr z,L_639F		;6391
	ld a,(0e107h)		;6393   ; de donde sale (0xC9 a 0xCF, soltar)
	cp 0c9h		;6396   ; de peon soltado: nunca llega aqui, porque 0x69F8 ya no lo da por mate
	jr nz,L_639F		;6398
	xor a			;639a   ; asi que esto no se ejecuta
	ld (0e4bfh),a		;639b   ; 1 = es mate
	ret			;639e
L_639F:
	ld a,(0e104h)		;639f   ; PELIGRO: la pieza mas cara que le pueden comer
	cp 014h		;63a2   ; el peligro es de menos de 20
	jr nc,retoque_se_mete		;63a4
	ld hl,0e341h		;63a6   ; la pieza que ha movido
	ld a,(0e106h)		;63a9   ; a donde va
	ld c,a			;63ac
	ld b,000h		;63ad
	add hl,bc			;63af
	ld a,(hl)			;63b0
	cp 017h		;63b1   ; un peon
	jr nz,retoque_se_mete		;63b3
	ld a,(0e108h)		;63b5   ; CAPTURA: lo que se come ahora
	or a			;63b8   ; que se come algo
	jr z,retoque_se_mete		;63b9
	ld a,(0e4c2h)		;63bb   ; PERDIDA: la suma de lo que le pueden comer
	dec a			;63be   ; un punto menos de perdida
	ld (0e4c2h),a		;63bf   ; PERDIDA: la suma de lo que le pueden comer
retoque_se_mete:
	ld a,(0e10ch)		;63c2   ; se mete donde se lo comen
	cp 001h		;63c5   ; se mete donde se la comen, sin comer nada
	jr nz,retoque_recomer		;63c7
	ld a,(0e112h)		;63c9   ; el peligro que ya habia antes de mover
	cp 01eh		;63cc   ; y no estaba en jaque
	jr nc,retoque_recomer		;63ce
	ld a,(0e4bfh)		;63d0   ; 1 = es mate
	or a			;63d3   ; y no es mate
	jr nz,retoque_recomer		;63d4
	ld a,014h		;63d6   ; 20 de perdida
	ld (0e4c2h),a		;63d8   ; PERDIDA: la suma de lo que le pueden comer
	ld (0e104h),a		;63db   ; PELIGRO: la pieza mas cara que le pueden comer
	xor a			;63de
	ld (0e14ah),a		;63df   ; y ninguna amenaza
	ld (0e102h),a		;63e2   ; AMENAZA: la pieza mas cara que puede comer despues
retoque_recomer:
	ld a,(0e4c0h)		;63e5   ; amenaza a la pieza que acaba de mover el jugador
	cp 002h		;63e8   ; no llega a valer 2 (0xE4C0 se borra en cada evaluacion): el premio no se da nunca
	jr nz,L_63F4		;63ea
	ld a,(0e108h)		;63ec   ; CAPTURA: lo que se come ahora
	add a,002h		;63ef   ; dos de captura mas
	ld (0e108h),a		;63f1   ; CAPTURA: lo que se come ahora
L_63F4:
	ld a,(0e4c1h)		;63f4   ; un peon o una lanza le va a entrar
	or a			;63f7   ; un peon o una lanza del jugador va a entrar
	jr z,retoque_lejos		;63f8
	ld a,(0e4c2h)		;63fa   ; PERDIDA: la suma de lo que le pueden comer
	add a,004h		;63fd   ; cuatro de perdida
	ld (0e4c2h),a		;63ff   ; PERDIDA: la suma de lo que le pueden comer
retoque_lejos:
	ld a,(0e4f6h)		;6402   ; FUERZA DE ATAQUE del ordenador: mano, promovidas y jugadas
	cp 00fh		;6405   ; a partir de 15 de fuerza
	jr nc,L_6412		;6407
	ld a,(0e710h)		;6409   ; la fuerza de los dos juntos
	cp 00fh		;640c   ; la suya o la de los dos
	jr nc,L_6412		;640e
	jr L_6431		;6410
L_6412:
	ld a,(0e4c2h)		;6412   ; PERDIDA: la suma de lo que le pueden comer
	cp 003h		;6415   ; con poca perdida
	jr nc,L_6431		;6417
	ld bc,(0e148h)		;6419   ; columna y fila del rey del ordenador
	ld a,(0e105h)		;641d   ; donde esta esa pieza
	call distancia		;6420   ; a cuantos pasos de rey
	cp 004h		;6423   ; y lejos de su rey
	jr c,L_6431		;6425
	ld hl,0e104h		;6427   ; PELIGRO: la pieza mas cara que le pueden comer
	ld a,(0e4c2h)		;642a   ; PERDIDA: la suma de lo que le pueden comer
	sub (hl)			;642d   ; no cuenta la pieza en peligro
	ld (0e4c2h),a		;642e   ; PERDIDA: la suma de lo que le pueden comer
L_6431:
	ld a,(0e4f6h)		;6431   ; FUERZA DE ATAQUE del ordenador: mano, promovidas y jugadas
	cp 019h		;6434   ; a partir de 25 de fuerza
	jr nc,retoque_tarde		;6436
	ld a,(0e710h)		;6438   ; la fuerza de los dos juntos
	cp 019h		;643b   ; la suya o la de los dos
	jr nc,retoque_tarde		;643d
	jp retoque_jaque_solo		;643f
retoque_tarde:
	ld bc,(0e10dh)		;6442   ; columna y fila del rey del jugador
	ld a,(0e103h)		;6446   ; donde esta esa pieza
	call distancia		;6449   ; a cuantos pasos de rey
	cp 004h		;644c   ; lo que amenaza esta lejos del rey del jugador
	jr c,L_6468		;644e
	ld bc,(0e148h)		;6450   ; columna y fila del rey del ordenador
	ld a,(0e103h)		;6454   ; donde esta esa pieza
	call distancia		;6457   ; a cuantos pasos de rey
	cp 003h		;645a   ; y del suyo
	jr c,L_6468		;645c
	ld hl,0e102h		;645e   ; AMENAZA: la pieza mas cara que puede comer despues
	ld a,(0e14ah)		;6461   ; AMENAZAS: la suma de lo que puede comer
	sub (hl)			;6464   ; no cuenta
	ld (0e14ah),a		;6465   ; AMENAZAS: la suma de lo que puede comer
L_6468:
	ld a,(0e104h)		;6468   ; PELIGRO: la pieza mas cara que le pueden comer
	cp 007h		;646b   ; el peligro es de menos de 7
	jr nc,L_6495		;646d
	ld bc,(0e10dh)		;646f   ; columna y fila del rey del jugador
	ld a,(0e105h)		;6473   ; donde esta esa pieza
	call distancia		;6476   ; a cuantos pasos de rey
	cp 003h		;6479   ; lejos del rey del jugador
	jr c,L_6495		;647b
	ld bc,(0e148h)		;647d   ; columna y fila del rey del ordenador
	ld a,(0e105h)		;6481   ; donde esta esa pieza
	call distancia		;6484   ; a cuantos pasos de rey
	cp 003h		;6487   ; y del suyo
	jr c,L_6495		;6489
	ld hl,0e104h		;648b   ; PELIGRO: la pieza mas cara que le pueden comer
	ld a,(0e4c2h)		;648e   ; PERDIDA: la suma de lo que le pueden comer
	sub (hl)			;6491   ; no cuenta
	ld (0e4c2h),a		;6492   ; PERDIDA: la suma de lo que le pueden comer
L_6495:
	ld a,(0e108h)		;6495   ; CAPTURA: lo que se come ahora
	or a			;6498   ; si se come algo
	jr z,retoque_jaque_solo		;6499
	ld bc,(0e10dh)		;649b   ; columna y fila del rey del jugador
	ld a,(0e106h)		;649f   ; a donde va
	call distancia		;64a2   ; a cuantos pasos de rey
	cp 004h		;64a5   ; a tres pasos o menos del rey del jugador
	jr c,L_64C1		;64a7
	ld bc,(0e148h)		;64a9   ; columna y fila del rey del ordenador
	ld a,(0e106h)		;64ad   ; a donde va
	call distancia		;64b0   ; a cuantos pasos de rey
	cp 004h		;64b3   ; o del suyo
	jr c,retoque_jaque_solo		;64b5
	ld a,(0e108h)		;64b7   ; CAPTURA: lo que se come ahora
	sub 003h		;64ba   ; lejos de los dos: tres de captura menos
	ld (0e108h),a		;64bc   ; CAPTURA: lo que se come ahora
	jr retoque_jaque_solo		;64bf
L_64C1:
	cp 003h		;64c1   ; a tres, igual
	jr nc,retoque_jaque_solo		;64c3
	ld a,(0e108h)		;64c5   ; CAPTURA: lo que se come ahora
	add a,002h		;64c8   ; a uno o dos: dos de captura mas
	ld (0e108h),a		;64ca   ; CAPTURA: lo que se come ahora
retoque_jaque_solo:
	ld a,(0e102h)		;64cd   ; AMENAZA: la pieza mas cara que puede comer despues
	cp 01eh		;64d0   ; da jaque
	jr c,retoque_soltar		;64d2
	ld a,(0e13fh)		;64d4   ; ataques propios cerca del rey del jugador
	cp 00ch		;64d7   ; con menos de 12 ataques cerca del rey
	jr nc,retoque_soltar		;64d9
	ld a,(0e711h)		;64db   ; torres, alfiles y promovidas que tiene para atacar
	cp 004h		;64de   ; con menos de cuatro piezas grandes
	jr nc,retoque_soltar		;64e0
	ld a,(0e4f6h)		;64e2   ; FUERZA DE ATAQUE del ordenador: mano, promovidas y jugadas
	cp 023h		;64e5   ; y poca fuerza
	jr nc,retoque_soltar		;64e7
	ld hl,0e102h		;64e9   ; AMENAZA: la pieza mas cara que puede comer despues
	ld a,(0e14ah)		;64ec   ; AMENAZAS: la suma de lo que puede comer
	sub (hl)			;64ef   ; las amenazas sin contar el rey
	cp 003h		;64f0
	jr nc,retoque_soltar		;64f2   ; si no queda casi nada, el jaque no vale
	ld (0e14ah),a		;64f4   ; AMENAZAS: la suma de lo que puede comer
retoque_soltar:
	ld a,(0e107h)		;64f7   ; de donde sale (0xC9 a 0xCF, soltar)
	cp 0cch		;64fa   ; suelta plata, oro, alfil o torre
	jr c,retoque_ataque		;64fc
	ld a,(0e106h)		;64fe   ; a donde va
	cp 042h		;6501   ; en las cinco primeras filas (0x42 = 6 x 11)
	jr nc,retoque_ataque		;6503
	ld a,(0e112h)		;6505   ; el peligro que ya habia antes de mover
	cp 01eh		;6508   ; sin estar en jaque
	jr nc,retoque_ataque		;650a
	ld a,(0e13ah)		;650c   ; pasos del destino al rey del jugador
	cp 003h		;650f   ; lejos del rey del jugador
	jr c,retoque_ataque		;6511
	ld a,(0e13eh)		;6513   ; pasos de su rey a la pieza que mueve
	cp 003h		;6516
	jr c,retoque_ataque		;6518   ; y del suyo
	ld a,(0e4c2h)		;651a   ; PERDIDA: la suma de lo que le pueden comer
	add a,002h		;651d   ; dos de perdida: es desperdiciarla
	ld (0e4c2h),a		;651f   ; PERDIDA: la suma de lo que le pueden comer
retoque_ataque:
	ld a,(0e4f6h)		;6522   ; FUERZA DE ATAQUE del ordenador: mano, promovidas y jugadas
	cp 01bh		;6525   ; a partir de 27 de fuerza
	jr c,retoque_soltar_grande		;6527
	ld ix,0e108h		;6529   ; CAPTURA: lo que se come ahora
	ld a,(0e14ah)		;652d   ; AMENAZAS: la suma de lo que puede comer
	cp 003h		;6530   ; amenaza 3 o mas
	jr c,L_6537		;6532
	inc (ix+000h)		;6534   ; uno de captura mas
L_6537:
	cp 006h		;6537   ; amenaza 6 o mas
	jr c,retoque_soltar_grande		;6539
	inc (ix+000h)		;653b   ; y otros tres
	inc (ix+000h)		;653e
	inc (ix+000h)		;6541
retoque_soltar_grande:
	ld a,(0e107h)		;6544   ; de donde sale (0xC9 a 0xCF, soltar)
	cp 0ceh		;6547   ; suelta alfil o torre
	jr c,retoque_rey		;6549
	ld a,(0e106h)		;654b   ; a donde va
	cp 059h		;654e   ; de la fila 8 para abajo
	jp nc,L_65C7		;6550
	ld a,(0e112h)		;6553   ; el peligro que ya habia antes de mover
	cp 01eh		;6556   ; si no estaba en jaque
	jr nc,retoque_rey		;6558
	ld a,(0e4c2h)		;655a   ; PERDIDA: la suma de lo que le pueden comer
	add a,002h		;655d   ; dos de perdida
	ld (0e4c2h),a		;655f   ; PERDIDA: la suma de lo que le pueden comer
	ld a,(0e14ah)		;6562   ; AMENAZAS: la suma de lo que puede comer
	sub 002h		;6565   ; y dos de amenaza menos
	ld (0e14ah),a		;6567   ; AMENAZAS: la suma de lo que puede comer
	ld a,(0e106h)		;656a   ; a donde va
	cp 038h		;656d   ; en las cuatro primeras filas
	jr nc,retoque_rey		;656f
	ld a,(0e4c2h)		;6571   ; PERDIDA: la suma de lo que le pueden comer
	add a,002h		;6574   ; y dos mas
	ld (0e4c2h),a		;6576   ; PERDIDA: la suma de lo que le pueden comer
retoque_rey:
	ld a,(0e107h)		;6579   ; de donde sale (0xC9 a 0xCF, soltar)
	cp 0c8h		;657c   ; si no sale de la mano
	jr nc,retoque_acoso		;657e
	call casilla_ordenador		;6580   ; que pieza del ordenador hay ahi
	cp 010h		;6583   ; y mueve el rey
	jr nz,retoque_acoso		;6585
	ld hl,0e108h		;6587   ; CAPTURA: lo que se come ahora
	dec (hl)			;658a   ; una de captura menos
	ld hl,0e14ah		;658b   ; AMENAZAS: la suma de lo que puede comer
	dec (hl)			;658e   ; dos de amenaza menos
	dec (hl)			;658f
retoque_acoso:
	ld a,(0e4f6h)		;6590   ; FUERZA DE ATAQUE del ordenador: mano, promovidas y jugadas
	cp 01fh		;6593   ; a partir de 31 de fuerza
	jr c,retoque_alfiles		;6595
	ld a,(0e102h)		;6597   ; AMENAZA: la pieza mas cara que puede comer despues
	cp 004h		;659a   ; amenaza poco
	jr nc,retoque_alfiles		;659c
	ld a,(0e104h)		;659e   ; PELIGRO: la pieza mas cara que le pueden comer
	or a			;65a1   ; sin peligro
	jr nz,retoque_alfiles		;65a2
	ld a,(0e13fh)		;65a4   ; ataques propios cerca del rey del jugador
	cp 007h		;65a7   ; con 7 ataques o mas junto al rey del jugador
	jr c,retoque_alfiles		;65a9
	ld a,(0e103h)		;65ab   ; donde esta esa pieza
	ld bc,(0e148h)		;65ae   ; columna y fila del rey del ordenador
	call distancia		;65b2   ; a cuantos pasos de rey
	cp 003h		;65b5   ; y lo amenazado, junto a su rey
	jr nc,retoque_alfiles		;65b7
	ld a,(0e13fh)		;65b9   ; ataques propios cerca del rey del jugador
	ld hl,0e14ah		;65bc   ; AMENAZAS: la suma de lo que puede comer
	sub 007h		;65bf   ; la mitad de los ataques que pasan de 7
	sra a		;65c1
	add a,(hl)			;65c3
	ld (hl),a			;65c4
	jr retoque_alfiles		;65c5
L_65C7:
	ld a,(0e14ah)		;65c7   ; torre o alfil soltados abajo del todo
	add a,002h		;65ca   ; dos de amenaza mas
	ld (0e14ah),a		;65cc   ; AMENAZAS: la suma de lo que puede comer
	ld a,(0e4c2h)		;65cf   ; PERDIDA: la suma de lo que le pueden comer
	sub 002h		;65d2   ; dos de perdida menos
	ld (0e4c2h),a		;65d4   ; PERDIDA: la suma de lo que le pueden comer
	jr retoque_rey		;65d7
retoque_alfiles:
	ld a,(0e102h)		;65d9   ; AMENAZA: la pieza mas cara que puede comer despues
	cp 010h		;65dc   ; amenaza un alfil
	jr nz,retoque_rey_flojo		;65de
	ld a,(0e106h)		;65e0   ; a donde va
	call prueba_ordenador		;65e3   ; pieza del ordenador en el tablero de pruebas
	cp 012h		;65e6   ; con el suyo
	jr nz,retoque_rey_flojo		;65e8
	ld a,(0e14ah)		;65ea   ; AMENAZAS: la suma de lo que puede comer
	ld hl,0e102h		;65ed   ; AMENAZA: la pieza mas cara que puede comer despues
	sub (hl)			;65f0   ; no cuenta
	ld (0e14ah),a		;65f1   ; AMENAZAS: la suma de lo que puede comer
	xor a			;65f4
	ld (0e102h),a		;65f5   ; AMENAZA: la pieza mas cara que puede comer despues
retoque_rey_flojo:
	ld a,(0e4f6h)		;65f8   ; FUERZA DE ATAQUE del ordenador: mano, promovidas y jugadas
	cp 01bh		;65fb   ; a partir de 27 de fuerza
	jr c,retoque_peon		;65fd
	ld a,(0e107h)		;65ff   ; de donde sale (0xC9 a 0xCF, soltar)
	cp 0ceh		;6602   ; si no suelta torre ni alfil
	jr nc,retoque_peon		;6604
	ld a,(0e712h)		;6606   ; casillas junto a su rey que no domina
	sla a		;6609   ; cuatro por cada casilla que no domina junto a su rey
	sla a		;660b
	ld (0e719h),a		;660d   ; el castigo
	ld hl,0e719h		;6610   ; el castigo
	ld a,(0e4c2h)		;6613   ; PERDIDA: la suma de lo que le pueden comer
	add a,(hl)			;6616   ; mas perdida
	ld (0e4c2h),a		;6617   ; PERDIDA: la suma de lo que le pueden comer
	ld a,(0e14ah)		;661a   ; AMENAZAS: la suma de lo que puede comer
	sub (hl)			;661d   ; y menos amenaza
	ld (0e14ah),a		;661e   ; AMENAZAS: la suma de lo que puede comer
retoque_peon:
	ld a,(0e107h)		;6621   ; de donde sale (0xC9 a 0xCF, soltar)
	cp 0cah		;6624   ; una lanza de la mano se libra
	jp z,retoque_rey_no_come		;6626
	ld a,006h		;6629
	call mano_jugador		;662b   ; cuantas tiene en la mano
	or a			;662e   ; el jugador tiene peones en la mano
	jp z,retoque_rey_no_come		;662f
	ld a,(0e106h)		;6632   ; a donde va
	call columna_y_fila		;6635   ; la columna de llegada
	ld a,l			;6638
	ld hl,0e725h		;6639   ; columnas con peon del ordenador, otra vez
	ld e,a			;663c
	ld d,000h		;663d
	add hl,de			;663f
	ld a,(hl)			;6640
	or a			;6641   ; si el ordenador no tiene peon en ella
	jp nz,retoque_rey_no_come		;6642
	ld a,(0e106h)		;6645   ; a donde va
	add a,00bh		;6648   ; la casilla de delante
	ld hl,0e103h		;664a   ; donde esta esa pieza
	cp (hl)			;664d   ; es la amenazada?
	jr z,retoque_rey_no_come		;664e
	ld a,(0e14ah)		;6650   ; AMENAZAS: la suma de lo que puede comer
	ld hl,0e102h		;6653   ; AMENAZA: la pieza mas cara que puede comer despues
	sub (hl)			;6656   ; si no, un peon del jugador la corta: no cuenta
	ld (0e14ah),a		;6657   ; AMENAZAS: la suma de lo que puede comer
retoque_rey_no_come:
	ld a,(0e716h)		;665a   ; ataques del jugador pegados al rey del ordenador
	cp 005h		;665d   ; cinco ataques o mas pegados a su rey
	jr c,retoque_jaque_y_captura		;665f
	ld a,(0e107h)		;6661   ; de donde sale (0xC9 a 0xCF, soltar)
	call casilla_ordenador		;6664   ; que pieza del ordenador hay ahi
	cp 010h		;6667   ; si mueve el rey
	jr nz,retoque_jaque_y_captura		;6669
	xor a			;666b   ; no cuenta lo que se coma
	ld (0e108h),a		;666c   ; CAPTURA: lo que se come ahora
retoque_jaque_y_captura:
	ld a,(0e4f6h)		;666f   ; FUERZA DE ATAQUE del ordenador: mano, promovidas y jugadas
	cp 023h		;6672   ; a partir de 35 de fuerza
	jr c,retoque_amenaza		;6674
	ld a,(0e102h)		;6676   ; AMENAZA: la pieza mas cara que puede comer despues
	cp 01eh		;6679   ; da jaque
	jr c,retoque_amenaza		;667b
	ld a,(0e108h)		;667d   ; CAPTURA: lo que se come ahora
	cp 002h		;6680   ; y se come algo
	jr c,retoque_amenaza		;6682
	ld a,(0e4c2h)		;6684   ; PERDIDA: la suma de lo que le pueden comer
	sub 002h		;6687   ; dos de perdida menos
	ld (0e4c2h),a		;6689   ; PERDIDA: la suma de lo que le pueden comer
retoque_amenaza:
	ld a,(0e4f6h)		;668c   ; FUERZA DE ATAQUE del ordenador: mano, promovidas y jugadas
	cp 014h		;668f   ; a partir de 20 de fuerza
	jr c,retoque_torre_en_mano		;6691
	ld a,(0e108h)		;6693   ; CAPTURA: lo que se come ahora
	cp 002h		;6696   ; si no se come casi nada
	jr nc,retoque_torre_en_mano		;6698
	ld a,(0e14ah)		;669a   ; AMENAZAS: la suma de lo que puede comer
	cp 005h		;669d   ; amenaza 5 o mas
	jr c,retoque_torre_en_mano		;669f
	ld hl,0e108h		;66a1   ; CAPTURA: lo que se come ahora
	inc (hl)			;66a4   ; uno de captura
	cp 00ah		;66a5   ; 10 o mas
	jr c,retoque_torre_en_mano		;66a7
	inc (hl)			;66a9   ; dos
	cp 014h		;66aa   ; 20 o mas
	jr c,retoque_torre_en_mano		;66ac
	inc (hl)			;66ae   ; tres
retoque_torre_en_mano:
	ld a,(0e107h)		;66af   ; de donde sale (0xC9 a 0xCF, soltar)
	cp 0ceh		;66b2   ; suelta alfil o torre
	jr c,retoque_acercarse		;66b4
	ld a,(0e106h)		;66b6   ; a donde va
	cp 04dh		;66b9   ; en las seis primeras filas
	jr nc,retoque_acercarse		;66bb
	ld a,(0e4c2h)		;66bd   ; PERDIDA: la suma de lo que le pueden comer
	add a,003h		;66c0   ; tres de perdida
	ld (0e4c2h),a		;66c2   ; PERDIDA: la suma de lo que le pueden comer
	ld a,(0e14ah)		;66c5   ; AMENAZAS: la suma de lo que puede comer
	sub 003h		;66c8   ; y tres de amenaza menos
	ld (0e14ah),a		;66ca   ; AMENAZAS: la suma de lo que puede comer
retoque_acercarse:
	ld a,(0e107h)		;66cd   ; de donde sale (0xC9 a 0xCF, soltar)
	cp 0c8h		;66d0   ; si no sale de la mano
	jr nc,retoque_jaque		;66d2
	call casilla_ordenador		;66d4   ; que pieza del ordenador hay ahi
	cp 018h		;66d7   ; y es una promovida
	jr c,retoque_jaque		;66d9
	ld bc,(0e10dh)		;66db   ; columna y fila del rey del jugador
	ld a,(0e106h)		;66df   ; a donde va
	call distancia		;66e2   ; a cuantos pasos del rey estaba
	push af			;66e5
	ld bc,(0e10dh)		;66e6   ; columna y fila del rey del jugador
	ld a,(0e107h)		;66ea   ; de donde sale (0xC9 a 0xCF, soltar)
	call distancia		;66ed   ; y a cuantos se queda
	pop bc			;66f0
	sub b			;66f1   ; lo que se acerca
	ld hl,0e14ah		;66f2   ; AMENAZAS: la suma de lo que puede comer
	add a,(hl)			;66f5   ; suma a las amenazas
	ld (0e14ah),a		;66f6   ; AMENAZAS: la suma de lo que puede comer
retoque_jaque:
	ld a,(0e4f6h)		;66f9   ; FUERZA DE ATAQUE del ordenador: mano, promovidas y jugadas
	cp 019h		;66fc   ; a partir de 25 de fuerza
	jr c,retoque_jaque_gordo		;66fe
	ld a,(0e102h)		;6700   ; AMENAZA: la pieza mas cara que puede comer despues
	cp 01eh		;6703   ; da jaque
	jr c,retoque_jaque_gordo		;6705
	ld a,(0e14ah)		;6707   ; AMENAZAS: la suma de lo que puede comer
	add a,004h		;670a   ; cuatro de amenaza mas
	ld (0e14ah),a		;670c   ; AMENAZAS: la suma de lo que puede comer
	ld a,(0e108h)		;670f   ; CAPTURA: lo que se come ahora
	inc a			;6712   ; uno de captura mas
	ld (0e108h),a		;6713   ; CAPTURA: lo que se come ahora
	ld a,(0e4c2h)		;6716   ; PERDIDA: la suma de lo que le pueden comer
	sub 002h		;6719   ; y dos de perdida menos
	ld (0e4c2h),a		;671b   ; PERDIDA: la suma de lo que le pueden comer
retoque_jaque_gordo:
	ld a,(0e102h)		;671e   ; AMENAZA: la pieza mas cara que puede comer despues
	cp 01eh		;6721   ; da jaque
	jr c,no_negativos		;6723
	ld a,(0e108h)		;6725   ; CAPTURA: lo que se come ahora
	cp 008h		;6728   ; y se come 8 o mas
	jr c,no_negativos		;672a
	ld a,(0e4c2h)		;672c   ; PERDIDA: la suma de lo que le pueden comer
	sub 004h		;672f   ; cuatro de perdida menos
	ld (0e4c2h),a		;6731   ; PERDIDA: la suma de lo que le pueden comer
no_negativos:
	ld a,(0e108h)		;6734   ; CAPTURA: lo que se come ahora
	or a			;6737
	jp p,L_673F		;6738   ; ninguna cuenta puede quedar negativa
	xor a			;673b
	ld (0e108h),a		;673c   ; CAPTURA: lo que se come ahora
L_673F:
	ld a,(0e14ah)		;673f   ; AMENAZAS: la suma de lo que puede comer
	or a			;6742
	jp p,L_674A		;6743
	xor a			;6746
	ld (0e14ah),a		;6747   ; AMENAZAS: la suma de lo que puede comer
L_674A:
	ld a,(0e4c2h)		;674a   ; PERDIDA: la suma de lo que le pueden comer
	or a			;674d
	jp p,rey_en_peligro		;674e
	xor a			;6751
	ld (0e4c2h),a		;6752   ; PERDIDA: la suma de lo que le pueden comer
rey_en_peligro:
	ld a,(0e10bh)		;6755   ; la casilla del rey del ordenador
	ld hl,0e107h		;6758   ; de donde sale (0xC9 a 0xCF, soltar)
	cp (hl)			;675b   ; si mueve el rey
	jr nz,L_6761		;675c
	ld a,(0e106h)		;675e   ; la casilla nueva
L_6761:
	call ataques_jugador		;6761   ; llega alguna del jugador?
	or a			;6764
	jr z,decide		;6765
	ld a,028h		;6767   ; deja al rey en jaque: no se puede
	ld (0e104h),a		;6769   ; PELIGRO: la pieza mas cara que le pueden comer
decide:
	ld a,(0e104h)		;676c   ; PELIGRO: la pieza mas cara que le pueden comer
	cp 028h		;676f   ; esta deja al rey en jaque?
	jr c,L_677D		;6771
	ld a,(0e118h)		;6773   ; el peligro de la mejor
	cp 028h		;6776   ; y la mejor no: descartada
	jp c,L_6833		;6778
	jr L_6784		;677b
L_677D:
	ld a,(0e118h)		;677d   ; el peligro de la mejor
	cp 028h		;6780   ; la mejor si y esta no: esta
	jr nc,es_la_mejor		;6782
L_6784:
	ld a,(0e4c2h)		;6784   ; compara las perdidas
	ld h,a			;6787
	ld a,(0e4c4h)		;6788   ; la perdida de la mejor
	cp h			;678b   ; esta pierde mas
	jp c,pierde_mas		;678c
	jp z,empate_perdida		;678f
	ld a,(0e4c4h)		;6792   ; 80 o mas: todavia no hay ninguna
	cp 050h		;6795
	jr nc,L_679D		;6797
	cp 01eh		;6799   ; la mejor perdia 30 o mas: esta
	jr nc,es_la_mejor		;679b
L_679D:
	ld a,(0e108h)		;679d   ; pierde menos: y se come lo mismo?
	ld b,a			;67a0
	ld a,(0e11ah)		;67a1   ; la captura de la mejor
	cp b			;67a4
	jr c,es_la_mejor		;67a5
	jr z,L_67BB		;67a7
	sub b			;67a9   ; lo que deja de comer
	ld c,a			;67aa
	ld a,(0e4c2h)		;67ab   ; PERDIDA: la suma de lo que le pueden comer
	ld b,a			;67ae
	ld a,(0e4c4h)		;67af   ; la perdida de la mejor
	sub b			;67b2   ; contra lo que deja de perder
	cp c			;67b3
	jr c,L_6833		;67b4   ; no compensa
	jp z,desempate		;67b6   ; lo mismo: a los desempates
	jr es_la_mejor		;67b9
L_67BB:
	ld a,(0e4f6h)		;67bb   ; FUERZA DE ATAQUE del ordenador: mano, promovidas y jugadas
	cp 012h		;67be   ; a partir de 18 de fuerza
	jr c,es_la_mejor		;67c0
	ld a,(0e108h)		;67c2   ; CAPTURA: lo que se come ahora
	or a			;67c5   ; y si no se come nada
	jr nz,es_la_mejor		;67c6
	ld a,(0e14ah)		;67c8   ; AMENAZAS: la suma de lo que puede comer
	ld b,a			;67cb
	ld a,(0e14ch)		;67cc   ; las amenazas de la mejor
	cp b			;67cf
	jr c,es_la_mejor		;67d0
	jr z,es_la_mejor		;67d2
	sub b			;67d4   ; lo que deja de amenazar
	ld c,a			;67d5
	ld a,(0e4c2h)		;67d6   ; PERDIDA: la suma de lo que le pueden comer
	ld b,a			;67d9
	ld a,(0e4c4h)		;67da   ; la perdida de la mejor
	sub b			;67dd   ; contra lo que deja de perder
	cp c			;67de
	jp c,L_6833		;67df   ; no compensa
	jp z,desempate		;67e2
es_la_mejor:		; Se queda esta jugada como la mejor
	ld hl,(0e106h)		;67e5   ; origen y destino
	ld (0e114h),hl		;67e8   ; la mejor jugada hasta ahora
	ld hl,(0e102h)		;67eb   ; amenaza y donde
	ld (0e116h),hl		;67ee   ; la amenaza de la mejor
	ld hl,(0e104h)		;67f1   ; peligro y donde
	ld (0e118h),hl		;67f4   ; el peligro de la mejor
	ld a,(0e108h)		;67f7   ; CAPTURA: lo que se come ahora
	ld (0e11ah),a		;67fa   ; la captura de la mejor
	ld a,(0e109h)		;67fd   ; si promociona
	ld (0e11ch),a		;6800   ; si la mejor promociona
	ld a,(0e14ah)		;6803   ; AMENAZAS: la suma de lo que puede comer
	ld (0e14ch),a		;6806   ; las amenazas de la mejor
	ld a,(0e4c2h)		;6809   ; PERDIDA: la suma de lo que le pueden comer
	ld (0e4c4h),a		;680c   ; la perdida de la mejor
	ld hl,(0e139h)		;680f   ; piezas promovidas del ordenador
	ld (0e140h),hl		;6812   ; lo mismo de la mejor: promovidas
	ld hl,(0e13bh)		;6815   ; ataques propios cerca de su rey
	ld (0e142h),hl		;6818   ; lo mismo de la mejor: ataques cerca de su rey
	ld hl,(0e13dh)		;681b   ; piezas propias que nadie defiende
	ld (0e144h),hl		;681e   ; lo mismo de la mejor: piezas sueltas
	ld a,(0e13fh)		;6821   ; ataques propios cerca del rey del jugador
	ld (0e146h),a		;6824   ; lo mismo de la mejor: ataques al rey
	ld a,(0e712h)		;6827   ; casillas junto a su rey que no domina
	ld (0e713h),a		;682a   ; (no se vuelve a mirar)
	ld a,(0e714h)		;682d   ; piezas promovidas del jugador
	ld (0e715h),a		;6830   ; (no se vuelve a mirar)
L_6833:
	ret			;6833
empate_perdida:
	ld a,(0e108h)		;6834   ; pierden lo mismo: la que mas coma
	ld h,a			;6837
	ld a,(0e11ah)		;6838   ; la captura de la mejor
	cp h			;683b
	jr c,es_la_mejor		;683c
	jr nz,L_6833		;683e
desempate:
	ld a,(0e139h)		;6840   ; mas promovidas
	ld h,a			;6843
	ld a,(0e140h)		;6844   ; lo mismo de la mejor: promovidas
	cp h			;6847
	jr c,es_la_mejor		;6848
	jr nz,L_6833		;684a
	ld a,(0e14ah)		;684c   ; mas amenazas
	ld h,a			;684f
	ld a,(0e14ch)		;6850   ; las amenazas de la mejor
	cp h			;6853
	jr c,es_la_mejor		;6854
	jr nz,L_6833		;6856
	ld a,(0e102h)		;6858   ; la amenaza mas cara
	ld h,a			;685b
	ld a,(0e116h)		;685c   ; la amenaza de la mejor
	cp h			;685f
	jr c,es_la_mejor		;6860
	jr nz,L_6833		;6862
	ld a,(0e107h)		;6864   ; de donde sale (0xC9 a 0xCF, soltar)
	cp 0c8h		;6867   ; si es soltar, otra regla
	jr nc,L_68B5		;6869
	ld a,(0e13fh)		;686b   ; mas ataques junto al rey del jugador
	ld h,a			;686e
	ld a,(0e146h)		;686f   ; lo mismo de la mejor: ataques al rey
	cp h			;6872
	jp c,es_la_mejor		;6873
	jr nz,L_6833		;6876
	ld a,(0e13bh)		;6878   ; mas defensas junto al suyo
	ld h,a			;687b
	ld a,(0e142h)		;687c   ; lo mismo de la mejor: ataques cerca de su rey
	cp h			;687f
	jp c,es_la_mejor		;6880
	jr nz,L_6833		;6883
	ld a,(0e143h)		;6885   ; menos ataques del jugador junto al suyo
	ld h,a			;6888
	ld a,(0e13ch)		;6889   ; ataques del jugador cerca del rey del ordenador
	cp h			;688c
	jp c,es_la_mejor		;688d
	jr nz,L_6833		;6890
	ld a,(0e144h)		;6892   ; menos piezas sueltas
	ld h,a			;6895
	ld a,(0e13dh)		;6896   ; piezas propias que nadie defiende
	cp h			;6899
	jp c,es_la_mejor		;689a
	jr nz,L_6833		;689d
	ld a,(0e107h)		;689f   ; de donde sale (0xC9 a 0xCF, soltar)
	cp 0cah		;68a2   ; aqui no se llega nunca: ya se sabe que no sale de la mano
	jr nz,L_68C8		;68a4
	ld a,(0e114h)		;68a6   ; la mejor jugada hasta ahora
	ld h,a			;68a9
	ld a,(0e106h)		;68aa   ; a donde va
	cp h			;68ad
	jp c,es_la_mejor		;68ae
	jr nz,L_6833		;68b1
	jr L_68C8		;68b3
L_68B5:
	ld a,(0e112h)		;68b5   ; el peligro que ya habia antes de mover
	cp 01eh		;68b8   ; si estaba en jaque
	jr c,L_68C7		;68ba
	ld a,(0e115h)		;68bc   ; de donde sale la mejor
	ld h,a			;68bf
	ld a,(0e107h)		;68c0   ; de donde sale (0xC9 a 0xCF, soltar)
	cp h			;68c3   ; suelta la mas barata
	jp c,es_la_mejor		;68c4
L_68C7:
	ret			;68c7   ; si no, se queda la primera que encontro
L_68C8:
	ld a,(0e13eh)		;68c8   ; pasos de su rey a la pieza que mueve
	cp 003h		;68cb   ; si la pieza no esta junto a su rey
	jr c,L_68DD		;68cd
	ld a,(0e141h)		;68cf   ; lo mismo de la mejor: cercania al rey
	ld h,a			;68d2
	ld a,(0e13ah)		;68d3   ; pasos del destino al rey del jugador
	cp h			;68d6   ; la que se acerca mas al rey del jugador
	jp c,es_la_mejor		;68d7
	jp nz,L_6833		;68da
L_68DD:
	ld a,(0e13eh)		;68dd   ; pasos de su rey a la pieza que mueve
	ld h,a			;68e0
	ld a,(0e145h)		;68e1   ; lo mismo de la mejor: distancia a su rey
	cp h			;68e4   ; la que esta mas lejos de su rey
	jp c,es_la_mejor		;68e5
	jp nz,L_6833		;68e8
	jp L_6833		;68eb
pierde_mas:
	ld a,(0e11ah)		;68ee   ; pierde mas: solo si come mas
	ld b,a			;68f1
	ld a,(0e108h)		;68f2   ; CAPTURA: lo que se come ahora
	cp b			;68f5
	jp c,L_6833		;68f6
	jr z,L_690F		;68f9
	sub b			;68fb   ; lo que come de mas
	ld c,a			;68fc
	ld a,(0e4c4h)		;68fd   ; la perdida de la mejor
	ld b,a			;6900
	ld a,(0e4c2h)		;6901   ; PERDIDA: la suma de lo que le pueden comer
	sub b			;6904   ; contra lo que pierde de mas
	cp c			;6905
	jp c,es_la_mejor		;6906   ; compensa
	jp z,es_la_mejor		;6909
	jp L_6833		;690c
L_690F:
	ld a,(0e4f6h)		;690f   ; FUERZA DE ATAQUE del ordenador: mano, promovidas y jugadas
	cp 012h		;6912   ; a partir de 18 de fuerza
	jp c,L_6833		;6914
	ld a,(0e108h)		;6917   ; CAPTURA: lo que se come ahora
	or a			;691a   ; si no se come nada
	jp nz,L_6833		;691b
	ld a,(0e14ch)		;691e   ; las amenazas de la mejor
	ld b,a			;6921
	ld a,(0e14ah)		;6922   ; AMENAZAS: la suma de lo que puede comer
	cp b			;6925
	jp c,L_6833		;6926
	jp z,L_6833		;6929
	sub b			;692c   ; lo que amenaza de mas
	ld c,a			;692d
	ld a,(0e4c4h)		;692e   ; la perdida de la mejor
	ld b,a			;6931
	ld a,(0e4c2h)		;6932   ; PERDIDA: la suma de lo que le pueden comer
	sub b			;6935   ; contra lo que pierde de mas
	cp c			;6936
	jp nc,L_6833		;6937   ; no compensa
	jp es_la_mejor		;693a

; ----------------------------------------------------------------------
; ===== EL MATE =====
; ----------------------------------------------------------------------
es_mate:		; Da jaque: busca si el jugador tiene salida; si no, 0xE4BF = 1
	xor a			;693d
	ld (0e4bfh),a		;693e   ; de momento, no
	call copia_a_pruebas		;6941   ; tablero de pruebas = tablero de verdad
	call repone_jugada		;6944   ; vuelve a poner la jugada que se examina
	call columnas_junto_al_rey		;6947   ; en que columnas no cabe otro peon
	xor a			;694a
	ld (0e4a5h),a		;694b   ; 1 = hay salida
	ld (0e4bdh),a		;694e   ; cual de las tres columnas
	ld a,(0e10ah)		;6951   ; la casilla del rey del jugador
	ld (0e4a6h),a		;6954   ; el rey, lo primero
	ld a,001h		;6957   ; pieza 1
	call defensas_de_una		;6959   ; las salidas con esa pieza
	ld a,(0e4a5h)		;695c   ; 1 = hay salida
	or a			;695f   ; tiene salida
	jp nz,L_6A1F		;6960
	ld hl,069a3h		;6963   ; soltar algo en las ocho casillas de al lado
	ld b,009h		;6966   ; nueve, con la suya
L_6968:
	push bc			;6968
	push hl			;6969
	ld a,(0e10ah)		;696a   ; la casilla del rey del jugador
	add a,(hl)			;696d   ; la casilla
	cp 06dh		;696e   ; fuera
	jr nc,L_6987		;6970
	cp 00ch		;6972   ; fuera
	jr c,L_6987		;6974
	call prueba_jugador		;6976   ; pieza del jugador en el tablero de pruebas
	ld hl,0e341h		;6979   ; el tablero de pruebas del ordenador
	add hl,de			;697c
	or (hl)			;697d   ; ocupada
	jr nz,L_6987		;697e
	ld (0e4a6h),de		;6980   ; la casilla que se mira
	call defiende_soltando		;6984   ; y soltando una pieza
L_6987:
	pop hl			;6987
	pop bc			;6988
	ld a,(0e4a5h)		;6989   ; 1 = hay salida
	or a			;698c
	jp nz,L_6A1F		;698d
	inc hl			;6990
	ld a,(0e4bdh)		;6991   ; cual de las tres columnas
	inc a			;6994
	cp 003h		;6995   ; columna 0, 1 y 2
	jr z,L_69A0		;6997
L_6999:
	ld (0e4bdh),a		;6999   ; cual de las tres columnas
	djnz L_6968		;699c
	jr $+14		;699e
L_69A0:
	xor a			;69a0
	jr L_6999		;69a1

; ----------------------------------------------------------------------
; DATOS alrededor_del_rey: Las nueve casillas alrededor del rey
;   0x69a3..0x69ac  (9 bytes)
DATA_alrededor_del_rey:
	defb 0f4h,0f5h,0f6h	; 69a3
	defb 0ffh,000h,001h	; 69a6
	defb 00ah,00bh,00ch	; 69a9

; ======================================================================
; CODIGO 0x69ac..0x6ad6  (298 bytes)
; ======================================================================


L_69AC:
	ld b,060h		;69ac   ; las 96 casillas, alejandose del rey hacia los dos lados
	ld a,(0e10ah)		;69ae   ; la casilla del rey del jugador
	ld h,a			;69b1   ; H hacia abajo y L hacia arriba
	ld l,a			;69b2
	inc h			;69b3
	dec l			;69b4
L_69B5:
	push bc			;69b5
	push hl			;69b6
	ld a,h			;69b7
	ld (0e4a6h),a		;69b8   ; la casilla que se mira
	call prueba_jugador		;69bb   ; pieza del jugador en el tablero de pruebas
	cp 010h		;69be   ; vacia no: borde
	jr nc,L_69CB		;69c0
	call defensas_de_una		;69c2   ; las salidas con esa pieza
	ld a,(0e4a5h)		;69c5   ; 1 = hay salida
	or a			;69c8   ; tiene salida
	jr nz,L_6A23		;69c9
L_69CB:
	pop hl			;69cb
	push hl			;69cc
	ld a,l			;69cd
	ld (0e4a6h),a		;69ce   ; la casilla que se mira
	call prueba_jugador		;69d1   ; pieza del jugador en el tablero de pruebas
	cp 010h		;69d4   ; borde
	jr nc,L_69E1		;69d6
	call defensas_de_una		;69d8   ; las salidas con esa pieza
	ld a,(0e4a5h)		;69db   ; 1 = hay salida
	or a			;69de
	jr nz,L_6A23		;69df   ; tiene salida
L_69E1:
	pop hl			;69e1
	inc h			;69e2
	dec l			;69e3
	ld a,h			;69e4
	cp 06dh		;69e5   ; se queda en el borde
	jr c,L_69EB		;69e7
	ld h,06dh		;69e9
L_69EB:
	ld a,l			;69eb
	cp 00ch		;69ec   ; se queda en el borde
	jr nc,L_69F2		;69ee
	ld l,00bh		;69f0
L_69F2:
	pop bc			;69f2
	djnz L_69B5		;69f3
	ld a,(0e107h)		;69f5   ; de donde sale (0xC9 a 0xCF, soltar)
	cp 0c9h		;69f8   ; peon soltado: no lo da por mate, pero tampoco lo prohibe; la jugada se sigue puntuando
	jr z,L_6A1F		;69fa
	xor a			;69fc
	ld (0e104h),a		;69fd   ; PELIGRO: la pieza mas cara que le pueden comer
	ld a,001h		;6a00   ; mate
	ld (0e4bfh),a		;6a02   ; 1 = es mate
	ld a,03ch		;6a05   ; 60 de todo: no habra otra mejor
	ld (0e108h),a		;6a07   ; CAPTURA: lo que se come ahora
	ld (0e102h),a		;6a0a   ; AMENAZA: la pieza mas cara que puede comer despues
	ld a,(0e106h)		;6a0d   ; y es la mejor
	ld (0e114h),a		;6a10   ; la mejor jugada hasta ahora
	ld a,(0e107h)		;6a13   ; de donde sale (0xC9 a 0xCF, soltar)
	ld (0e115h),a		;6a16   ; de donde sale la mejor
	ld a,(0e109h)		;6a19   ; si promociona
	ld (0e11ch),a		;6a1c   ; si la mejor promociona
L_6A1F:
	call copia_a_pruebas		;6a1f   ; tablero de pruebas = tablero de verdad
	ret			;6a22
L_6A23:
	pop hl			;6a23
	pop bc			;6a24
	jr L_6A1F		;6a25
defensas_de_una:		; Las jugadas de la pieza del jugador que hay en 0xE4A6
	cp 010h		;6a27   ; si no es una pieza del jugador
	jr nc,L_6A53		;6a29
	or a			;6a2b
	jp m,L_6A53		;6a2c
L_6A2F:
	ld (0e4aeh),a		;6a2f   ; la pieza que defiende
	sla a		;6a32   ; dos bytes por pieza
	ld e,a			;6a34
	ld d,000h		;6a35
	ld ix,08166h		;6a37   ; su lista de pasos
	add ix,de		;6a3b
	ld l,(ix+000h)		;6a3d
	ld h,(ix+001h)		;6a40
	ld (0e4aah),hl		;6a43   ; por donde va la lista de pasos
	ld ix,06c3ah		;6a46   ; su rutina
	add ix,de		;6a4a
	ld l,(ix+000h)		;6a4c
	ld h,(ix+001h)		;6a4f
	jp (hl)			;6a52   ; a su rutina
L_6A53:
	xor a			;6a53   ; la pieza 0 no hace nada
	jr L_6A2F		;6a54
defiende_por_pasos:
	ld b,009h		;6a56   ; nueve como mucho
L_6A58:
	push bc			;6a58
	ld hl,(0e4aah)		;6a59   ; por donde va la lista de pasos
	ld a,(hl)			;6a5c
	inc hl			;6a5d
	ld (0e4aah),hl		;6a5e   ; por donde va la lista de pasos
	or a			;6a61   ; un cero acaba la lista
	jr nz,L_6A66		;6a62
	pop bc			;6a64
	ret			;6a65
L_6A66:
	ld hl,0e4a6h		;6a66   ; la casilla que se mira
	add a,(hl)			;6a69   ; la casilla de llegada
	cp 00ch		;6a6a   ; fuera
	jr c,L_6A7B		;6a6c
	cp 06dh		;6a6e   ; fuera
	jr nc,L_6A7B		;6a70
	call prueba_jugador		;6a72   ; pieza del jugador en el tablero de pruebas
	or a			;6a75   ; hay una suya
	jr nz,L_6A7B		;6a76
	call prueba_defensa		;6a78   ; la prueba
L_6A7B:
	pop bc			;6a7b
	ld a,(0e4a5h)		;6a7c   ; 1 = hay salida
	or a			;6a7f   ; ya hay salida
	ret nz			;6a80
	djnz L_6A58		;6a81
	ret			;6a83
prueba_defensa:		; Hace la jugada y mira si el rey sigue en jaque
	ld a,e			;6a84
	ld (0e4a2h),a		;6a85   ; a donde mueve la defensa
	ld a,(0e4a6h)		;6a88   ; la casilla que se mira
	ld (0e4a1h),a		;6a8b   ; de donde mueve la defensa
	call haz_defensa		;6a8e   ; la hace en el tablero de pruebas
	call borra_ataques		;6a91   ; mapas de ataques, a cero
	call ataques_del_ordenador		;6a94   ; solo hace falta saber a donde llega el ordenador
	call sigue_en_jaque		;6a97   ; se ha salvado el rey?
	call copia_a_pruebas		;6a9a   ; tablero de pruebas = tablero de verdad
	call repone_jugada		;6a9d   ; la jugada examinada, otra vez en su sitio
	ret			;6aa0
haz_defensa:
	ld a,(0e4a1h)		;6aa1   ; de donde mueve la defensa
	call prueba_jugador		;6aa4   ; pieza del jugador en el tablero de pruebas
	xor a			;6aa7   ; la casilla de salida, vacia
	ld (hl),a			;6aa8
	ld a,(0e4a2h)		;6aa9   ; a donde mueve la defensa
	call prueba_ordenador		;6aac   ; pieza del ordenador en el tablero de pruebas
	xor a			;6aaf   ; lo que se coma, fuera
	ld (hl),a			;6ab0
	ld (0e4a3h),a		;6ab1   ; (no se vuelve a mirar)
	ld a,(0e4a2h)		;6ab4   ; a donde mueve la defensa
	call prueba_jugador		;6ab7   ; pieza del jugador en el tablero de pruebas
	ld a,(0e4aeh)		;6aba   ; la pieza que defiende
	ld (hl),a			;6abd   ; la pieza, sin promocionar
	ret			;6abe
defensa_nada:
	ret			;6abf
defiende_cuatro_lineas:
	ld b,004h		;6ac0   ; cuatro direcciones
L_6AC2:
	push bc			;6ac2
	push hl			;6ac3
	ld a,(hl)			;6ac4
	ld (0e4b1h),a		;6ac5   ; el paso de la linea
	call defiende_linea		;6ac8   ; recorre la linea
	pop hl			;6acb
	pop bc			;6acc
	ld a,(0e4a5h)		;6acd   ; 1 = hay salida
	or a			;6ad0   ; ya hay salida
	ret nz			;6ad1
	inc hl			;6ad2
	djnz L_6AC2		;6ad3
	ret			;6ad5

; ----------------------------------------------------------------------
; DATOS direcciones_prueba: Las cuatro rectas y las cuatro diagonales, otra
;   copia
;   0x6ad6..0x6ade  (8 bytes)
DATA_direcciones_prueba:
	defb 0f5h,00bh,0ffh,001h	; 6ad6
	defb 0f4h,0f6h,00ah,00ch	; 6ada

; ======================================================================
; CODIGO 0x6ade..0x6b82  (164 bytes)
; ======================================================================


defiende_torre:
	ld hl,06ad6h		;6ade   ; las cuatro rectas
	call defiende_cuatro_lineas		;6ae1   ; las cuatro lineas
	ret			;6ae4
defiende_alfil:
	ld hl,06adah		;6ae5   ; las cuatro diagonales
	call defiende_cuatro_lineas		;6ae8   ; las cuatro lineas
	ret			;6aeb
defiende_lanza:
	ld a,0f5h		;6aec   ; -11: hacia arriba
	ld (0e4b1h),a		;6aee   ; el paso de la linea
	call defiende_linea		;6af1   ; recorre la linea
	ret			;6af4
defiende_dragon:
	ld hl,06ad6h		;6af5   ; las cuatro rectas
	call defiende_cuatro_lineas		;6af8   ; las cuatro lineas
	ld a,(0e4a5h)		;6afb   ; 1 = hay salida
	or a			;6afe
	ret nz			;6aff
	jp defiende_por_pasos		;6b00   ; y los pasos en diagonal
defiende_caballo_dragon:
	ld hl,06adah		;6b03   ; las cuatro diagonales
	call defiende_cuatro_lineas		;6b06   ; las cuatro lineas
	ld a,(0e4a5h)		;6b09   ; 1 = hay salida
	or a			;6b0c
	ret nz			;6b0d
	jp defiende_por_pasos		;6b0e   ; y los pasos rectos
defiende_linea:
	ld b,008h		;6b11   ; ocho casillas como mucho
	ld a,(0e4a6h)		;6b13   ; la casilla que se mira
	ld (0e4b0h),a		;6b16   ; la casilla de la linea
L_6B19:
	push bc			;6b19
	ld ix,0e4b0h		;6b1a   ; la casilla de la linea
	ld a,(ix+000h)		;6b1e
	add a,(ix+001h)		;6b21   ; un paso mas
	ld (ix+000h),a		;6b24
	call prueba_jugador		;6b27   ; pieza del jugador en el tablero de pruebas
	or a			;6b2a
	jr nz,L_6B44		;6b2b   ; una suya: se acabo la linea
	ld hl,0e341h		;6b2d   ; el tablero de pruebas del ordenador
	add hl,de			;6b30
	ld a,(hl)			;6b31
	ld (0e4beh),a		;6b32   ; lo que haya del ordenador
	call prueba_defensa		;6b35   ; la prueba
	pop bc			;6b38
	ld a,(0e4beh)		;6b39   ; lo que habia en esa casilla
	ld hl,0e4a5h		;6b3c   ; 1 = hay salida
	or (hl)			;6b3f   ; se ha comido algo, o ya hay salida
	ret nz			;6b40
	djnz L_6B19		;6b41
	ret			;6b43
L_6B44:
	pop bc			;6b44
	ret			;6b45
defiende_soltando:		; Suelta una pieza del jugador al lado de su rey
	ld b,007h		;6b46   ; siete clases
L_6B48:
	ld hl,0e432h		;6b48   ; 0xE432 + clase: las manos de prueba
	ld e,b			;6b4b
	ld d,000h		;6b4c
	add hl,de			;6b4e
	ld a,(hl)			;6b4f
	or a			;6b50   ; no tiene
	jr z,L_6B7F		;6b51
	ld a,(0e4a6h)		;6b53   ; la casilla que se mira
	ld hl,l6b81h		;6b56   ; desde que casilla se puede soltar (0x6B81 + clase)
	add hl,de			;6b59
	cp (hl)			;6b5a
	jr c,L_6B7F		;6b5b
	ld a,b			;6b5d
	cp 007h		;6b5e   ; 7: el peon
	jr nz,L_6B70		;6b60
	ld hl,0e4b2h		;6b62   ; las tres columnas junto al rey, con peon o no
	ld a,(0e4bdh)		;6b65   ; cual de las tres columnas
	ld e,a			;6b68
	ld d,000h		;6b69
	add hl,de			;6b6b
	ld a,(hl)			;6b6c
	or a			;6b6d   ; ya tiene uno en la columna
	jr nz,L_6B7F		;6b6e
L_6B70:
	ld a,0d4h		;6b70   ; 0xD5 la torre ... 0xDB el peon
	add a,b			;6b72
	ld (0e4a1h),a		;6b73   ; de donde mueve la defensa
	ld a,b			;6b76
	inc a			;6b77
	ld (0e4aeh),a		;6b78   ; la pieza que defiende
	call prueba_defensa_soltada		;6b7b   ; basta con probar una: tapa lo mismo que otra
	ret			;6b7e
L_6B7F:
	djnz L_6B48		;6b7f
L_6B81:
	ret			;6b81

; ----------------------------------------------------------------------
; DATOS desde_donde_soltar: Primera casilla permitida al soltar torre, alfil,
;   oro, plata (0x0C), caballo (0x22), lanza y peon (0x17)
;   0x6b82..0x6b89  (7 bytes)
DATA_desde_donde_soltar:
	defb 00ch,00ch,00ch,00ch,022h,017h,017h	; 6b82

; ======================================================================
; CODIGO 0x6b89..0x6c3a  (177 bytes)
; ======================================================================


columnas_junto_al_rey:		; Si hay peon del jugador en las tres columnas de su rey
	ld ix,0e4b2h		;6b89   ; tres columnas: la del rey y las de los lados
	xor a			;6b8d
	ld (ix+000h),a		;6b8e
	ld (ix+001h),a		;6b91
	ld (ix+002h),a		;6b94
	ld a,(0e10eh)		;6b97   ; la columna del rey del jugador
	add a,00ah		;6b9a   ; la casilla de la primera fila, una a la izquierda
	call prueba_jugador		;6b9c   ; pieza del jugador en el tablero de pruebas
	ld de,0000bh		;6b9f   ; de fila en fila
	ld b,003h		;6ba2
L_6BA4:
	push bc			;6ba4
	ld b,009h		;6ba5
	push hl			;6ba7
L_6BA8:
	ld a,(hl)			;6ba8   ; un peon del jugador sin promocionar
	cp 008h		;6ba9
	jr z,L_6BB8		;6bab
	add hl,de			;6bad
	djnz L_6BA8		;6bae
L_6BB0:
	pop hl			;6bb0
	inc hl			;6bb1
	inc ix		;6bb2
	pop bc			;6bb4
	djnz L_6BA4		;6bb5
	ret			;6bb7
L_6BB8:
	ld a,0ffh		;6bb8   ; columna ocupada
	ld (ix+000h),a		;6bba
	jr L_6BB0		;6bbd
prueba_defensa_soltada:
	xor a			;6bbf
	ld (0e4a3h),a		;6bc0   ; (no se vuelve a mirar)
	ld a,(0e4a6h)		;6bc3   ; la casilla que se mira
	ld (0e4a2h),a		;6bc6   ; a donde mueve la defensa
	call prueba_jugador		;6bc9   ; pieza del jugador en el tablero de pruebas
	ld a,(0e4aeh)		;6bcc   ; la pieza que defiende
	ld (hl),a			;6bcf   ; la pieza soltada
	call borra_ataques		;6bd0   ; mapas de ataques, a cero
	call ataques_del_ordenador		;6bd3   ; a donde llega el ordenador
	call sigue_en_jaque		;6bd6   ; se ha salvado el rey?
	call copia_a_pruebas		;6bd9   ; tablero de pruebas = tablero de verdad
	call repone_jugada		;6bdc   ; vuelve a poner la jugada que se examina
	ret			;6bdf
repone_jugada:		; Vuelve a hacer en el tablero de pruebas la jugada que se examina
	push de			;6be0
	push ix		;6be1
	push hl			;6be3
	ld a,(0e107h)		;6be4   ; de donde sale (0xC9 a 0xCF, soltar)
	cp 0c8h		;6be7   ; sale de la mano o del tablero?
	jr nc,L_6C10		;6be9
	call prueba_ordenador		;6beb   ; pieza del ordenador en el tablero de pruebas
	xor a			;6bee   ; la casilla de salida, vacia
	ld (hl),a			;6bef
	ld a,(0e106h)		;6bf0   ; a donde va
	call prueba_jugador		;6bf3   ; pieza del jugador en el tablero de pruebas
	xor a			;6bf6   ; y lo comido, fuera
	ld (hl),a			;6bf7
	ld a,(0e106h)		;6bf8   ; a donde va
	call prueba_ordenador		;6bfb   ; pieza del ordenador en el tablero de pruebas
	ld a,(0e109h)		;6bfe   ; si promociona
	or a			;6c01
	jr z,L_6C06		;6c02   ; promocionada?
	ld a,007h		;6c04   ; siete mas
L_6C06:
	ld ix,0e122h		;6c06   ; la pieza que se prueba
	add a,(ix+000h)		;6c0a   ; la pieza
	ld (hl),a			;6c0d
	jr L_6C1A		;6c0e
L_6C10:
	ld a,(0e106h)		;6c10   ; a donde va
	call prueba_ordenador		;6c13   ; pieza del ordenador en el tablero de pruebas
	ld a,(0e122h)		;6c16   ; la pieza que se prueba
	ld (hl),a			;6c19   ; la soltada, en su sitio
L_6C1A:
	pop hl			;6c1a
	pop ix		;6c1b
	pop de			;6c1d
	ret			;6c1e
sigue_en_jaque:		; Si al rey del jugador ya no llega nadie, 0xE4A5 = 1
	ld a,(0e4a2h)		;6c1f   ; a donde mueve la defensa
	ld e,a			;6c22
	ld a,(0e4aeh)		;6c23   ; la pieza que defiende
	cp 001h		;6c26   ; si lo que mueve es el rey, la casilla nueva
	jr z,L_6C2E		;6c28
	ld a,(0e10ah)		;6c2a   ; si no, donde esta el rey
	ld e,a			;6c2d
L_6C2E:
	ld a,e			;6c2e
	call ataques_ordenador		;6c2f   ; cuantas del ordenador llegan ahi
	or a			;6c32   ; llega alguien
	jr nz,L_6C39		;6c33
	inc a			;6c35   ; no: hay salida
	ld (0e4a5h),a		;6c36   ; 1 = hay salida
L_6C39:
	ret			;6c39

; ----------------------------------------------------------------------
; DATOS rutinas_defensa: La rutina de cada pieza, de 0 a 15
;   0x6c3a..0x6c5a  (32 bytes)
DATA_rutinas_defensa:
	defw 06abfh,06a56h,06adeh,06ae5h,06a56h,06a56h,06a56h,06aech	; 6c3a
	defw 06a56h,06af5h,06b03h,06abfh,06a56h,06a56h,06a56h,06a56h	; 6c4a

; ======================================================================
; CODIGO 0x6c5a..0x7154  (1274 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LAS REGLAS =====
; ----------------------------------------------------------------------
azar:		; El registro R mas lo que hubiera en 0xE463
	push bc			;6c5a
	ld bc,(0e463h)		;6c5b   ; la semilla
	ld a,r		;6c5f   ; el registro R del Z80 cambia con cada instruccion
	add a,c			;6c61
	add a,b			;6c62
	ld c,b			;6c63   ; y se guarda cruzado para la proxima vez
	ld b,a			;6c64
	ld (0e463h),bc		;6c65   ; la semilla
	pop bc			;6c69
	ret			;6c6a
casilla_de:		; A = columna D + 11 x fila E
	push bc			;6c6b
	ld c,d			;6c6c
	ld a,e			;6c6d
	or a			;6c6e   ; fila 0
	jr z,L_6C78		;6c6f
	ld b,e			;6c71
L_6C72:
	ld a,c			;6c72
	add a,00bh		;6c73   ; once casillas por fila
	ld c,a			;6c75
	djnz L_6C72		;6c76
L_6C78:
	ld a,c			;6c78
	pop bc			;6c79
	ret			;6c7a
comprueba_jugada:		; La jugada del jugador: 0xE45A = 1 si no vale
	ld a,(0e441h)		;6c7b   ; la columna donde esta la mano
	ld hl,0e442h		;6c7e   ; la columna de donde salio la pieza
	sub (hl)			;6c81
	ld (0e443h),a		;6c82   ; columnas
	ld a,(0e444h)		;6c85   ; la fila donde esta la mano
	ld hl,0e445h		;6c88   ; la fila de donde salio la pieza
	sub (hl)			;6c8b
	ld (0e446h),a		;6c8c   ; filas
	ld a,(0e442h)		;6c8f   ; la columna de donde salio la pieza
	cp 00ah		;6c92   ; de la mesa?
	jp z,vale_soltar		;6c94
	ld a,(0e447h)		;6c97   ; la casilla de llegada
	call casilla_jugador_ix		;6c9a   ; que pieza del jugador hay ahi
	or a			;6c9d   ; en el destino hay una suya
	jp nz,no_vale		;6c9e
	ld a,(0e448h)		;6ca1   ; la casilla de salida (de 0xD5 a 0xDB, de la mano)
	call casilla_jugador_iy		;6ca4   ; que pieza del jugador hay ahi
	or a			;6ca7   ; en la salida no hay nada
	jr z,no_vale		;6ca8
	cp 010h		;6caa   ; ni es del jugador
	jr nc,no_vale		;6cac
	ld a,(iy+000h)		;6cae
	cp 002h		;6cb1   ; torre
	jp z,vale_torre		;6cb3
	cp 009h		;6cb6   ; torre promovida
	jp z,vale_dragon		;6cb8
	cp 003h		;6cbb   ; alfil
	jp z,vale_alfil		;6cbd
	cp 00ah		;6cc0   ; alfil promovido
	jp z,vale_caballo_dragon		;6cc2
	cp 007h		;6cc5   ; lanza
	jr z,vale_lanza		;6cc7
	ld (0e449h),a		;6cc9   ; las demas, con su lista
	call carga_movimientos		;6ccc   ; como se mueve
	ld ix,0e44ah		;6ccf   ; como se mueve: las columnas
	ld iy,0e452h		;6cd3   ; como se mueve: las filas
	ld b,008h		;6cd7   ; ocho movimientos
L_6CD9:
	ld a,(ix+000h)		;6cd9
	ld hl,0e443h		;6cdc   ; cuantas columnas se mueve
	cp (hl)			;6cdf   ; coincide la columna
	jr nz,L_6CEA		;6ce0
	ld a,(iy+000h)		;6ce2
	ld hl,0e446h		;6ce5   ; cuantas filas se mueve
	cp (hl)			;6ce8   ; y la fila: vale
	ret z			;6ce9
L_6CEA:
	inc ix		;6cea
	inc iy		;6cec
	djnz L_6CD9		;6cee
no_vale:
	ld a,001h		;6cf0   ; no vale
	ld (0e45ah),a		;6cf2   ; 1 = la jugada no vale
	ret			;6cf5
carga_movimientos:		; Los ocho (columna, fila) de la pieza A, de 0x81C6 a 0xE44A
	ld ix,081c6h		;6cf6
	sla a		;6cfa   ; dos bytes por pieza
	ld e,a			;6cfc
	ld d,000h		;6cfd
	add ix,de		;6cff
	ld l,(ix+000h)		;6d01
	ld h,(ix+001h)		;6d04
	ld de,0e44ah		;6d07   ; como se mueve: las columnas
	ld bc,00010h		;6d0a   ; ocho columnas y ocho filas
	ldir		;6d0d
	ret			;6d0f
vale_lanza:
	ld a,(0e443h)		;6d10   ; cuantas columnas se mueve
	or a			;6d13   ; la lanza no cambia de columna
	jr nz,no_vale		;6d14
	ld a,(0e446h)		;6d16   ; cuantas filas se mueve
	neg		;6d19
	or a			;6d1b
	jp m,no_vale		;6d1c   ; ni va hacia atras
	cp 002h		;6d1f   ; un paso: vale
	ret c			;6d21
	ld c,00bh		;6d22   ; de fila en fila
	ld hl,(0e447h)		;6d24   ; la casilla de llegada
	jp camino_libre		;6d27
vale_dragon:
	ld a,(0e446h)		;6d2a   ; cuantas filas se mueve
	ld b,a			;6d2d
	ld a,(0e443h)		;6d2e   ; cuantas columnas se mueve
	call un_paso		;6d31   ; es un solo paso?
	ret c			;6d34   ; un paso en cualquier direccion: vale
vale_torre:
	ld a,(0e446h)		;6d35   ; cuantas filas se mueve
	or a			;6d38   ; si no cambia de fila
	jr nz,L_6D46		;6d39
	ld a,(0e443h)		;6d3b   ; cuantas columnas se mueve
	ld c,001h		;6d3e   ; de lado
	ld hl,(0e447h)		;6d40   ; la casilla de llegada
	jp camino_libre		;6d43
L_6D46:
	ld a,(0e443h)		;6d46   ; cuantas columnas se mueve
	or a			;6d49   ; ni de columna: no vale
	jp nz,no_vale		;6d4a
	ld a,(0e446h)		;6d4d   ; cuantas filas se mueve
	ld c,00bh		;6d50   ; de fila en fila
	ld hl,(0e447h)		;6d52   ; la casilla de llegada
	jp camino_libre		;6d55
vale_caballo_dragon:
	ld a,(0e446h)		;6d58   ; cuantas filas se mueve
	ld b,a			;6d5b
	ld a,(0e443h)		;6d5c   ; cuantas columnas se mueve
	call un_paso		;6d5f   ; es un solo paso?
	ret c			;6d62   ; un paso en cualquier direccion: vale
vale_alfil:
	ld a,(0e443h)		;6d63   ; cuantas columnas se mueve
	ld hl,0e446h		;6d66   ; cuantas filas se mueve
	cp (hl)			;6d69   ; tantas columnas como filas
	jr nz,L_6D77		;6d6a
	ld a,(0e443h)		;6d6c   ; cuantas columnas se mueve
	ld c,00ch		;6d6f   ; una diagonal
	ld hl,(0e447h)		;6d71   ; la casilla de llegada
	jp camino_libre		;6d74
L_6D77:
	neg		;6d77
	cp (hl)			;6d79   ; o al reves
	jp nz,no_vale		;6d7a
	ld a,(0e443h)		;6d7d   ; cuantas columnas se mueve
	ld c,00ah		;6d80   ; la otra diagonal
	ld hl,(0e447h)		;6d82   ; la casilla de llegada
	jp camino_libre		;6d85
vale_soltar:		; Soltar una pieza de la mano
	ld a,(0e447h)		;6d88   ; la casilla de llegada
	call casilla_jugador		;6d8b   ; que pieza del jugador hay ahi
	ld ix,0e1c8h		;6d8e   ; el tablero del ordenador
	add ix,de		;6d92
	ld a,(hl)			;6d94   ; la casilla de llegada tiene que estar vacia
	or (ix+000h)		;6d95
	jp nz,no_vale		;6d98
	ld a,(0e445h)		;6d9b   ; la fila de donde salio la pieza
	sub 003h		;6d9e   ; la clase
	call mano_jugador		;6da0   ; cuantas tiene en la mano
	or a			;6da3   ; no le queda ninguna
	jp z,no_vale		;6da4
	ld a,(0e444h)		;6da7   ; la fila donde esta la mano
	cp 001h		;6daa   ; en la primera fila
	jr nz,L_6DB6		;6dac
	ld a,(0e445h)		;6dae   ; la fila de donde salio la pieza
	cp 007h		;6db1   ; ni caballo, ni lanza, ni peon: no tendrian salida
	jp nc,no_vale		;6db3
L_6DB6:
	ld a,(0e444h)		;6db6   ; la fila donde esta la mano
	cp 002h		;6db9   ; en la segunda
	jr nz,L_6DC5		;6dbb
	ld a,(0e445h)		;6dbd   ; la fila de donde salio la pieza
	cp 007h		;6dc0   ; el caballo, tampoco
	jp z,no_vale		;6dc2
L_6DC5:
	ld a,(0e445h)		;6dc5   ; la fila de donde salio la pieza
	cp 009h		;6dc8   ; si no es un peon, vale
	ret nz			;6dca
	ld a,(0e441h)		;6dcb   ; la columna donde esta la mano
	add a,00bh		;6dce   ; la primera casilla de la columna
	call casilla_jugador		;6dd0   ; que pieza del jugador hay ahi
	ld de,0000bh		;6dd3
	ld b,009h		;6dd6   ; nueve filas
L_6DD8:
	ld a,(hl)			;6dd8
	cp 008h		;6dd9   ; un peon suyo sin promocionar
	jp z,no_vale		;6ddb   ; dos peones en columna: prohibido
	add hl,de			;6dde
	djnz L_6DD8		;6ddf
	ret			;6de1
camino_libre:		; Ninguna pieza en medio, de C en C casillas
	or a			;6de2
	jp p,L_6DE8		;6de3
	neg		;6de6   ; sin signo
L_6DE8:
	dec a			;6de8
	ret z			;6de9   ; casillas contiguas: no hay nada en medio
	ld b,a			;6dea
	ld a,h			;6deb
	cp l			;6dec   ; desde la menor de las dos
	jr c,L_6DF0		;6ded
	ld a,l			;6def
L_6DF0:
	add a,c			;6df0
	push af			;6df1
	call casilla_jugador_ix		;6df2   ; que pieza del jugador hay ahi
	pop af			;6df5
	call casilla_ordenador		;6df6   ; que pieza del ordenador hay ahi
	ld e,c			;6df9
	ld d,000h		;6dfa
L_6DFC:
	ld a,(ix+000h)		;6dfc
	or (hl)			;6dff   ; hay una pieza en medio
	jp nz,no_vale		;6e00
	add ix,de		;6e03
	add hl,de			;6e05
	djnz L_6DFC		;6e06
	ret			;6e08
un_paso:		; Acarreo si no se mueve mas de una casilla en ninguna direccion
	or a			;6e09
	jp p,L_6E0F		;6e0a
	neg		;6e0d   ; sin signo
L_6E0F:
	ld c,a			;6e0f
	ld a,b			;6e10
	or a			;6e11
	jp p,L_6E17		;6e12
	neg		;6e15   ; sin signo
L_6E17:
	cp c			;6e17
	jr nc,L_6E1B		;6e18
	ld a,c			;6e1a   ; la mayor
L_6E1B:
	cp 002h		;6e1b   ; menos de dos
	ret			;6e1d
comprueba_libro:		; Si la jugada del libro se puede hacer
	ld a,(0e45bh)		;6e1e   ; columna de llegada
	ld hl,0e45ch		;6e21   ; columna de salida (0xFF, de la mano)
	sub (hl)			;6e24   ; columnas
	ld (0e45dh),a		;6e25   ; cuantas columnas se mueve
	ld a,(0e45eh)		;6e28   ; fila de llegada
	ld hl,0e45fh		;6e2b   ; fila de salida, o que pieza de la mano
	sub (hl)			;6e2e   ; filas
	ld (0e460h),a		;6e2f   ; cuantas filas se mueve
	ld a,(0e45ch)		;6e32   ; columna de salida (0xFF, de la mano)
	cp 0ffh		;6e35   ; de la mano?
	jp z,libro_soltar		;6e37
	ld a,(0e461h)		;6e3a   ; a donde mueve el ordenador
	call casilla_ordenador_ix		;6e3d   ; que pieza del ordenador hay ahi
	or a			;6e40   ; en el destino hay una suya
	jp nz,no_vale		;6e41
	ld a,(0e462h)		;6e44   ; de donde mueve el ordenador
	call casilla_ordenador_iy		;6e47   ; que pieza del ordenador hay ahi
	or a			;6e4a   ; en la salida no hay nada
	jp z,no_vale		;6e4b
	cp 010h		;6e4e   ; el rey
	jr nz,L_6E5C		;6e50
	ld a,(0e461h)		;6e52   ; a donde mueve el ordenador
	call ataques_jugador		;6e55   ; cuantas del jugador llegan ahi
	or a			;6e58   ; no a una casilla atacada
	jp nz,no_vale		;6e59
L_6E5C:
	ld a,(iy+000h)		;6e5c
	cp 011h		;6e5f   ; torre
	jp z,libro_torre		;6e61
	cp 018h		;6e64   ; torre promovida
	jp z,libro_dragon		;6e66
	cp 012h		;6e69   ; alfil
	jp z,libro_alfil		;6e6b
	cp 019h		;6e6e   ; alfil promovido
	jp z,libro_caballo_dragon		;6e70
	cp 016h		;6e73   ; lanza
	jp z,libro_lanza		;6e75
	sub 00fh		;6e78   ; las demas, con su lista
	ld (0e449h),a		;6e7a   ; la pieza
	call carga_movimientos		;6e7d   ; como se mueve
	ld ix,0e44ah		;6e80   ; como se mueve: las columnas
	ld iy,0e452h		;6e84   ; como se mueve: las filas
	ld b,008h		;6e88   ; ocho movimientos
L_6E8A:
	ld a,(ix+000h)		;6e8a
	ld hl,0e45dh		;6e8d   ; cuantas columnas se mueve
	cp (hl)			;6e90   ; coincide la columna
	jr nz,L_6E9D		;6e91
	ld a,(iy+000h)		;6e93
	neg		;6e96   ; las filas, del reves
	ld hl,0e460h		;6e98   ; cuantas filas se mueve
	cp (hl)			;6e9b
	ret z			;6e9c   ; vale
L_6E9D:
	inc ix		;6e9d
	inc iy		;6e9f
	djnz L_6E8A		;6ea1
	jp no_vale		;6ea3
libro_lanza:
	ld a,(0e45dh)		;6ea6   ; cuantas columnas se mueve
	or a			;6ea9   ; la lanza no cambia de columna
	jp nz,no_vale		;6eaa
	ld a,(0e460h)		;6ead   ; cuantas filas se mueve
	or a			;6eb0
	jp m,no_vale		;6eb1   ; ni va hacia atras
	cp 002h		;6eb4
	ret c			;6eb6   ; un paso: vale
	ld c,00bh		;6eb7
	ld hl,(0e461h)		;6eb9   ; a donde mueve el ordenador
	jp camino_libre		;6ebc
libro_dragon:
	ld a,(0e460h)		;6ebf   ; cuantas filas se mueve
	ld b,a			;6ec2
	ld a,(0e45dh)		;6ec3   ; cuantas columnas se mueve
	call un_paso		;6ec6   ; es un solo paso?
	ret c			;6ec9   ; un paso en cualquier direccion: vale
libro_torre:
	ld a,(0e460h)		;6eca   ; cuantas filas se mueve
	or a			;6ecd
	jr nz,L_6EDB		;6ece   ; si no cambia de fila
	ld a,(0e45dh)		;6ed0   ; cuantas columnas se mueve
	ld c,001h		;6ed3
	ld hl,(0e461h)		;6ed5   ; a donde mueve el ordenador
	jp camino_libre		;6ed8
L_6EDB:
	ld a,(0e45dh)		;6edb   ; cuantas columnas se mueve
	or a			;6ede   ; ni de columna: no vale
	jp nz,no_vale		;6edf
	ld a,(0e460h)		;6ee2   ; cuantas filas se mueve
	ld c,00bh		;6ee5
	ld hl,(0e461h)		;6ee7   ; a donde mueve el ordenador
	jp camino_libre		;6eea
libro_caballo_dragon:
	ld a,(0e460h)		;6eed   ; cuantas filas se mueve
	ld b,a			;6ef0
	ld a,(0e45dh)		;6ef1   ; cuantas columnas se mueve
	call un_paso		;6ef4   ; es un solo paso?
	ret c			;6ef7   ; un paso en cualquier direccion: vale
libro_alfil:
	ld a,(0e45dh)		;6ef8   ; cuantas columnas se mueve
	ld hl,0e460h		;6efb   ; cuantas filas se mueve
	cp (hl)			;6efe   ; tantas columnas como filas
	jr nz,L_6F0C		;6eff
	ld a,(0e45dh)		;6f01   ; cuantas columnas se mueve
	ld c,00ch		;6f04
	ld hl,(0e461h)		;6f06   ; a donde mueve el ordenador
	jp camino_libre		;6f09
L_6F0C:
	neg		;6f0c
	cp (hl)			;6f0e   ; o al reves
	jp nz,no_vale		;6f0f
	ld a,(0e45dh)		;6f12   ; cuantas columnas se mueve
	ld c,00ah		;6f15
	ld hl,(0e461h)		;6f17   ; a donde mueve el ordenador
	jp camino_libre		;6f1a
libro_soltar:
	ld a,(0e461h)		;6f1d   ; a donde mueve el ordenador
	call casilla_jugador		;6f20   ; que pieza del jugador hay ahi
	ld ix,0e1c8h		;6f23   ; el tablero del ordenador
	add ix,de		;6f27
	ld a,(hl)			;6f29
	or (ix+000h)		;6f2a
	jp nz,no_vale		;6f2d   ; la casilla de llegada tiene que estar vacia
	ld a,(0e45fh)		;6f30   ; fila de salida, o que pieza de la mano
	neg		;6f33   ; 7 menos la de 0xE45F
	add a,007h		;6f35
	call mano_ordenador		;6f37   ; cuantas tiene en la mano el ordenador
	or a			;6f3a   ; no le queda ninguna
	jp z,no_vale		;6f3b
	ld a,(0e45eh)		;6f3e   ; fila de llegada
	cp 009h		;6f41   ; en la ultima fila
	jr nz,L_6F4D		;6f43
	ld a,(0e45fh)		;6f45   ; fila de salida, o que pieza de la mano
	cp 004h		;6f48   ; ni peon, ni lanza, ni caballo
	jp c,no_vale		;6f4a
L_6F4D:
	ld a,(0e45fh)		;6f4d   ; fila de salida, o que pieza de la mano
	cp 003h		;6f50   ; el caballo
	jr nz,L_6F5C		;6f52
	ld a,(0e45eh)		;6f54   ; fila de llegada
	cp 008h		;6f57   ; tampoco en la penultima
	jp z,no_vale		;6f59
L_6F5C:
	ld a,(0e45fh)		;6f5c   ; fila de salida, o que pieza de la mano
	cp 001h		;6f5f   ; si no es un peon, vale
	ret nz			;6f61
	ld a,(0e45bh)		;6f62   ; columna de llegada
	add a,00bh		;6f65   ; la primera casilla de la columna
	call casilla_ordenador		;6f67   ; que pieza del ordenador hay ahi
	ld de,0000bh		;6f6a
	ld b,009h		;6f6d
L_6F6F:
	ld a,(hl)			;6f6f
	cp 017h		;6f70   ; un peon suyo sin promocionar
	jp z,no_vale		;6f72   ; dos peones en columna: prohibido
	add hl,de			;6f75
	djnz L_6F6F		;6f76
	ret			;6f78

; ----------------------------------------------------------------------
; ===== LAS APERTURAS DE MEMORIA =====
; ----------------------------------------------------------------------
abre_libro:		; Los dos punteros del libro 0xE466 y las 40 marcas a cero
	ld a,(0e466h)		;6f79   ; el libro de aperturas (0x63, se acabo)
	sla a		;6f7c   ; dos bytes por libro
	ld e,a			;6f7e
	ld d,000h		;6f7f
	ld hl,072d2h		;6f81   ; las reglas (0x72D2)
	add hl,de			;6f84
	ld c,(hl)			;6f85
	inc hl			;6f86
	ld b,(hl)			;6f87
	ld (0e4edh),bc		;6f88   ; las reglas del libro
	ld hl,072ech		;6f8c   ; y la lista de serie (0x72EC)
	add hl,de			;6f8f
	ld c,(hl)			;6f90
	inc hl			;6f91
	ld b,(hl)			;6f92
	ld (0e4efh),bc		;6f93   ; la lista de serie del libro
	ld hl,0e4c5h		;6f97   ; ninguna jugada hecha todavia
	ld de,0e4c6h		;6f9a
	ld bc,00027h		;6f9d
	xor a			;6fa0
	ld (hl),a			;6fa1
	ldir		;6fa2
	ret			;6fa4
juega_de_libro:		; La siguiente jugada de memoria; si se acaba, 0xE466 = 0x63
	call copia_a_pruebas		;6fa5   ; tablero de pruebas = tablero de verdad
	call borra_ataques		;6fa8   ; mapas de ataques, a cero
	call ataques_del_jugador		;6fab   ; a donde llega el jugador
	call ataques_del_ordenador		;6fae   ; a donde llega el ordenador
L_6FB1:
	ld ix,(0e4edh)		;6fb1   ; las reglas, desde la primera
	ld iy,0e4c5h		;6fb5   ; las marcas de lo que ya ha jugado del libro
L_6FB9:
	ld a,(iy+000h)		;6fb9
	or a			;6fbc   ; esta ya se jugo
	jr nz,L_6FCD		;6fbd
	ld a,(ix+000h)		;6fbf
	or a			;6fc2   ; no hay mas reglas
	jr z,L_7019		;6fc3
	cp 001h		;6fc5   ; 1: si hay tal pieza en tal sitio, tal jugada
	jr z,L_6FFA		;6fc7
	cp 002h		;6fc9   ; 2: si la hay, cambia de libro
	jr z,L_6FD7		;6fcb
L_6FCD:
	ld de,00005h		;6fcd   ; cinco bytes por regla
	add ix,de		;6fd0
	inc iy		;6fd2
	jp L_6FB9		;6fd4
L_6FD7:
	ld a,(ix+001h)		;6fd7   ; en que casilla
	call prueba_jugador		;6fda   ; pieza del jugador en el tablero de pruebas
	cp (ix+002h)		;6fdd   ; que pieza
	jr nz,L_6FCD		;6fe0
	ld a,(ix+004h)		;6fe2   ; hasta que jugada vale el cambio
	cp 0ffh		;6fe5   ; 0xFF, siempre (ninguna lo usa)
	jr z,L_6FEF		;6fe7
	ld hl,0e469h		;6fe9   ; jugadas hechas entre los dos (hasta 100)
	cp (hl)			;6fec   ; ya es tarde
	jr c,L_6FCD		;6fed
L_6FEF:
	ld a,(ix+003h)		;6fef   ; el libro nuevo
	ld (0e466h),a		;6ff2   ; el libro de aperturas (0x63, se acabo)
	call abre_libro		;6ff5   ; abre ese libro
	jr L_6FB1		;6ff8
L_6FFA:
	ld a,(ix+001h)		;6ffa   ; en que casilla
	call prueba_jugador		;6ffd   ; pieza del jugador en el tablero de pruebas
	cp (ix+002h)		;7000   ; que pieza
	jr nz,L_6FCD		;7003
	ld a,(ix+003h)		;7005   ; de donde
	ld (0e462h),a		;7008   ; de donde mueve el ordenador
	ld a,(ix+004h)		;700b   ; a donde
	ld (0e461h),a		;700e   ; a donde mueve el ordenador
	ld a,(0e469h)		;7011   ; jugadas hechas entre los dos (hasta 100)
	ld (iy+000h),a		;7014   ; la marca: en que jugada se hizo
	jr L_7051		;7017
L_7019:
	ld ix,(0e4efh)		;7019   ; la lista de serie, en orden
	ld iy,0e4d5h		;701d   ; las marcas de la lista de serie
L_7021:
	ld a,(iy+000h)		;7021
	or a			;7024   ; esta ya se jugo
	jr nz,L_7048		;7025
	ld a,(ix+000h)		;7027
	or a			;702a   ; se acabo
	jr nz,L_7034		;702b
	ld a,063h		;702d   ; el libro ha terminado
	ld (0e466h),a		;702f   ; el libro de aperturas (0x63, se acabo)
	jr L_7051		;7032
L_7034:
	ld a,(ix+000h)		;7034   ; de donde
	ld (0e462h),a		;7037   ; de donde mueve el ordenador
	ld a,(ix+001h)		;703a   ; a donde
	ld (0e461h),a		;703d   ; a donde mueve el ordenador
	ld a,(0e469h)		;7040   ; jugadas hechas entre los dos (hasta 100)
	ld (iy+000h),a		;7043   ; la marca: en que jugada se hizo
	jr L_7051		;7046
L_7048:
	inc ix		;7048   ; dos bytes por jugada
	inc ix		;704a
	inc iy		;704c
	jp L_7021		;704e
L_7051:
	ld a,(0e466h)		;7051   ; el libro de aperturas (0x63, se acabo)
	cp 063h		;7054   ; no hay jugada
	ret z			;7056
	xor a			;7057
	ld (0e468h),a		;7058   ; si promociona
	ld a,(0e461h)		;705b   ; a donde mueve el ordenador
	call columna_y_fila		;705e   ; saca su columna (L) y su fila (H)
	ld a,h			;7061
	ld (0e45eh),a		;7062   ; fila de llegada
	ld a,l			;7065
	ld (0e45bh),a		;7066   ; columna de llegada
	ld a,(0e462h)		;7069   ; de donde mueve el ordenador
	cp 0c8h		;706c   ; de la mano?
	jr nc,L_707D		;706e
	call columna_y_fila		;7070   ; saca su columna (L) y su fila (H)
	ld a,l			;7073
	ld (0e45ch),a		;7074   ; columna de salida (0xFF, de la mano)
	ld a,h			;7077
	ld (0e45fh),a		;7078   ; fila de salida, o que pieza de la mano
	jr L_7087		;707b
L_707D:
	sub 0c8h		;707d   ; la clase, del 1 al 7
	ld (0e45fh),a		;707f   ; fila de salida, o que pieza de la mano
	ld a,0ffh		;7082
	ld (0e45ch),a		;7084   ; columna de salida (0xFF, de la mano)
L_7087:
	xor a			;7087   ; de entrada, vale
	ld (0e45ah),a		;7088   ; 1 = la jugada no vale
	call comprueba_libro		;708b   ; se puede hacer?
	ld a,(0e45ah)		;708e   ; 1 = la jugada no vale
	or a			;7091
	jp nz,L_6FB1		;7092   ; no se puede hacer: la siguiente
	ld a,(0e461h)		;7095   ; a donde mueve el ordenador
	call ataques_jugador		;7098   ; cuantas del jugador llegan ahi
	ld iy,0e3bah		;709b   ; cuantas piezas del ordenador llegan a cada casilla
	add iy,de		;709f
	ld a,(0e45ch)		;70a1   ; columna de salida (0xFF, de la mano)
	cp 0ffh		;70a4   ; si suelta una pieza no mira si se la comen
	jr z,L_70AF		;70a6
	ld a,(hl)			;70a8
	cp (iy+000h)		;70a9   ; el jugador llega con tantas piezas o mas
	jp nc,L_6FB1		;70ac   ; la siguiente
L_70AF:
	call libro_sin_riesgo		;70af   ; deja algo en peligro?
	ld a,(0e45ah)		;70b2   ; 1 = la jugada no vale
	or a			;70b5   ; deja algo en peligro: la siguiente
	jp nz,juega_de_libro		;70b6
	xor a			;70b9
	ld (0e116h),a		;70ba   ; sin amenaza
	ret			;70bd
libro_sin_riesgo:		; Hace la jugada del libro en el tablero de pruebas y mira si deja algo en peligro
	call copia_a_pruebas		;70be   ; tablero de pruebas = tablero de verdad
	call borra_ataques		;70c1   ; mapas de ataques, a cero
	ld a,(0e461h)		;70c4   ; a donde mueve el ordenador
	call prueba_ordenador_ix		;70c7   ; pieza del ordenador en el tablero de pruebas
	ld iy,0e24fh		;70ca   ; el tablero de pruebas del jugador
	add iy,de		;70ce
	ld a,(0e45ch)		;70d0   ; columna de salida (0xFF, de la mano)
	cp 0ffh		;70d3   ; si suelta una pieza, la da por buena
	jr nz,L_70D8		;70d5
	ret			;70d7
L_70D8:
	ld a,(0e462h)		;70d8   ; de donde mueve el ordenador
	call prueba_ordenador		;70db   ; pieza del ordenador en el tablero de pruebas
	ld (ix+000h),a		;70de   ; la pieza, en el destino
	xor a			;70e1
	ld (hl),a			;70e2   ; fuera de donde estaba
	ld (iy+000h),a		;70e3   ; y lo comido, fuera
	call ataques_del_jugador		;70e6   ; a donde llega el jugador
	call ataques_del_ordenador		;70e9   ; a donde llega el ordenador
	call evalua		;70ec   ; mide amenazas y peligros
	ld a,(0e104h)		;70ef   ; PELIGRO: la pieza mas cara que le pueden comer
	or a			;70f2
	ret z			;70f3   ; nada en peligro
	ld a,(0e469h)		;70f4   ; jugadas hechas entre los dos (hasta 100)
	cp 007h		;70f7   ; en las seis primeras
	jr nc,L_7101		;70f9
	ld a,(0e447h)		;70fb   ; la casilla de llegada
	cp 03dh		;70fe   ; si el jugador acaba de mover a 0x3D (4e), da igual
	ret z			;7100
L_7101:
	ld a,001h		;7101   ; no sirve
	ld (0e45ah),a		;7103   ; 1 = la jugada no vale
	ret			;7106

; ----------------------------------------------------------------------
; ===== EL VIDEO Y EL FINAL =====
; ----------------------------------------------------------------------
prepara_video:		; SCREEN 2, sprites de 16 x 16 y todo negro
	call 00041h		;7107   ; BIOS DISSCR - Inhibits the screen display
	ld a,001h		;710a
	ld (0e49ah),a		;710c   ; uno de cada dos cuadros
	ld d,000h		;710f   ; los ocho registros
	ld hl,07154h		;7111   ; 0x7154
L_7114:
	ld c,d			;7114
	ld b,(hl)			;7115
	call 00047h		;7116   ; BIOS WRTVDP - Writes data in the VDP-register
	ld a,008h		;7119
	inc d			;711b
	inc hl			;711c
	cp d			;711d
	jr nz,L_7114		;711e
	ld hl,00000h		;7120   ; toda la VRAM a cero
	ld bc,03fffh		;7123
	xor a			;7126
	call 00056h		;7127   ; BIOS FILVRM - Fills VRAM with value
	ld hl,03800h		;712a   ; nombres: 0 a 255, tres veces
	ld b,003h		;712d
	ld c,000h		;712f
L_7131:
	ld a,c			;7131
	call 0004dh		;7132   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;7135
	inc c			;7136
	jr nz,L_7131		;7137
	djnz L_7131		;7139
	ld hl,08d60h		;713b   ; los dibujos de los sprites
	ld de,01800h		;713e
	ld bc,00190h		;7141
	call 0005ch		;7144   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,08ea0h		;7147   ; y donde esta cada uno
	ld de,03b00h		;714a
	ld bc,00058h		;714d
	call 0005ch		;7150   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;7153

; ----------------------------------------------------------------------
; DATOS registros_vdp: R0 a R7: SCREEN 2, sprites de 16 x 16, fondo negro;
;   nombres en 0x3800, colores en 0x2000, dibujos en 0, sprites en 0x3B00 y
;   0x1800
;   0x7154..0x715c  (8 bytes)
DATA_registros_vdp:
	defb 002h,0e2h,00eh,0ffh,003h,076h,003h,0f0h	; 7154  .....v..

; ======================================================================
; CODIGO 0x715c..0x7227  (203 bytes)
; ======================================================================


fin_de_partida:		; Musica, quien ha ganado y que hacer despues
	or a			;715c
	push af			;715d
	jr nz,L_7165		;715e   ; quien ha ganado
	call musica_perdida		;7160   ; la musica de perder
	jr L_7168		;7163
L_7165:
	call musica_ganada		;7165   ; la musica de ganar
L_7168:
	ld hl,01006h		;7168   ; seis letras de 16 lineas
	ld (0e4f7h),hl		;716b   ; ancho y alto del dibujo
	ld hl,01640h		;716e   ; donde
	pop af			;7171
	or a			;7172
	jr z,L_717C		;7173
	ld de,07abah		;7175   ; "anata", el jugador
	ld a,080h		;7178   ; en rojo
	jr L_7181		;717a
L_717C:
	ld de,0799ah		;717c   ; "COM"
	ld a,070h		;717f   ; en azul claro
L_7181:
	call pinta_letras		;7181   ; las letras
	ld hl,01002h		;7184   ; dos letras
	ld (0e4f7h),hl		;7187   ; ancho y alto del dibujo
	ld hl,01678h		;718a   ; donde
	ld de,07b1ah		;718d   ; "no"
	ld a,0f0h		;7190
	call pinta_letras		;7192   ; las letras
	ld hl,01002h		;7195   ; dos letras
	ld (0e4f7h),hl		;7198   ; ancho y alto del dibujo
	ld hl,01690h		;719b   ; donde
	ld de,07b3ah		;719e   ; "ka"
	ld a,0f0h		;71a1
	call pinta_letras		;71a3   ; las letras
	ld hl,01002h		;71a6   ; dos letras
	ld (0e4f7h),hl		;71a9   ; ancho y alto del dibujo
	ld hl,016a0h		;71ac   ; donde
	ld de,07a9ah		;71af   ; "chi"
	ld a,0f0h		;71b2
	call pinta_letras		;71b4   ; las letras
L_71B7:
	ld a,(0e488h)		;71b7   ; si hay algo sonando
	or a			;71ba
	jr nz,L_71B7		;71bb   ; espera a que acabe la musica
L_71BD:
	ld ix,07227h		;71bd   ; "HIT SPACE KEY!"
	ld hl,01608h		;71c1
	ld bc,00210h		;71c4
	call pinta_mapa		;71c7   ; y lo pinta
L_71CA:
	ld a,(0e488h)		;71ca   ; si hay algo sonando
	or a			;71cd
	call z,sonido_espera		;71ce   ; el pip de la espera
	call lee_ordenes		;71d1   ; que tecla de ordenes hay apretada
	cp 003h		;71d4   ; F3: grabar la partida
	jr z,L_71F4		;71d6
	cp 004h		;71d8   ; F4: cargar otra
	jr z,L_7206		;71da
	cp 002h		;71dc   ; F5: volver a verla
	jr z,L_7216		;71de
	call lee_boton		;71e0   ; algun boton?
	or a			;71e3
	jr z,L_71CA		;71e4   ; un boton: otra partida
	ld ix,07247h		;71e6   ; borra el letrero
	ld hl,01608h		;71ea
	ld bc,00210h		;71ed
	call pinta_mapa		;71f0   ; y lo pinta
	ret			;71f3
L_71F4:
	ld ix,07247h		;71f4
	ld hl,01608h		;71f8
	ld bc,00210h		;71fb
	call pinta_mapa		;71fe   ; y lo pinta
	call graba_cinta		;7201   ; a la cinta
	jr L_71BD		;7204
L_7206:
	ld ix,07247h		;7206
	ld hl,01608h		;720a
	ld bc,00210h		;720d
	call pinta_mapa		;7210   ; y lo pinta
	call carga_cinta		;7213   ; de la cinta
L_7216:
	ld ix,07247h		;7216
	ld hl,01608h		;721a
	ld bc,00210h		;721d
	call pinta_mapa		;7220   ; y lo pinta
	call empieza_repeticion		;7223   ; en modo repeticion
	ret			;7226

; ----------------------------------------------------------------------
; DATOS texto_hit_space: Dos filas de 16 baldosas: "HIT SPACE KEY!"
;   0x7227..0x7247  (32 bytes)
DATA_texto_hit_space:
	defb 0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah	; 7227  ................
	defb 0aah,0a4h,0b0h,09eh,0aah,09ch,0a5h,0f4h,0a3h,09fh,0aah,0f5h,09fh,09dh,0f6h,0aah	; 7237  ................

; ----------------------------------------------------------------------
; DATOS texto_vacio: Lo mismo en blanco, para borrarlo
;   0x7247..0x7267  (32 bytes)
DATA_texto_vacio:
	defb 0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah	; 7247  ................
	defb 0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah	; 7257  ................

; ======================================================================
; CODIGO 0x7267..0x7294  (45 bytes)
; ======================================================================


pinta_letras:		; Dibujos sueltos por columnas: DE el dibujo, HL la pantalla, A el color, 0xE4F7 el tamanio
	ld bc,(0e4f7h)		;7267   ; ancho y alto del dibujo
L_726B:
	push bc			;726b
	push hl			;726c
L_726D:
	push af			;726d   ; el color
	ld a,(de)			;726e
	inc de			;726f
	call 0004dh		;7270   ; BIOS WRTVRM - Writes data in VRAM | el dibujo
	set 5,h		;7273   ; la tabla de colores
	pop af			;7275
	push af			;7276
	call 0004dh		;7277   ; BIOS WRTVRM - Writes data in VRAM | el color de esa linea
	res 5,h		;727a
	inc l			;727c
	ld a,l			;727d   ; cada ocho lineas
	and 007h		;727e
	jr nz,L_7287		;7280   ; no ha llegado al final de la baldosa
	ld a,0f8h		;7282   ; a la baldosa de debajo
	add a,l			;7284
	ld l,a			;7285
	inc h			;7286
L_7287:
	pop af			;7287
	djnz L_726D		;7288
	pop hl			;728a
	ld bc,00008h		;728b   ; la columna siguiente
	add hl,bc			;728e
	pop bc			;728f
	dec c			;7290
	jr nz,L_726B		;7291
	ret			;7293

; ----------------------------------------------------------------------
; DATOS piezas_del_ordenador: Las tres primeras filas del tablero, con dos
;   bytes de borde entre fila y fila
;   0x7294..0x72b3  (31 bytes)

; ----------------------------------------------------------------------
; ===== TABLAS DEL JUEGO =====
; ----------------------------------------------------------------------
DATA_piezas_del_ordenador:
	defb 016h,015h,014h,013h,010h,013h,014h,015h,016h,063h,063h	; 7294  .........cc
	defb 000h,011h,000h,000h,000h,000h,000h,012h,000h,063h,063h	; 729f  .........cc
	defb 017h,017h,017h,017h,017h,017h,017h,017h,017h	; 72aa  .........

; ----------------------------------------------------------------------
; DATOS piezas_del_jugador: Las tres ultimas
;   0x72b3..0x72d2  (31 bytes)
DATA_piezas_del_jugador:
	defb 008h,008h,008h,008h,008h,008h,008h,008h,008h,063h,063h	; 72b3  .........cc
	defb 000h,003h,000h,000h,000h,000h,000h,002h,000h,063h,063h	; 72be  .........cc
	defb 007h,006h,005h,004h,001h,004h,005h,006h,007h	; 72c9  .........

; ----------------------------------------------------------------------
; DATOS libros_reglas: Las reglas de los 13 libros de aperturas
;   0x72d2..0x72ec  (26 bytes)
DATA_libros_reglas:
	defw 07306h,0733eh,07349h,07354h,07364h,07379h,0737fh,0738ah,0739ah,073afh,073ceh,073e3h,073e4h	; 72d2

; ----------------------------------------------------------------------
; DATOS libros_listas: Las listas de serie de los 13 libros
;   0x72ec..0x7306  (26 bytes)
DATA_libros_listas:
	defw 073e5h,0740eh,07437h,0745ch,07487h,074aah,074d1h,074fah,0751bh,07538h,07559h,07586h,0759bh	; 72ec

; ----------------------------------------------------------------------
; DATOS reglas_aperturas: Cinco bytes. 1, casilla, pieza, de, a: si el jugador
;   tiene esa pieza ahi, contesta esa jugada. 2, casilla, pieza, libro,
;   jugada: cambia de libro si no se ha pasado de esa jugada. 0 acaba
;   0x7306..0x73e5  (223 bytes)
DATA_reglas_aperturas:
	defb 002h,01eh,003h,001h,003h	; 7306
	defb 002h,01eh,00ah,001h,003h	; 730b
	defb 001h,03fh,008h,01eh,028h	; 7310
	defb 001h,04bh,008h,02ah,035h	; 7315
	defb 001h,043h,008h,022h,02dh	; 731a
	defb 001h,048h,003h,032h,03dh	; 731f
	defb 001h,048h,005h,032h,03dh	; 7324
	defb 001h,04ah,005h,01ch,01dh	; 7329
	defb 001h,03eh,005h,032h,03dh	; 732e
	defb 001h,048h,008h,01eh,028h	; 7333
	defb 001h,03ch,008h,032h,03dh	; 7338
	defb 000h	; 733d
	defb 002h,03dh,003h,002h,005h	; 733e
	defb 001h,043h,008h,022h,02dh	; 7343
	defb 000h	; 7348
	defb 001h,043h,008h,022h,02dh	; 7349
	defb 001h,04bh,008h,02ah,035h	; 734e
	defb 000h	; 7353
	defb 001h,04bh,008h,02ah,035h	; 7354
	defb 001h,043h,008h,022h,02dh	; 7359
	defb 001h,03eh,005h,028h,010h	; 735e
	defb 000h	; 7363
	defb 001h,04bh,008h,02ah,035h	; 7364
	defb 001h,043h,008h,022h,02dh	; 7369
	defb 001h,01eh,003h,012h,01eh	; 736e
	defb 001h,01eh,00ah,012h,01eh	; 7373
	defb 000h	; 7378
	defb 001h,047h,008h,026h,031h	; 7379
	defb 000h	; 737e
	defb 001h,043h,008h,022h,02dh	; 737f
	defb 001h,04bh,008h,02ah,035h	; 7384
	defb 000h	; 7389
	defb 001h,03fh,008h,01eh,028h	; 738a
	defb 001h,043h,008h,022h,02dh	; 738f
	defb 001h,04bh,008h,02ah,035h	; 7394
	defb 000h	; 7399
	defb 001h,04bh,008h,02ah,035h	; 739a
	defb 001h,043h,008h,022h,02dh	; 739f
	defb 001h,047h,008h,026h,031h	; 73a4
	defb 001h,03eh,008h,012h,01eh	; 73a9
	defb 000h	; 73ae
	defb 002h,01eh,003h,001h,005h	; 73af
	defb 002h,01eh,00ah,001h,005h	; 73b4
	defb 001h,034h,002h,0c9h,029h	; 73b9
	defb 001h,01eh,003h,012h,01eh	; 73be
	defb 001h,01eh,00ah,012h,01eh	; 73c3
	defb 001h,033h,002h,010h,011h	; 73c8
	defb 000h	; 73cd
	defb 002h,045h,008h,009h,003h	; 73ce
	defb 002h,03fh,008h,000h,003h	; 73d3
	defb 001h,043h,008h,022h,02dh	; 73d8
	defb 001h,04bh,008h,02ah,035h	; 73dd
	defb 000h	; 73e2
	defb 000h	; 73e3
	defb 000h	; 73e4

; ----------------------------------------------------------------------
; DATOS listas_aperturas: Parejas de casillas, de donde y a donde; 0xC9 a
;   0xCF, soltar una pieza. 0 acaba cada libro
;   0x73e5..0x75b4  (463 bytes)
DATA_listas_aperturas:
	defb 028h,033h,027h,032h,012h,01dh,018h,01ch,010h,01ah,01ah,019h,019h,018h,00eh,019h,011h,01bh,01eh,028h,025h,030h,01bh,025h,024h,02fh,01dh,027h,01ch,011h,026h,031h,032h,03dh,022h,02dh,02ah,035h,027h,032h,000h	; 73e5  (3'2...............(%0.%$/.'..&12="-*5'2.
	defb 028h,033h,012h,01eh,01eh,028h,00eh,01ah,023h,02eh,011h,01dh,02eh,039h,00fh,01bh,010h,011h,025h,030h,01ah,025h,024h,02fh,011h,012h,012h,01eh,027h,032h,01bh,027h,022h,02dh,00dh,024h,030h,03bh,025h,031h,000h	; 740e  (3...(..#....9....%0.%$/....'2.'"-.$0;%1.
	defb 028h,033h,012h,01eh,00fh,01bh,011h,01dh,01eh,028h,00eh,01ah,023h,02eh,02eh,039h,010h,011h,025h,030h,01ah,025h,026h,031h,024h,02fh,00dh,024h,022h,02dh,02ah,035h,028h,032h,030h,03bh,000h	; 7437  (3.......(..#..9..%0.%&1$/.$"-*5(20;.
	defb 028h,033h,01eh,028h,018h,01eh,012h,01ch,027h,032h,01ch,027h,010h,01ah,01ah,019h,019h,018h,00eh,019h,011h,01bh,026h,031h,025h,030h,01bh,025h,024h,02fh,022h,02dh,02ah,035h,023h,02eh,019h,023h,00fh,019h,029h,034h,000h	; 745c  (3.(....'2.'..........&1%0.%$/"-*5#..#..)4.
	defb 028h,033h,023h,02eh,02eh,039h,011h,01dh,00eh,01ah,00fh,01bh,010h,011h,026h,031h,024h,02fh,012h,01ch,025h,030h,01ah,025h,00dh,024h,022h,02dh,02ah,035h,01eh,028h,030h,03bh,000h	; 7487  (3#..9........&1$/..%0.%.$"-*5.(0;.
	defb 028h,033h,025h,030h,030h,03bh,018h,01ah,024h,02fh,02fh,03ah,00eh,019h,019h,024h,011h,01dh,00fh,01bh,010h,011h,012h,01ch,026h,031h,024h,02fh,00dh,024h,022h,02dh,02ah,035h,01ah,00fh,03ah,045h,000h	; 74aa  (3%00;..$//:...$........&1$/.$"-*5..:E.
	defb 023h,02eh,02eh,039h,011h,01dh,00eh,01ah,026h,031h,01ah,026h,00fh,01ah,010h,01bh,027h,032h,025h,030h,01ah,025h,024h,02fh,012h,01ch,01ch,027h,028h,033h,022h,02dh,02ah,035h,00dh,024h,018h,00dh,030h,03bh,000h	; 74d1  #..9....&1.&....'2%0.%$/...'(3"-*5.$..0;.
	defb 028h,033h,027h,032h,011h,01dh,012h,01ch,01ch,027h,010h,01ah,01ah,019h,00eh,01ah,026h,031h,02ah,035h,022h,02dh,025h,030h,01ah,025h,00fh,01ah,024h,02fh,01eh,028h,000h	; 74fa  (3'2.....'......&1*5"-%0.%..$/.(.
	defb 011h,01dh,00eh,01ah,026h,031h,01ah,026h,00fh,01ah,025h,030h,01ah,025h,024h,02fh,010h,01ah,02ah,035h,022h,02dh,00dh,024h,012h,01ch,030h,03bh,000h	; 751b  ....&1.&..%0.%$/..*5"-.$..0;.
	defb 028h,033h,011h,01dh,023h,02eh,02eh,039h,00eh,01ah,010h,011h,00fh,01bh,012h,01ch,025h,030h,01ah,025h,026h,031h,024h,02fh,00dh,024h,022h,02dh,02ah,035h,030h,03bh,000h	; 7538  (3..#..9........%0.%&1$/.$"-*50;.
	defb 028h,033h,012h,01ch,01ch,028h,023h,02eh,00eh,01ah,011h,01dh,010h,011h,00fh,01bh,026h,031h,01eh,012h,012h,01ch,027h,032h,01bh,027h,011h,012h,012h,01eh,02eh,039h,025h,030h,01ah,025h,00dh,024h,018h,00dh,022h,02dh,02fh,03ah,000h	; 7559  (3...(#.........&1....'2.'.....9%0.%.$.."-/:.
	defb 028h,033h,023h,02eh,02eh,039h,022h,02dh,02dh,038h,00ch,022h,018h,017h,00eh,01ah,012h,01dh,038h,043h,000h	; 7586  (3#..9"--8."......8C.
	defb 011h,01dh,00fh,019h,012h,01eh,010h,01bh,00eh,01ah,026h,031h,01ah,026h,027h,032h,025h,030h,01bh,027h,028h,033h,030h,03bh,000h	; 759b  ..........&1.&'2%0.'(30;.

; ======================================================================
; CODIGO 0x75b4..0x75ba  (6 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL SONIDO =====
; Notas de 1 (sol de la segunda octava, un poco alto: 99,96 Hz) en adelante, de semitono en semitono; 0xFE alarga la anterior, 0xFF calla y 0 acaba.
; ----------------------------------------------------------------------
sonido_espera:		; Un pip corto; lo pide una y otra vez quien espera un boton
	ld hl,075bah		;75b4
	jp toca_una_voz		;75b7

; ----------------------------------------------------------------------
; DATOS notas_espera: Una nota aguda y dos silencios
;   0x75ba..0x75be  (4 bytes)
DATA_notas_espera:
	defb 024h,0ffh,0ffh,000h	; 75ba

; ======================================================================
; CODIGO 0x75be..0x75c4  (6 bytes)
; ======================================================================


sonido_error:
	ld hl,075c4h		;75be
	jp toca_una_voz		;75c1

; ----------------------------------------------------------------------
; DATOS notas_error
;   0x75c4..0x75cf  (11 bytes)
DATA_notas_error:
	defb 00eh,00fh,00eh,00fh,00eh,00fh,00eh,00fh,00eh,00fh,000h	; 75c4  ...........

; ======================================================================
; CODIGO 0x75cf..0x75d8  (9 bytes)
; ======================================================================


sonido_jaque:
	ld hl,075d8h		;75cf
	ld de,075e1h		;75d2
	jp toca_dos_voces		;75d5

; ----------------------------------------------------------------------
; DATOS notas_jaque: La voz A y la voz B
;   0x75d8..0x75ea  (18 bytes)
DATA_notas_jaque:
	defb 028h,0feh,025h,0feh,021h,021h,021h,0feh,000h	; 75d8  (.%.!!!..
	defb 015h,0feh,015h,0feh,015h,026h,015h,0feh,000h	; 75e1  .....&...

; ======================================================================
; CODIGO 0x75ea..0x75f0  (6 bytes)
; ======================================================================


sonido_coger:
	ld hl,075f0h		;75ea
	jp toca_una_voz		;75ed

; ----------------------------------------------------------------------
; DATOS notas_coger
;   0x75f0..0x75f4  (4 bytes)
DATA_notas_coger:
	defb 019h,01ah,019h,000h	; 75f0

; ======================================================================
; CODIGO 0x75f4..0x75fa  (6 bytes)
; ======================================================================


resto_sonido_sube:		; Nadie la llama: ocho notas subiendo
	ld hl,075fah		;75f4
	jp toca_una_voz		;75f7

; ----------------------------------------------------------------------
; DATOS notas_sube: Un sonido que no pide nadie
;   0x75fa..0x7602  (8 bytes)
DATA_notas_sube:
	defb 01eh,01fh,020h,021h,022h,023h,023h,000h	; 75fa  .. !"##.

; ======================================================================
; CODIGO 0x7602..0x760b  (9 bytes)
; ======================================================================


sonido_deshacer:
	ld hl,0760bh		;7602
	ld de,0760bh		;7605
	jp toca_dos_voces		;7608

; ----------------------------------------------------------------------
; DATOS notas_deshacer: Las dos voces tocan lo mismo
;   0x760b..0x7612  (7 bytes)
DATA_notas_deshacer:
	defb 010h,0feh,010h,010h,010h,0feh,000h	; 760b

; ======================================================================
; CODIGO 0x7612..0x7618  (6 bytes)
; ======================================================================


resto_sonido_baja:		; Solo la llama 0x47E8, que tampoco llama nadie: diez notas bajando
	ld hl,07618h		;7612
	jp toca_una_voz		;7615

; ----------------------------------------------------------------------
; DATOS notas_baja: Otro que no suena nunca
;   0x7618..0x7623  (11 bytes)
DATA_notas_baja:
	defb 01eh,01dh,01ch,01bh,01ah,019h,018h,017h,017h,017h,000h	; 7618  ...........

; ======================================================================
; CODIGO 0x7623..0x7652  (47 bytes)
; ======================================================================


golpe_de_pieza:		; La pieza contra el tablero: ruido escrito a mano en el PSG
	ld de,0079ch		;7623   ; R7 = 0x9C: tono en A y B, ruido en C
	call escribe_psg		;7626   ; al PSG
	ld de,0060fh		;7629   ; R6 = 0x0F: el ruido, mas bien agudo
	call escribe_psg		;762c   ; al PSG
	ld de,00a0fh		;762f   ; R10 = 15: a todo volumen
	call escribe_psg		;7632   ; al PSG
	ld hl,02710h		;7635   ; 10000 vueltas: menos de una decima
L_7638:
	dec hl			;7638
	ld a,h			;7639
	or l			;763a
	jr nz,L_7638		;763b
	ld de,007b8h		;763d   ; R7 = 0xB8: otra vez solo tonos
	call escribe_psg		;7640   ; al PSG
	ld de,00a00h		;7643   ; R10 = 0
	jp escribe_psg		;7646
musica_perdida:
	ld hl,07652h		;7649
	ld de,07663h		;764c
	jp toca_dos_voces		;764f

; ----------------------------------------------------------------------
; DATOS notas_perdida: La voz A y la voz B
;   0x7652..0x7674  (34 bytes)
DATA_notas_perdida:
	defb 024h,023h,024h,01fh,021h,01fh,021h,01dh,01ch,0feh,01ah,0feh,018h,0feh,0feh,0feh,000h	; 7652  $#$.!.!..........
	defb 018h,018h,018h,018h,01dh,01dh,01dh,01dh,01ch,01ch,01ah,01ah,018h,0feh,0feh,0feh,000h	; 7663  .................

; ======================================================================
; CODIGO 0x7674..0x767d  (9 bytes)
; ======================================================================


musica_ganada:
	ld hl,0767dh		;7674
	ld de,076a6h		;7677
	jp toca_dos_voces		;767a

; ----------------------------------------------------------------------
; DATOS notas_ganada: La voz A y la voz B
;   0x767d..0x76cf  (82 bytes)
DATA_notas_ganada:
	defb 018h,0feh,01fh,0feh,01ch,01fh,01fh,0feh,018h,0feh,01fh,0feh,01ch,01fh,01fh,0feh,01ah,0feh,021h,0feh,01dh,021h,021h,0feh,01ah,0feh,021h,0feh,01dh,021h,021h,0feh,024h,024h,01fh,01fh,024h,0feh,0feh,0feh,000h	; 767d  ..................!..!!...!..!!.$$..$....
	defb 00ch,010h,013h,010h,00ch,010h,013h,00ch,00ch,010h,013h,010h,00ch,010h,013h,00ch,00eh,011h,015h,011h,00eh,011h,015h,011h,00eh,011h,015h,011h,00eh,011h,015h,011h,018h,013h,018h,013h,018h,0feh,0feh,0feh,000h	; 76a6  .........................................

; ======================================================================
; CODIGO 0x76cf..0x770b  (60 bytes)
; ======================================================================


toca_dos_voces:		; HL la voz A, DE la voz B; 14 cuadros por nota
	ld a,007h		;76cf   ; 14 cuadros por nota
L_76D1:
	ld (0e603h),a		;76d1   ; cuadros por nota
	ld ix,0e489h		;76d4   ; las dos voces
	ld (ix+000h),000h		;76d8   ; las dos voces, a leer la primera nota
	ld (ix+001h),000h		;76dc
	ld (ix+002h),h		;76e0
	ld (ix+004h),l		;76e3
	ld (ix+003h),d		;76e6
	ld (ix+005h),e		;76e9
	ld hl,0773dh		;76ec   ; la envolvente de la voz A
	ld de,07759h		;76ef   ; y la de la voz B
	ld (ix+00ch),h		;76f2
	ld (ix+00dh),d		;76f5
	ld (ix+00eh),l		;76f8
	ld (ix+00fh),e		;76fb
	ld a,001h		;76fe   ; a sonar
	ld (0e488h),a		;7700   ; si hay algo sonando
	ret			;7703
toca_una_voz:		; HL la voz A; 4 cuadros por nota
	ld a,002h		;7704   ; 4 cuadros por nota
	ld de,0770bh		;7706   ; la voz B, en silencio
	jr L_76D1		;7709

; ----------------------------------------------------------------------
; DATOS notas_silencio: Treinta silencios: la voz B cuando no hay
;   0x770b..0x7729  (30 bytes)
DATA_notas_silencio:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 770b  ...............
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 771a  ...............

; ======================================================================
; CODIGO 0x7729..0x773d  (20 bytes)
; ======================================================================


reloj_sin_uso:		; Descuenta 0xE49E y avisa en 0xE49F; nadie los pone ni los mira
	ld a,(0e49eh)		;7729   ; el reloj que nadie pone en marcha
	or a			;772c
	ret z			;772d
	dec a			;772e
	ld (0e49eh),a		;772f   ; el reloj que nadie pone en marcha
	jr nz,L_773A		;7732
	ld a,001h		;7734
L_7736:
	ld (0e49fh),a		;7736   ; su aviso
	ret			;7739
L_773A:
	xor a			;773a
	jr L_7736		;773b

; ----------------------------------------------------------------------
; DATOS envolvente_a: El volumen de la voz A, un valor cada dos cuadros
;   0x773d..0x7759  (28 bytes)
DATA_envolvente_a:
	defb 00fh,00fh,00fh,00eh,00eh,00eh,00dh,00dh,00dh,00ch,00ch,00ch,00bh,00bh	; 773d  ..............
	defb 00ah,00ah,009h,009h,008h,008h,007h,006h,005h,004h,003h,002h,001h,000h	; 774b  ..............

; ----------------------------------------------------------------------
; DATOS envolvente_b: El de la voz B
;   0x7759..0x776e  (21 bytes)
DATA_envolvente_b:
	defb 00dh,00dh,00ch,00ch,00bh,00bh,00ah,00ah,009h,009h,008h,007h,006h,005h,004h,003h,002h,001h,000h,000h,000h	; 7759  .....................

; ----------------------------------------------------------------------
; DATOS periodos: El periodo de cada nota, desde sol 2 (0x045F)
;   0x776e..0x77f6  (136 bytes)
DATA_periodos:
	defw 0045fh,00420h,003e4h,003ach,00377h,00346h,00316h,002eah,002c0h,00298h,00273h,00250h	; 776e
	defw 0022fh,0020fh,001f1h,001d5h,001bbh,001a2h,0018bh,00174h,0015fh,0014ch,00139h,00127h	; 7786
	defw 00117h,00107h,000f8h,000eah,000ddh,000d1h,000c5h,000bah,000afh,000a6h,0009ch,00093h	; 779e
	defw 0008bh,00083h,0007ch,00075h,0006eh,00068h,00062h,0005dh,00058h,00053h,0004eh,0004ah	; 77b6
	defw 00045h,00042h,0003eh,0003ah,00037h,00034h,00031h,0002eh,0002ch,00029h,00027h,00025h	; 77ce
	defw 00023h,00021h,0001fh,0001dh,0001ch,0001ah,00019h,00017h	; 77e6

; ----------------------------------------------------------------------
; DATOS relleno_2: Dos ceros
;   0x77f6..0x77f8  (2 bytes)
DATA_relleno_2:
	defb 000h,000h	; 77f6

; ======================================================================
; CODIGO 0x77f8..0x790a  (274 bytes)
; ======================================================================


interrupcion:		; Cada cuadro: el sonido y las teclas para salir de la demostracion
	push iy		;77f8   ; la BIOS no guarda IX ni IY
	push ix		;77fa
	push af			;77fc
	push bc			;77fd
	push de			;77fe
	push hl			;77ff
	call reloj_sin_uso		;7800   ; no hace nada
	ld a,(0e49ah)		;7803   ; uno de cada dos cuadros
	dec a			;7806
	ld (0e49ah),a		;7807   ; uno de cada dos cuadros
	jr nz,L_7814		;780a   ; solo en uno de cada dos cuadros
	ld a,002h		;780c
	ld (0e49ah),a		;780e   ; uno de cada dos cuadros
	call toca		;7811   ; el sonido
L_7814:
	ld hl,(0e731h)		;7814   ; cuadros para la demostracion: 512 sin tocar nada
	inc hl			;7817
	ld (0e731h),hl		;7818   ; cuadros sin tocar nada en la presentacion
	ld a,001h		;781b   ; el boton del mando 1
	call 000d8h		;781d   ; BIOS GTTRIG - Returns current trigger status
	cp 0ffh		;7820
	jp z,L_784C		;7822
	ld a,002h		;7825   ; y el del 2
	call 000d8h		;7827   ; BIOS GTTRIG - Returns current trigger status
	cp 0ffh		;782a
	jp z,L_784C		;782c
	ld b,009h		;782f   ; las nueve primeras filas del teclado
	xor a			;7831
L_7832:
	push af			;7832
	push bc			;7833
	call 00141h		;7834   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0ffh		;7837   ; ninguna tecla
	jp nz,L_784A		;7839
	pop bc			;783c
	pop af			;783d
	inc a			;783e
	djnz L_7832		;783f
L_7841:
	pop hl			;7841
	pop de			;7842
	pop bc			;7843
	pop af			;7844
	pop ix		;7845
	pop iy		;7847
	ret			;7849
L_784A:
	pop bc			;784a   ; se tira lo guardado
	pop af			;784b
L_784C:
	ld a,001h		;784c   ; alguien ha tocado algo
	ld (0e733h),a		;784e   ; han tocado algo
	jr L_7841		;7851
toca:		; Un paso de las dos voces
	ld a,(0e488h)		;7853   ; si hay algo sonando
	or a			;7856
	ret z			;7857   ; no hay nada sonando
	ld b,002h		;7858   ; dos voces
	ld ix,0e489h		;785a   ; la voz A
	xor a			;785e
	ld (0e499h),a		;785f   ; la voz, 0 o 1
L_7862:
	push bc			;7862
	call toca_voz		;7863   ; una voz
	pop bc			;7866
	ld a,(0e499h)		;7867   ; la voz, 0 o 1
	inc a			;786a
	ld (0e499h),a		;786b   ; la voz, 0 o 1
	inc ix		;786e   ; los campos de la voz B estan un byte detras
	djnz L_7862		;7870
	ret			;7872
toca_voz:		; La voz de IX
	ld a,(ix+000h)		;7873
	or a			;7876   ; le queda nota
	jr nz,L_789A		;7877
	ld a,(0e603h)		;7879   ; cuadros de la nota
	ld (ix+000h),a		;787c
	ld h,(ix+002h)		;787f
	ld l,(ix+004h)		;7882
	ld a,(hl)			;7885   ; la nota
	or a			;7886   ; 0: se acabo
	jr z,calla		;7887
	inc hl			;7889
	ld (ix+002h),h		;788a
	ld (ix+004h),l		;788d
	cp 0feh		;7890   ; 0xFE: sigue la anterior
	jr z,L_78C2		;7892   ; sigue la envolvente
	cp 0ffh		;7894   ; 0xFF: silencio
	jr z,L_78C4		;7896
	jr L_78CA		;7898
L_789A:
	dec (ix+000h)		;789a
	ld a,(ix+00ah)		;789d
	or a			;78a0
	jr z,L_78AE		;78a1
L_78A3:
	ld e,000h		;78a3   ; volumen 0
L_78A5:
	ld a,(0e499h)		;78a5   ; registro 8 o 9
	add a,008h		;78a8
	ld d,a			;78aa
	jp escribe_psg		;78ab
L_78AE:
	ld h,(ix+006h)		;78ae
	ld l,(ix+008h)		;78b1   ; la envolvente
	ld a,(hl)			;78b4
	or a			;78b5   ; se acabo: volumen 0
	jr z,L_78A3		;78b6
	inc hl			;78b8
	ld (ix+006h),h		;78b9
	ld (ix+008h),l		;78bc
	ld e,a			;78bf
	jr L_78A5		;78c0
L_78C2:
	jr L_789A		;78c2
L_78C4:
	ld (ix+00ah),001h		;78c4   ; callada
	jr L_789A		;78c8
L_78CA:
	ld hl,0776ch		;78ca   ; dos bytes por nota, desde la 1
L_78CD:
	inc hl			;78cd
	inc hl			;78ce
	dec a			;78cf
	jr nz,L_78CD		;78d0
	ld a,(0e499h)		;78d2   ; la voz, 0 o 1
	sla a		;78d5   ; registros 0 y 1, o 2 y 3
	ld d,a			;78d7
	ld e,(hl)			;78d8
	call escribe_psg		;78d9   ; al PSG
	inc hl			;78dc
	inc d			;78dd
	ld e,(hl)			;78de
	call escribe_psg		;78df   ; al PSG
	ld h,(ix+00ch)		;78e2   ; la envolvente, desde el principio
	ld l,(ix+00eh)		;78e5
	ld (ix+006h),h		;78e8
	ld (ix+008h),l		;78eb
	ld (ix+00ah),000h		;78ee
	jr L_789A		;78f2
calla:		; Se acabo la melodia
	ld (0e488h),a		;78f4   ; nada sonando
	ld (ix+000h),000h		;78f7
	ld (ix+001h),000h		;78fb
	ld de,00800h		;78ff   ; y volumen 0
	call escribe_psg		;7902   ; al PSG
	inc d			;7905

; ----------------------------------------------------------------------
; ===== LOS DIBUJOS DE LA PRESENTACION =====
; ----------------------------------------------------------------------
escribe_psg:		; El registro D = E
	ld a,d			;7906
	jp 00093h		;7907   ; BIOS WRTPSG - Writes data to PSG-register

; ----------------------------------------------------------------------
; DATOS letras_titulo: Los dos kanji de "shougi", 24 x 24, por columnas
;   0x790a..0x799a  (144 bytes)
DATA_letras_titulo:
	defb 000h,001h,000h,000h,018h,01ch,00ch,00eh,002h,000h,000h,002h,002h,006h,00ch,01ch,018h,018h,000h,002h,003h,001h,000h,000h	; 790a  ........................
	defb 000h,0c0h,0e0h,063h,060h,064h,0e7h,0e3h,0c2h,0c8h,0dfh,0c2h,0c1h,0e1h,0e3h,067h,060h,060h,062h,063h,0e1h,0e0h,0c0h,000h	; 7922  ...c`d.........g``bc....
	defb 000h,01eh,07ch,0c0h,00eh,0c6h,06ch,028h,018h,03ch,0feh,01eh,018h,0d8h,098h,018h,018h,01ch,00ch,00ch,0cch,0fch,078h,000h	; 793a  ..|...l(.<............x.
	defb 000h,003h,001h,001h,00fh,03fh,033h,007h,00dh,00dh,019h,01bh,037h,03dh,039h,011h,001h,001h,011h,019h,00fh,007h,003h,000h	; 7952  .....?3.....7=9.........
	defb 000h,086h,083h,0e3h,0cfh,087h,083h,083h,0a3h,0e3h,0c3h,083h,083h,083h,083h,09fh,08fh,088h,080h,099h,08fh,08eh,006h,000h	; 796a  ........................
	defb 000h,070h,038h,018h,0fch,0feh,018h,018h,0f8h,0f8h,018h,0f8h,0f8h,018h,018h,0fch,0feh,006h,0a0h,018h,00eh,026h,01ch,000h	; 7982  .p8..................&..

; ----------------------------------------------------------------------
; DATOS letras_opciones: Letras de 16 x 16 en cuatro trozos: COM, A, NA, TA,
;   NO, KATSU, CHI, SEN, TE, HI, KAKU, RAKU, ROKU, MAI
;   0x799a..0x7ba2  (520 bytes)
DATA_letras_opciones:
	defb 003h,00fh,01eh,038h,030h,070h,060h,060h	; 799a  ...80p``
	defb 060h,070h,030h,038h,01ch,01fh,007h,000h	; 79a2  `p08....
	defb 0e0h,0f8h,03ch,00eh,006h,006h,000h,000h	; 79aa  ..<.....
	defb 000h,006h,006h,00eh,03ch,0f8h,0e0h,000h	; 79b2  ....<...
	defb 003h,00fh,01eh,038h,030h,070h,060h,060h	; 79ba  ...80p``
	defb 060h,070h,030h,038h,01eh,00fh,003h,000h	; 79c2  `p08....
	defb 0c0h,0f0h,078h,03ch,00ch,00eh,006h,006h	; 79ca  ..x<....
	defb 006h,00eh,00ch,01ch,078h,0f0h,0c0h,000h	; 79d2  ....x...
	defb 070h,070h,078h,078h,07ch,06ch,06eh,067h	; 79da  ppxx|lng
	defb 063h,061h,060h,060h,060h,060h,060h,000h	; 79e2  ca`````.
	defb 00eh,00eh,01eh,01eh,03eh,036h,076h,0e6h	; 79ea  ....>6v.
	defb 0c6h,086h,006h,006h,006h,006h,006h,000h	; 79f2  ........
	defb 031h,031h,03fh,07fh,071h,061h,001h,03fh	; 79fa  11?.qa.?
	defb 03fh,006h,006h,00eh,01ch,038h,030h,000h	; 7a02  ?....80.
	defb 080h,080h,0f8h,0f8h,080h,080h,080h,0fch	; 7a0a  ........
	defb 0fch,060h,060h,060h,066h,07eh,03ch,000h	; 7a12  .```f~<.
	defb 000h,007h,01fh,01dh,001h,001h,03fh,03fh	; 7a1a  ......??
	defb 001h,07fh,07fh,001h,00dh,00fh,007h,000h	; 7a22  ........
	defb 078h,0f8h,0c0h,080h,080h,080h,0fch,0fch	; 7a2a  x.......
	defb 080h,0feh,0feh,080h,080h,080h,000h,000h	; 7a32  ........
	defb 00fh,01ch,078h,001h,01fh,01fh,019h,01fh	; 7a3a  ..x.....
	defb 019h,01fh,019h,03fh,030h,070h,060h,000h	; 7a42  ...?0p`.
	defb 0c0h,0c0h,0c0h,080h,0fch,0fch,08ch,0fch	; 7a4a  ........
	defb 08ch,0fch,08ch,0fch,00ch,01ch,038h,000h	; 7a52  ......8.
	defb 00ch,07fh,00ch,001h,073h,076h,00dh,000h	; 7a5a  ....sv..
	defb 071h,077h,003h,013h,033h,073h,063h,000h	; 7a62  qw..3sc.
	defb 030h,0fch,030h,080h,0f0h,010h,0d0h,060h	; 7a6a  0.0....`
	defb 0d8h,00eh,0f8h,018h,018h,018h,0f8h,000h	; 7a72  ........
	defb 03fh,03fh,009h,019h,019h,031h,031h,07fh	; 7a7a  ??...11.
	defb 07fh,019h,019h,019h,019h,031h,031h,000h	; 7a82  .....11.
	defb 0feh,0f8h,09eh,098h,09eh,09eh,080h,0f8h	; 7a8a  ........
	defb 0feh,098h,098h,0b6h,0b0h,09eh,09eh,000h	; 7a92  ........
	defb 003h,003h,03fh,03fh,003h,003h,003h,003h	; 7a9a  ..??....
	defb 001h,000h,000h,000h,000h,007h,007h,000h	; 7aa2  ........
	defb 000h,000h,0fch,0fch,000h,000h,0f0h,0f8h	; 7aaa  ........
	defb 08ch,006h,006h,00eh,01ch,0f8h,0f8h,000h	; 7ab2  ........
	defb 001h,001h,03fh,03fh,001h,001h,007h,00fh	; 7aba  ..??....
	defb 01dh,019h,031h,030h,030h,03fh,01fh,000h	; 7ac2  ..100?..
	defb 080h,080h,0fch,0fch,080h,08ch,0ech,0fch	; 7aca  ........
	defb 0bch,09eh,0beh,076h,0e6h,0cch,0cch,000h	; 7ad2  ...v....
	defb 018h,018h,07eh,07eh,018h,018h,038h,031h	; 7ada  ..~~..81
	defb 073h,073h,066h,006h,006h,007h,003h,000h	; 7ae2  ssf.....
	defb 000h,070h,07eh,01eh,000h,018h,018h,0feh	; 7aea  .p~.....
	defb 0feh,018h,018h,030h,070h,0e0h,0c0h,000h	; 7af2  ...0p...
	defb 018h,018h,07eh,07eh,018h,018h,018h,038h	; 7afa  ..~~...8
	defb 030h,030h,071h,061h,061h,041h,040h,000h	; 7b02  00qaaA@.
	defb 000h,000h,000h,0f8h,0fch,00eh,006h,006h	; 7b0a  ........
	defb 000h,000h,080h,080h,080h,0feh,0feh,000h	; 7b12  ........
	defb 000h,003h,00fh,01fh,039h,071h,061h,061h	; 7b1a  ....9qaa
	defb 061h,061h,061h,063h,076h,03eh,018h,000h	; 7b22  aaacv>..
	defb 000h,0c0h,0f0h,0f8h,09ch,086h,086h,086h	; 7b2a  ........
	defb 086h,086h,086h,006h,00ch,01ch,018h,000h	; 7b32  ........
	defb 07eh,066h,066h,07eh,066h,066h,07eh,066h	; 7b3a  ~ff~ff~f
	defb 066h,066h,066h,066h,066h,062h,062h,000h	; 7b42  fffffbb.
	defb 05ah,05ah,05ah,018h,0feh,018h,0feh,03ch	; 7b4a  ZZZ....<
	defb 066h,0dah,018h,0feh,032h,032h,076h,000h	; 7b52  f...22v.
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7b5a  ........
	defb 003h,003h,003h,07fh,07fh,000h,000h,00eh	; 7b62  ........
	defb 00eh,00eh,01ch,01ch,038h,030h,060h,000h	; 7b6a  ....80`.
	defb 080h,080h,080h,0fch,0fch,000h,000h,070h	; 7b72  .......p
	defb 070h,070h,038h,038h,01ch,00ch,006h,000h	; 7b7a  pp88....
	defb 018h,018h,018h,07ch,07dh,01bh,018h,03ch	; 7b82  ...|}..<
	defb 03ah,03ah,05ah,058h,058h,018h,019h,000h	; 7b8a  ::ZXX...
	defb 0c0h,0c0h,0feh,0feh,08ch,0c8h,048h,078h	; 7b92  ......Hx
	defb 038h,030h,070h,058h,0cch,08ch,086h,000h	; 7b9a  80pX....

; ----------------------------------------------------------------------
; DATOS rotulos_opciones: Las diez opciones, dos filas de 18 trozos
;   0x7ba2..0x7d0a  (360 bytes)
DATA_rotulos_opciones:
	defb 024h,026h,028h,02ah,02ch,02eh,030h,032h,038h,038h,00ch,00eh,038h,038h,010h,012h,038h,038h	; 7ba2  $&(*,.0288..88..88
	defb 025h,027h,029h,02bh,02dh,02fh,031h,033h,038h,038h,00dh,00fh,038h,038h,011h,013h,038h,038h	; 7bb4  %')+-/1388..88..88
	defb 024h,026h,028h,02ah,02ch,02eh,030h,032h,038h,038h,014h,016h,018h,01ah,020h,022h,038h,038h	; 7bc6  $&(*,.0288.... "88
	defb 025h,027h,029h,02bh,02dh,02fh,031h,033h,038h,038h,015h,017h,019h,01bh,021h,023h,038h,038h	; 7bd8  %')+-/1388....!#88
	defb 024h,026h,028h,02ah,02ch,02eh,030h,032h,038h,038h,01ch,01eh,018h,01ah,020h,022h,038h,038h	; 7bea  $&(*,.0288.... "88
	defb 025h,027h,029h,02bh,02dh,02fh,031h,033h,038h,038h,01dh,01fh,019h,01bh,021h,023h,038h,038h	; 7bfc  %')+-/1388....!#88
	defb 024h,026h,028h,02ah,02ch,02eh,030h,032h,038h,038h,01ch,01eh,014h,016h,018h,01ah,020h,022h	; 7c0e  $&(*,.0288...... "
	defb 025h,027h,029h,02bh,02dh,02fh,031h,033h,038h,038h,01dh,01fh,015h,017h,019h,01bh,021h,023h	; 7c20  %')+-/1388......!#
	defb 024h,026h,028h,02ah,02ch,02eh,030h,032h,038h,038h,039h,03bh,03dh,03fh,018h,01ah,020h,022h	; 7c32  $&(*,.02889;=?.. "
	defb 025h,027h,029h,02bh,02dh,02fh,031h,033h,038h,038h,03ah,03ch,03eh,040h,019h,01bh,021h,023h	; 7c44  %')+-/1388:<>@..!#
	defb 000h,002h,004h,006h,008h,00ah,030h,032h,038h,038h,00ch,00eh,038h,038h,010h,012h,038h,038h	; 7c56  ......0288..88..88
	defb 001h,003h,005h,007h,009h,00bh,031h,033h,038h,038h,00dh,00fh,038h,038h,011h,013h,038h,038h	; 7c68  ......1388..88..88
	defb 000h,002h,004h,006h,008h,00ah,030h,032h,038h,038h,014h,016h,018h,01ah,020h,022h,038h,038h	; 7c7a  ......0288.... "88
	defb 001h,003h,005h,007h,009h,00bh,031h,033h,038h,038h,015h,017h,019h,01bh,021h,023h,038h,038h	; 7c8c  ......1388....!#88
	defb 000h,002h,004h,006h,008h,00ah,030h,032h,038h,038h,01ch,01eh,018h,01ah,020h,022h,038h,038h	; 7c9e  ......0288.... "88
	defb 001h,003h,005h,007h,009h,00bh,031h,033h,038h,038h,01dh,01fh,019h,01bh,021h,023h,038h,038h	; 7cb0  ......1388....!#88
	defb 000h,002h,004h,006h,008h,00ah,030h,032h,038h,038h,01ch,01eh,014h,016h,018h,01ah,020h,022h	; 7cc2  ......0288...... "
	defb 001h,003h,005h,007h,009h,00bh,031h,033h,038h,038h,01dh,01fh,015h,017h,019h,01bh,021h,023h	; 7cd4  ......1388......!#
	defb 000h,002h,004h,006h,008h,00ah,030h,032h,038h,038h,039h,03bh,03dh,03fh,018h,01ah,020h,022h	; 7ce6  ......02889;=?.. "
	defb 001h,003h,005h,007h,009h,00bh,031h,033h,038h,038h,03ah,03ch,03eh,040h,019h,01bh,021h,023h	; 7cf8  ......1388:<>@..!#

; ----------------------------------------------------------------------
; DATOS mapa_habitacion: 22 x 12 baldosas de 0x8246: la habitacion
;   0x7d0a..0x7e12  (264 bytes)
DATA_mapa_habitacion:
	defb 0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h	; 7d0a  ......................
	defb 0f3h,0c9h,0c9h,0b6h,0b3h,0b3h,0b3h,0b3h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b3h,0b3h,0b3h,0b3h,0b6h,0c9h,0c9h,0f3h	; 7d20  ......................
	defb 0f3h,0c9h,0c9h,0b6h,0b3h,0b3h,0b3h,0b3h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b3h,0b3h,0b3h,0b3h,0b6h,0c9h,0c9h,0f3h	; 7d36  ......................
	defb 0f3h,0c9h,0c9h,0b6h,0b3h,0b3h,0b3h,0b3h,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0b3h,0b3h,0b3h,0b3h,0b6h,0c9h,0c9h,0f3h	; 7d4c  ......................
	defb 0f3h,0c9h,0c9h,0b6h,0b3h,0b3h,0b3h,0b3h,0bbh,0b7h,0bbh,0b7h,0bbh,0b7h,0b3h,0b3h,0b3h,0b3h,0b6h,0c9h,0c9h,0f3h	; 7d62  ......................
	defb 0f3h,0c9h,0c9h,0b6h,0b5h,0e4h,0e5h,0e6h,0bch,0b8h,0bch,0b8h,0bch,0b8h,0d5h,0d6h,0d7h,0b5h,0b6h,0c9h,0c9h,0f3h	; 7d78  ......................
	defb 0f3h,0c9h,0c9h,0b6h,0b5h,0e7h,0e8h,0e9h,0b6h,0b6h,0b6h,0b6h,0b6h,0b6h,0d8h,0d9h,0dah,0b5h,0b6h,0c9h,0c9h,0f3h	; 7d8e  ......................
	defb 0f3h,0c9h,0cah,0bah,0bah,0eah,0ebh,0ech,0bah,0bah,0bah,0bah,0bah,0bah,0dbh,0dch,0ddh,0bah,0bah,0cch,0c9h,0f3h	; 7da4  ......................
	defb 0f3h,0c9h,0cbh,0b9h,0b9h,0edh,0eeh,0efh,0b9h,0beh,0c1h,0c4h,0c6h,0b9h,0deh,0dfh,0e0h,0b9h,0b9h,0cdh,0c9h,0f3h	; 7dba  ......................
	defb 0f3h,0cah,0b9h,0b9h,0d3h,0f0h,0f1h,0f2h,0d1h,0bfh,0c2h,0c5h,0c7h,0d4h,0e1h,0e2h,0e3h,0d2h,0b9h,0b9h,0cch,0f3h	; 7dd0  ......................
	defb 0f3h,0cbh,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0c0h,0c3h,0c3h,0c8h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0cdh,0f3h	; 7de6  ......................
	defb 0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h	; 7dfc  ......................

; ----------------------------------------------------------------------
; DATOS sprites_jugadores: Doce sprites de 16 x 16: los dos jugadores
;   0x7e12..0x7f92  (384 bytes)
DATA_sprites_jugadores:
	defb 000h,000h,000h,000h,000h,000h,000h,038h,04ch,04ch,038h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e12  .......8LL8.....................
	defb 03fh,003h,000h,000h,000h,000h,000h,000h,030h,030h,000h,000h,000h,000h,000h,000h,0f0h,0f8h,0fch,03ch,01eh,00eh,00fh,007h,007h,006h,004h,000h,000h,000h,000h,000h	; 7e32  ?.......00.........<............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,020h,010h,008h,000h,084h,044h,044h	; 7e52  ......................... ....DD
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,01eh,01fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e72  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0f0h,0f8h,07ch,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e92  ......................|.........
	defb 000h,000h,000h,010h,020h,060h,040h,0c0h,0a0h,0e8h,0fah,0ffh,07bh,079h,038h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h,080h,080h,000h,000h,000h,000h	; 7eb2  .... `@.....{y8.................
	defb 000h,000h,000h,000h,000h,080h,080h,080h,000h,008h,03ch,0e0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ed2  ..........<.....................
	defb 000h,000h,004h,002h,001h,004h,002h,001h,000h,000h,000h,000h,000h,000h,000h,003h,000h,000h,000h,000h,000h,000h,000h,000h,080h,040h,040h,020h,020h,010h,000h,000h	; 7ef2  .........................@@  ...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,078h,0f8h	; 7f12  ..............................x.
	defb 000h,000h,000h,000h,00fh,01fh,03eh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f32  ......>.........................
	defb 002h,004h,004h,008h,008h,000h,008h,008h,008h,004h,004h,03ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f52  ...........<....................
	defb 000h,000h,001h,001h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,08ch,094h,014h,024h,024h,000h,008h,008h,008h,004h,004h,03ch,000h,000h,000h,000h	; 7f72  ...................$$......<....

; ----------------------------------------------------------------------
; DATOS atributos_jugadores: Y, X, dibujo y color
;   0x7f92..0x7fc2  (48 bytes)
DATA_atributos_jugadores:
	defb 06fh,09eh,028h,00fh	; 7f92
	defb 06fh,09eh,02ch,001h	; 7f96
	defb 07fh,080h,030h,001h	; 7f9a
	defb 07fh,098h,034h,009h	; 7f9e
	defb 08fh,0a0h,038h,009h	; 7fa2
	defb 06fh,050h,03ch,001h	; 7fa6
	defb 06fh,060h,040h,001h	; 7faa
	defb 07fh,058h,044h,001h	; 7fae
	defb 07fh,058h,048h,009h	; 7fb2
	defb 08fh,050h,04ch,009h	; 7fb6
	defb 08fh,070h,050h,001h	; 7fba
	defb 08fh,080h,054h,001h	; 7fbe

; ======================================================================
; CODIGO 0x7fc2..0x8059  (151 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA PRESENTACION =====
; ----------------------------------------------------------------------
presentacion:		; Dibuja la presentacion y elige la opcion
	ld hl,00000h		;7fc2   ; a cero la espera
	ld (0e731h),hl		;7fc5   ; cuadros sin tocar nada en la presentacion
	xor a			;7fc8   ; modo normal
	ld (0e730h),a		;7fc9   ; 0, partida; 1, demostracion; 2, repeticion
	call 00041h		;7fcc   ; BIOS DISSCR - Inhibits the screen display
	ld hl,00000h		;7fcf   ; los dibujos, a cero
	xor a			;7fd2
	ld bc,01800h		;7fd3
	call 00056h		;7fd6   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02000h		;7fd9   ; blanco sobre negro
	ld bc,01800h		;7fdc
	ld a,0f0h		;7fdf
	call 00056h		;7fe1   ; BIOS FILVRM - Fills VRAM with value
	ld hl,03b00h		;7fe4   ; los 17 sprites
	ld b,011h		;7fe7
L_7FE9:
	push hl			;7fe9
	push bc			;7fea
	ld a,0d1h		;7feb   ; fuera de la pantalla
	call 0004dh		;7fed   ; BIOS WRTVRM - Writes data in VRAM
	pop bc			;7ff0
	pop hl			;7ff1
	inc l			;7ff2
	inc l			;7ff3
	inc l			;7ff4
	inc l			;7ff5
	djnz L_7FE9		;7ff6
	ld hl,07e12h		;7ff8   ; los dibujos de los dos jugadores
	ld de,01940h		;7ffb
	ld bc,00180h		;7ffe
	call 0005ch		;8001   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,07f92h		;8004   ; y sus doce sprites
	ld de,03b00h		;8007
	ld bc,00030h		;800a
	call 0005ch		;800d   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,01803h		;8010   ; tres columnas de 24 lineas
	ld (0e4f7h),hl		;8013   ; ancho y alto del dibujo
	ld hl,00057h		;8016   ; donde
	ld de,0790ah		;8019   ; "sho" de shougi
	ld a,090h		;801c   ; en rojo claro
	call pinta_letras		;801e   ; las letras
	ld hl,0009fh		;8021   ; donde
	ld de,07952h		;8024   ; "gi"
	ld a,090h		;8027
	call pinta_letras		;8029   ; las letras
	xor a			;802c   ; la primera opcion
	ld (0e605h),a		;802d   ; la opcion que se ensenia, de 0 a 9
	ld hl,00608h		;8030
	ld bc,00212h		;8033
	call pinta_opcion		;8036   ; su rotulo
	ld ix,07d0ah		;8039   ; la habitacion: 22 x 12 baldosas (0x7D0A)
	ld hl,00905h		;803d
	ld bc,00c16h		;8040
	call pinta_mapa		;8043   ; y lo pinta
	ld ix,08059h		;8046   ; "COPYRIGHT (c)1985 PONY INC."
	ld hl,01704h		;804a
	ld bc,00119h		;804d
	call pinta_mapa		;8050   ; y lo pinta
	call 00044h		;8053   ; BIOS ENASCR - Displays the screen
	jp espera_opcion		;8056

; ----------------------------------------------------------------------
; DATOS texto_copyright: "COPYRIGHT (c)1985 PONY INC."
;   0x8059..0x8072  (25 bytes)
DATA_texto_copyright:
	defb 0a3h,0a1h,0a5h,09dh,0a6h,0b0h,0b1h,0a4h,09eh,0aah,097h,098h,099h,09ah,09bh,0aah,0a5h,0a1h,0a7h,09dh,0aah,0b0h,0a7h,0a3h,0b2h	; 8059  .........................

; ======================================================================
; CODIGO 0x8072..0x8141  (207 bytes)
; ======================================================================


espera_opcion:
	ld a,(0e488h)		;8072   ; si hay algo sonando
	or a			;8075
	call z,sonido_espera		;8076   ; que haya siempre algo sonando
	ld a,(0e732h)		;8079   ; cuadros sin tocar nada, de 256 en 256
	cp 002h		;807c   ; 512 cuadros sin tocar nada
	jr nc,L_8097		;807e
	call lee_boton		;8080   ; algun boton?
	or a			;8083
	jr z,L_80A2		;8084   ; boton: elegida
L_8086:
	ld hl,08ea0h		;8086   ; los sprites de la partida
	ld de,03b00h		;8089
	ld bc,00044h		;808c
	call 0005ch		;808f   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld a,(0e605h)		;8092   ; la opcion que se ensenia, de 0 a 9
	inc a			;8095   ; de 1 a 10
	ret			;8096
L_8097:
	ld a,001h		;8097   ; la demostracion
	ld (0e730h),a		;8099   ; 0, partida; 1, demostracion; 2, repeticion
	xor a			;809c   ; con las piezas de la opcion 1
	ld (0e605h),a		;809d   ; la opcion que se ensenia, de 0 a 9
	jr L_8086		;80a0
L_80A2:
	call lee_palanca		;80a2   ; hacia donde empuja
	or a			;80a5
	jr z,espera_opcion		;80a6
	cp 001h		;80a8   ; arriba
	jr z,L_80B2		;80aa
	cp 005h		;80ac   ; abajo
	jr z,L_80BF		;80ae
	jr espera_opcion		;80b0
L_80B2:
	ld a,(0e605h)		;80b2   ; la anterior
	or a			;80b5
	jr z,L_80BB		;80b6
	dec a			;80b8
	jr L_80CC		;80b9
L_80BB:
	ld a,009h		;80bb   ; antes de la primera, la ultima
	jr L_80CC		;80bd
L_80BF:
	ld a,(0e605h)		;80bf   ; la siguiente
	cp 009h		;80c2   ; despues de la ultima, la primera
	jr z,L_80C9		;80c4
	inc a			;80c6
	jr L_80CC		;80c7
L_80C9:
	xor a			;80c9
	jr L_80CC		;80ca
L_80CC:
	ld (0e605h),a		;80cc   ; la opcion que se ensenia, de 0 a 9
	ld hl,00608h		;80cf
	ld bc,00212h		;80d2
	call pinta_opcion		;80d5   ; su rotulo
	call espera_soltar		;80d8   ; una por pulsacion
	ld hl,00000h		;80db   ; la espera de la demostracion, desde cero
	ld (0e731h),hl		;80de   ; cuadros sin tocar nada en la presentacion
	jp espera_opcion		;80e1
pinta_opcion:		; El rotulo de la opcion 0xE605
	push bc			;80e4
	ld ix,07ba2h		;80e5
	ld a,(0e605h)		;80e9   ; la opcion que se ensenia, de 0 a 9
	push hl			;80ec
	push de			;80ed
	ld h,a			;80ee
	ld e,024h		;80ef   ; 36 baldosas por opcion
	call multiplica		;80f1   ; por
	ld b,h			;80f4
	ld c,l			;80f5
	pop de			;80f6
	pop hl			;80f7
	add ix,bc		;80f8
	pop bc			;80fa
L_80FB:
	push bc			;80fb
	push hl			;80fc
	ld b,c			;80fd
L_80FE:
	push bc			;80fe
	push ix		;80ff
	push hl			;8101
	ld a,(ix+000h)		;8102
	call pinta_baldosa_opcion		;8105   ; un trozo de letra
	pop hl			;8108
	pop ix		;8109
	pop bc			;810b
	inc l			;810c
	inc ix		;810d
	djnz L_80FE		;810f
	pop hl			;8111
	pop bc			;8112
	inc h			;8113
	djnz L_80FB		;8114
	ret			;8116
pinta_baldosa_opcion:		; Un trozo de letra de 0x799A
	push af			;8117
	sla l		;8118
	sla l		;811a
	sla l		;811c
	push hl			;811e
	ld e,a			;811f
	ld h,008h		;8120   ; ocho bytes por dibujo
	call multiplica		;8122   ; por
	ld bc,0799ah		;8125
	add hl,bc			;8128
	pop de			;8129
	push de			;812a
	ld bc,00008h		;812b
	call 0005ch		;812e   ; BIOS LDIRVM - Block transfers to VRAM from memory | el dibujo
	pop de			;8131
	pop af			;8132
	ex de,hl			;8133
	ld bc,02000h		;8134   ; la tabla de colores
	add hl,bc			;8137
	ld bc,00008h		;8138
	ld a,071h		;813b   ; azul claro sobre negro
	call 00056h		;813d   ; BIOS FILVRM - Fills VRAM with value
	ret			;8140

; ----------------------------------------------------------------------
; DATOS pasos: Los pasos de cada pieza sobre el tablero de 11 x 11, vistos por
;   el jugador; 0 acaba
;   0x8141..0x8166  (37 bytes)

; ----------------------------------------------------------------------
; ===== LAS PIEZAS =====
; ----------------------------------------------------------------------
DATA_pasos:
	defb 0f4h,0f5h,0f6h,0ffh,001h,00ah,00bh,00ch,000h	; 8141  .........
	defb 0f4h,0f5h,0f6h,0ffh,001h,00bh,000h	; 814a
	defb 0f4h,0f5h,0f6h,00ah,00ch,000h	; 8151
	defb 0e9h,0ebh,000h	; 8157
	defb 0f5h,000h	; 815a
	defb 0f4h,0f6h,00ah,00ch,000h	; 815c
	defb 0f5h,0ffh,001h,00bh,000h	; 8161

; ----------------------------------------------------------------------
; DATOS pasos_por_pieza: Donde empiezan los de cada pieza, de 0 a 15
;   0x8166..0x8186  (32 bytes)
DATA_pasos_por_pieza:
	defw 081e6h,08141h,081e6h,081e6h,0814ah,08151h,08157h,081e6h	; 8166
	defw 0815ah,0815ch,08161h,081e6h,0814ah,0814ah,0814ah,0814ah	; 8176

; ----------------------------------------------------------------------
; DATOS valores_captura: Lo que vale comerse cada pieza: rey 40, torre 17,
;   alfil 16, oro 8, plata 8, caballo 4, lanza 4, peon 1; promovidas 22, 20,
;   -, 8, 6, 5 y 2
;   0x8186..0x8196  (16 bytes)
DATA_valores_captura:
	defb 0ffh,028h,011h,010h,008h,008h,004h,004h,001h,016h,014h,063h,008h,006h,005h,002h	; 8186  .(.........c....

; ----------------------------------------------------------------------
; DATOS valores_jugador: Lo que vale una pieza del jugador amenazada: las
;   promovidas, 22, 22, -, 8, 8, 8 y 8
;   0x8196..0x81a6  (16 bytes)
DATA_valores_jugador:
	defb 0ffh,028h,011h,010h,008h,008h,004h,004h,001h,016h,016h,063h,008h,008h,008h,008h	; 8196  .(.........c....

; ----------------------------------------------------------------------
; DATOS valores_atacante: Lo que arriesga el jugador al atacar con cada una
;   0x81a6..0x81b6  (16 bytes)
DATA_valores_atacante:
	defb 0ffh,028h,011h,010h,008h,008h,004h,004h,001h,016h,016h,063h,008h,008h,008h,002h	; 81a6  .(.........c....

; ----------------------------------------------------------------------
; DATOS valores_ordenador: Lo que vale una pieza del ordenador amenazada:
;   caballo y lanza promovidos valen 4, y el peon promovido 1
;   0x81b6..0x81c6  (16 bytes)
DATA_valores_ordenador:
	defb 0ffh,028h,011h,010h,008h,008h,004h,004h,001h,016h,014h,063h,008h,004h,004h,001h	; 81b6  .(.........c....

; ----------------------------------------------------------------------
; DATOS movimientos_por_pieza: Donde empiezan los movimientos de cada pieza,
;   de 0 a 15
;   0x81c6..0x81e6  (32 bytes)
DATA_movimientos_por_pieza:
	defw 081e6h,081f6h,081e6h,081e6h,08206h,08216h,08226h,081e6h	; 81c6
	defw 08236h,081e6h,081e6h,081e6h,08206h,08206h,08206h,08206h	; 81d6

; ----------------------------------------------------------------------
; DATOS movimientos: Para comprobar la jugada del jugador: ocho columnas y
;   ocho filas (ninguno, rey, oro, plata, caballo, peon)
;   0x81e6..0x8246  (96 bytes)
DATA_movimientos:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 81e6  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 81ee  ........
	defb 0ffh,000h,001h,0ffh,001h,0ffh,000h,001h	; 81f6  ........
	defb 0ffh,0ffh,0ffh,000h,000h,001h,001h,001h	; 81fe  ........
	defb 0ffh,000h,001h,0ffh,001h,000h,000h,000h	; 8206  ........
	defb 0ffh,0ffh,0ffh,000h,000h,001h,000h,000h	; 820e  ........
	defb 0ffh,000h,001h,0ffh,001h,000h,000h,000h	; 8216  ........
	defb 0ffh,0ffh,0ffh,001h,001h,000h,000h,000h	; 821e  ........
	defb 0ffh,001h,000h,000h,000h,000h,000h,000h	; 8226  ........
	defb 0feh,0feh,000h,000h,000h,000h,000h,000h	; 822e  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8236  ........
	defb 0ffh,000h,000h,000h,000h,000h,000h,000h	; 823e  ........

; ----------------------------------------------------------------------
; DATOS baldosas: 249 dibujos de 8 x 8: piezas, tablero, letras y rotulos. Los
;   de 0x867E a 0x877D (COM, anata) se leen tambien por columnas de 16
;   0x8246..0x8a0e  (1992 bytes)

; ----------------------------------------------------------------------
; ===== LOS DIBUJOS DE LA PARTIDA =====
; ----------------------------------------------------------------------
DATA_baldosas:
	defb 0e7h,081h,000h,000h,00eh,078h,010h,01ch	; 8246  .....x..
	defb 036h,034h,018h,037h,0feh,000h,000h,0ffh	; 824e  64.7....
	defb 0e7h,081h,000h,000h,00ch,07eh,025h,057h	; 8256  .....~%W
	defb 0fch,075h,056h,055h,093h,000h,000h,0ffh	; 825e  .uVU....
	defb 0e8h,081h,000h,000h,03ch,048h,0feh,056h	; 8266  ....<H.V
	defb 07eh,056h,07eh,046h,08eh,000h,000h,0ffh	; 826e  ~V~F....
	defb 0e7h,081h,000h,010h,010h,028h,03ch,056h	; 8276  .....(<V
	defb 0fbh,054h,058h,034h,07eh,000h,000h,0ffh	; 827e  .TX4~...
	defb 0e7h,081h,000h,000h,02eh,05ah,07eh,0aah	; 8286  .....Z~.
	defb 07eh,0adh,0fah,06fh,0cdh,000h,000h,0ffh	; 828e  ~..o....
	defb 0e7h,081h,000h,000h,044h,047h,0ech,047h	; 8296  ....DG.G
	defb 0fch,0e7h,0dch,045h,05fh,000h,000h,0ffh	; 829e  ...E_...
	defb 0e7h,081h,000h,000h,01ch,008h,07fh,01ch	; 82a6  ........
	defb 02ah,063h,03eh,022h,03eh,000h,000h,0ffh	; 82ae  *c>">...
	defb 0e7h,081h,000h,000h,008h,02eh,028h,07fh	; 82b6  ......(.
	defb 02ah,02bh,044h,00ch,038h,000h,000h,0ffh	; 82be  *+D.8...
	defb 0e7h,081h,000h,000h,04ah,0e8h,04eh,0e2h	; 82c6  ....J.N.
	defb 02eh,0e8h,0adh,0e9h,0a7h,000h,000h,0ffh	; 82ce  ........
	defb 0e7h,081h,000h,000h,03ch,028h,03ch,028h	; 82d6  ....<(<(
	defb 03eh,023h,09fh,0e2h,044h,000h,000h,0ffh	; 82de  >#..D...
	defb 0e7h,081h,000h,010h,010h,028h,03ch,056h	; 82e6  .....(<V
	defb 0ffh,010h,07ch,010h,07eh,000h,000h,0ffh	; 82ee  ..|.~...
	defb 0e7h,081h,000h,010h,010h,028h,03ch,056h	; 82f6  .....(<V
	defb 0b3h,03ch,054h,038h,07eh,000h,000h,0ffh	; 82fe  .<T8~...
	defb 0e7h,081h,000h,010h,010h,020h,03ch,090h	; 8306  ..... <.
	defb 0feh,02ah,030h,010h,01ch,000h,000h,0ffh	; 830e  .*0.....
	defb 0e7h,081h,000h,000h,010h,010h,014h,01ch	; 8316  ........
	defb 018h,010h,020h,022h,01eh,000h,000h,0ffh	; 831e  .. "....
	defb 000h,000h,07fh,0ech,018h,02ch,06ch,038h	; 8326  .....,l8
	defb 008h,01eh,070h,000h,000h,081h,0e7h,0ffh	; 832e  ..p.....
	defb 000h,000h,0c9h,0aah,06ah,0aeh,03fh,0eah	; 8336  ....j.?.
	defb 0a4h,07eh,030h,000h,000h,081h,0e7h,0ffh	; 833e  .~0.....
	defb 000h,000h,071h,062h,07eh,06ah,07eh,06ah	; 8346  ..qb~j~j
	defb 07fh,012h,03ch,000h,000h,081h,0e7h,0ffh	; 834e  ..<.....
	defb 000h,000h,07eh,020h,01ah,02ah,0dfh,06ah	; 8356  ..~ .*.j
	defb 03ch,014h,008h,008h,000h,081h,0e7h,0ffh	; 835e  <.......
	defb 000h,000h,0b3h,0f6h,05fh,0b5h,07eh,055h	; 8366  ...._.~U
	defb 07eh,05ah,074h,000h,000h,081h,0e7h,0ffh	; 836e  ~Zt.....
	defb 000h,000h,0fah,0a2h,03bh,0e7h,03fh,0e2h	; 8376  ....;.?.
	defb 037h,0e2h,022h,000h,000h,081h,0e7h,0ffh	; 837e  7.".....
	defb 000h,000h,07ch,044h,07ch,0c6h,054h,038h	; 8386  ..|D|.T8
	defb 0feh,010h,038h,000h,000h,081h,0e7h,0ffh	; 838e  ..8.....
	defb 000h,000h,01ch,030h,022h,0d4h,054h,0feh	; 8396  ...0".T.
	defb 014h,074h,010h,000h,000h,081h,0e7h,0ffh	; 839e  .t......
	defb 000h,000h,0e5h,097h,0b5h,017h,074h,047h	; 83a6  ......tG
	defb 072h,017h,052h,000h,000h,081h,0e7h,0ffh	; 83ae  r.R.....
	defb 000h,000h,022h,047h,0f9h,0c4h,07ch,014h	; 83b6  .."G..|.
	defb 03ch,014h,03ch,000h,000h,081h,0e7h,0ffh	; 83be  <.<.....
	defb 000h,000h,07eh,008h,03eh,008h,0ffh,06ah	; 83c6  ..~.>..j
	defb 03ch,014h,008h,008h,000h,081h,0e7h,0ffh	; 83ce  <.......
	defb 000h,000h,07eh,01ch,02ah,03ch,0cdh,06ah	; 83d6  ..~.*<.j
	defb 03ch,014h,001h,001h,000h,081h,0e7h,0ffh	; 83de  <.......
	defb 000h,000h,038h,008h,00ch,054h,07fh,009h	; 83e6  ..8..T..
	defb 03ch,004h,008h,008h,000h,081h,0e7h,0ffh	; 83ee  <.......
	defb 000h,000h,078h,044h,004h,008h,018h,038h	; 83f6  ..xD...8
	defb 028h,008h,008h,000h,000h,081h,0e7h,0ffh	; 83fe  (.......
	defb 000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh	; 8406  ........
	defb 000h,0ffh,0ffh,0ffh,055h,0aah,055h,0aah	; 840e  ....U.U.
	defb 0f0h,0ffh,0ffh,0ffh,055h,0aah,055h,0aah	; 8416  ....U.U.
	defb 007h,0ffh,0ffh,0ffh,055h,0aah,055h,0aah	; 841e  ....U.U.
	defb 0f0h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h	; 8426  ........
	defb 0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h	; 842e  ........
	defb 007h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h	; 8436  ........
	defb 055h,0aah,055h,0aah,055h,0aah,055h,0aah	; 843e  U.U.U.U.
	defb 000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 8446  ........
	defb 000h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h	; 844e  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 8456  ........
	defb 0f0h,0f7h,0f7h,0f6h,0f6h,0f6h,0f6h,0f4h	; 845e  ........
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f7h	; 8466  ........
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h	; 846e  ........
	defb 0f6h,0f6h,0f6h,0f6h,0f7h,0f7h,0f7h,0f7h	; 8476  ........
	defb 007h,0f7h,0f7h,077h,077h,077h,077h,037h	; 847e  ...wwww7
	defb 037h,037h,037h,037h,037h,037h,037h,0f7h	; 8486  7777777.
	defb 027h,037h,037h,037h,037h,037h,037h,037h	; 848e  '7777777
	defb 077h,077h,077h,077h,0f7h,0f7h,0f7h,0f7h	; 8496  wwww....
	defb 000h,0f7h,0f7h,077h,077h,077h,077h,037h	; 849e  ...wwww7
	defb 020h,037h,037h,037h,037h,037h,037h,037h	; 84a6   7777777
	defb 000h,0f7h,0f7h,0f6h,0f6h,0f6h,0f6h,0f4h	; 84ae  ........
	defb 004h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h	; 84b6  ........
	defb 000h,0f7h,0f7h,076h,076h,076h,076h,034h	; 84be  ...vvvv4
	defb 034h,034h,034h,034h,034h,034h,034h,0f7h	; 84c6  4444444.
	defb 004h,0f4h,0f4h,074h,074h,074h,074h,034h	; 84ce  ...tttt4
	defb 036h,036h,036h,036h,037h,037h,037h,037h	; 84d6  66667777
	defb 020h,037h,037h,036h,036h,036h,036h,034h	; 84de   7766664
	defb 074h,074h,074h,074h,0f4h,0f4h,0f4h,0f4h	; 84e6  tttt....
	defb 024h,034h,034h,034h,034h,034h,034h,034h	; 84ee  $4444444
	defb 076h,076h,076h,076h,0f7h,0f7h,0f7h,0f7h	; 84f6  vvvv....
	defb 0ffh,0ffh,0ffh,0feh,0feh,0feh,0feh,0fch	; 84fe  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0ffh	; 8506  ........
	defb 0ffh,0ffh,0ffh,07fh,07fh,07fh,07fh,03fh	; 850e  .......?
	defb 03fh,03fh,03fh,03fh,03fh,03fh,03fh,0ffh	; 8516  ???????.
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 851e  ........
	defb 0feh,0feh,0feh,0feh,0ffh,0ffh,0ffh,0ffh	; 8526  ........
	defb 03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh	; 852e  ????????
	defb 07fh,07fh,07fh,07fh,0ffh,0ffh,0ffh,0ffh	; 8536  ........
	defb 000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh	; 853e  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 8546  ........
	defb 0aah,055h,0aah,055h,0aah,055h,0aah,055h	; 854e  .U.U.U.U
	defb 0a0h,040h,0a0h,040h,0a0h,040h,0a0h,040h	; 8556  .@.@.@.@
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 855e  ........
	defb 0ffh,0ffh,0e0h,0e0h,0e1h,0e1h,0e3h,0e1h	; 8566  ........
	defb 0e1h,0e2h,0e2h,0e2h,0e2h,0e0h,0e0h,0ffh	; 856e  ........
	defb 0ffh,0ffh,000h,000h,000h,000h,080h,020h	; 8576  ....... 
	defb 000h,020h,020h,0f8h,0a0h,060h,000h,0ffh	; 857e  .  ..`..
	defb 0ffh,0ffh,000h,000h,000h,000h,000h,000h	; 8586  ........
	defb 000h,000h,000h,000h,000h,000h,000h,0ffh	; 858e  ........
	defb 0ffh,0ffh,000h,000h,004h,044h,044h,044h	; 8596  .....DDD
	defb 064h,004h,00ch,008h,010h,000h,000h,0ffh	; 859e  d.......
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 85a6  ........
	defb 0ffh,0e0h,0e0h,0e1h,0e1h,0e3h,0e1h,0e1h	; 85ae  ........
	defb 0e2h,0e2h,0e2h,0e2h,0e0h,0e0h,0ffh,0ffh	; 85b6  ........
	defb 0ffh,000h,000h,008h,00fh,081h,02ch,008h	; 85be  ......,.
	defb 028h,027h,0f0h,0afh,060h,000h,0ffh,0ffh	; 85c6  ('..`...
	defb 0ffh,000h,000h,010h,010h,038h,012h,010h	; 85ce  .....8..
	defb 022h,0a2h,0afh,0aah,006h,000h,0ffh,0ffh	; 85d6  ".......
	defb 0ffh,000h,000h,008h,004h,084h,084h,084h	; 85de  ........
	defb 084h,084h,044h,060h,000h,000h,0ffh,0ffh	; 85e6  ..D`....
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 85ee  ........
	defb 000h,000h,000h,001h,001h,001h,001h,001h	; 85f6  ........
	defb 001h,001h,001h,001h,001h,001h,001h,000h	; 85fe  ........
	defb 000h,000h,000h,000h,000h,003h,00fh,03fh	; 8606  .......?
	defb 07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 860e  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h	; 8616  ........
	defb 000h,000h,000h,000h,000h,000h,0c0h,0f0h	; 861e  ........
	defb 0f8h,0fch,0fch,0feh,0feh,0feh,0feh,0feh	; 8626  ........
	defb 0feh,0fch,0fch,0f8h,0f0h,0c0h,000h,000h	; 862e  ........
	defb 000h,000h,000h,000h,000h,001h,007h,01fh	; 8636  ........
	defb 03fh,07fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh	; 863e  ?.......
	defb 0ffh,07fh,07fh,03fh,01fh,007h,001h,000h	; 8646  ...?....
	defb 000h,000h,000h,000h,000h,080h,0e0h,0f8h	; 864e  ........
	defb 0fch,0feh,0feh,0ffh,0ffh,000h,000h,0ffh	; 8656  ........
	defb 000h,007h,03eh,07ch,00ch,07fh,07fh,00ch	; 865e  ..>|....
	defb 07fh,07fh,00ch,00ch,04ch,07ch,03ch,000h	; 8666  ....L|<.
	defb 000h,07fh,07fh,063h,063h,07fh,07fh,063h	; 866e  ...cc..c
	defb 063h,07fh,07fh,063h,063h,07fh,07fh,000h	; 8676  c..cc...
	defb 000h,03eh,03fh,061h,060h,060h,060h,060h	; 867e  .>?a````
	defb 060h,060h,060h,060h,061h,03fh,03eh,000h	; 8686  ````a?>.
	defb 000h,03eh,03eh,063h,063h,063h,063h,063h	; 868e  .>>ccccc
	defb 063h,063h,063h,063h,063h,03eh,03eh,000h	; 8696  ccccc>>.
	defb 000h,041h,063h,063h,077h,05dh,05dh,041h	; 869e  .Accw]]A
	defb 041h,063h,063h,063h,063h,063h,063h,000h	; 86a6  Acccccc.
	defb 000h,000h,000h,000h,000h,01eh,031h,069h	; 86ae  ......1i
	defb 049h,049h,049h,049h,04bh,032h,034h,000h	; 86b6  IIIIK24.
	defb 000h,01eh,078h,02ah,07fh,01ch,02ah,049h	; 86be  ..x*..*I
	defb 03eh,07fh,06bh,07fh,06bh,07fh,07fh,000h	; 86c6  >.k.k...
	defb 000h,018h,018h,018h,07eh,018h,018h,010h	; 86ce  ....~...
	defb 010h,01dh,032h,055h,059h,073h,016h,000h	; 86d6  ..2UYs..
	defb 000h,030h,030h,07ch,030h,033h,030h,032h	; 86de  .00|0302
	defb 032h,022h,022h,02fh,02bh,02ah,024h,000h	; 86e6  2""/+*$.
	defb 000h,060h,060h,0f8h,060h,060h,06fh,063h	; 86ee  .``.``oc
	defb 066h,040h,040h,058h,050h,053h,05eh,000h	; 86f6  f@@XPS^.
	defb 03eh,041h,05dh,051h,05dh,041h,03eh,000h	; 86fe  >A]Q]A>.
	defb 018h,028h,008h,008h,008h,008h,03eh,000h	; 8706  .(....>.
	defb 07eh,042h,042h,07eh,002h,042h,07eh,000h	; 870e  ~BB~.B~.
	defb 07eh,042h,042h,03ch,042h,042h,07eh,000h	; 8716  ~BB<BB~.
	defb 07eh,040h,040h,07eh,002h,042h,07eh,000h	; 871e  ~@@~.B~.
	defb 07eh,042h,040h,03ch,002h,042h,07eh,000h	; 8726  ~B@<.B~.
	defb 063h,036h,01ch,008h,008h,01ch,01ch,000h	; 872e  c6......
	defb 07fh,049h,008h,008h,008h,01ch,01ch,000h	; 8736  .I......
	defb 07eh,042h,040h,078h,040h,042h,07eh,000h	; 873e  ~B@x@B~.
	defb 063h,077h,055h,05dh,041h,063h,063h,000h	; 8746  cwU]Acc.
	defb 03ch,042h,042h,042h,042h,042h,03ch,000h	; 874e  <BBBBB<.
	defb 07eh,042h,040h,07ch,040h,040h,040h,000h	; 8756  ~B@|@@@.
	defb 03ch,042h,040h,040h,040h,042h,03ch,000h	; 875e  <B@@@B<.
	defb 0e7h,042h,042h,07eh,042h,042h,0e7h,000h	; 8766  .BB~BB..
	defb 07ch,046h,046h,07ch,040h,040h,0e0h,000h	; 876e  |FF|@@..
	defb 07ch,046h,046h,07ch,058h,04ch,0e6h,000h	; 8776  |FF|XL..
	defb 067h,062h,052h,05ah,04ah,046h,0e6h,000h	; 877e  gbRZJF..
	defb 07ch,046h,043h,043h,043h,036h,07ch,000h	; 8786  |FCCC6|.
	defb 07ch,042h,042h,07ch,042h,042h,07ch,000h	; 878e  |BB|BB|.
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8796  ........
	defb 0ffh,0feh,0feh,0fch,0f8h,0e0h,080h,000h	; 879e  ........
	defb 000h,071h,07bh,04ah,07ah,072h,043h,041h	; 87a6  .q{JzrCA
	defb 000h,092h,0dah,05ah,05eh,056h,0d6h,092h	; 87ae  ...Z^V..
	defb 000h,089h,0dbh,072h,072h,022h,023h,021h	; 87b6  ...rr"#!
	defb 000h,08ch,0cch,01eh,012h,012h,0deh,092h	; 87be  ........
	defb 038h,010h,010h,010h,010h,010h,038h,000h	; 87c6  8.....8.
	defb 03ch,042h,040h,040h,04eh,046h,03ah,000h	; 87ce  <B@@NF:.
	defb 000h,000h,000h,000h,000h,030h,030h,000h	; 87d6  .....00.
	defb 07eh,07eh,07eh,07eh,07eh,07eh,000h,000h	; 87de  ~~~~~~..
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 87e6  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 87ee  ........
	defb 0aah,055h,0aah,055h,0aah,055h,0aah,055h	; 87f6  .U.U.U.U
	defb 001h,087h,0efh,0d7h,0ffh,0ffh,074h,0f8h	; 87fe  ......t.
	defb 050h,000h,000h,000h,000h,000h,000h,000h	; 8806  P.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 880e  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8816  ........
	defb 0c0h,0a0h,0fbh,0f7h,0ffh,0ffh,0bfh,07fh	; 881e  ........
	defb 01dh,01fh,004h,000h,000h,000h,000h,000h	; 8826  ........
	defb 000h,0ffh,000h,000h,0ffh,000h,0ffh,0ffh	; 882e  ........
	defb 003h,007h,00fh,01fh,03fh,03fh,03fh,03fh	; 8836  ....????
	defb 03fh,03fh,03fh,03fh,03fh,03fh,018h,018h	; 883e  ??????..
	defb 018h,03ch,03ch,03ch,000h,000h,000h,000h	; 8846  .<<<....
	defb 000h,0ffh,0ffh,0ffh,000h,0efh,09ch,073h	; 884e  .......s
	defb 0efh,0dfh,0b9h,0b6h,06dh,000h,000h,000h	; 8856  ....m...
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 885e  ........
	defb 000h,0ffh,0ffh,0ffh,000h,0dfh,0e7h,07bh	; 8866  .......{
	defb 0bbh,0bbh,0bbh,0b7h,0afh,000h,000h,000h	; 886e  ........
	defb 0c0h,0e0h,0f0h,0f8h,0fch,0fch,0fch,0fch	; 8876  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,018h,018h	; 887e  ........
	defb 018h,03ch,03ch,03ch,000h,000h,000h,000h	; 8886  .<<<....
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 888e  ........
	defb 000h,000h,001h,001h,003h,003h,007h,007h	; 8896  ........
	defb 00fh,00fh,01fh,01fh,03fh,03fh,07fh,07fh	; 889e  ....??..
	defb 000h,000h,080h,080h,0c0h,0c0h,0e0h,0e0h	; 88a6  ........
	defb 0f0h,0f0h,0f8h,0f8h,0fch,0fch,0feh,0feh	; 88ae  ........
	defb 000h,000h,000h,003h,00fh,03fh,0ffh,07fh	; 88b6  .....?..
	defb 00fh,03fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 88be  .?......
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 88c6  ........
	defb 000h,000h,0c0h,0e0h,0e0h,0f0h,0f0h,0e0h	; 88ce  ........
	defb 000h,000h,000h,000h,000h,080h,0e0h,0c0h	; 88d6  ........
	defb 000h,000h,000h,000h,000h,001h,007h,003h	; 88de  ........
	defb 000h,000h,003h,007h,007h,00fh,00fh,007h	; 88e6  ........
	defb 000h,000h,000h,001h,001h,003h,003h,007h	; 88ee  ........
	defb 000h,070h,0fch,0ffh,0ffh,0ffh,0ffh,01fh	; 88f6  .p......
	defb 000h,000h,000h,000h,080h,0c0h,0c0h,0e0h	; 88fe  ........
	defb 006h,00eh,00fh,01fh,00fh,007h,007h,003h	; 8906  ........
	defb 00fh,00fh,01fh,0ffh,0ffh,0ffh,0ffh,0ffh	; 890e  ........
	defb 0e0h,0e4h,0ech,0fch,0f8h,0f0h,0e0h,0c0h	; 8916  ........
	defb 001h,000h,000h,000h,000h,000h,001h,003h	; 891e  ........
	defb 0ffh,01fh,03fh,07fh,0ffh,0ffh,0ffh,0ffh	; 8926  ..?.....
	defb 080h,000h,080h,000h,080h,080h,0c0h,0c0h	; 892e  ........
	defb 003h,007h,007h,00fh,00fh,00fh,001h,000h	; 8936  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 893e  ........
	defb 0e0h,0e0h,0f0h,0f0h,0f0h,0e0h,0c0h,0e0h	; 8946  ........
	defb 03fh,07fh,0ffh,0ffh,0ffh,0ffh,03fh,000h	; 894e  ?.....?.
	defb 0dfh,0dfh,0bfh,0bfh,0bfh,0c0h,0ffh,000h	; 8956  ........
	defb 0e0h,0e0h,0f0h,0e0h,00eh,007h,080h,0ffh	; 895e  ........
	defb 000h,000h,007h,00fh,01fh,01fh,03fh,03fh	; 8966  ......??
	defb 000h,0f8h,0feh,0ffh,0ffh,0ffh,0feh,0ffh	; 896e  ........
	defb 000h,000h,000h,080h,0e0h,070h,070h,078h	; 8976  .....ppx
	defb 05fh,017h,005h,000h,004h,006h,007h,01fh	; 897e  _.......
	defb 0ffh,0ffh,07fh,07fh,0ffh,0ffh,0ffh,0ffh	; 8986  ........
	defb 0f8h,0f0h,0c0h,01ch,0f0h,080h,0f0h,0c0h	; 898e  ........
	defb 007h,000h,001h,000h,001h,001h,003h,003h	; 8996  ........
	defb 0ffh,0f8h,0f8h,0fch,0feh,0fbh,0fdh,0feh	; 899e  ........
	defb 080h,000h,000h,000h,000h,000h,080h,0c0h	; 89a6  ........
	defb 007h,007h,00fh,00fh,00fh,007h,003h,007h	; 89ae  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fch	; 89b6  ........
	defb 040h,0a0h,0a0h,0d0h,0d0h,0e0h,080h,000h	; 89be  @.......
	defb 007h,007h,00fh,007h,070h,0e0h,001h,000h	; 89c6  ....p...
	defb 0fbh,0fbh,0fdh,0fdh,0fdh,003h,0ffh,000h	; 89ce  ........
	defb 0fch,0feh,0ffh,0ffh,0ffh,0ffh,0fch,000h	; 89d6  ........
	defb 0aah,055h,0aah,055h,0aah,055h,0aah,055h	; 89de  .U.U.U.U
	defb 018h,018h,024h,024h,07eh,042h,042h,000h	; 89e6  ..$$~BB.
	defb 04eh,048h,050h,060h,050h,048h,04eh,000h	; 89ee  NHP`PHN.
	defb 00eh,00ch,00ch,018h,010h,000h,010h,000h	; 89f6  ........
	defb 077h,022h,022h,036h,014h,01ch,008h,000h	; 89fe  w""6....
	defb 070h,020h,020h,020h,020h,022h,03eh,000h	; 8a06  p    ">.

; ----------------------------------------------------------------------
; DATOS colores_de_baldosa: Que juego de colores lleva cada una
;   0x8a0e..0x8b07  (249 bytes)
DATA_colores_de_baldosa:
	defb 000h,001h,000h,001h,000h,001h,000h,001h,000h,001h,000h,001h,000h,001h,000h,001h	; 8a0e  ................
	defb 002h,003h,002h,003h,002h,003h,002h,003h,002h,003h,002h,003h,004h,005h,004h,005h	; 8a1e  ................
	defb 004h,005h,004h,005h,004h,005h,004h,005h,004h,005h,004h,005h,006h,007h,006h,007h	; 8a2e  ................
	defb 006h,007h,006h,007h,006h,007h,006h,007h,009h,008h,008h,008h,00ah,00ah,00ah,009h	; 8a3e  ................
	defb 00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah	; 8a4e  ................
	defb 00ah,00ah,00ah,00ah,00ah,00ah,00ah,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00ch	; 8a5e  ................
	defb 00ch,00ch,00ch,00ch,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh	; 8a6e  ................
	defb 00eh,00eh,00eh,00eh,00eh,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; 8a7e  ................
	defb 011h,011h,011h,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 8a8e  ................
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 8a9e  ................
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,010h,011h,011h,011h,011h,011h	; 8aae  ................
	defb 00fh,00fh,00fh,012h,013h,012h,014h,015h,016h,017h,018h,015h,016h,019h,01ah,01bh	; 8abe  ................
	defb 01ch,01dh,01eh,01fh,01dh,01eh,01ah,01bh,01ch,020h,020h,020h,020h,020h,021h,021h	; 8ace  .........     !!
	defb 021h,021h,021h,021h,021h,022h,022h,022h,023h,024h,022h,025h,025h,025h,026h,026h	; 8ade  !!!!!"""#$"%%%&&
	defb 026h,027h,028h,029h,02ah,02ah,02ah,02ah,02ah,02ah,02bh,02bh,02bh,02ch,02ch,02ch	; 8aee  &'()******+++,,,
	defb 02dh,02eh,02fh,030h,00fh,00fh,00fh,00fh,00fh	; 8afe  -./0.....

; ----------------------------------------------------------------------
; DATOS juegos_de_colores: 49 juegos de ocho colores, uno por linea
;   0x8b07..0x8c8f  (392 bytes)
DATA_juegos_de_colores:
	defb 0afh,0afh,0afh,01fh,01fh,01fh,01fh,01fh	; 8b07  ........
	defb 01fh,01fh,01fh,01fh,01fh,01fh,01fh,0afh	; 8b0f  ........
	defb 0afh,0afh,0afh,08fh,08fh,08fh,08fh,08fh	; 8b17  ........
	defb 08fh,08fh,08fh,08fh,08fh,08fh,08fh,0afh	; 8b1f  ........
	defb 01fh,01fh,01fh,01fh,01fh,01fh,01fh,01fh	; 8b27  ........
	defb 01fh,01fh,01fh,01fh,0afh,0afh,0afh,0afh	; 8b2f  ........
	defb 08fh,08fh,08fh,08fh,08fh,08fh,08fh,08fh	; 8b37  ........
	defb 08fh,08fh,08fh,08fh,0afh,0afh,0afh,0afh	; 8b3f  ........
	defb 0afh,0afh,0afh,0afh,0a1h,0a1h,0a1h,0a1h	; 8b47  ........
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; 8b4f  ........
	defb 0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh	; 8b57  ........
	defb 0cfh,0cfh,0cfh,0cfh,0cfh,0cfh,0cfh,0cfh	; 8b5f  ........
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 8b67  ........
	defb 071h,071h,071h,071h,071h,071h,071h,071h	; 8b6f  qqqqqqqq
	defb 041h,041h,041h,041h,041h,041h,041h,041h	; 8b77  AAAAAAAA
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; 8b7f  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8b87  ........
	defb 081h,081h,081h,081h,081h,081h,081h,081h	; 8b8f  ........
	defb 0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah	; 8b97  ........
	defb 007h,007h,007h,007h,007h,007h,007h,007h	; 8b9f  ........
	defb 01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah	; 8ba7  ........
	defb 035h,035h,035h,035h,03ch,03ch,03ch,03ch	; 8baf  5555<<<<
	defb 03ch,03ch,03ch,03ch,03ch,03ch,03ch,03ch	; 8bb7  <<<<<<<<
	defb 00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh	; 8bbf  ........
	defb 011h,00bh,00bh,00bh,00bh,00bh,00bh,00bh	; 8bc7  ........
	defb 057h,057h,057h,057h,057h,057h,057h,057h	; 8bcf  WWWWWWWW
	defb 01bh,0abh,0abh,0abh,01bh,0abh,0abh,0abh	; 8bd7  ........
	defb 0abh,0abh,0abh,0abh,0abh,01bh,0abh,0abh	; 8bdf  ........
	defb 0abh,0abh,0abh,0abh,0abh,0abh,0abh,0abh	; 8be7  ........
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; 8bef  ........
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0abh,0abh	; 8bf7  ........
	defb 0abh,0abh,0abh,0abh,0abh,0abh,0abh,0abh	; 8bff  ........
	defb 0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh	; 8c07  ........
	defb 0dbh,0dbh,0dbh,0dbh,0dbh,0dbh,0dbh,0dbh	; 8c0f  ........
	defb 09ah,09ah,09ah,09ah,09ah,09ah,09ah,09ah	; 8c17  ........
	defb 09ah,09ah,09ah,09ah,09ah,09ah,09ah,08ah	; 8c1f  ........
	defb 09ah,09ah,09ah,09ah,09ah,09ah,09ah,098h	; 8c27  ........
	defb 091h,09bh,04bh,04bh,04bh,04bh,04bh,04bh	; 8c2f  ..KKKKKK
	defb 04bh,04bh,04bh,04bh,04bh,04bh,04bh,04bh	; 8c37  KKKKKKKK
	defb 04bh,04bh,04dh,04dh,04dh,04dh,04dh,04dh	; 8c3f  KKMMMMMM
	defb 041h,041h,041h,041h,041h,041h,041h,04dh	; 8c47  AAAAAAAM
	defb 04bh,04bh,04bh,04bh,0dbh,0dbh,04dh,0dbh	; 8c4f  KKKK..M.
	defb 09ah,09ah,09ah,09ah,09ah,09ah,09ah,09ah	; 8c57  ........
	defb 091h,09bh,0cbh,0cbh,0cbh,0cbh,0cbh,0cbh	; 8c5f  ........
	defb 0cbh,0cbh,0cbh,0cbh,0cbh,0cbh,0cbh,0cbh	; 8c67  ........
	defb 0cbh,0cbh,0cbh,0cbh,0dbh,0dbh,0cdh,0cdh	; 8c6f  ........
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0cdh	; 8c77  ........
	defb 0cbh,0cbh,0cbh,0cbh,0cbh,0cbh,0cdh,0cdh	; 8c7f  ........
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 8c87  ........

; ----------------------------------------------------------------------
; DATOS ventana_promocion: 5 x 4 baldosas: "nari" (promociona) y "naranai" (no
;   promociona)
;   0x8c8f..0x8ca3  (20 bytes)
DATA_ventana_promocion:
	defb 064h,066h,068h,06ah,06ch	; 8c8f
	defb 065h,067h,069h,06bh,06ch	; 8c94
	defb 06dh,06fh,071h,073h,06ch	; 8c99
	defb 06eh,070h,072h,074h,06ch	; 8c9e

; ----------------------------------------------------------------------
; DATOS mapa_ponyca: 5 x 4 baldosas: el logotipo
;   0x8ca3..0x8cb7  (20 bytes)
DATA_mapa_ponyca:
	defb 075h,078h,07bh,07eh,081h	; 8ca3
	defb 076h,079h,07ch,07fh,082h	; 8ca8
	defb 077h,07ah,07dh,080h,0abh	; 8cad
	defb 063h,0ach,0adh,0aeh,0afh	; 8cb2

; ----------------------------------------------------------------------
; DATOS mapa_orilla: La orilla de arriba del tablero
;   0x8cb7..0x8ccf  (24 bytes)
DATA_mapa_orilla:
	defb 063h,063h,063h,063h,063h,038h,038h,038h,038h,038h,038h,038h,038h,038h,038h,038h,038h,038h,038h,038h,038h,038h,038h,038h	; 8cb7  ccccc8888888888888888888

; ----------------------------------------------------------------------
; DATOS mapa_abajo: 29 x 5 baldosas: la orilla de abajo, "teme" (numero de
;   jugada), "no teban" y "SYSTEM SOFT"
;   0x8ccf..0x8d60  (145 bytes)
DATA_mapa_abajo:
	defb 063h,063h,063h,063h,063h,03ah,039h,039h,039h,039h,039h,039h,039h,039h,039h,039h,039h,039h,039h,039h,039h,039h,039h,03bh,063h,061h,061h,061h,061h	; 8ccf  ccccc:99999999999999999;caaaa
	defb 063h,063h,063h,063h,063h,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,063h,063h,063h,063h,063h	; 8cec  ccccc???????????????????ccccc
	defb 063h,063h,063h,063h,063h,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,063h,063h,063h,063h,063h	; 8d09  ccccc???????????????????ccccc
	defb 063h,063h,063h,083h,085h,063h,087h,089h,08bh,08dh,083h,08fh,063h,063h,063h,063h,063h,063h,063h,063h,063h,063h,063h,09ch,09dh,09ch,09eh,09fh,0a0h	; 8d26  ccc..c......ccccccccccc......
	defb 063h,063h,063h,084h,086h,063h,088h,08ah,08ch,08eh,084h,090h,063h,063h,063h,063h,063h,063h,063h,063h,063h,063h,063h,09ch,0a1h,0a2h,09eh,063h,063h	; 8d43  ccc..c......ccccccccccc....cc

; ----------------------------------------------------------------------
; DATOS sprites_mano: La mano abierta (tres sprites) y dos huecos
;   0x8d60..0x8e00  (160 bytes)
DATA_sprites_mano:
	defb 007h,007h,007h,007h,007h,007h,077h,077h,077h,077h,077h,077h,07fh,07fh,07fh,07fh,000h,000h,000h,060h,060h,060h,060h,060h,060h,06ch,06ch,0fch,0fch,0fch,0fch,0fch	; 8d60  ......wwwwww.......``````ll.....
	defb 07fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,0fch,0fch,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,000h,000h,000h,000h,000h,000h,000h,000h	; 8d80  ................................
	defb 000h,000h,000h,000h,000h,000h,008h,008h,008h,008h,008h,008h,008h,000h,000h,000h,080h,080h,080h,090h,090h,090h,090h,090h,090h,092h,092h,002h,002h,002h,000h,000h	; 8da0  ................................
	defb 0feh,0f8h,0f0h,0e0h,0e0h,0e0h,0e0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0ffh,07fh,01fh,00fh,007h,007h,007h,007h,003h,003h,003h,003h,003h,003h,003h,003h,0ffh	; 8dc0  ................................
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0e0h,0e0h,0e0h,0e0h,0f0h,0f8h,0feh,0ffh,003h,003h,003h,003h,003h,003h,003h,003h,007h,007h,007h,007h,00fh,01fh,07fh,0ffh	; 8de0  ................................

; ----------------------------------------------------------------------
; DATOS sprites_mano_cogiendo: La mano que lleva una pieza, y la flecha de la
;   promocion
;   0x8e00..0x8ea0  (160 bytes)
DATA_sprites_mano_cogiendo:
	defb 00ch,00ch,00eh,006h,006h,006h,006h,006h,007h,007h,007h,007h,007h,01fh,01fh,01fh,000h,000h,000h,060h,060h,060h,060h,060h,060h,06ch,06ch,0fch,0fch,0fch,0fch,0fch	; 8e00  ...................``````ll.....
	defb 01fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,0feh,0feh,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,000h,000h,000h,000h,000h,000h,000h,000h	; 8e20  ................................
	defb 002h,002h,001h,001h,001h,001h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,010h,010h,010h,010h,090h,092h,092h,002h,002h,002h,002h,002h	; 8e40  ................................
	defb 006h,006h,00eh,01eh,01eh,03fh,07fh,0ffh,07fh,03fh,01eh,01eh,00eh,006h,006h,000h,000h,000h,000h,000h,000h,0feh,0feh,0feh,0feh,0feh,000h,000h,000h,000h,000h,000h	; 8e60  .....?...?......................
	defb 001h,007h,01fh,01fh,01fh,01fh,03fh,03fh,03fh,03fh,07fh,07fh,07fh,07fh,07fh,07fh,080h,0f0h,0f8h,0f8h,0f8h,0f8h,0fch,0fch,0fch,0fch,0feh,0feh,0feh,0feh,0feh,0feh	; 8e80  ......????......................

; ----------------------------------------------------------------------
; DATOS atributos_partida: Y, X, dibujo y color de los 22 sprites, casi todos
;   fuera de la pantalla
;   0x8ea0..0x8ef8  (88 bytes)
DATA_atributos_partida:
	defb 0d1h,000h,000h,009h	; 8ea0
	defb 0d1h,000h,004h,009h	; 8ea4
	defb 0d1h,000h,008h,006h	; 8ea8
	defb 027h,0dch,00ch,00ch	; 8eac
	defb 037h,0dch,00ch,00ch	; 8eb0
	defb 047h,0dch,00ch,00ch	; 8eb4
	defb 057h,0dch,00ch,00ch	; 8eb8
	defb 067h,0dch,00ch,00ch	; 8ebc
	defb 077h,0dch,00ch,00ch	; 8ec0
	defb 087h,0dch,00ch,00ch	; 8ec4
	defb 007h,01ch,010h,00ch	; 8ec8
	defb 017h,01ch,010h,00ch	; 8ecc
	defb 027h,01ch,010h,00ch	; 8ed0
	defb 037h,01ch,010h,00ch	; 8ed4
	defb 047h,01ch,010h,00ch	; 8ed8
	defb 057h,01ch,010h,00ch	; 8edc
	defb 067h,01ch,010h,00ch	; 8ee0
	defb 0d1h,000h,014h,009h	; 8ee4
	defb 0d1h,000h,018h,009h	; 8ee8
	defb 0d1h,000h,01ch,009h	; 8eec
	defb 0d1h,036h,020h,006h	; 8ef0
	defb 0d1h,020h,024h,008h	; 8ef4

; ----------------------------------------------------------------------
; DATOS parejas_de_baldosas: La baldosa de arriba y la de abajo: 0 a 30, las
;   piezas; 31 en adelante, las juntas
;   0x8ef8..0x8f5e  (102 bytes)
DATA_parejas_de_baldosas:
	defb 040h,042h	; 8ef8
	defb 000h,001h	; 8efa
	defb 002h,003h	; 8efc
	defb 004h,005h	; 8efe
	defb 006h,007h	; 8f00
	defb 008h,009h	; 8f02
	defb 00ah,00bh	; 8f04
	defb 00ch,00dh	; 8f06
	defb 00eh,00fh	; 8f08
	defb 010h,011h	; 8f0a
	defb 012h,013h	; 8f0c
	defb 041h,03dh	; 8f0e
	defb 014h,015h	; 8f10
	defb 016h,017h	; 8f12
	defb 018h,019h	; 8f14
	defb 01ah,01bh	; 8f16
	defb 01ch,01dh	; 8f18
	defb 01eh,01fh	; 8f1a
	defb 020h,021h	; 8f1c
	defb 022h,023h	; 8f1e
	defb 024h,025h	; 8f20
	defb 026h,027h	; 8f22
	defb 028h,029h	; 8f24
	defb 02ah,02bh	; 8f26
	defb 02ch,02dh	; 8f28
	defb 02eh,02fh	; 8f2a
	defb 041h,03dh	; 8f2c
	defb 030h,031h	; 8f2e
	defb 032h,033h	; 8f30
	defb 034h,035h	; 8f32
	defb 036h,037h	; 8f34
	defb 05bh,05ch	; 8f36
	defb 05dh,05eh	; 8f38
	defb 043h,044h	; 8f3a
	defb 045h,046h	; 8f3c
	defb 047h,048h	; 8f3e
	defb 049h,04ah	; 8f40
	defb 04dh,044h	; 8f42
	defb 04eh,046h	; 8f44
	defb 04bh,048h	; 8f46
	defb 04ch,04ah	; 8f48
	defb 04fh,050h	; 8f4a
	defb 053h,054h	; 8f4c
	defb 051h,052h	; 8f4e
	defb 055h,056h	; 8f50
	defb 03ch,03dh	; 8f52
	defb 03eh,03dh	; 8f54
	defb 041h,03dh	; 8f56
	defb 060h,060h	; 8f58
	defb 057h,058h	; 8f5a
	defb 059h,05ah	; 8f5c

; ----------------------------------------------------------------------
; DATOS cifras_jugador: Del dos al diez en kanji, 8 x 16
;   0x8f5e..0x8fee  (144 bytes)
DATA_cifras_jugador:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,083h,083h,0ffh,0ffh,0ffh,0ffh,001h,001h,0ffh	; 8f5e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,083h,083h,0ffh,0ffh,083h,083h,0ffh,0ffh,001h,001h,0ffh	; 8f6e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,001h,001h,055h,055h,055h,031h,031h,07ch,001h,001h,0ffh	; 8f7e  .......UUU11|...
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,083h,083h,0efh,0efh,083h,083h,0ebh,0ebh,000h,000h,0ffh	; 8f8e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0c7h,0c7h,0ffh,001h,001h,0ffh,0d3h,093h,091h,039h,03dh,0ffh	; 8f9e  .............9=.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0cfh,0cfh,0cfh,001h,000h,0cfh,0cdh,0c9h,0c1h,0c1h,0ffh	; 8fae  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,093h,093h,093h,093h,093h,011h,039h,039h,039h,039h,0ffh	; 8fbe  ...........9999.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0cfh,0cfh,0cfh,001h,001h,0c9h,0c9h,089h,018h,018h,0ffh	; 8fce  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0cfh,0cfh,0cfh,003h,001h,0cfh,0cfh,0cfh,0cfh,0efh,0ffh	; 8fde  ................

; ----------------------------------------------------------------------
; DATOS cifras_ordenador: Lo mismo, del reves
;   0x8fee..0x907e  (144 bytes)
DATA_cifras_ordenador:
	defb 0ffh,080h,080h,0ffh,0ffh,0ffh,0ffh,0c1h,0c1h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 8fee  ................
	defb 0ffh,080h,080h,0ffh,0ffh,0c1h,0c1h,0ffh,0ffh,0c1h,0c1h,0ffh,0ffh,0ffh,0ffh,0ffh	; 8ffe  ................
	defb 0ffh,080h,080h,0beh,08ch,08ch,0aah,0aah,0aah,080h,080h,0ffh,0ffh,0ffh,0ffh,0ffh	; 900e  ................
	defb 0ffh,000h,000h,0d7h,0d7h,0c1h,0c1h,0f7h,0f7h,0c1h,0c1h,0ffh,0ffh,0ffh,0ffh,0ffh	; 901e  ................
	defb 0ffh,0bch,09ch,089h,0c9h,0cbh,0ffh,080h,080h,0ffh,0e3h,0e3h,0ffh,0ffh,0ffh,0ffh	; 902e  ................
	defb 0ffh,083h,083h,093h,0b3h,0f3h,000h,080h,0f3h,0f3h,0f3h,0ffh,0ffh,0ffh,0ffh,0ffh	; 903e  ................
	defb 0ffh,09ch,09ch,09ch,09ch,088h,0c9h,0c9h,0c9h,0c9h,0c9h,0ffh,0ffh,0ffh,0ffh,0ffh	; 904e  ................
	defb 0ffh,018h,018h,091h,093h,093h,080h,080h,0f3h,0f3h,0f3h,0ffh,0ffh,0ffh,0ffh,0ffh	; 905e  ................
	defb 0ffh,0f7h,0f3h,0f3h,0f3h,0f3h,080h,0c0h,0f3h,0f3h,0f3h,0ffh,0ffh,0ffh,0ffh,0ffh	; 906e  ................

; ----------------------------------------------------------------------
; DATOS cifras: Del 0 al 9, 8 x 16: el numero de jugada
;   0x907e..0x911e  (160 bytes)
DATA_cifras:
	defb 000h,038h,07ch,06ch,0c6h,0c6h,0c6h,082h,082h,0c6h,0c6h,0c6h,06ch,07ch,038h,000h	; 907e  .8|l........l|8.
	defb 000h,018h,038h,078h,018h,018h,018h,018h,018h,018h,018h,018h,018h,07eh,07eh,000h	; 908e  ..8x.........~~.
	defb 000h,038h,07ch,0ech,0c6h,006h,00eh,01ch,018h,070h,0e0h,0c6h,0c6h,0feh,0feh,000h	; 909e  .8|......p......
	defb 000h,078h,07ch,0cch,0c6h,086h,00eh,03ch,03ch,00eh,086h,0c6h,0cch,07ch,078h,000h	; 90ae  .x|....<<....|x.
	defb 000h,060h,060h,060h,06ch,0ech,0cch,0cch,0cch,0feh,0feh,00ch,00ch,00ch,018h,000h	; 90be  .```l...........
	defb 000h,0feh,0c6h,0c0h,080h,080h,0f8h,0fch,0ceh,006h,006h,006h,0ceh,0fch,078h,000h	; 90ce  ..............x.
	defb 000h,07eh,0e6h,0c0h,080h,080h,0b8h,0feh,0eeh,0c6h,0c6h,0c6h,0eeh,0feh,078h,000h	; 90de  .~............x.
	defb 000h,0feh,0feh,0c6h,006h,00eh,00ch,018h,018h,030h,030h,030h,030h,030h,030h,000h	; 90ee  .........000000.
	defb 000h,038h,0feh,0eeh,0c6h,0c6h,0eeh,038h,0eeh,0c6h,0c6h,0c6h,0eeh,0feh,038h,000h	; 90fe  .8.....8......8.
	defb 000h,03ch,0feh,0eeh,0c6h,0c6h,0c6h,0eeh,0feh,03ah,002h,002h,006h,0ceh,0fch,000h	; 910e  .<.......:......

; ----------------------------------------------------------------------
; DATOS letras_jaque: "oute" en su recuadro, 32 x 16, por columnas
;   0x911e..0x915e  (64 bytes)
DATA_letras_jaque:
	defb 0ffh,0ffh,0c0h,0c3h,0cfh,0c0h,0c0h,0c3h,0c3h,0c0h,0c0h,0cfh,0deh,0c0h,0ffh,0ffh	; 911e  ................
	defb 0ffh,0ffh,000h,0f8h,0f0h,0c0h,0c0h,0f0h,0f0h,0c0h,0c0h,0feh,01eh,000h,0ffh,0ffh	; 912e  ................
	defb 0ffh,0ffh,000h,007h,01fh,001h,03fh,001h,001h,07fh,001h,019h,00fh,000h,0ffh,0ffh	; 913e  ......?.........
	defb 0ffh,0ffh,0c3h,083h,083h,083h,0f3h,083h,093h,0fbh,083h,083h,003h,003h,0ffh,0ffh	; 914e  ................

; ----------------------------------------------------------------------
; DATOS relleno_3: Relleno que no lee nadie, igual que el de 0x406C: lo que
;   habia en la memoria
;   0x915e..0xc000  (11938 bytes)
DATA_relleno_3:
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,073h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 915e  ...........s.............
	defb 000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,076h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9177  ...........v.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,079h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9190  ...........y.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,07ch,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 91a9  ...........|.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,07fh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 91c2  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,082h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh	; 91db  .........................
	defb 000h,0ffh,000h,0ffh,012h,0ffh,000h,0ffh,000h,0ffh,000h,085h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 91f4  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,088h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 920d  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,08bh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9226  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,08eh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 923f  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,091h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9258  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,000h,0ffh,000h,094h,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9271  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,097h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 928a  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,09ah,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 92a3  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,09dh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 92bc  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0a0h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 92d5  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,010h,0a3h,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 92ee  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0a6h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9307  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0a9h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9320  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ach,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9339  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0afh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9352  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0b2h,000h,0efh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; 936b  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0b5h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9384  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0b8h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 939d  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0bbh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 93b6  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0beh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 93cf  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0c1h,000h,0ffh,000h,0ffh,010h,0ffh,000h,0ffh,000h,0ffh,000h,0dfh,0ffh	; 93e8  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0c4h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9401  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0c7h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 941a  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0cah,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9433  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0cdh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 944c  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0d0h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9465  .........................
	defb 0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0d3h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 947e  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0d6h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9497  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0d9h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 94b0  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0dch,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 94c9  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0dfh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 94e2  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0e2h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 94fb  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0e5h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9514  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0e8h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 952d  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ebh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9546  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0eeh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 955f  .........................
	defb 0efh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0f1h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9578  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0f4h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9591  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0f7h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 95aa  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0fah,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 95c3  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 95dc  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 95f5  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,003h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 960e  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,006h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9627  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,009h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9640  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,00ch,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9659  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0edh,000h,0ffh,000h,0ffh,00fh,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9672  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,012h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 968b  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,015h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 96a4  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,018h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 96bd  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,01bh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 96d6  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,01eh,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0fbh,000h,0ffh,000h	; 96ef  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,021h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9708  ...........!.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,024h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9721  ...........$.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,027h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 973a  ...........'.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,02ah,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9753  ...........*.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,02dh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,004h	; 976c  ...........-.............
	defb 0dfh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0dfh,000h,0ffh,030h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9785  ...........0.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,033h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 979e  ...........3.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,036h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 97b7  ...........6.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,039h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 97d0  ...........9.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,03ch,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0dfh,0ffh,000h	; 97e9  ...........<.............
	defb 0ffh,000h,0f7h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,03fh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9802  ...........?.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,042h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 981b  ...........B.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,045h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9834  ...........E.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,048h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 984d  ...........H.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,04bh,0ffh,000h,0ffh,000h,0ffh,000h,0efh,000h,0ffh,000h,0ffh,000h,0ffh	; 9866  ...........K.............
	defb 002h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,04eh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 987f  ...........N.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,051h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9898  ...........Q.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,054h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 98b1  ...........T.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,057h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 98ca  ...........W.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,05ah,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,012h,0ffh,000h,0ffh	; 98e3  ...........Z.............
	defb 000h,0ffh,000h,0dfh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,05dh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 98fc  ...........].............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,060h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9915  ...........`.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,063h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 992e  ...........c.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,066h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9947  ...........f.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,069h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0edh	; 9960  ...........i.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,06ch,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9979  ...........l.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,06fh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9992  ...........o.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,072h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 99ab  ...........r.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,075h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 99c4  ...........u.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,078h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 99dd  ...........x.............
	defb 000h,0ffh,010h,0ffh,000h,0ffh,000h,0ffh,000h,0dfh,0ffh,07bh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 99f6  ...........{.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,07eh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9a0f  ...........~.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,081h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9a28  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,084h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9a41  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,087h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9a5a  .........................
	defb 000h,0ffh,000h,0ffh,000h,0efh,000h,0ffh,000h,0ffh,000h,08ah,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9a73  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,08dh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9a8c  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,090h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9aa5  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,093h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9abe  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,096h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9ad7  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,099h,000h,0ffh,000h,0dfh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9af0  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,09ch,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9b09  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,09fh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9b22  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0a2h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9b3b  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0a5h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9b54  .........................
	defb 000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0a8h,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh	; 9b6d  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0abh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9b86  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0aeh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9b9f  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0b1h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9bb8  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0b4h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9bd1  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0b7h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0dfh,0ffh,000h,0ffh	; 9bea  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0bah,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9c03  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0bdh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9c1c  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0c0h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9c35  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0c3h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9c4e  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0c6h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9c67  .........................
	defb 000h,0ffh,000h,0ffh,008h,0ffh,000h,0ffh,000h,0ffh,000h,0c9h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9c80  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0cch,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9c99  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0cfh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9cb2  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0d2h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9ccb  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0d5h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9ce4  .........................
	defb 0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0d8h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9cfd  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0dbh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9d16  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0deh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9d2f  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0e1h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9d48  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0e4h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9d61  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,002h,000h,0ffh,000h,0ffh,000h,0e7h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9d7a  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0eah,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9d93  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0edh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9dac  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0f0h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9dc5  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0f3h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9dde  .........................
	defb 0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0f6h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9df7  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0f9h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9e10  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fch,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9e29  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9e42  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,002h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9e5b  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,005h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9e74  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,008h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9e8d  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,00bh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9ea6  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,00eh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9ebf  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,011h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9ed8  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,012h,0ffh,000h,0ffh,014h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0fbh,000h,0ffh,000h,0ffh,000h	; 9ef1  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,017h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9f0a  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,01ah,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9f23  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,01dh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9f3c  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,020h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9f55  ........... .............
	defb 0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,023h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9f6e  ...........#.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,026h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9f87  ...........&.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,029h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9fa0  ...........).............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,02ch,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9fb9  ...........,.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,02fh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9fd2  .........../.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,032h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0dfh,0ffh,000h,0ffh,000h	; 9feb  ...........2.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,035h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a004  ...........5.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,038h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a01d  ...........8.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,03bh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a036  ...........;.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,03eh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a04f  ...........>.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,041h,0ffh,000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h	; a068  ...........A.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,044h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a081  ...........D.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,047h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a09a  ...........G.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,04ah,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a0b3  ...........J.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,04dh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a0cc  ...........M.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,050h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a0e5  ...........P.............
	defb 000h,0ffh,0ffh,000h,0ffh,000h,0fbh,000h,0ffh,000h,0ffh,053h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a0fe  ...........S.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,056h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a117  ...........V.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,059h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a130  ...........Y.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,05ch,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a149  ...........\.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,05fh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0efh,000h,0ffh	; a162  ..........._.............
	defb 000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,062h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a17b  ...........b.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,065h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a194  ...........e.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,068h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a1ad  ...........h.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,06bh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a1c6  ...........k.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,06eh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a1df  ...........n.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,071h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a1f8  ...........q.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,074h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a211  ...........t.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,077h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a22a  ...........w.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,07ah,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a243  ...........z.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,07dh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a25c  ...........}.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,080h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a275  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,083h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a28e  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,086h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a2a7  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,089h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a2c0  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,08ch,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a2d9  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,08fh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a2f2  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,092h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a30b  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,095h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a324  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,098h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a33d  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,09bh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a356  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,09eh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a36f  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0a1h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a388  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0a4h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a3a1  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0a7h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a3ba  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0aah,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a3d3  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0adh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0dfh,0ffh,000h,0ffh,000h,0ffh	; a3ec  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0b0h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a405  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0b3h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a41e  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0b6h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a437  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0b9h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a450  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0bch,000h,0ffh,000h,0edh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh	; a469  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0bfh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a482  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0c2h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a49b  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0c5h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a4b4  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0c8h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a4cd  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0cbh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a4e6  .........................
	defb 0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ceh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a4ff  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0d1h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a518  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0d4h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a531  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0d7h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a54a  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0dah,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,000h,0ffh,000h	; a563  .........................
	defb 0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ddh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a57c  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0e0h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a595  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0e3h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a5ae  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0e6h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a5c7  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0e9h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h	; a5e0  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ech,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a5f9  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0efh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a612  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0f2h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a62b  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0f5h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a644  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0f8h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a65d  .........................
	defb 0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0fbh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a676  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0feh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a68f  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,001h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a6a8  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,004h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a6c1  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,007h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a6da  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,00ah,0dfh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a6f3  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,00dh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a70c  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,010h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a725  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,013h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a73e  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,016h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a757  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,019h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a770  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,01ch,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a789  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,01fh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a7a2  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,022h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a7bb  ...........".............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,025h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a7d4  ...........%.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,028h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h	; a7ed  ...........(.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,02bh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a806  ...........+.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,02eh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a81f  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,031h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a838  ...........1.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,034h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a851  ...........4.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,037h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; a86a  ...........7.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,03ah,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a883  ...........:.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,03dh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a89c  ...........=.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,040h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a8b5  ...........@.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,043h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a8ce  ...........C.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,046h,0ffh,000h,0ffh,000h,0ffh,010h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a8e7  ...........F.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,049h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a900  ...........I.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,04ch,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a919  ...........L.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,04fh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a932  ...........O.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,052h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a94b  ...........R.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,055h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a964  ...........U.............
	defb 000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,058h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a97d  ...........X.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,05bh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a996  ...........[.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,05eh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a9af  ...........^.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,061h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a9c8  ...........a.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,064h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh	; a9e1  ...........d.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,067h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a9fa  ...........g.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,06ah,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aa13  ...........j.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,06dh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; aa2c  ...........m.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,070h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aa45  ...........p.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,073h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; aa5e  ...........s.............
	defb 000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,076h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; aa77  ...........v.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,079h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aa90  ...........y.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,07ch,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; aaa9  ...........|.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,07fh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aac2  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,082h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; aadb  .........................
	defb 000h,0ffh,000h,0ffh,010h,0ffh,000h,0ffh,000h,0ffh,000h,085h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; aaf4  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,088h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ab0d  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,08bh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ab26  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,08eh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ab3f  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,091h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ab58  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0efh,000h,0ffh,000h,094h,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ab71  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,097h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ab8a  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,09ah,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; aba3  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,09dh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; abbc  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0a0h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; abd5  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0a3h,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; abee  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0a6h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ac07  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0a9h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ac20  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ach,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ac39  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0afh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ac52  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0b2h,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh	; ac6b  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0b5h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ac84  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0b8h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ac9d  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0bbh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; acb6  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0beh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; accf  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0c1h,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh	; ace8  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0c4h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ad01  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0c7h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ad1a  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0cah,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ad33  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0cdh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ad4c  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0d0h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0edh,000h,0ffh,000h,0ffh,000h	; ad65  .........................
	defb 0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0d3h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ad7e  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0d6h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ad97  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0d9h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; adb0  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0dch,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; adc9  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0dfh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ade2  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0f7h,000h,0e2h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; adfb  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0e5h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ae14  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0e8h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ae2d  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ebh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ae46  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0eeh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ae5f  .........................
	defb 0edh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0f1h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ae78  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0f4h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ae91  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0f7h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aeaa  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0fah,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; aec3  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aedc  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; aef5  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,003h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; af0e  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,006h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; af27  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,009h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; af40  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,00ch,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; af59  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0efh,000h,0ffh,000h,0ffh,00fh,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; af72  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,012h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; af8b  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,015h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; afa4  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,018h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; afbd  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,01bh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; afd6  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,01eh,0ffh,000h,0ffh,000h,0fbh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; afef  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,021h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b008  ...........!.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,024h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b021  ...........$.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,027h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b03a  ...........'.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,02ah,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b053  ...........*.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,02dh,0edh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h	; b06c  ...........-.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,030h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b085  ...........0.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,033h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b09e  ...........3.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,036h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b0b7  ...........6.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,039h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b0d0  ...........9.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,03ch,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h	; b0e9  ...........<.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,03fh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b102  ...........?.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,042h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b11b  ...........B.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,045h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b134  ...........E.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,048h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b14d  ...........H.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,04bh,0ffh,000h,0ffh,000h,0ffh,000h,0edh,000h,0ffh,000h,0ffh,000h,0ffh	; b166  ...........K.............
	defb 000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,04eh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b17f  ...........N.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,051h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b198  ...........Q.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,054h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b1b1  ...........T.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,057h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b1ca  ...........W.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,05ah,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh	; b1e3  ...........Z.............
	defb 000h,0ffh,000h,0dfh,0ffh,000h,0ffh,000h,0f7h,000h,0ffh,05dh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b1fc  ...........].............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,060h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b215  ...........`.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,063h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b22e  ...........c.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,066h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b247  ...........f.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,069h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b260  ...........i.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,06ch,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b279  ...........l.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,06fh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b292  ...........o.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,072h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b2ab  ...........r.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,075h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b2c4  ...........u.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,078h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b2dd  ...........x.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0dfh,0ffh,07bh,0ffh,000h,0fbh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b2f6  ...........{.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,07eh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b30f  ...........~.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,081h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b328  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,084h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b341  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,087h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b35a  .........................
	defb 000h,0ffh,000h,0ffh,000h,0efh,000h,0ffh,000h,0ffh,000h,08ah,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b373  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,08dh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b38c  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,090h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b3a5  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,093h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b3be  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,096h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b3d7  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,099h,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b3f0  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,09ch,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b409  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,09fh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b422  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0a2h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b43b  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0a5h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b454  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0a8h,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh	; b46d  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0abh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b486  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0aeh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b49f  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0b1h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b4b8  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0b4h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b4d1  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0b7h,000h,0ffh,010h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; b4ea  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0bah,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b503  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0bdh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b51c  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0c0h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b535  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0c3h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b54e  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0c6h,000h,0ffh,000h,0ffh,000h,0efh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b567  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0c9h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b580  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0cch,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b599  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0cfh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b5b2  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0d2h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b5cb  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0d5h,010h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,012h,0ffh,000h,0ffh,000h	; b5e4  .........................
	defb 0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0fbh,000h,0ffh,000h,0d8h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b5fd  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0dbh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b616  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0deh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b62f  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0e1h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b648  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0e4h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0efh,000h	; b661  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0e7h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b67a  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0eah,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b693  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0edh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b6ac  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0f0h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b6c5  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0f3h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b6de  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0dfh,0ffh,000h,0f6h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b6f7  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0f9h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b710  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fch,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b729  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b742  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,002h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b75b  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,005h,000h,0ffh,000h,0ffh,000h,0dfh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b774  .........................
	defb 0dfh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,008h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b78d  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,00bh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b7a6  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,00eh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b7bf  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,011h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b7d8  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,014h,0ffh,000h,0dfh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b7f1  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,017h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b80a  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,01ah,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b823  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,01dh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b83c  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,020h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b855  ........... .............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0edh,023h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0dfh,000h	; b86e  ...........#.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0dfh,000h,0ffh,000h,0ffh,026h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b887  ...........&.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,029h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b8a0  ...........).............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,02ch,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b8b9  ...........,.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,02fh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b8d2  .........../.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,032h,0ffh,012h,0ffh,000h,0ffh,000h,0ffh,000h,0dfh,0ffh,000h,0ffh,000h	; b8eb  ...........2.............
	defb 0f7h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,035h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b904  ...........5.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,038h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b91d  ...........8.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,03bh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b936  ...........;.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,03eh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b94f  ...........>.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,041h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h	; b968  ...........A.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,044h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b981  ...........D.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,047h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b99a  ...........G.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,04ah,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b9b3  ...........J.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,04dh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; b9cc  ...........M.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,050h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,010h,0ffh,000h,0ffh,000h,0ffh	; b9e5  ...........P.............
	defb 000h,0dfh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,053h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b9fe  ...........S.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,056h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ba17  ...........V.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,059h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ba30  ...........Y.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,05ch,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ba49  ...........\.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,05fh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ba62  ..........._.............
	defb 000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,062h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; ba7b  ...........b.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,065h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; ba94  ...........e.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,068h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; baad  ...........h.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,06bh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bac6  ...........k.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,06eh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; badf  ...........n.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,0ffh,000h,0ffh,071h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; baf8  ...........q.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,074h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bb11  ...........t.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,077h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bb2a  ...........w.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,07ah,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bb43  ...........z.............
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,07dh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bb5c  ...........}.............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,080h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bb75  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,083h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bb8e  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,086h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bba7  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,089h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bbc0  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,08ch,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh	; bbd9  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,08fh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bbf2  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,092h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bc0b  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,095h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bc24  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,098h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bc3d  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,09bh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bc56  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,09eh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,004h,0ffh,000h,0ffh	; bc6f  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0a1h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bc88  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0a4h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bca1  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0a7h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bcba  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0aah,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bcd3  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0adh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh	; bcec  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0b0h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bd05  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0b3h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bd1e  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0b6h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bd37  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0b9h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bd50  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0bch,000h,0ffh,000h,0efh,000h,0ffh,000h,0ffh,000h,0ffh,000h,040h,0ffh	; bd69  .......................@.
	defb 000h,0ffh,000h,0ffh,000h,0ffh,040h,0ffh,000h,0ffh,000h,0bfh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bd82  ......@..................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0c2h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bd9b  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0c5h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bdb4  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0c8h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bdcd  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0cbh,000h,0ffh,000h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,000h,0ffh,000h	; bde6  .........................
	defb 0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ceh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bdff  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0d1h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; be18  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0d4h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; be31  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0d7h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; be4a  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0dah,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; be63  .........................
	defb 0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ddh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; be7c  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0e0h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; be95  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0e3h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; beae  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0e6h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bec7  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0e9h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,002h	; bee0  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0dfh,0ffh,000h,0ffh,000h,0ech,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bef9  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0efh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bf12  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0f2h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bf2b  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0f5h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bf44  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0f8h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bf5d  .........................
	defb 0ffh,000h,0efh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0fbh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bf76  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0feh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bf8f  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,001h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bfa8  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,004h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bfc1  .........................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,007h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bfda  .........................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,00ah,0ffh	; bff3  .............
