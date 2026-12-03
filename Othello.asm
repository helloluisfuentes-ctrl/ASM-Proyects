; Documentacion OTHELLO
; ITCR
; IC3101 Arquitectura de Computadores
; Segundo Semestre 2026
; Estudiante: Luis Carlos Fuentes Calvo 2026106554

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

;Manual de usuario:
;   Othello
;
;   Como se juega:
;   - Mueven primero las fichas negras. Una jugada es legal si encierra
;     una o mas fichas del oponente en linea recta  contra otra ficha propia; esas fichas se voltean.
;   - Gana quien tenga mas fichas cuando nadie pueda mover.
;   - Si un jugador no tiene jugadas pierde el turno (su marco parpadea).
;
;   Controles:
;   - Flechas : mueven el cursor rojo (tablero) o la opcion (menu)
;   - Enter : pone la ficha en el cursor (tablero) o ejecuta la
;                      opcion elegida (menu)
;   - Tab o Esc : pasan el foco entre el tablero y el menu
;   - Una jugada ilegal hace parpadear el cursor y no cambia nada
;   - Despues de cada jugada de la IA se espera una tecla: Tab o Esc van
;     al menu, cualquier otra tecla continua
;
;   Menu:
;   1. Triangulo : Modo de juego (regresa al tablero)
;   2. Flecha circular Resetear partida (vuelve al 2 contra 2)
;   3. Octagono y cuadrado: Cambiar jugadores. Octagono = Ser Humano ,cuadrado = IA
;   4. Letra i: Acerca de (cualquier tecla la cierra)
;   5. X : Salir al sistema operativo
;
;   Marcador:
;   El marco amarillo indica a quien le toca
;   al terminar la partida destella el marco del ganador

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

;Analisis de resultados
;   A - Concluido con exito


;#########################################################################
;MACROS
PUSHS Macro R1,R2,R3,R4,R5,R6,R7,R8,R9,R10
  IRP R, <R1,R2,R3,R4,R5,R6,R7,R8,R9,R10>
     IFNB <R>
        Push R
     EndIF
  EndM
EndM

POPS Macro R1,R2,R3,R4,R5,R6,R7,R8,R9,R10
  IRP R, <R1,R2,R3,R4,R5,R6,R7,R8,R9,R10>
     IFNB <R>
        Pop R
     EndIF
  EndM
EndM

Pause Macro N
Local Cic1, Cic2
     Push cx
     Mov cx, N
Cic1: Push cx
     Mov cx, N
Cic2: Nop
     Loop Cic2
     Pop cx
     Loop Cic1
     Pop cx
EndM
;#########################################################################



;#########################################################################
;CONSTANTES: paleta de los 16 colores VGA del modo 12h
C_Negro     Equ 0
C_Azul      Equ 1
C_Verde     Equ 2
C_Cian      Equ 3
C_Rojo      Equ 4
C_Magenta   Equ 5
C_Cafe      Equ 6
C_GrisCl    Equ 7
C_GrisOsc   Equ 8
C_AzulCl    Equ 9
C_VerdeCl   Equ 10
C_CianCl    Equ 11
C_RojoCl    Equ 12
C_MagentaCl Equ 13
C_Amarillo  Equ 14
C_Blanco    Equ 15

; Direcciones de LineDiag
D_Baja      Equ 0       ; "\"  columna +1, fila +1
D_Sube      Equ 1       ; "/"  columna +1, fila -1

; Contenido de las casillas
P_Vacia     Equ 0
P_Negra     Equ 1
P_Blanca    Equ 2

; Layout de la pantalla (640x480)
; El area de juego de la Ventana empieza 8 pixeles dentro de su borde
CELDA       Equ 50      ; Lado de cada casilla en pixeles
TAB_Lado    Equ 400     ; Lado del area de juego (8 * CELDA)
TAB_Fil     Equ 40      ; Fila del area de juego (esquina superior izq.)
TAB_Col     Equ 24      ; Columna del area de juego (esquina superior izq.)
; Panel del Marcador (arriba a la derecha)
MAR_Fil1    Equ 32
MAR_Col1    Equ 448
MAR_Fil2    Equ 200
MAR_Col2    Equ 624
; Panel del Menu (abajo a la derecha)
MEN_Fil1    Equ 216
MEN_Col1    Equ 448
MEN_Fil2    Equ 447
MEN_Col2    Equ 624
; Filas del Marcador: cada jugador tiene un recuadro de 68 de alto
MARK_FilN   Equ 46      ; Recuadro de las negras (arriba)
MARK_FilB   Equ 119     ; Recuadro de las blancas (abajo)
MARK_Col1   Equ 462     ; Columnas del recuadro
MARK_Col2   Equ 610
DIG_ColD    Equ 540     ; Columna de las decenas
DIG_ColU    Equ 576     ; Columna de las unidades
; Botones apilados del Menu (5 botones)
BTN_Fil0    Equ 229     ; Fila del primer boton
BTN_Alto    Equ 38      ; Alto de cada boton
BTN_Paso    Equ 42      ; Distancia entre botones (alto + 4 de separacion)
BTN_Col1    Equ 464
BTN_Col2    Equ 608
BTN_IconCol Equ 521     ; Columna de los iconos de 30x30 (centrados)
; Ventana "Acerca de" (300x180 centrada). Region que se guarda y restaura
AB_Fil1     Equ 150
AB_Col1     Equ 170
AB_Fil2     Equ 329
AB_Col2     Equ 469
AC_GatoFil  Equ 200     ; Gato de la firma (80x80)
AC_GatoCol  Equ 195
AC_PalFil   Equ 212     ; Palabra ARKY (4 letras de 34x56)
AC_PalCol   Equ 296
T_Parpadeo  Equ 3       ; Ticks (1/18.2 s) de cada fase de un parpadeo
;#########################################################################



;#########################################################################
Data Segment
    ; Parametros para los procedimientos graficos del profesor
    LH_Color db ?   ; Parametros para el procedimiento LineH
    LH_Col1  dw ?
    LH_Col2  dw ?
    LH_Fil   dw ?

    LV_Color db ?   ; Parametros para el procedimiento LineV
    LV_Fil1  dw ?
    LV_Fil2  dw ?
    LV_Col   dw ?

    Rc_Color db ?   ; Parametros para Rectangle y RSolid
    Rc_Fil1  dw ?
    Rc_Col1  dw ?
    Rc_Fil2  dw ?
    Rc_Col2  dw ?

    LD_Color db ?   ; Parametros para el procedimiento LineDiag
    LD_Fil   dw ?   ; Fila del punto inicial
    LD_Col   dw ?   ; Columna del punto inicial
    LD_Largo dw ?   ; Cantidad de pixeles de la linea
    LD_Dir   db ?   ; D_Baja o D_Sube

    Semilla  dw ?   ; Semilla para Randomize y RandomXor

    MatrixBoard db 64 Dup (0) ; Tablero 8x8 en memoria: indice = Fila*8 + Col
                              ; valores: P_Vacia, P_Negra, P_Blanca
    CursorRow   db 3          ; Fila del cursor (0..7)
    CursorCol   db 3          ; Columna del cursor (0..7)

    DC_Fil   dw ?   ; Salida de GetCellCoords: fila en pixeles de la casilla
    DC_Col   dw ?   ; Salida de GetCellCoords: columna en pixeles

    OC_Fil   dw ?   ; Parametros de DrawOcta (esquina superior izquierda)
    OC_Col   dw ?
    OC_Lado  dw ?   ; Lado del cuadrado que contiene al octagono
    OC_Corte dw ?   ; Cuanto se recortan las esquinas (diagonales de 45 grados)
    OC_Color db ?

    DD_Sombra db ?  ; Colores de la ficha para DrawDisco
    DD_Base   db ?
    DD_Brillo db ?

    ScoreNegra  db 2          ; Fichas negras en el tablero (0..64)
    ScoreBlanca db 2          ; Fichas blancas en el tablero (0..64)
    Turno       db P_Negra    ; Jugador que mueve: P_Negra o P_Blanca

    Seg_Fil    dw ?   ; Parametros de DrawDigit7Seg (esquina sup. izq. del digito)
    Seg_Col    dw ?
    Seg_Digito db ?   ; Digito a dibujar (0..9)

    ; Segmentos encendidos por digito. Bits: a=1 b=2 c=4 d=8 e=16 f=32 g=64
    ;   aaa
    ;  f   b
    ;   ggg
    ;  e   c
    ;   ddd
    SegTable db 3Fh, 06h, 5Bh, 4Fh, 66h, 6Dh, 7Dh, 07h, 7Fh, 6Fh

    ; Geometria de cada segmento (a..g) relativa al digito de 24x44:
    ; Fil1, Col1, Fil2, Col2 (segmentos de 5 pixeles de grosor)
    SegGeom  db  0, 3,  4, 20      ; a
             db  3,19, 21, 23      ; b
             db 23,19, 41, 23      ; c
             db 39, 3, 43, 20      ; d
             db 23, 0, 41,  4      ; e
             db  3, 0, 21,  4      ; f
             db 20, 3, 24, 20      ; g

    SR_Fil    dw ?    ; Parametros de DrawScoreRow
    SR_Score  db ?    ; Puntaje a mostrar (0..64)
    SR_Cat    db ?    ; P_Negra o P_Blanca: color del gato del jugador
    SR_Activo db ?    ; 1 si es el jugador en turno (marco amarillo)

    GT_Fil    dw ?    ; Parametros de DrawGato (esquina sup. izq. de 40x40)
    GT_Col    dw ?
    GT_Cuerpo db ?    ; Colores del gato
    GT_Ojos   db ?
    GT_Bigote db ?

    FocusMode  db 0   ; Foco del teclado: 0 = tablero, 1 = menu
    MenuOption db 0   ; Opcion del menu elegida (0..4)
    ModoJug    db 0   ; Quien juega: 0 SH-SH, 1 SH-IA, 2 IA-SH, 3 IA-IA
                      ; (primero negras, luego blancas)

    RB_Fil    dw ?    ; Punto base de RSolidRel (figuras relativas)
    RB_Col    dw ?
    IC_Fil    dw ?    ; Esquina sup. izq. del area de un icono (30x30)
    IC_Col    dw ?
    BT_Fil    dw ?    ; Fila superior del boton que se dibuja
    GL_Fil    dw ?    ; Parametros de DrawGlifo
    GL_Col    dw ?
    GL_Color  db ?
    GL_Tipo   db ?    ; 0 = SH, 1 = IA

    BG_Fil    dw ?    ; Parametros de DrawGatoGrande (area de 80x80)

    MV_Row    db ?    ; Jugada en estudio: fila, columna y jugador
    MV_Col    db ?
    MV_Jug    db ?
    JuegoTerminado db 0   ; 1 cuando ya nadie puede mover
    TurnoGanador   db 0   ; Mascara del ganador: 1 negras, 2 blancas, 3 empate

    ; Las 8 direcciones (N, NE, E, SE, S, SO, O, NO) como pasos de fila/columna
    DirRow db -1, -1, -1,  0, 0,  1, 1,  1
    DirCol db -1,  0,  1, -1, 1, -1, 0,  1
    BG_Col    dw ?

    ; Letras de la firma "ARKY": rectangulos (Fil1, Col1, Fil2, Col2)
    ; relativos a la esquina de cada letra (34x56); termina con 0FFh
    LetraA   db  0, 4, 7,29,   4, 0,55, 7,   4,26,55,33,  26, 8,33,25, 0FFh
    LetraR   db  0, 0, 7,25,   0, 0,55, 7,   4,26,27,33,  24, 0,31,29
             db 32,18,43,25,  44,26,55,33, 0FFh
    LetraK   db  0, 0,55, 7,   0,26,13,33,  14,18,27,25,  22, 8,33,17
             db 28,18,41,25,  42,26,55,33, 0FFh
    LetraY   db  0, 0,13, 7,   0,26,13,33,  14, 8,27,15,  14,18,27,25
             db 28,13,55,20, 0FFh
    LetraTabla dw Offset LetraA, Offset LetraR, Offset LetraK, Offset LetraY
Data EndS
;#########################################################################



;#########################################################################
Pila Segment Stack 'stack'
    dw 256 Dup (?)
Pila EndS
;#########################################################################



;#########################################################################
; Segmento extra donde se guardan los pixeles bajo la ventana "Acerca de":
; 300 x 180 pixeles, 2 por byte (4 bits cada uno) = 27000 bytes
Buffer Segment
    BgBuf db 27000 Dup (?)
Buffer EndS
;#########################################################################



;#########################################################################
Code Segment
;-------------------------------------------------------------------------
Assume DS:Data, SS:Pila, CS:Code, ES:Buffer
;-------------------------------------------------------------------------
;***RUTINAS***

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;SetGraphMode
    ;Input:
    ;   Ninguno
    ;Output:
    ;   Pone la pantalla en modo grafico 12h (640x480, 16 colores)
    SetGraphMode Proc Near
        Push ax
        Mov ax, 0012h
        Int 10h
        Pop ax
        Ret
    SetGraphMode EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;RestoreTextMode
    ;Input:
    ;   Ninguno
    ;Output:
    ;   Restaura el modo texto 03h (80x25)
    RestoreTextMode Proc Near
        Push ax
        Mov ax, 0003h
        Int 10h
        Pop ax
        Ret
    RestoreTextMode EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;Randomize
    ;Input:
    ;   Ninguno
    ;Output:
    ;   Semilla <- hora del sistema (centesimas y segundos)
    Randomize Proc Near
        PUSHS ax, cx, dx
        Mov ah, 2Ch             ; Pedimos la hora del sistema
        Int 21h                 ; dh = segundos, dl = centesimas
        Mov word ptr Semilla, dx
        POPS dx, cx, ax
        Ret
    Randomize EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;RandomXor
    ;Input:
    ;   bx <- Limite superior (exclusivo)
    ;   Semilla debe estar inicializada (llamar antes a Randomize)
    ;Output:
    ;   ax <- Numero seudoaleatorio entre 0 y bx-1 (algoritmo xorshift)
    RandomXor Proc Near
        PUSHS cx, dx
        Mov ax, Semilla         ; Calculamos la nueva semilla
        Mov cl, 7
        Mov dx, ax
        Shl dx, cl
        Xor ax, dx
        Mov cl, 9
        Mov dx, ax
        Shr dx, cl
        Xor ax, dx
        Mov cl, 8
        Mov dx, ax
        Shl dx, cl
        Xor ax, dx
        Mov Semilla, ax         ; Guardamos la semilla para el siguiente
        Xor dx, dx              ; Normalizamos al rango pedido en bx
        Div bx
        Mov ax, dx
        POPS dx, cx
        Ret
    RandomXor EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;PutPixel
    ;Input:
    ;   al <- Color (0..15)
    ;   cx <- Columna (0..639)
    ;   dx <- Fila (0..479)
    ;Output:
    ;   Pinta un pixel en pantalla (int 10h, ah = 0Ch)
    PutPixel Proc Near
        PUSHS ax, bx
        Xor bx, bx              ; Pagina 0
        Mov ah, 0Ch
        Int 10h
        POPS bx, ax
        Ret
    PutPixel EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;GetPixel
    ;Input:
    ;   cx <- Columna (0..639)
    ;   dx <- Fila (0..479)
    ;Output:
    ;   al <- Color del pixel leido (int 10h, ah = 0Dh)
    GetPixel Proc Near
        Push bx
        Xor bx, bx              ; Pagina 0
        Mov ah, 0Dh
        Int 10h
        Pop bx
        Ret
    GetPixel EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;LineH
    ;Input:
    ;   LH_Color <- Color de la linea (0..15)
    ;   LH_Col1  <- Columna inicial (0..639)
    ;   LH_Col2  <- Columna final (0..639)
    ;   LH_Fil   <- Fila (0..479)
    ;Output:
    ;   Despliega una linea horizontal. Si Col1 > Col2 las intercambia
    LineH Proc Near
        PUSHS ax, bx, cx, dx, si
        Xor bx, bx
        Mov ah, 0Ch
        Mov al, LH_Color
        Mov dx, LH_Fil
        Mov cx, LH_Col1
        Mov si, LH_Col2
        Cmp cx, si              ; Normalizamos: cx <= si
        Jle LH_Ciclo
        Xchg cx, si
    LH_Ciclo:
        Cmp cx, si
        Jg LH_Salir
        Int 10h
        Inc cx
        Jmp LH_Ciclo
    LH_Salir:
        POPS si, dx, cx, bx, ax
        Ret
    LineH EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;LineV
    ;Input:
    ;   LV_Color <- Color de la linea (0..15)
    ;   LV_Fil1  <- Fila inicial (0..479)
    ;   LV_Fil2  <- Fila final (0..479)
    ;   LV_Col   <- Columna (0..639)
    ;Output:
    ;   Despliega una linea vertical. Si Fil1 > Fil2 las intercambia
    LineV Proc Near
        PUSHS ax, bx, cx, dx, si
        Xor bx, bx
        Mov ah, 0Ch
        Mov al, LV_Color
        Mov dx, LV_Fil1
        Mov si, LV_Fil2
        Mov cx, LV_Col
        Cmp dx, si              ; Normalizamos: dx <= si
        Jle LV_Ciclo
        Xchg dx, si
    LV_Ciclo:
        Cmp dx, si
        Jg LV_Salir
        Int 10h
        Inc dx
        Jmp LV_Ciclo
    LV_Salir:
        POPS si, dx, cx, bx, ax
        Ret
    LineV EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;LineDiag
    ;Input:
    ;   LD_Color <- Color de la linea (0..15)
    ;   LD_Fil   <- Fila del punto inicial
    ;   LD_Col   <- Columna del punto inicial
    ;   LD_Largo <- Cantidad de pixeles a pintar
    ;   LD_Dir   <- D_Baja (\ : col+1, fil+1) o D_Sube (/ : col+1, fil-1)
    ;Output:
    ;   Despliega una linea a 45 grados moviendo columna y fila a la vez
    LineDiag Proc Near
        PUSHS ax, bx, cx, dx, si
        Xor bx, bx
        Mov ah, 0Ch
        Mov al, LD_Color
        Mov cx, LD_Col
        Mov dx, LD_Fil
        Mov si, LD_Largo
    LD_Ciclo:
        Cmp si, 0
        Je LD_Salir
        Int 10h
        Inc cx                  ; La columna siempre avanza
        Cmp LD_Dir, D_Sube
        Je LD_Arriba
        Inc dx                  ; "\" la fila baja
        Jmp LD_Sigue
    LD_Arriba:
        Dec dx                  ; "/" la fila sube
    LD_Sigue:
        Dec si
        Jmp LD_Ciclo
    LD_Salir:
        POPS si, dx, cx, bx, ax
        Ret
    LineDiag EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;Rectangle
    ;Input:
    ;   Rc_Color <- Color del marco (0..15)
    ;   Rc_Fil1, Rc_Col1 <- Esquina superior izquierda
    ;   Rc_Fil2, Rc_Col2 <- Esquina inferior derecha
    ;Output:
    ;   Despliega el marco de un rectangulo (sin relleno)
    Rectangle Proc Near
        Push ax
        Mov al, Rc_Color
        Mov LH_Color, al
        Mov ax, Rc_Fil1
        Mov LH_Fil, ax
        Mov ax, Rc_Col1
        Mov LH_Col1, ax
        Mov ax, Rc_Col2
        Mov LH_Col2, ax
        Call LineH              ; Borde superior
        Mov ax, Rc_Fil2
        Mov LH_Fil, ax
        Call LineH              ; Borde inferior
        Mov al, Rc_Color
        Mov LV_Color, al
        Mov ax, Rc_Fil1
        Mov LV_Fil1, ax
        Mov ax, Rc_Fil2
        Mov LV_Fil2, ax
        Mov ax, Rc_Col1
        Mov LV_Col, ax
        Call LineV              ; Borde izquierdo
        Mov ax, Rc_Col2
        Mov LV_Col, ax
        Call LineV              ; Borde derecho
        Pop ax
        Ret
    Rectangle EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;RSolid
    ;Input:
    ;   Rc_Color <- Color de relleno (0..15)
    ;   Rc_Fil1, Rc_Col1 <- Esquina superior izquierda
    ;   Rc_Fil2, Rc_Col2 <- Esquina inferior derecha
    ;Output:
    ;   Despliega un rectangulo solido (filas de LineH). Normaliza Fil1/Fil2
    RSolid Proc Near
        PUSHS ax, cx, si
        Mov al, Rc_Color
        Mov LH_Color, al
        Mov ax, Rc_Col1
        Mov LH_Col1, ax
        Mov ax, Rc_Col2
        Mov LH_Col2, ax
        Mov cx, Rc_Fil1
        Mov si, Rc_Fil2
        Cmp cx, si              ; Normalizamos: cx <= si
        Jle RS_Ciclo
        Xchg cx, si
    RS_Ciclo:
        Cmp cx, si
        Jg RS_Salir
        Mov LH_Fil, cx
        Call LineH
        Inc cx
        Jmp RS_Ciclo
    RS_Salir:
        POPS si, cx, ax
        Ret
    RSolid EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;Ventana
    ;Input:
    ;   Rc_Fil1, Rc_Col1 <- Esquina superior izquierda (Fil1<=Fil2, Col1<=Col2)
    ;   Rc_Fil2, Rc_Col2 <- Esquina inferior derecha
    ;Output:
    ;   Despliega una ventana azul en 3D (version del profesor, en azules):
    ;   borde blanco, linea azul claro, 5 capas azules, filo negro y fondo azul.
    ;   Rc_* queda modificado (encogido hacia el centro)
    Ventana Proc Near
        Push cx
        Mov Rc_Color, C_Blanco
        Call Rectangle
        Inc Rc_Fil1
        Dec Rc_Fil2
        Inc Rc_Col1
        Dec Rc_Col2
        Mov Rc_Color, C_AzulCl
        Call Rectangle
        Mov Rc_Color, C_Azul
        Mov cx, 5
    VT_Capas:
        Inc Rc_Fil1
        Dec Rc_Fil2
        Inc Rc_Col1
        Dec Rc_Col2
        Call Rectangle
        Loop VT_Capas
        Inc Rc_Fil1
        Dec Rc_Fil2
        Inc Rc_Col1
        Dec Rc_Col2
        Mov Rc_Color, C_Negro
        Call Rectangle
        Inc Rc_Fil1
        Dec Rc_Fil2
        Inc Rc_Col1
        Dec Rc_Col2
        Mov Rc_Color, C_Azul
        Call RSolid
        Pop cx
        Ret
    Ventana EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawFondo
    ;Input:
    ;   Ninguno
    ;Output:
    ;   Pinta toda la pantalla (640x480) de negro
    DrawFondo Proc Near
        Mov Rc_Color, C_Negro
        Mov Rc_Fil1, 0
        Mov Rc_Col1, 0
        Mov Rc_Fil2, 479
        Mov Rc_Col2, 639
        Call RSolid
        Ret
    DrawFondo EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawPanel
    ;Input:
    ;   Rc_Fil1, Rc_Col1, Rc_Fil2, Rc_Col2 <- Esquinas del panel
    ;Output:
    ;   Despliega un panel 3D azul (usa Ventana)
    DrawPanel Proc Near
        Call Ventana
        Ret
    DrawPanel EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawTablero
    ;Input:
    ;   Ninguno (usa las constantes TAB_*, CELDA)
    ;Output:
    ;   Despliega el panel 3D del tablero y dibuja el contenido del tablero
    ;   y las 64 casillas (ver DrawFullBoard)
    DrawTablero Proc Near
        PUSHS ax, cx
        ; --- Panel azul 3D; el area de juego queda 8 pixeles hacia adentro
        Mov Rc_Fil1, TAB_Fil - 8
        Mov Rc_Col1, TAB_Col - 8
        Mov Rc_Fil2, TAB_Fil + TAB_Lado + 7
        Mov Rc_Col2, TAB_Col + TAB_Lado + 7
        Call DrawPanel
        Call DrawFullBoard      ; Casillas ajedrezadas, fichas y cursor
        POPS cx, ax
        Ret
    DrawTablero EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawInterfaz
    ;Input:
    ;   Ninguno
    ;Output:
    ;   Despliega los 3 elementos: fondo, Tablero (izquierda),
    ;   Marcador (arriba derecha) y Menu (abajo derecha)
    DrawInterfaz Proc Near
        Call DrawFondo
        Call DrawTablero
        Mov Rc_Fil1, MAR_Fil1   ; Panel del Marcador
        Mov Rc_Col1, MAR_Col1
        Mov Rc_Fil2, MAR_Fil2
        Mov Rc_Col2, MAR_Col2
        Call DrawPanel
        Mov Rc_Fil1, MEN_Fil1   ; Panel del Menu
        Mov Rc_Col1, MEN_Col1
        Mov Rc_Fil2, MEN_Fil2
        Mov Rc_Col2, MEN_Col2
        Call DrawPanel
        Call ContarFichas
        Call DrawMarcador
        Call DrawMenu
        Ret
    DrawInterfaz EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawDigit7Seg
    ;Input:
    ;   Seg_Fil, Seg_Col <- Esquina superior izquierda del digito (24x44)
    ;   Seg_Digito       <- Digito a dibujar (0..9)
    ;Output:
    ;   Dibuja un digito de 7 segmentos relativo al punto base. Primero
    ;   pinta todos los segmentos apagados (rojo oscuro) y luego los
    ;   encendidos (rojo claro), para que no se pisen donde se traslapan
    DrawDigit7Seg Proc Near
        PUSHS ax, bx, dx, si, di
        Xor bh, bh
        Mov bl, Seg_Digito
        Mov dl, SegTable[bx]    ; dl = mascara de segmentos encendidos
        Xor di, di              ; di = pasada (0 apagados, 1 encendidos)
    SG_Pasada:
        Mov dh, dl              ; dh = copia de la mascara que se va rotando
        Xor si, si              ; si = segmento (0..6 = a..g)
    SG_Seg:
        Mov bx, si
        Shl bx, 1
        Shl bx, 1               ; bx = si * 4 (indice en SegGeom)
        Mov al, SegGeom[bx]
        Xor ah, ah
        Add ax, Seg_Fil
        Mov Rc_Fil1, ax
        Mov al, SegGeom[bx+1]
        Xor ah, ah
        Add ax, Seg_Col
        Mov Rc_Col1, ax
        Mov al, SegGeom[bx+2]
        Xor ah, ah
        Add ax, Seg_Fil
        Mov Rc_Fil2, ax
        Mov al, SegGeom[bx+3]
        Xor ah, ah
        Add ax, Seg_Col
        Mov Rc_Col2, ax
        Test dh, 1              ; Bit del segmento actual
        Jz SG_Apagado
        Cmp di, 1               ; Encendido: solo se pinta en la pasada 1
        Jne SG_Sig
        Mov Rc_Color, C_RojoCl
        Call RSolid
        Jmp SG_Sig
    SG_Apagado:
        Cmp di, 0               ; Apagado: solo se pinta en la pasada 0
        Jne SG_Sig
        Mov Rc_Color, C_GrisOsc ; Apagado: gris oscuro, se distingue del rojo
        Call RSolid
    SG_Sig:
        Shr dh, 1
        Inc si
        Cmp si, 7
        Jae SG_FinPasada        ; Trampolin: el ciclo es muy largo para Jb
        Jmp SG_Seg
    SG_FinPasada:
        Inc di
        Cmp di, 2
        Jae SG_Salir
        Jmp SG_Pasada
    SG_Salir:
        POPS di, si, dx, bx, ax
        Ret
    DrawDigit7Seg EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawGato
    ;Input:
    ;   GT_Fil, GT_Col <- Esquina superior izquierda del area de 40x40
    ;   GT_Cuerpo, GT_Ojos, GT_Bigote <- Colores del gato
    ;Output:
    ;   Dibuja una carita de gato sobre una base verde de 44x44: orejas
    ;   triangulares (LineH de ancho creciente), cabeza octagonal, ojos,
    ;   nariz y bigotes
    DrawGato Proc Near
        PUSHS ax, cx
        ; --- Base verde
        Mov Rc_Color, C_Verde
        Mov ax, GT_Fil
        Sub ax, 2
        Mov Rc_Fil1, ax
        Add ax, 43
        Mov Rc_Fil2, ax
        Mov ax, GT_Col
        Sub ax, 2
        Mov Rc_Col1, ax
        Add ax, 43
        Mov Rc_Col2, ax
        Call RSolid
        ; --- Orejas: en la fila k ocupan k+1 pixeles de ancho
        Mov al, GT_Cuerpo
        Mov LH_Color, al
        Xor cx, cx
    GA_Oreja:
        Mov ax, GT_Fil
        Add ax, cx
        Mov LH_Fil, ax
        Mov ax, GT_Col          ; Oreja izquierda: Col+4 .. Col+4+k
        Add ax, 4
        Mov LH_Col1, ax
        Add ax, cx
        Mov LH_Col2, ax
        Call LineH
        Mov ax, GT_Col          ; Oreja derecha: Col+35-k .. Col+35
        Add ax, 35
        Mov LH_Col2, ax
        Sub ax, cx
        Mov LH_Col1, ax
        Call LineH
        Inc cx
        Cmp cx, 10
        Jb GA_Oreja
        ; --- Cabeza: octagono de 32x32
        Mov ax, GT_Fil
        Add ax, 6
        Mov OC_Fil, ax
        Mov ax, GT_Col
        Add ax, 4
        Mov OC_Col, ax
        Mov OC_Lado, 32
        Mov OC_Corte, 6
        Mov al, GT_Cuerpo
        Mov OC_Color, al
        Call DrawOcta
        ; --- Ojos
        Mov al, GT_Ojos
        Mov Rc_Color, al
        Mov ax, GT_Fil
        Add ax, 16
        Mov Rc_Fil1, ax
        Add ax, 5
        Mov Rc_Fil2, ax
        Mov ax, GT_Col
        Add ax, 11
        Mov Rc_Col1, ax
        Add ax, 3
        Mov Rc_Col2, ax
        Call RSolid
        Mov ax, GT_Col
        Add ax, 25
        Mov Rc_Col1, ax
        Add ax, 3
        Mov Rc_Col2, ax
        Call RSolid
        ; --- Nariz
        Mov Rc_Color, C_MagentaCl
        Mov ax, GT_Fil
        Add ax, 24
        Mov Rc_Fil1, ax
        Inc ax
        Mov Rc_Fil2, ax
        Mov ax, GT_Col
        Add ax, 18
        Mov Rc_Col1, ax
        Add ax, 3
        Mov Rc_Col2, ax
        Call RSolid
        ; --- Bigotes (2 por lado)
        Mov al, GT_Bigote
        Mov LH_Color, al
        Mov ax, GT_Fil
        Add ax, 27
        Mov LH_Fil, ax
        Mov ax, GT_Col
        Add ax, 6
        Mov LH_Col1, ax
        Add ax, 8
        Mov LH_Col2, ax
        Call LineH
        Mov ax, GT_Col
        Add ax, 25
        Mov LH_Col1, ax
        Add ax, 8
        Mov LH_Col2, ax
        Call LineH
        Add LH_Fil, 3
        Call LineH
        Mov ax, GT_Col
        Add ax, 6
        Mov LH_Col1, ax
        Add ax, 8
        Mov LH_Col2, ax
        Call LineH
        POPS cx, ax
        Ret
    DrawGato EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawScoreRow
    ;Input:
    ;   SR_Fil    <- Fila superior del recuadro (68 de alto)
    ;   SR_Score  <- Puntaje (0..64)
    ;   SR_Cat    <- P_Negra o P_Blanca (gato del jugador)
    ;   SR_Activo <- 1 si es el turno de este jugador
    ;Output:
    ;   Recuadro negro con marco (amarillo si esta activo, gris si no),
    ;   gato a la izquierda y puntaje de 2 digitos (decenas y unidades)
    DrawScoreRow Proc Near
        PUSHS ax, bx, cx
        ; --- Fondo negro
        Mov Rc_Color, C_Negro
        Mov ax, SR_Fil
        Mov Rc_Fil1, ax
        Add ax, 67
        Mov Rc_Fil2, ax
        Mov Rc_Col1, MARK_Col1
        Mov Rc_Col2, MARK_Col2
        Call RSolid
        ; --- Marco de 3 pixeles de grosor
        Mov Rc_Color, C_GrisOsc
        Cmp SR_Activo, 0
        Je DS_Marco
        Mov Rc_Color, C_Amarillo
    DS_Marco:
        Mov cx, 3
    DS_Capa:
        Call Rectangle
        Inc Rc_Fil1
        Dec Rc_Fil2
        Inc Rc_Col1
        Dec Rc_Col2
        Loop DS_Capa
        ; --- Gato del jugador
        Mov ax, SR_Fil
        Add ax, 14
        Mov GT_Fil, ax
        Mov GT_Col, MARK_Col1 + 8
        Cmp SR_Cat, P_Negra
        Jne DS_Blanco
        Mov GT_Cuerpo, C_Negro
        Mov GT_Ojos, C_Amarillo
        Mov GT_Bigote, C_GrisCl
        Jmp DS_Gato
    DS_Blanco:
        Mov GT_Cuerpo, C_Blanco
        Mov GT_Ojos, C_Azul
        Mov GT_Bigote, C_GrisOsc
    DS_Gato:
        Call DrawGato
        ; --- Puntaje: decenas y unidades con el mismo procedimiento
        Mov ax, SR_Fil
        Add ax, 12
        Mov Seg_Fil, ax
        Xor ah, ah
        Mov al, SR_Score
        Mov bl, 10
        Div bl                  ; al = decenas, ah = unidades
        Mov Seg_Digito, al
        Mov Seg_Col, DIG_ColD
        Push ax
        Call DrawDigit7Seg
        Pop ax
        Mov Seg_Digito, ah
        Mov Seg_Col, DIG_ColU
        Call DrawDigit7Seg
        POPS cx, bx, ax
        Ret
    DrawScoreRow EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawMarcador
    ;Input:
    ;   ScoreNegra, ScoreBlanca, Turno
    ;Output:
    ;   Dibuja los dos recuadros de puntaje: negras arriba, blancas abajo
    DrawMarcador Proc Near
        Push ax
        Mov SR_Fil, MARK_FilN
        Mov al, ScoreNegra
        Mov SR_Score, al
        Mov SR_Cat, P_Negra
        Mov SR_Activo, 0
        Test Turno, P_Negra     ; Turno: bit 1 negras, bit 2 blancas
        Jz DM_Blancas
        Mov SR_Activo, 1
    DM_Blancas:
        Call DrawScoreRow
        Mov SR_Fil, MARK_FilB
        Mov al, ScoreBlanca
        Mov SR_Score, al
        Mov SR_Cat, P_Blanca
        Mov SR_Activo, 0
        Test Turno, P_Blanca
        Jz DM_Fin
        Mov SR_Activo, 1
    DM_Fin:
        Call DrawScoreRow
        Pop ax
        Ret
    DrawMarcador EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ContarFichas
    ;Input:
    ;   MatrixBoard
    ;Output:
    ;   ScoreNegra, ScoreBlanca <- cantidad de fichas de cada color
    ContarFichas Proc Near
        PUSHS ax, bx, cx, si
        Xor bx, bx              ; bl = negras, bh = blancas
        Xor si, si
        Mov cx, 64
    CF_Ciclo:
        Mov al, MatrixBoard[si]
        Cmp al, P_Negra
        Jne CF_Blanca
        Inc bl
        Jmp CF_Sig
    CF_Blanca:
        Cmp al, P_Blanca
        Jne CF_Sig
        Inc bh
    CF_Sig:
        Inc si
        Loop CF_Ciclo
        Mov ScoreNegra, bl
        Mov ScoreBlanca, bh
        POPS si, cx, bx, ax
        Ret
    ContarFichas EndP


; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;InitBoard
    ;Input:
    ;   Ninguno
    ;Output:
    ;   MatrixBoard <- vacio, con las 4 fichas centrales iniciales:
    ;   D4 y E5 blancas, E4 y D5 negras. Cursor en (3,3)
    InitBoard Proc Near
        PUSHS cx, si
        Mov cx, 64
        Xor si, si
    IB_Ciclo:
        Mov MatrixBoard[si], P_Vacia
        Inc si
        Loop IB_Ciclo
        Mov MatrixBoard[27], P_Blanca   ; D4 = fila 3, col 3 -> 3*8+3
        Mov MatrixBoard[28], P_Negra    ; E4 = fila 3, col 4 -> 3*8+4
        Mov MatrixBoard[35], P_Negra    ; D5 = fila 4, col 3 -> 4*8+3
        Mov MatrixBoard[36], P_Blanca   ; E5 = fila 4, col 4 -> 4*8+4
        Mov CursorRow, 3
        Mov CursorCol, 3
        POPS si, cx
        Ret
    InitBoard EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;GetCellCoords
    ;Input:
    ;   bl <- Fila de la casilla (0..7)
    ;   bh <- Columna de la casilla (0..7)
    ;Output:
    ;   DC_Fil <- TAB_Fil + Fila * CELDA   (pixel de la esquina sup. izq.)
    ;   DC_Col <- TAB_Col + Columna * CELDA
    GetCellCoords Proc Near
        PUSHS ax, dx
        Mov dl, CELDA
        Mov al, bl
        Mul dl                  ; ax = Fila * CELDA
        Add ax, TAB_Fil
        Mov DC_Fil, ax
        Mov al, bh
        Mul dl                  ; ax = Columna * CELDA
        Add ax, TAB_Col
        Mov DC_Col, ax
        POPS dx, ax
        Ret
    GetCellCoords EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawOcta
    ;Input:
    ;   OC_Fil, OC_Col <- Esquina superior izquierda del cuadrado contenedor
    ;   OC_Lado        <- Lado del cuadrado (en pixeles)
    ;   OC_Corte       <- Recorte de cada esquina (diagonal a 45 grados)
    ;   OC_Color       <- Color de relleno
    ;Output:
    ;   Despliega un octagono solido, una LineH por fila. El recorte de la
    ;   fila r es Corte-r arriba y Corte-(Lado-1-r) abajo (0 en el medio)
    DrawOcta Proc Near
        PUSHS ax, bx, cx, dx
        Mov al, OC_Color
        Mov LH_Color, al
        Xor cx, cx              ; cx = r (fila relativa)
    OC_Ciclo:
        Cmp cx, OC_Lado
        Jae OC_Salir
        Xor ax, ax              ; ax = recorte de esta fila
        Mov bx, OC_Corte
        Sub bx, cx              ; Corte - r
        Jle OC_Abajo
        Mov ax, bx              ; zona superior
        Jmp OC_Dibuja
    OC_Abajo:
        Mov bx, OC_Lado
        Dec bx
        Sub bx, cx              ; Lado - 1 - r
        Mov dx, OC_Corte
        Sub dx, bx              ; Corte - (Lado-1-r)
        Jle OC_Dibuja           ; zona media: recorte 0
        Mov ax, dx              ; zona inferior
    OC_Dibuja:
        Mov dx, OC_Fil
        Add dx, cx
        Mov LH_Fil, dx
        Mov dx, OC_Col
        Add dx, ax
        Mov LH_Col1, dx
        Mov dx, OC_Col
        Add dx, OC_Lado
        Dec dx
        Sub dx, ax
        Mov LH_Col2, dx
        Call LineH
        Inc cx
        Jmp OC_Ciclo
    OC_Salir:
        POPS dx, cx, bx, ax
        Ret
    DrawOcta EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawDisco
    ;Input:
    ;   DC_Fil, DC_Col <- Casilla donde se dibuja (ver GetCellCoords)
    ;   DD_Sombra, DD_Base, DD_Brillo <- Colores de la ficha
    ;Output:
    ;   Ficha octagonal 3D: octagono de sombra (40x40), octagono base
    ;   un poco mas chico arriba a la izquierda (deja la sombra abajo a la
    ;   derecha) y un pequeno octagono de brillo
    DrawDisco Proc Near
        Push ax
        Mov ax, DC_Fil
        Add ax, 5
        Mov OC_Fil, ax
        Mov ax, DC_Col
        Add ax, 5
        Mov OC_Col, ax
        Mov OC_Lado, 40         ; Sombra
        Mov OC_Corte, 12
        Mov al, DD_Sombra
        Mov OC_Color, al
        Call DrawOcta
        Mov OC_Lado, 37         ; Base
        Mov OC_Corte, 11
        Mov al, DD_Base
        Mov OC_Color, al
        Call DrawOcta
        Add OC_Fil, 4           ; Brillo
        Add OC_Col, 4
        Mov OC_Lado, 10
        Mov OC_Corte, 3
        Mov al, DD_Brillo
        Mov OC_Color, al
        Call DrawOcta
        Pop ax
        Ret
    DrawDisco EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawCursor
    ;Input:
    ;   DC_Fil, DC_Col <- Casilla donde se dibuja el cursor
    ;Output:
    ;   Marco rojo de 3 pixeles de grosor dentro de la casilla
    DrawCursor Proc Near
        PUSHS ax, cx
        Mov Rc_Color, C_RojoCl
        Mov ax, DC_Fil
        Inc ax
        Mov Rc_Fil1, ax
        Add ax, CELDA - 3
        Mov Rc_Fil2, ax
        Mov ax, DC_Col
        Inc ax
        Mov Rc_Col1, ax
        Add ax, CELDA - 3
        Mov Rc_Col2, ax
        Mov cx, 3
    DK_Ciclo:
        Call Rectangle
        Inc Rc_Fil1
        Dec Rc_Fil2
        Inc Rc_Col1
        Dec Rc_Col2
        Loop DK_Ciclo
        POPS cx, ax
        Ret
    DrawCursor EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawCell
    ;Input:
    ;   bl <- Fila de la casilla (0..7)
    ;   bh <- Columna de la casilla (0..7)
    ;Output:
    ;   Dibuja la casilla: fondo ajedrezado (verde si Fila+Col es par, verde
    ;   claro si es impar), la ficha que contenga MatrixBoard y, si es la
    ;   casilla del cursor, el marco rojo
    DrawCell Proc Near
        PUSHS ax, bx, cx, dx, si
        Call GetCellCoords
        Mov al, bl
        Add al, bh
        And al, 1               ; Paridad de Fila+Col
        Mov Rc_Color, C_Verde
        Jz DC_Pinta
        Mov Rc_Color, C_VerdeCl
    DC_Pinta:
        Mov ax, DC_Fil
        Mov Rc_Fil1, ax
        Add ax, CELDA - 1
        Mov Rc_Fil2, ax
        Mov ax, DC_Col
        Mov Rc_Col1, ax
        Add ax, CELDA - 1
        Mov Rc_Col2, ax
        Call RSolid
        Mov al, bl              ; Indice = Fila*8 + Col
        Mov cl, 3
        Shl al, cl
        Add al, bh
        Xor ah, ah
        Mov si, ax
        Mov al, MatrixBoard[si]
        Cmp al, P_Negra
        Je DC_Negra
        Cmp al, P_Blanca
        Je DC_Blanca
        Jmp DC_Cursor
    DC_Negra:
        Mov DD_Sombra, C_GrisOsc
        Mov DD_Base, C_Negro
        Mov DD_Brillo, C_GrisCl
        Call DrawDisco
        Jmp DC_Cursor
    DC_Blanca:
        Mov DD_Sombra, C_GrisOsc
        Mov DD_Base, C_Blanco
        Mov DD_Brillo, C_Blanco
        Call DrawDisco
    DC_Cursor:
        Cmp bl, CursorRow
        Jne DC_Salir
        Cmp bh, CursorCol
        Jne DC_Salir
        Call DrawCursor
    DC_Salir:
        POPS si, dx, cx, bx, ax
        Ret
    DrawCell EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawFullBoard
    ;Input:
    ;   Ninguno
    ;Output:
    ;   Dibuja las 64 casillas llamando a DrawCell
    DrawFullBoard Proc Near
        PUSHS bx
        Xor bl, bl              ; bl = fila
    DF_Fila:
        Xor bh, bh              ; bh = columna
    DF_Col:
        Call DrawCell
        Inc bh
        Cmp bh, 8
        Jb DF_Col
        Inc bl
        Cmp bl, 8
        Jb DF_Fila
        POPS bx
        Ret
    DrawFullBoard EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;MoverCursor
    ;Input:
    ;   ah <- Scan code de la tecla: 48h arriba, 50h abajo, 4Bh izq., 4Dh der.
    ;Output:
    ;   Mueve el cursor una casilla (sin salirse del tablero) y redibuja
    ;   solo la casilla anterior y la nueva
    MoverCursor Proc Near
        PUSHS bx
        Mov bl, CursorRow       ; Casilla actual, para borrarle el cursor
        Mov bh, CursorCol
        Cmp ah, 48h
        Jne MC_Abajo
        Cmp CursorRow, 0
        Je MC_Salir
        Dec CursorRow
        Jmp MC_Redibuja
    MC_Abajo:
        Cmp ah, 50h
        Jne MC_Izq
        Cmp CursorRow, 7
        Je MC_Salir
        Inc CursorRow
        Jmp MC_Redibuja
    MC_Izq:
        Cmp ah, 4Bh
        Jne MC_Der
        Cmp CursorCol, 0
        Je MC_Salir
        Dec CursorCol
        Jmp MC_Redibuja
    MC_Der:
        Cmp ah, 4Dh
        Jne MC_Salir
        Cmp CursorCol, 7
        Je MC_Salir
        Inc CursorCol
    MC_Redibuja:
        Call DrawCell           ; Casilla anterior, ya sin cursor
        Mov bl, CursorRow
        Mov bh, CursorCol
        Call DrawCell           ; Casilla nueva, con cursor
    MC_Salir:
        POPS bx
        Ret
    MoverCursor EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;RSolidRel
    ;Input:
    ;   RB_Fil, RB_Col   <- Punto base (esquina del icono o figura)
    ;   Rc_Color         <- Color
    ;   Rc_Fil1, Rc_Col1, Rc_Fil2, Rc_Col2 <- Esquinas RELATIVAS al punto base
    ;Output:
    ;   Suma el punto base a las esquinas y despliega un rectangulo solido.
    ;   Rc_* queda con las coordenadas absolutas
    RSolidRel Proc Near
        Push ax
        Mov ax, RB_Fil
        Add Rc_Fil1, ax
        Add Rc_Fil2, ax
        Mov ax, RB_Col
        Add Rc_Col1, ax
        Add Rc_Col2, ax
        Call RSolid
        Pop ax
        Ret
    RSolidRel EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawIconPlay
    ;Input:
    ;   IC_Fil, IC_Col <- Esquina superior izquierda del area de 30x30
    ;Output:
    ;   Triangulo "play" blanco pequeno (20 de alto), centrado y sin tocar
    ;   los bordes. Cada fila k mide 2*m pixeles, con m = k (mitad
    ;   superior) o 19-k (mitad inferior)
    DrawIconPlay Proc Near
        PUSHS ax, cx
        Mov LH_Color, C_Blanco
        Xor cx, cx
    IP_Fila:
        Mov ax, IC_Fil
        Add ax, 5
        Add ax, cx
        Mov LH_Fil, ax
        Mov ax, IC_Col
        Add ax, 6
        Mov LH_Col1, ax
        Mov ax, cx
        Cmp ax, 9
        Jbe IP_Ancho
        Mov ax, 19
        Sub ax, cx
    IP_Ancho:
        Shl ax, 1
        Add ax, LH_Col1
        Mov LH_Col2, ax
        Call LineH
        Inc cx
        Cmp cx, 20
        Jb IP_Fila
        POPS cx, ax
        Ret
    DrawIconPlay EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawIconReset
    ;Input:
    ;   IC_Fil, IC_Col <- Esquina superior izquierda del area de 30x30
    ;Output:
    ;   Flecha circular blanca: anillo octagonal al que se le recorta el
    ;   cuadrante superior derecho y se le pone una punta de flecha
    DrawIconReset Proc Near
        PUSHS ax, cx
        Mov ax, IC_Fil          ; Anillo exterior
        Add ax, 4
        Mov OC_Fil, ax
        Mov ax, IC_Col
        Add ax, 2
        Mov OC_Col, ax
        Mov OC_Lado, 26
        Mov OC_Corte, 8
        Mov OC_Color, C_Blanco
        Call DrawOcta
        Add OC_Fil, 4           ; Hueco interior
        Add OC_Col, 4
        Mov OC_Lado, 18
        Mov OC_Corte, 5
        Mov OC_Color, C_Negro
        Call DrawOcta
        Mov ax, IC_Fil          ; Recorte del cuadrante superior derecho
        Mov RB_Fil, ax
        Mov ax, IC_Col
        Mov RB_Col, ax
        Mov Rc_Color, C_Negro
        Mov Rc_Fil1, 4
        Mov Rc_Col1, 15
        Mov Rc_Fil2, 16
        Mov Rc_Col2, 27
        Call RSolidRel
        Mov LH_Color, C_Blanco  ; Punta de flecha apuntando a la derecha
        Xor cx, cx
    IR_Fila:
        Mov ax, IC_Fil
        Add ax, cx
        Mov LH_Fil, ax
        Mov ax, IC_Col
        Add ax, 14
        Mov LH_Col1, ax
        Mov ax, cx
        Cmp ax, 5
        Jbe IR_Ancho
        Mov ax, 11
        Sub ax, cx
    IR_Ancho:
        Shl ax, 1
        Add ax, LH_Col1
        Mov LH_Col2, ax
        Call LineH
        Inc cx
        Cmp cx, 12
        Jb IR_Fila
        POPS cx, ax
        Ret
    DrawIconReset EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawGlifo
    ;Input:
    ;   GL_Fil, GL_Col <- Esquina superior izquierda (area de 22x22)
    ;   GL_Color       <- C_Negro (jugador de las negras) o C_Blanco
    ;   GL_Tipo        <- 0 = Ser Humano (SH), 1 = Inteligencia Artificial (IA)
    ;Output:
    ;   Simbolo minimalista: octagono = SH, cuadrado = IA. La figura de las
    ;   blancas es blanca solida; la de las negras es negra con contorno blanco
    DrawGlifo Proc Near
        Push ax
        Mov ax, GL_Fil
        Mov OC_Fil, ax
        Mov Rc_Fil1, ax
        Add ax, 21
        Mov Rc_Fil2, ax
        Mov ax, GL_Col
        Mov OC_Col, ax
        Mov Rc_Col1, ax
        Add ax, 21
        Mov Rc_Col2, ax
        Mov OC_Lado, 22
        Mov OC_Corte, 6
        Mov OC_Color, C_Blanco
        Mov Rc_Color, C_Blanco
        Cmp GL_Tipo, 0          ; Figura exterior blanca
        Jne GG_CuadroB
        Call DrawOcta
        Jmp GG_Interior
    GG_CuadroB:
        Call RSolid
    GG_Interior:
        Cmp GL_Color, C_Negro   ; Solo las negras llevan interior negro
        Jne GG_Salir
        Mov ax, GL_Fil
        Add ax, 3
        Mov OC_Fil, ax
        Mov Rc_Fil1, ax
        Add ax, 15
        Mov Rc_Fil2, ax
        Mov ax, GL_Col
        Add ax, 3
        Mov OC_Col, ax
        Mov Rc_Col1, ax
        Add ax, 15
        Mov Rc_Col2, ax
        Mov OC_Lado, 16
        Mov OC_Corte, 4
        Mov OC_Color, C_Negro
        Mov Rc_Color, C_Negro
        Cmp GL_Tipo, 0
        Jne GG_CuadroN
        Call DrawOcta
        Jmp GG_Salir
    GG_CuadroN:
        Call RSolid
    GG_Salir:
        Pop ax
        Ret
    DrawGlifo EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawIconJug
    ;Input:
    ;   IC_Fil <- Fila superior del area del icono
    ;   ModoJug <- 0 SH-SH, 1 SH-IA, 2 IA-SH, 3 IA-IA (negras, blancas)
    ;Output:
    ;   Dos figuras: a la izquierda quien controla las negras y a la derecha
    ;   quien controla las blancas (octagono = SH, cuadrado = IA).
    ;   Bit 1 de ModoJug = negras son IA; bit 0 = blancas son IA
    DrawIconJug Proc Near
        Push ax
        Mov ax, IC_Fil
        Add ax, 4
        Mov GL_Fil, ax
        Mov GL_Color, C_Negro
        Mov al, ModoJug
        Shr al, 1
        And al, 1
        Mov GL_Tipo, al
        Mov GL_Col, 504
        Call DrawGlifo
        Mov GL_Color, C_Blanco
        Mov al, ModoJug
        And al, 1
        Mov GL_Tipo, al
        Mov GL_Col, 546
        Call DrawGlifo
        Pop ax
        Ret
    DrawIconJug EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawIconAcerca
    ;Input:
    ;   IC_Fil, IC_Col <- Esquina superior izquierda del area de 30x30
    ;Output:
    ;   Una "i" blanca (punto, tallo y dos serifas)
    DrawIconAcerca Proc Near
        Push ax
        Mov ax, IC_Fil
        Mov RB_Fil, ax
        Mov ax, IC_Col
        Mov RB_Col, ax
        Mov Rc_Color, C_Blanco
        Mov Rc_Fil1, 3          ; Punto de la i
        Mov Rc_Col1, 12
        Mov Rc_Fil2, 7
        Mov Rc_Col2, 17
        Call RSolidRel
        Mov Rc_Fil1, 12         ; Tallo
        Mov Rc_Col1, 12
        Mov Rc_Fil2, 26
        Mov Rc_Col2, 17
        Call RSolidRel
        Mov Rc_Fil1, 12         ; Serifa superior
        Mov Rc_Col1, 8
        Mov Rc_Fil2, 14
        Mov Rc_Col2, 17
        Call RSolidRel
        Mov Rc_Fil1, 24         ; Serifa inferior
        Mov Rc_Col1, 8
        Mov Rc_Fil2, 26
        Mov Rc_Col2, 21
        Call RSolidRel
        Pop ax
        Ret
    DrawIconAcerca EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawIconSalir
    ;Input:
    ;   IC_Fil, IC_Col <- Esquina superior izquierda del area de 30x30
    ;Output:
    ;   Una "X" blanca gruesa (5 pixeles) hecha con dos LineDiag
    ;   (una "\" y una "/") repetidas desplazadas una columna
    DrawIconSalir Proc Near
        PUSHS ax, cx
        Mov LD_Color, C_Blanco
        Mov LD_Largo, 22
        Xor cx, cx
    IS_Grosor:
        Mov ax, IC_Col
        Add ax, 3
        Add ax, cx
        Mov LD_Col, ax
        Mov ax, IC_Fil
        Add ax, 4
        Mov LD_Fil, ax
        Mov LD_Dir, D_Baja
        Call LineDiag
        Mov ax, IC_Fil
        Add ax, 25
        Mov LD_Fil, ax
        Mov LD_Dir, D_Sube
        Call LineDiag
        Inc cx
        Cmp cx, 5
        Jb IS_Grosor
        POPS cx, ax
        Ret
    DrawIconSalir EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawBoton
    ;Input:
    ;   bl <- Numero de opcion (0 Modo, 1 Resetear, 2 Jugadores, 3 Acerca, 4 Salir)
    ;Output:
    ;   Boton apilado: fondo negro, marco de 3 pixeles (amarillo si el menu
    ;   tiene el foco y es la opcion elegida, gris oscuro si no) e icono
    DrawBoton Proc Near
        PUSHS ax, bx, cx, dx
        Mov al, bl
        Xor ah, ah
        Mov dl, BTN_Paso
        Mul dl                  ; ax = opcion * BTN_Paso
        Add ax, BTN_Fil0
        Mov BT_Fil, ax
        Mov Rc_Color, C_Negro   ; Fondo del boton
        Mov Rc_Fil1, ax
        Add ax, BTN_Alto - 1
        Mov Rc_Fil2, ax
        Mov Rc_Col1, BTN_Col1
        Mov Rc_Col2, BTN_Col2
        Call RSolid
        Mov Rc_Color, C_GrisOsc ; Marco
        Cmp FocusMode, 1
        Jne DB_Marco
        Cmp bl, MenuOption
        Jne DB_Marco
        Mov Rc_Color, C_Amarillo
    DB_Marco:
        Mov cx, 3
    DB_Capa:
        Call Rectangle
        Inc Rc_Fil1
        Dec Rc_Fil2
        Inc Rc_Col1
        Dec Rc_Col2
        Loop DB_Capa
        Mov ax, BT_Fil          ; Icono centrado en el boton
        Add ax, 4
        Mov IC_Fil, ax
        Mov IC_Col, BTN_IconCol
        Cmp bl, 0
        Jne DB_Op1
        Call DrawIconPlay
        Jmp DB_Salir
    DB_Op1:
        Cmp bl, 1
        Jne DB_Op2
        Call DrawIconReset
        Jmp DB_Salir
    DB_Op2:
        Cmp bl, 2
        Jne DB_Op3
        Call DrawIconJug
        Jmp DB_Salir
    DB_Op3:
        Cmp bl, 3
        Jne DB_Op4
        Call DrawIconAcerca
        Jmp DB_Salir
    DB_Op4:
        Call DrawIconSalir
    DB_Salir:
        POPS dx, cx, bx, ax
        Ret
    DrawBoton EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawMenu
    ;Input:
    ;   FocusMode, MenuOption
    ;Output:
    ;   Dibuja los 5 botones apilados del menu
    DrawMenu Proc Near
        Push bx
        Xor bl, bl
    DM2_Ciclo:
        Call DrawBoton
        Inc bl
        Cmp bl, 5
        Jb DM2_Ciclo
        Pop bx
        Ret
    DrawMenu EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;TeclaMenu
    ;Input:
    ;   al <- Codigo ASCII de la tecla, ah <- scan code
    ;Output:
    ;   Flecha arriba/abajo: cambia MenuOption (circular) y redibuja el menu.
    ;   Enter: ejecuta la opcion elegida (Modo, Resetear, Jugadores, Acerca,
    ;   Salir). Carry = 1 si se eligio Salir al sistema operativo
    TeclaMenu Proc Near
        Push bx
        Cmp ah, 48h             ; Flecha arriba
        Jne TM_Abajo
        Dec MenuOption
        Jns TM_Redibuja
        Mov MenuOption, 4
        Jmp TM_Redibuja
    TM_Abajo:
        Cmp ah, 50h             ; Flecha abajo
        Jne TM_Enter
        Inc MenuOption
        Cmp MenuOption, 5
        Jb TM_Redibuja
        Mov MenuOption, 0
    TM_Redibuja:
        Call DrawMenu
        Jmp TM_Nada
    TM_Enter:
        Cmp al, 0Dh
        Je TM_EsEnter           ; Trampolin: TM_Nada queda lejos para Jne
        Jmp TM_Nada
    TM_EsEnter:
        Cmp MenuOption, 0       ; Modo de juego: devuelve el foco al tablero
        Jne TM_Op1
        Mov FocusMode, 0
        Call DrawMenu
        Jmp TM_Nada
    TM_Op1:
        Cmp MenuOption, 1       ; Resetear partida: vuelve al 2 vs 2
        Jne TM_Op2
        Call InitBoard
        Mov Turno, P_Negra
        Mov JuegoTerminado, 0
        Call DrawFullBoard
        Call ContarFichas
        Call DrawMarcador
        Jmp TM_Nada
    TM_Op2:
        Cmp MenuOption, 2       ; Cambiar jugadores: cicla SH/IA
        Jne TM_Op3
        Inc ModoJug
        And ModoJug, 3
        Mov bl, 2
        Call DrawBoton
        Jmp TM_Nada
    TM_Op3:
        Cmp MenuOption, 3       ; Acerca de: ventana con la firma
        Jne TM_Op4
        Call ShowAcercaDe
        Jmp TM_Nada
    TM_Op4:
        Stc                     ; Salir: avisa al programa principal
        Pop bx
        Ret
    TM_Nada:
        Clc
        Pop bx
        Ret
    TeclaMenu EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;SaveBg
    ;Input:
    ;   Ninguno (usa la region AB_Fil1..AB_Fil2, AB_Col1..AB_Col2)
    ;Output:
    ;   Buffer:BgBuf <- los pixeles de la region, 2 por byte (4 bits cada
    ;   uno): el pixel de la izquierda en el nibble alto, el de la derecha
    ;   en el bajo. Se lee con GetPixel (int 10h, ah = 0Dh)
    SaveBg Proc Near
        PUSHS ax, bx, cx, dx, di, es
        Mov ax, Buffer
        Mov es, ax
        Xor di, di
        Mov dx, AB_Fil1
    SB_Fila:
        Mov cx, AB_Col1
    SB_Col:
        Call GetPixel           ; Pixel izquierdo -> nibble alto
        Mov bl, al
        Shl bl, 1
        Shl bl, 1
        Shl bl, 1
        Shl bl, 1
        Inc cx
        Call GetPixel           ; Pixel derecho -> nibble bajo
        Or al, bl
        Mov es:[di], al
        Inc di
        Inc cx
        Cmp cx, AB_Col2 + 1
        Jb SB_Col
        Inc dx
        Cmp dx, AB_Fil2 + 1
        Jb SB_Fila
        POPS es, di, dx, cx, bx, ax
        Ret
    SaveBg EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;RestoreBg
    ;Input:
    ;   Buffer:BgBuf <- region guardada por SaveBg
    ;Output:
    ;   Vuelve a pintar la region exactamente como estaba (PutPixel)
    RestoreBg Proc Near
        PUSHS ax, bx, cx, dx, di, es
        Mov ax, Buffer
        Mov es, ax
        Xor di, di
        Mov dx, AB_Fil1
    RS2_Fila:
        Mov cx, AB_Col1
    RS2_Col:
        Mov al, es:[di]
        Mov bl, al              ; bl conserva el byte (PutPixel respeta bx)
        Shr al, 1               ; Nibble alto -> pixel izquierdo
        Shr al, 1
        Shr al, 1
        Shr al, 1
        Call PutPixel
        Inc cx
        Mov al, bl
        And al, 0Fh             ; Nibble bajo -> pixel derecho
        Call PutPixel
        Inc di
        Inc cx
        Cmp cx, AB_Col2 + 1
        Jb RS2_Col
        Inc dx
        Cmp dx, AB_Fil2 + 1
        Jb RS2_Fila
        POPS es, di, dx, cx, bx, ax
        Ret
    RestoreBg EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawRectList
    ;Input:
    ;   si       <- Direccion de una lista de rectangulos: bloques de 4 bytes
    ;               (Fil1, Col1, Fil2, Col2) relativos al punto base,
    ;               terminada con el byte 0FFh
    ;   RB_Fil, RB_Col <- Punto base
    ;   Rc_Color <- Color
    ;Output:
    ;   Dibuja todos los rectangulos de la lista con RSolidRel
    DrawRectList Proc Near
        PUSHS ax, si
    RL_Ciclo:
        Mov al, [si]
        Cmp al, 0FFh
        Je RL_Fin
        Xor ah, ah
        Mov Rc_Fil1, ax
        Mov al, [si+1]
        Xor ah, ah
        Mov Rc_Col1, ax
        Mov al, [si+2]
        Xor ah, ah
        Mov Rc_Fil2, ax
        Mov al, [si+3]
        Xor ah, ah
        Mov Rc_Col2, ax
        Call RSolidRel
        Add si, 4
        Jmp RL_Ciclo
    RL_Fin:
        POPS si, ax
        Ret
    DrawRectList EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawLetra
    ;Input:
    ;   si <- Lista de rectangulos de la letra (ver DrawRectList)
    ;   RB_Fil, RB_Col <- Esquina superior izquierda de la letra (34x56)
    ;Output:
    ;   Letra amarilla con sombra roja desplazada 3 pixeles (efecto 3D)
    DrawLetra Proc Near
        Add RB_Fil, 3
        Add RB_Col, 3
        Mov Rc_Color, C_RojoCl
        Call DrawRectList
        Sub RB_Fil, 3
        Sub RB_Col, 3
        Mov Rc_Color, C_Amarillo
        Call DrawRectList
        Ret
    DrawLetra EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawPalabra
    ;Input:
    ;   Ninguno (usa LetraTabla y las constantes AC_PalFil, AC_PalCol)
    ;Output:
    ;   Dibuja la palabra ARKY con cuatro letras separadas 40 pixeles
    DrawPalabra Proc Near
        PUSHS ax, bx, cx, si
        Mov RB_Fil, AC_PalFil
        Mov RB_Col, AC_PalCol
        Xor cx, cx
    DP_Letra:
        Mov bx, cx
        Shl bx, 1
        Mov si, LetraTabla[bx]
        Call DrawLetra
        Add RB_Col, 40
        Inc cx
        Cmp cx, 4
        Jb DP_Letra
        POPS si, cx, bx, ax
        Ret
    DrawPalabra EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawGatoGrande
    ;Input:
    ;   BG_Fil, BG_Col <- Esquina superior izquierda del area de 80x80
    ;Output:
    ;   Gato negro grande (el gato de la firma): orejas triangulares,
    ;   cabeza octagonal de 64x64, ojos amarillos con pupila, nariz y bigotes
    DrawGatoGrande Proc Near
        PUSHS ax, cx
        Mov LH_Color, C_Negro   ; Orejas: la fila k mide k+1 pixeles
        Xor cx, cx
    BG_Oreja:
        Mov ax, BG_Fil
        Add ax, cx
        Mov LH_Fil, ax
        Mov ax, BG_Col          ; Izquierda: Col+8 .. Col+8+k
        Add ax, 8
        Mov LH_Col1, ax
        Add ax, cx
        Mov LH_Col2, ax
        Call LineH
        Mov ax, BG_Col          ; Derecha: Col+71-k .. Col+71
        Add ax, 71
        Mov LH_Col2, ax
        Sub ax, cx
        Mov LH_Col1, ax
        Call LineH
        Inc cx
        Cmp cx, 20
        Jb BG_Oreja
        Mov ax, BG_Fil          ; Cabeza
        Add ax, 12
        Mov OC_Fil, ax
        Mov ax, BG_Col
        Add ax, 8
        Mov OC_Col, ax
        Mov OC_Lado, 64
        Mov OC_Corte, 12
        Mov OC_Color, C_Negro
        Call DrawOcta
        Mov ax, BG_Fil          ; Detalles relativos al punto base
        Mov RB_Fil, ax
        Mov ax, BG_Col
        Mov RB_Col, ax
        Mov Rc_Color, C_Amarillo ; Ojos
        Mov Rc_Fil1, 32
        Mov Rc_Col1, 22
        Mov Rc_Fil2, 43
        Mov Rc_Col2, 29
        Call RSolidRel
        Mov Rc_Fil1, 32
        Mov Rc_Col1, 50
        Mov Rc_Fil2, 43
        Mov Rc_Col2, 57
        Call RSolidRel
        Mov Rc_Color, C_MagentaCl ; Nariz
        Mov Rc_Fil1, 48
        Mov Rc_Col1, 36
        Mov Rc_Fil2, 51
        Mov Rc_Col2, 43
        Call RSolidRel
        Mov Rc_Color, C_Blanco  ; Bigotes
        Mov Rc_Fil1, 54
        Mov Rc_Col1, 10
        Mov Rc_Fil2, 55
        Mov Rc_Col2, 28
        Call RSolidRel
        Mov Rc_Fil1, 60
        Mov Rc_Col1, 10
        Mov Rc_Fil2, 61
        Mov Rc_Col2, 28
        Call RSolidRel
        Mov Rc_Fil1, 54
        Mov Rc_Col1, 51
        Mov Rc_Fil2, 55
        Mov Rc_Col2, 69
        Call RSolidRel
        Mov Rc_Fil1, 60
        Mov Rc_Col1, 51
        Mov Rc_Fil2, 61
        Mov Rc_Col2, 69
        Call RSolidRel
        POPS cx, ax
        Ret
    DrawGatoGrande EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ShowAcercaDe
    ;Input:
    ;   Ninguno
    ;Output:
    ;   Guarda los pixeles bajo la ventana, dibuja la ventana "Acerca de"
    ;   con la firma (gato y la palabra ARKY), espera una tecla y restaura
    ;   exactamente lo que habia debajo
    ShowAcercaDe Proc Near
        PUSHS ax
        Call SaveBg
        Mov Rc_Fil1, AB_Fil1
        Mov Rc_Col1, AB_Col1
        Mov Rc_Fil2, AB_Fil2
        Mov Rc_Col2, AB_Col2
        Call Ventana
        Mov BG_Fil, AC_GatoFil
        Mov BG_Col, AC_GatoCol
        Call DrawGatoGrande
        Call DrawPalabra
        Xor ax, ax              ; Espera cualquier tecla
        Int 16h
        Call RestoreBg
        POPS ax
        Ret
    ShowAcercaDe EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;Espera
    ;Input:
    ;   cx <- Cantidad de ticks del reloj de la BIOS a esperar (18.2 por segundo)
    ;Output:
    ;   Regresa despues de transcurrido ese tiempo (int 1Ah, ah = 0).
    ;   No modifica ningun registro
    Espera Proc Near
        PUSHS ax, bx, cx, dx, di
        Mov bx, cx
        Xor ah, ah
        Int 1Ah                 ; dx = parte baja del contador de ticks
        Mov di, dx              ; Tick inicial
    EP_Ciclo:
        Xor ah, ah
        Int 1Ah
        Sub dx, di              ; Ticks transcurridos
        Cmp dx, bx
        Jb EP_Ciclo
        POPS di, dx, cx, bx, ax
        Ret
    Espera EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;CellIndex
    ;Input:
    ;   dl <- Fila (0..7), dh <- Columna (0..7)
    ;Output:
    ;   si <- Indice en MatrixBoard = Fila*8 + Columna
    CellIndex Proc Near
        Push ax
        Mov al, dl
        Shl al, 1
        Shl al, 1
        Shl al, 1
        Add al, dh
        Xor ah, ah
        Mov si, ax
        Pop ax
        Ret
    CellIndex EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;CheckDirection
    ;Input:
    ;   MV_Row, MV_Col <- Casilla donde se quiere poner la ficha
    ;   MV_Jug         <- Jugador que mueve (P_Negra o P_Blanca)
    ;   di             <- Direccion (0..7, indice en DirRow / DirCol)
    ;Output:
    ;   al <- Cantidad de fichas contrarias que se voltearian en esa
    ;         direccion (0 si el rayo no termina en una ficha propia)
    ;   Camina desde la casilla en la direccion di contando fichas del
    ;   oponente; si llega a una propia devuelve la cuenta, si llega a una
    ;   casilla vacia o al borde devuelve 0
    CheckDirection Proc Near
        PUSHS bx, cx, dx, si
        Mov dl, MV_Row
        Mov dh, MV_Col
        Xor cl, cl              ; cl = fichas contrarias encontradas
        Mov bl, 3
        Sub bl, MV_Jug          ; bl = color del oponente
    CD_Paso:
        Add dl, DirRow[di]      ; Avanza una casilla en la direccion
        Add dh, DirCol[di]
        Cmp dl, 7               ; Sin signo: -1 (0FFh) tambien se sale
        Ja CD_Nada
        Cmp dh, 7
        Ja CD_Nada
        Call CellIndex
        Mov al, MatrixBoard[si]
        Cmp al, P_Vacia
        Je CD_Nada
        Cmp al, bl
        Jne CD_Propia
        Inc cl                  ; Ficha contraria: sigue caminando
        Jmp CD_Paso
    CD_Propia:
        Mov al, cl              ; Ficha propia: devuelve la cuenta
        Jmp CD_Fin
    CD_Nada:
        Xor al, al
    CD_Fin:
        POPS si, dx, cx, bx
        Ret
    CheckDirection EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;IsValidMove
    ;Input:
    ;   MV_Row, MV_Col <- Casilla elegida
    ;   MV_Jug         <- Jugador que mueve
    ;Output:
    ;   al <- Total de fichas que se voltearian (0 = jugada ilegal).
    ;   La casilla debe estar vacia y voltear al menos una ficha
    IsValidMove Proc Near
        PUSHS bx, dx, si, di
        Mov dl, MV_Row
        Mov dh, MV_Col
        Call CellIndex
        Cmp MatrixBoard[si], P_Vacia
        Jne IV_No
        Xor bl, bl              ; bl = total de fichas a voltear
        Xor di, di              ; di = direccion
    IV_Dir:
        Call CheckDirection
        Add bl, al
        Inc di
        Cmp di, 8
        Jb IV_Dir
        Mov al, bl
        Jmp IV_Fin
    IV_No:
        Xor al, al
    IV_Fin:
        POPS di, si, dx, bx
        Ret
    IsValidMove EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ApplyMove
    ;Input:
    ;   MV_Row, MV_Col, MV_Jug <- Jugada ya validada con IsValidMove
    ;Output:
    ;   Pone la ficha en MatrixBoard, voltea las fichas de cada direccion
    ;   valida y redibuja solo las casillas que cambiaron
    ApplyMove Proc Near
        PUSHS ax, bx, cx, dx, si, di
        Mov dl, MV_Row
        Mov dh, MV_Col
        Call CellIndex
        Mov al, MV_Jug
        Mov MatrixBoard[si], al ; Coloca la ficha nueva
        Xor di, di              ; di = direccion
    AM_Dir:
        Call CheckDirection
        Mov cl, al              ; cl = fichas a voltear en esta direccion
        Cmp cl, 0
        Je AM_Sig
        Mov dl, MV_Row
        Mov dh, MV_Col
    AM_Flip:
        Add dl, DirRow[di]
        Add dh, DirCol[di]
        Call CellIndex
        Mov al, MV_Jug
        Mov MatrixBoard[si], al
        Mov bl, dl
        Mov bh, dh
        Call DrawCell
        Dec cl
        Jnz AM_Flip
    AM_Sig:
        Inc di
        Cmp di, 8
        Jb AM_Dir
        Mov bl, MV_Row          ; Dibuja la ficha recien puesta
        Mov bh, MV_Col
        Call DrawCell
        POPS di, si, dx, cx, bx, ax
        Ret
    ApplyMove EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;HasValidMoves
    ;Input:
    ;   MV_Jug <- Jugador a revisar
    ;Output:
    ;   al <- Cantidad de casillas donde ese jugador tiene jugada legal
    ;   (0 = debe pasar). Deja MV_Row y MV_Col modificados
    HasValidMoves Proc Near
        PUSHS bx, dx
        Xor bl, bl              ; bl = cantidad de jugadas legales
        Xor dl, dl              ; dl = fila
    HV_Fila:
        Xor dh, dh              ; dh = columna
    HV_Col:
        Mov MV_Row, dl
        Mov MV_Col, dh
        Call IsValidMove
        Cmp al, 0
        Je HV_Sig
        Inc bl
    HV_Sig:
        Inc dh
        Cmp dh, 8
        Jb HV_Col
        Inc dl
        Cmp dl, 8
        Jb HV_Fila
        Mov al, bl
        POPS dx, bx
        Ret
    HasValidMoves EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ParpadeoIlegal
    ;Input:
    ;   CursorRow, CursorCol
    ;Output:
    ;   El marco rojo del cursor parpadea 3 veces (jugada ilegal). Para
    ;   apagarlo se pone CursorRow en 0FFh y se redibuja la casilla
    ParpadeoIlegal Proc Near
        PUSHS bx, cx, dx, di
        Mov dl, CursorRow
        Mov dh, CursorCol
        Mov bl, dl
        Mov bh, dh
        Mov cx, T_Parpadeo
        Mov di, 3
    PI_Ciclo:
        Mov CursorRow, 0FFh     ; Cursor apagado
        Call DrawCell
        Call Espera
        Mov CursorRow, dl       ; Cursor encendido
        Call DrawCell
        Call Espera
        Dec di
        Jnz PI_Ciclo
        POPS di, dx, cx, bx
        Ret
    ParpadeoIlegal EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;FinPartida
    ;Input:
    ;   ScoreNegra, ScoreBlanca
    ;Output:
    ;   Marca JuegoTerminado y hace destellar el marco del ganador en el
    ;   marcador (ambos si hay empate); el marco del ganador queda encendido.
    ;   Turno = 1 negras, 2 blancas, 3 ambas
    FinPartida Proc Near
        PUSHS ax, cx, di
        Mov JuegoTerminado, 1
        Mov al, 3               ; Empate: ambos marcos
        Mov ah, ScoreNegra
        Cmp ah, ScoreBlanca
        Je FP_Destello
        Mov al, P_Negra
        Ja FP_Destello
        Mov al, P_Blanca
    FP_Destello:
        Mov TurnoGanador, al
        Mov cx, T_Parpadeo
        Mov di, 6
    FP_Ciclo:
        Mov al, TurnoGanador
        Mov Turno, al           ; Marco(s) del ganador encendido(s)
        Call DrawMarcador
        Call Espera
        Mov Turno, 0            ; Todos apagados
        Call DrawMarcador
        Call Espera
        Dec di
        Jnz FP_Ciclo
        Mov al, TurnoGanador    ; Queda encendido el del ganador
        Mov Turno, al
        Call DrawMarcador
        POPS di, cx, ax
        Ret
    FinPartida EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;AvanzarTurno
    ;Input:
    ;   Turno <- Jugador que acaba de mover
    ;Output:
    ;   Si el oponente tiene jugadas, pasa el turno a el. Si no, y el
    ;   jugador actual si tiene, el marco del oponente parpadea y el turno
    ;   sigue siendo del actual (el oponente pasa). Si nadie tiene jugadas,
    ;   termina la partida. Siempre redibuja el marcador
    AvanzarTurno Proc Near
        PUSHS ax, bx, cx, dx
        Mov bl, Turno           ; bl = jugador actual
        Mov bh, 3
        Sub bh, bl              ; bh = oponente
        Mov MV_Jug, bh
        Call HasValidMoves
        Cmp al, 0
        Je AT_OponentePasa
        Mov Turno, bh           ; El oponente tiene jugadas: es su turno
        Call DrawMarcador
        Jmp AT_Fin
    AT_OponentePasa:
        Mov MV_Jug, bl
        Call HasValidMoves
        Cmp al, 0
        Jne AT_Parpadea
        Call FinPartida         ; Nadie puede mover
        Jmp AT_Fin
    AT_Parpadea:
        Mov cx, T_Parpadeo
        Mov dl, 3
    AT_Ciclo:
        Mov Turno, bh           ; Marco del que pasa encendido
        Call DrawMarcador
        Call Espera
        Mov Turno, 0            ; Apagado
        Call DrawMarcador
        Call Espera
        Dec dl
        Jnz AT_Ciclo
        Mov Turno, bl           ; Sigue el jugador actual
        Call DrawMarcador
    AT_Fin:
        POPS dx, cx, bx, ax
        Ret
    AvanzarTurno EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;JugarHumano
    ;Input:
    ;   CursorRow, CursorCol, Turno
    ;Output:
    ;   Intenta poner la ficha del jugador en turno en la casilla del
    ;   cursor. Si la jugada es ilegal el marco rojo parpadea y nada cambia.
    ;   Si es legal se aplica, se cuentan las fichas y avanza el turno.
    ;   No hace nada si la partida ya termino
    JugarHumano Proc Near
        Push ax
        Cmp JuegoTerminado, 0
        Jne JH_Fin
        Mov al, CursorRow
        Mov MV_Row, al
        Mov al, CursorCol
        Mov MV_Col, al
        Mov al, Turno
        Mov MV_Jug, al
        Call IsValidMove
        Cmp al, 0
        Jne JH_Legal
        Call ParpadeoIlegal
        Jmp JH_Fin
    JH_Legal:
        Call ApplyMove
        Call ContarFichas
        Call AvanzarTurno
    JH_Fin:
        Pop ax
        Ret
    JugarHumano EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;EsTurnoIA
    ;Input:
    ;   Turno, ModoJug (bit 1 = negras son IA, bit 0 = blancas son IA)
    ;Output:
    ;   al <- 1 si el jugador en turno es la IA, 0 si es un humano
    EsTurnoIA Proc Near
        Mov al, ModoJug
        Cmp Turno, P_Negra
        Jne ETI_Blancas
        Shr al, 1               ; Negras: usa el bit 1
    ETI_Blancas:
        And al, 1
        Ret
    EsTurnoIA EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;JugarIA
    ;Input:
    ;   Turno <- Jugador de la IA que mueve (siempre tiene jugada legal)
    ;Output:
    ;   Elige al azar una de sus jugadas legales: cuenta las jugadas con
    ;   HasValidMoves, saca k con RandomXor (0..n-1) y recorre el tablero
    ;   hasta la k-esima casilla legal. Mueve el cursor rojo a esa casilla
    ;   para que se vea donde jugo, aplica la jugada y avanza el turno
    JugarIA Proc Near
        PUSHS ax, bx, cx, dx
        Mov al, Turno
        Mov MV_Jug, al
        Call HasValidMoves      ; al = cantidad de jugadas legales
        Cmp al, 0
        Jne JI_Hay              ; Trampolin: JI_Fin queda lejos para Je
        Jmp JI_Fin
    JI_Hay:
        Xor ah, ah
        Mov bx, ax
        Call RandomXor          ; ax = numero entre 0 y n-1
        Mov cx, ax              ; cx = cuantas jugadas legales saltar
        Xor dl, dl              ; dl = fila
    JI_Fila:
        Xor dh, dh              ; dh = columna
    JI_Col:
        Mov MV_Row, dl
        Mov MV_Col, dh
        Call IsValidMove
        Cmp al, 0
        Je JI_Sig
        Cmp cx, 0
        Je JI_Elegida
        Dec cx
    JI_Sig:
        Inc dh
        Cmp dh, 8
        Jb JI_Col
        Inc dl
        Cmp dl, 8
        Jb JI_Fila
        Jmp JI_Fin
    JI_Elegida:
        Mov bl, CursorRow       ; Quita el cursor de la casilla anterior
        Mov bh, CursorCol
        Mov al, MV_Row
        Mov CursorRow, al
        Mov al, MV_Col
        Mov CursorCol, al
        Call DrawCell
        Call ApplyMove          ; Dibuja la ficha nueva con el cursor
        Call ContarFichas
        Call AvanzarTurno
    JI_Fin:
        POPS dx, cx, bx, ax
        Ret
    JugarIA EndP


;-------------------------------------------------------------------------
;***PROGRAMA PRINCIPAL***
Main:
    Mov ax, Pila
    Mov ss, ax
    Mov ax, Data
    Mov ds, ax

    Call SetGraphMode
    Call Randomize
    Call InitBoard
    Call DrawInterfaz

Main_Tecla:                     ; Tab o Esc cambian el foco tablero <-> menu
    Cmp FocusMode, 0            ; Con el foco en el tablero, si es turno de
    Jne Main_Leer               ; la IA juega sola, y luego espera una tecla
    Cmp JuegoTerminado, 0
    Jne Main_Leer
    Call EsTurnoIA
    Cmp al, 0
    Je Main_Leer
    Call JugarIA
    Xor ax, ax                  ; Pausa obligatoria tras la jugada de la IA:
    Int 16h                     ; Tab o Esc van al menu, otra tecla continua
    Cmp al, 9
    Je Main_Foco
    Cmp al, 1Bh
    Je Main_Foco
    Jmp Main_Tecla
Main_Leer:
    Xor ax, ax                  ; Espera una tecla (int 16h, ah = 0)
    Int 16h
    Cmp al, 9                   ; Tab
    Je Main_Foco
    Cmp al, 1Bh                 ; Esc
    Je Main_Foco
    Cmp FocusMode, 1
    Je Main_Menu
    Cmp al, 0Dh                 ; Enter: pone la ficha en la casilla del cursor
    Jne Main_Mover
    Call JugarHumano
    Jmp Main_Tecla
Main_Mover:
    Call MoverCursor            ; Flechas mueven el cursor en el tablero
    Jmp Main_Tecla
Main_Foco:
    Xor FocusMode, 1
    Call DrawMenu
    Jmp Main_Tecla
Main_Menu:
    Call TeclaMenu              ; Carry = 1 si se eligio Salir
    Jc Main_Fin
    Jmp Main_Tecla
Main_Fin:

    Call RestoreTextMode
    Mov ax, 4C00h
    Int 21h

Code EndS
End Main
;#########################################################################
