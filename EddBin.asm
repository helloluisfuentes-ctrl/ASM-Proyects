; Documentacion EDDBIN
; ITCR
; IC3101 Arquitectura de Computadores
; Segundo Semestre 2026
; Estudiante: Luis Carlos Fuentes Calvo 2026106554

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

;Manual de usuario:
;   Se puede ingresar llamando al programa junto al archivo
;
;           FueLui MiPoemaFavorito.txt
;
;   O solamente con el nombre del programa, este pedira el nombre del archivo automaticamente desde la linea amarilla
;
;   El editor se divide en dos paneles sincronizados:
;   - Panel Hexadecimal (Izquierdo): Muestra los valores en Hexadecimal
;   - Panel de Texto (Derecho): Muestra la representacion en caracter.
;     Se edita presionando directamente las teclas.
;
;   Controles de Navegacion:
;     Flechas        : Mueven el cursor por la cuadricula.
;     PgUp / PgDn    : Pasan a la pagina anterior o siguiente del archivo.
;     Alt-H / Alt-T  : Cambian el control al Panel Hexadecimal (H) o Texto (T).
;
;   Teclas de Funcion:
;     F1  : Mostrar pantalla de ayuda.
;     F2  : Guardar los cambios realizados en el archivo original.
;     F3  : Cargar un archivo nuevo (si hay cambios sin guardar, preguntara).
;     F9  : Mostrar los creditos del desarrollador.
;     F10 : Salir de EDDBIN.



;Analisis de resultados
;   B - Concluido con problemas pequeños
;   No se puede acceder al menu de ayuda, salir, o mostrar el acerca de cuando no hay ningun archivo cargado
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

;#########################################################################



;#########################################################################
Data Segment

BYTESROW Equ 18
ROWSPAGE Equ 18
BYTESPAGE Equ BYTESROW * ROWSPAGE

;Colores de frente segun el grupo del byte
COL_LETTER Equ 0Fh      ;letras = blanco
COL_DIGIT Equ 0Ch       ;digitos = rojo claro
COL_CONTROL Equ 07h     ;control (0-31 y 127) = gris claro
COL_SPECIAL Equ 09h     ;especiales = azul claro
COL_EXTENDED Equ 0Eh    ;ascii extendido = amarillo

;Colores de fondo (ya movidos al nibble alto del atributo)
BG_USED Equ 00h         ;byte ocupado = negro
BG_FREE Equ 80h         ;byte libre = gris oscuro

;Caracter para los no imprimibles
NONPRINT Equ 0FEh       ;cuadro

;Zona superior de la pantalla (filas 0 a 2)
INFOROW Equ 0           ;fila de la linea de informacion
KEYSROW Equ 1           ;fila del manual de teclas
MSGROW Equ 2            ;fila del espacio para mensajes
COL_INFO Equ 0Fh        ;linea de informacion = blanco sobre negro
COL_KEYS Equ 07h        ;manual de teclas = gris
COL_MSG Equ 0Eh         ;mensajes = amarillo

;Titulo (fila 3). El texto mide 25 y va centrado: (80 - 25) / 2 = 27
TITLEROW Equ 3
TITLECOL Equ 27
TITLELEN Equ 25
COL_TITLE Equ 4Fh       ;titulo = blanco sobre rojo
COL_WIN Equ 0Fh         ;ventanas emergentes = blanco sobre negro

;Bordes de las cajas y etiquetas de los paneles
BORDER_ACTIVE Equ 0Ch   ;borde del panel activo = rojo claro (sobre negro)
BORDER_INACTIVE Equ 07h ;borde del panel inactivo = gris (sobre negro)
COL_LABEL_ON Equ 4Fh    ;etiqueta del panel activo = blanco sobre rojo
COL_LABEL_OFF Equ 07h   ;etiqueta del panel inactivo = gris sobre negro

;Colores del cursor (atributo completo: fondo y frente)
COL_CURSOR_ON Equ 1Fh   ;cursor en panel activo = blanco sobre azul
COL_CURSOR_OFF Equ 8Fh  ;cursor en panel inactivo = blanco sobre gris oscuro
COL_PENDING Equ 5Fh     ;byte con 1er digito digitado = blanco sobre magenta

HexNumbers db "0123456789ABCDEF"

;Variables manejo de archivos
FileName db "C:\DATOS\PRUEBA.BIN", 109 Dup (00h)    ;temporal para probar
FileCopyName db "~EDDBIN$.TMP", 00h
Handle dw ?
FileSize dd 0
PageStart dd 0
CursorPos dd 0
PageBuffer db BYTESPAGE Dup (?)
BytesInBuffer dw ?
ActivePanel db 0    ;0=hex, 1=texto
HexPending db 0
HiNibble db 0        ;caracter del 1er digito (para dibujarlo)
HiValue db 0         ;valor numerico del 1er digito
SrcHandle dw ?       ;handle del original mientras se copia
OneByte db ?         ;byte suelto para escribir en la copia
DstHandle dw ?       ;handle del original mientras se salva
WinRow db ?          ;posicion y medidas de la ventana emergente
WinCol db ?
WinH db ?
WinW db ?
Dirty db 0
ScreenSave db 4000 Dup (?)

;Buffer con el numero convertido a texto (maximo 10 digitos + 00h)
NumBuf db 12 Dup (?)

;Textos de la linea de informacion
TxtArch db "Arch:", 00h
TxtPos db "Pos:", 00h
TxtPag db "Pag:", 00h
TxtSlash db "/", 00h
TxtSaved db "[Salvado]", 00h
TxtDirty db "[Modificado]", 00h

;Manual de teclas
TxtKeys db "F1 Ayuda F2 Salvar F3 Cargar F9 Ace"
db "rca F10 Salir Alt-H Hex Alt-T Texto", 00h

;Mensaje de prueba
TxtTest db "Mensaje de prueba: aqui salen los avisos", 00h

;Mensajes de la capa de archivos
TxtPrompt db " Digite el nombre del archivo: ", 00h
TxtErrOpen db " Error: no se pudo abrir el archivo", 00h
TxtErrRead db " Error: no se pudo leer el archivo", 00h
TxtLoaded db " Archivo cargado", 00h
TxtSavedOk db " Archivo salvado", 00h
TxtNoChanges db " No hay cambios que salvar", 00h
TxtErrSave db " Error: no se pudo salvar (solo lectura?)", 00h

;Ventanas emergentes (cada linea termina en 00h, y un 00h extra al final)
WinDirtyTxt db "Hay cambios sin salvar.", 00h
            db " ", 00h
            db "S = Salvar   D = Descartar   C = Cancelar", 00h, 00h

WinSaveTxt db "Salvar los cambios en el archivo original?", 00h
           db " ", 00h
           db "S = Si    N = No", 00h, 00h

;Textos para la ventana de Ayuda (F1)
WinHelpTxt db "      = MANUAL DE USUARIO EDDBIN =      ", 00h
           db " ", 00h
           db " Navegacion:", 00h
           db "   Flechas       : Mover el cursor", 00h
           db "   PgUp / PgDn   : Cambiar de pagina", 00h
           db "   Alt-H / Alt-T : Ir al panel Hex/Texto", 00h
           db " ", 00h
           db " Edicion:", 00h
           db "   Panel Hex     : Digitar 2 numeros (0-F)", 00h
           db "   Panel Texto   : Digitar el valor ASCII", 00h
           db " ", 00h
           db " Sistema:", 00h
           db "   F1  : Esta pantalla de ayuda", 00h
           db "   F2  : Salvar los cambios", 00h
           db "   F3  : Cargar un archivo distinto", 00h
           db "   F9  : Creditos y Acerca de...", 00h
           db "   F10 : Salir", 00h
           db " ", 00h
           db " Cargar Archivos", 00h
           db "   digite el del archivo nombre en la linea amarilla", 00h
           db " ", 00h
           db " = PRESIONE CUALQUIER TECLA PARA SALIR = ", 00h, 00h


;ASCII art de un gato en una computadora jeje   

WinAcercaDeTxt  db "                                                             ", 00h
db "                                         ,                   ", 00h
db "  EDDBIN!         ,-.       _,---._ __  / \                  ", 00h
db "                 /  )    .-'       `./ /   \                 ", 00h
db "  Hecho por     (  (   ,'            `/    /|                ", 00h
db "  Luis Fuentes   \  `-'             \'\   / |                ", 00h
db "                  `.              ,  \ \ /  |                ", 00h
db "  Para ARKY        /`.          ,'-`----Y   |                ", 00h
db "  II Semestre     (            ;        |   '                ", 00h
db "  2026            |  ,-.    ,-'         |  /                 ", 00h
db "                  |  | (   |       ARKY | /                  ", 00h
db "                  )  |  \  `.___________|/                   ", 00h
db "                  `--'   `--'                                ", 00h
db "                                                             ", 00h
db 00h, 00h


;Titulo y etiquetas de los paneles
TxtTitle db " EDDBIN - TELAR DE BYTES ", 00h
TxtLabHex db " HEX - Alt-H ", 00h
TxtLabText db " TEXTO - Alt-T ", 00h

;Colores de los rombos del titulo: rojo, blanco, amarillo, azul
TitleColors db 0Ch, 0Fh, 0Eh, 09h

Data EndS
;#########################################################################



;#########################################################################
Pila Segment Stack 'stack'
    dw 256 Dup (?)
Pila EndS
;#########################################################################



;#########################################################################
Code Segment
;-------------------------------------------------------------------------
Assume DS:Data, SS:Pila, CS:Code
;-------------------------------------------------------------------------
;***RUTINAS***
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
;SetVideoMode
    ;Input:
    ;
    ;Output:
    ;   Configura el modo video
    SetVideoMode Proc Near
        PUSHS ax, bx, cx

        ;Empieza modo 80x25, 16 colores. Y limpia la pantalla
        Mov ah, 00h
        Mov al, 03h
        int 10h

        ;Usar bit 7 como fondo claron, no como blinking
        Mov ax, 1003h
        Mov bl, 00h         
        int 10h

        ;Esconder el cursor
        Mov ah, 01h
        Mov cx, 2000h
        Int 10h

        POPS cx, bx, ax
        ret
    SetVideoMode EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;PutCharAttr
    ;Input:
    ;   DL = fila (0–24)
    ;   DH = columna (0–79)
    ;   AL = caracter (ASCII)
    ;   AH = attributos
    ;Output:
    ;   Escribe el caracter dado en la posicion dada
    PutCharAttr Proc Near
        PUSHS ax, bx, cx, dx, di, es

        ;Pone el ES a apuntar al segmento de video
        Mov bx, 0B800h        
        Mov es, bx

        ;Calcular desplazamiento
        Push ax
        Mov al, dl            ; calcula el desplazamiento en la memoria de video necesario para llegar
        Mov cl, 80            ; a la fila y columna solicitada. 
        Mul cl                ; es similar a accesar una matriz.
        Mov cl, dh
        Xor ch, ch
        Add ax, cx
        Shl ax, 1
        Mov di, ax ;<-- offset ((dl * 80) + dh) * 2
        Pop ax

        ;Escribo en el segmento de video
        mov word ptr es:[di], ax

        POPS  es, di, dx, cx, bx, ax
        Ret
    PutCharAttr EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawBox
    ;Input:
    ;   DL = fila de esquina izquierda superior(0–24)
    ;   DH = columna esquina izquierda superior(0–79)
    ;   CL = Altura
    ;   CH = Ancho
    ;   AH = Atributos
    ;Output:
    ;
    DrawBox Proc Near
        PUSHS ax, cx, dx

        ;Descuento esquinas
        Dec ch
        Dec ch
        Dec cl
        Dec cl

        ;Dibujar esquina sup izq
        Mov al, 0C9h
        Call PutCharAttr
        Inc dh

        ;Dibujar limite superior
        Push cx
        Mov cl, ch
        Xor ch, ch
        Mov al, 0CDh
        DB_TopLine:
            Call PutCharAttr
            Inc dh
        Loop DB_TopLine
        Pop cx

        ;Dibujar esquina sup der
        Mov al, 0BBh
        Call PutCharAttr
        Inc dl

        ;Dibujar limite derecho
        Push cx
        Xor ch, ch
        Mov al, 0BAh
        DB_RightLine:
            Call PutCharAttr
            Inc dl
        Loop DB_RightLine
        Pop cx

        ;Dibujar esquina inf der
        Mov al, 0BCh
        Call PutCharAttr
        Dec dh

        ;Dibujar limite inferior
        Push cx
        Mov cl, ch
        Xor ch, ch
        Mov al, 0CDh
        DB_BottomLine:
            Call PutCharAttr
            Dec dh
        Loop DB_BottomLine
        Pop cx

        ;Dibujar esquina inf izq
        Mov al, 0C8h
        Call PutCharAttr
        Dec dl

        ;Dibujar limite izq
        Push cx
        Xor ch, ch
        Mov al, 0BAh
        DB_LeftLine:
            Call PutCharAttr
            Dec dl
        Loop DB_LeftLine
        Pop cx

        POPS dx, cx, ax
        Ret
    DrawBox EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;FillBox
    ;Input:
    ;   DL = fila de esquina izquierda superior(0–24)
    ;   DH = columna esquina izquierda superior(0–79)
    ;   CL = Altura
    ;   CH = Ancho
    ;   AH = Atributos
    ;   Al = Simbolo
    ;Output:
    ;   Dibuja un cuadrado
    FillBox Proc Near
        PUSHS ax, bx, cx, dx

        Mov bh, dh

        Add ch, dh
        Add cl, dl
        
        FB_Row:
         
            FB_Col:
            Call PutCharAttr
            Inc dh
            Cmp dh, ch
            jb FB_Col

        Mov dh, bh 
        Inc dl
        Cmp dl, cl    
        jb FB_Row

        POPS dx, cx, bx, ax
        Ret
    FillBox EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ByteToHex
    ;Input:
    ;   AL = byte a convertir
    ;Output:
    ;   AH = caracter ASCII del digito hexadecimal alto  (nibble alto)
    ;   AL = caracter ASCII del digito hexadecimal bajo  (nibble bajo)
    ByteToHex Proc Near
        PUSHS bx, cx

        ;Separo los nibles
        Xor ah, ah
        Mov cl, 4
        Shl ax, cl
        Shr al, cl

        ;Traduzco los nibles a ascii mediante una tabla
        Xor bx, bx
        Mov bl, al
        Mov al, HexNumbers[bx]
        Mov bl, ah
        Mov ah, HexNumbers[bx]

        POPS cx, bx
        Ret
    ByteToHex EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;HexCharToNibble
    ;Input:
    ;   AL = caracter ASCII a convertir (nible bajo)
    ;Output:
    ;   AL = valor del byte (0-15) si es valido
    ;   CF = 0 si el caracter es '0'-'9', 'A'-'F' o 'a'-'f'
    ;   CF = 1 si el caracter  NO es un digito hexadecimal 
    HexCharToNibble Proc Near
        Clc

        ;Determina donde brincar
        Cmp al, '0'
        jb HCTN_InvalidHex
        
        Cmp al, '9'
        Jbe HCTN_0to9

        Cmp al, 'A'
        jb HCTN_InvalidHex

        Cmp al, 'F'
        jbe HCTN_AToF_UpperC

        Cmp al, 'a'
        jb HCTN_InvalidHex

        Cmp al, 'f'
        Jbe HCTN_AToF_LowerC

        Jmp HCTN_InvalidHex

        ;Subtrae los necesario para convertitlo en numero
        HCTN_0To9:
            Sub al, '0'
            Ret

        HCTN_AToF_UpperC:
            Sub al, 37h
            Ret

        HCTN_AToF_LowerC:
            Sub al, 57h
            Ret

        ;Si es un hexadecimal invladi cf = 1
        HCTN_InvalidHex:
            Stc
            Ret
    HexCharToNibble EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ByteToAttr
    ;Input:
    ;   AL = byte del archivo
    ;Output:
    ;   AH = color de frente (foreground) segun el grupo del byte:
    ;        letras, digitos, caracteres de control (0-31 y 127),
    ;        caracteres especiales, ascii extendido (128-255)
    ;   AL = se conserva el byte original
    ;   Nota: devuelve solo el frente; el fondo depende de si el byte
    ;         esta ocupado o libre y lo decide quien llama.
    ByteToAttr Proc Near
        ;Primero separo los casos de arriba hacia abajo
        Cmp al, 80h
        Jae BTA_Extended

        Cmp al, 7Fh
        Je BTA_Control

        Cmp al, 20h
        Jb BTA_Control

        Cmp al, '0'
        Jb BTA_Special

        Cmp al, '9'
        Jbe BTA_Digit

        Cmp al, 'A'
        Jb BTA_Special

        Cmp al, 'Z'
        Jbe BTA_Letter

        Cmp al, 'a'
        Jb BTA_Special

        Cmp al, 'z'
        Jbe BTA_Letter

        ;Si no cayo en ninguno es un caracter especial
        BTA_Special:
            Mov ah, COL_SPECIAL
            Ret

        BTA_Digit:
            Mov ah, COL_DIGIT
            Ret

        BTA_Letter:
            Mov ah, COL_LETTER
            Ret

        BTA_Control:
            Mov ah, COL_CONTROL
            Ret

        BTA_Extended:
            Mov ah, COL_EXTENDED
            Ret
    ByteToAttr EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ByteToPrintable
    ;Input:
    ;   AL = byte del archivo
    ;Output:
    ;   AL = caracter a desplegar en el panel de texto: el mismo byte si es
    ;        imprimible, o el simbolo elegido para "no imprimible" si no lo es
    ;   Los demas registros se conservan.
    ByteToPrintable Proc Near
        ;Los de control (0-31 y 127) no se pueden dibujar
        Cmp al, 20h
        Jb BTP_NonPrint
        Cmp al, 7Fh
        Je BTP_NonPrint

        ;Cualquier otro (incluye el extendido) se dibuja igual
        Ret

        ;Los cambio por el simbolo de no imprimible
        BTP_NonPrint:
            Mov al, NONPRINT
            Ret
    ByteToPrintable EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;Div32By16
    ;Input:
    ;   DX:AX = dividendo (32 bits)
    ;   BX = divisor
    ;Output:
    ;   DX:AX = cociente (32 bits)
    ;   CX = residuo
    ;   BX se conserva
    Div32By16 Proc Near
        ;Guardo la parte baja y divido primero la parte alta
        Mov cx, ax
        Mov ax, dx
        Xor dx, dx
        Div bx              ;ax = cociente alto, dx = residuo

        ;Guardo el cociente alto, el residuo queda en dx para la 2da division
        Push ax
        Mov ax, cx
        Div bx              ;ax = cociente bajo, dx = residuo final

        Mov cx, dx
        Pop dx              ;dx:ax = cociente completo
        Ret
    Div32By16 EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;NumToStr
    ;Input:
    ;   DX:AX = numero de 32 bits
    ;Output:
    ;   NumBuf = numero en decimal como texto terminado en 00h
    ;   Los registros se conservan
    NumToStr Proc Near
        PUSHS ax, bx, cx, dx, di

        Mov bx, 10
        Xor di, di              ;di cuenta los digitos

        ;Divido entre 10 y voy guardando los residuos en la pila
        NTS_Div:
            Call Div32By16
            Push cx             ;residuo = un digito
            Inc di
            Mov cx, ax
            Or cx, dx           ;cociente = 0 ? ya no hay mas digitos
        Jnz NTS_Div

        ;Saco los digitos de la pila (salen en el orden correcto)
        Xor bx, bx
        NTS_Write:
            Pop ax
            Add al, '0'
            Mov NumBuf[bx], al
            Inc bx
            Dec di
        Jnz NTS_Write

        Mov NumBuf[bx], 00h     ;marca de fin del texto

        POPS di, dx, cx, bx, ax
        Ret
    NumToStr EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;PrnRot
    ;Input:
    ;   SI = offset del texto (termina en 00h)
    ;   DL = fila
    ;   DH = columna donde empieza
    ;   AH = atributos
    ;   CX = maximo de caracteres a escribir
    ;Output:
    ;   Escribe el texto con color
    ;   DH = columna siguiente al ultimo caracter escrito
    PrnRot Proc Near
        PUSHS ax, cx, si

        PR_Next:
            Jcxz PR_End         ;ya llegue al maximo
            Mov al, [si]
            Cmp al, 00h
            Je PR_End
            Call PutCharAttr
            Inc dh
            Inc si
            Dec cx
        Jmp PR_Next

        PR_End:
        POPS si, cx, ax
        Ret
    PrnRot EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ClearRow
    ;Input:
    ;   DL = fila
    ;   AH = atributos
    ;Output:
    ;   Llena la fila completa con espacios
    ClearRow Proc Near
        PUSHS ax, cx, dx

        Mov al, ' '
        Xor dh, dh
        Mov cx, 80
        CR_Loop:
            Call PutCharAttr
            Inc dh
        Loop CR_Loop

        POPS dx, cx, ax
        Ret
    ClearRow EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawInfoLine
    ;Input:
    ;   Usa FileName, CursorPos, PageStart, FileSize y Dirty
    ;Output:
    ;   Dibuja la fila 0:
    ;   Arch:nombre   Pos:n   Pag:actual/total   [Salvado] o [Modificado]
    DrawInfoLine Proc Near
        PUSHS ax, bx, cx, dx, si, di

        Mov dl, INFOROW
        Mov ah, COL_INFO
        Call ClearRow

        ;Archivo (columna 0, el nombre se corta a 28 caracteres)
        Mov dh, 0
        Mov si, Offset TxtArch
        Mov cx, 80
        Call PrnRot
        Mov si, Offset FileName
        Mov cx, 28
        Call PrnRot

        ;Posicion (columna 34)
        Mov dh, 34
        Mov si, Offset TxtPos
        Mov cx, 80
        Call PrnRot
        Mov di, dx              ;di guarda fila y columna
        Mov ax, Word Ptr CursorPos
        Mov dx, Word Ptr CursorPos+2
        Call NumToStr
        Mov dx, di
        Mov ah, COL_INFO
        Mov si, Offset NumBuf
        Mov cx, 10
        Call PrnRot

        ;Pagina actual = (PageStart / BYTESPAGE) + 1  (columna 50)
        Mov dl, INFOROW
        Mov dh, 50
        Mov si, Offset TxtPag
        Mov cx, 80
        Call PrnRot
        Mov di, dx
        Mov ax, Word Ptr PageStart
        Mov dx, Word Ptr PageStart+2
        Mov bx, BYTESPAGE
        Call Div32By16
        Add ax, 1
        Adc dx, 0
        Call NumToStr
        Mov dx, di
        Mov ah, COL_INFO
        Mov si, Offset NumBuf
        Mov cx, 5
        Call PrnRot

        ;Separador
        Mov si, Offset TxtSlash
        Mov cx, 80
        Call PrnRot

        ;Total de paginas = (FileSize + BYTESPAGE - 1) / BYTESPAGE, minimo 1
        Mov di, dx
        Mov ax, Word Ptr FileSize
        Mov dx, Word Ptr FileSize+2
        Add ax, BYTESPAGE - 1
        Adc dx, 0
        Mov bx, BYTESPAGE
        Call Div32By16
        Mov cx, ax
        Or cx, dx
        Jnz DIL_TotalOk
        Mov ax, 1               ;archivo vacio cuenta como 1 pagina
        DIL_TotalOk:
        Call NumToStr
        Mov dx, di
        Mov ah, COL_INFO
        Mov si, Offset NumBuf
        Mov cx, 5
        Call PrnRot

        ;Estado del archivo (columna 66)
        Mov dh, 66
        Mov si, Offset TxtSaved
        Cmp Dirty, 0
        Je DIL_PrintState
        Mov si, Offset TxtDirty
        DIL_PrintState:
        Mov cx, 80
        Call PrnRot

        POPS di, si, dx, cx, bx, ax
        Ret
    DrawInfoLine EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawKeysLine
    ;Input:
    ;Output:
    ;   Dibuja el manual de teclas en la fila 1
    DrawKeysLine Proc Near
        PUSHS ax, cx, dx, si

        Mov dl, KEYSROW
        Mov ah, COL_KEYS
        Call ClearRow
        Mov dh, 0
        Mov si, Offset TxtKeys
        Mov cx, 80
        Call PrnRot

        POPS si, dx, cx, ax
        Ret
    DrawKeysLine EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ShowStatus
    ;Input:
    ;   SI = offset del mensaje (termina en 00h)
    ;Output:
    ;   Escribe el mensaje en la fila 2, borrando el anterior
    ShowStatus Proc Near
        PUSHS ax, cx, dx

        Mov dl, MSGROW
        Mov ah, COL_MSG
        Call ClearRow
        Mov dh, 0
        Mov cx, 80
        Call PrnRot

        POPS dx, cx, ax
        Ret
    ShowStatus EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawTitle
    ;Input:
    ;Output:
    ;   Dibuja la fila 3: rombos de colores mapuche a los lados y el
    ;   titulo en el centro
    DrawTitle Proc Near
        PUSHS ax, bx, cx, dx, si

        Mov dl, TITLEROW
        Xor dh, dh                  ;dh = columna actual
        DT_Pattern:
            ;Salto el espacio donde va el titulo
            Cmp dh, TITLECOL
            Jb DT_Draw
            Cmp dh, TITLECOL + TITLELEN
            Jb DT_Skip

            ;El color sale de la tabla, se repite cada 4 columnas
            DT_Draw:
            Mov bl, dh
            And bl, 03h
            Xor bh, bh
            Mov ah, TitleColors[bx]
            Mov al, 04h             ;rombo
            Call PutCharAttr

            DT_Skip:
            Inc dh
            Cmp dh, 80
        Jb DT_Pattern

        ;Escribo el titulo en el centro
        Mov dh, TITLECOL
        Mov si, Offset TxtTitle
        
        DT_TitleLoop:
            Mov al, [si]
            Cmp al, 00h
            Je DT_End
            
            ;El color de cada letra sale de la tabla, se repite cada 4 columnas
            Mov bl, dh
            And bl, 03h
            Xor bh, bh
            Mov ah, TitleColors[bx]    ;fondo 0 (negro), frente segun rombos
            
            Call PutCharAttr
            Inc dh
            Inc si
        Jmp DT_TitleLoop
        
        DT_End:

        POPS si, dx, cx, bx, ax
        Ret
    DrawTitle EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawFrame
    ;Input:
    ;   Usa ActivePanel para saber cual borde iluminar
    ;Output:
    ;   Dibuja las cajas de los paneles Hex y Texto
    DrawFrame Proc Near
        PUSHS ax, cx, dx, si

        ;Panel Hex (izquierdo)
        Mov dl, 4
        Mov dh, 0
        Mov cl, 20
        Mov ch, 57
        Mov ah, BORDER_INACTIVE
        Cmp ActivePanel, 0
        Jne DF_DrawHex
        Mov ah, BORDER_ACTIVE
        DF_DrawHex:
        Call DrawBox

        ;Etiqueta Panel Hex
        Mov dh, 2
        Mov ah, COL_LABEL_OFF
        Cmp ActivePanel, 0
        Jne DF_LabHex
        Mov ah, COL_LABEL_ON
        DF_LabHex:
        Mov si, Offset TxtLabHex
        Mov cx, 80
        Call PrnRot

        ;Panel Texto (derecho)
        Mov dl, 4
        Mov dh, 58
        Mov cl, 20
        Mov ch, 22
        Mov ah, BORDER_INACTIVE
        Cmp ActivePanel, 1
        Jne DF_DrawText
        Mov ah, BORDER_ACTIVE
        DF_DrawText:
        Call DrawBox

        ;Etiqueta Panel Texto
        Mov dh, 60
        Mov ah, COL_LABEL_OFF
        Cmp ActivePanel, 1
        Jne DF_LabText
        Mov ah, COL_LABEL_ON
        DF_LabText:
        Mov si, Offset TxtLabText
        Mov cx, 80
        Call PrnRot

        POPS si, dx, cx, ax
        Ret
    DrawFrame EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawCell
    ;Input:
    ;   DI = indice del byte en PageBuffer (0 a BYTESPAGE-1)
    ;Output:
    ;   Dibuja el byte en el panel Hex y su representacion en Texto
    DrawCell Proc Near
        PUSHS ax, bx, cx, dx

        ;Calcula fila: DL = (DI / BYTESROW) + 5
        Mov ax, di
        Mov cl, BYTESROW
        Div cl              ;al = fila relativa, ah = columna
        Mov dl, al
        Add dl, 5           ;DL = fila absoluta en pantalla
        Mov ch, ah          ;CH = columna relativa (0 a 17)

        ;Determina si la celda esta ocupada o vacia
        Cmp di, BytesInBuffer
        Jae DC_Empty

        ;Celda ocupada
        Mov al, PageBuffer[di]
        Mov bl, al          ;guardo el byte en bl
        Call ByteToAttr     ;AH = color frente, AL = byte
        Or ah, BG_USED      ;AH = atributo completo (frente + fondo negro)
        Mov bh, ah          ;guardo atributo en bh
        Jmp DC_DrawBoth

        DC_Empty:
        Mov bl, ' '         ;byte ficticio para texto
        Mov bh, 08h         ;atributo: gris oscuro sobre negro para el area libre

        DC_DrawBoth:
        ;--- Dibujar en Panel Texto ---
        ;Columna texto = CH + 60
        Mov al, ch
        Xor ah, ah
        Add al, 60
        Mov dh, al          ;DH = columna texto
        
        ;Caracter para texto
        Mov al, bl          ;recupero el byte
        Cmp di, BytesInBuffer
        Jae DC_TextEmpty
        Call ByteToPrintable ;AL = caracter
        Jmp DC_PrintText
        DC_TextEmpty:
        Mov al, ' '
        DC_PrintText:
        Mov ah, bh          ;recupero atributos
        Call PutCharAttr

        ;--- Dibujar en Panel Hex ---
        ;Columna Hex = (CH * 3) + 2
        Mov al, ch
        Mov cl, 3
        Mul cl
        Add al, 2
        Mov dh, al          ;DH = columna hex
        Mov ah, bh          ;recupero atributos

        ;Si esta vacia imprimo "__ "
        Cmp di, BytesInBuffer
        Jae DC_HexEmpty

        ;Celda ocupada: convierto a hex
        Mov al, bl          ;recupero el byte
        Call ByteToHex      ;AH = nibble alto, AL = nibble bajo
        Mov bl, al          ;guardo el nibble bajo

        ;Imprimo nibble alto
        Mov al, ah
        Mov ah, bh          ;atributos
        Call PutCharAttr
        Inc dh              ;siguiente columna

        ;Imprimo nibble bajo
        Mov al, bl
        Call PutCharAttr
        Jmp DC_End

        DC_HexEmpty:
        Mov al, '_'
        Call PutCharAttr
        Inc dh
        Call PutCharAttr

        DC_End:
        POPS dx, cx, bx, ax
        Ret
    DrawCell EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawPanels
    ;Input:
    ;   Usa PageBuffer y BytesInBuffer
    ;Output:
    ;   Dibuja todas las celdas de la pagina
    DrawPanels Proc Near
        PUSHS di
        Xor di, di
        DP_Loop:
            Call DrawCell
            Inc di
            Cmp di, BYTESPAGE
        Jb DP_Loop
        POPS di
        Ret
    DrawPanels EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawCursor
    ;Input:
    ;   Usa CursorPos, PageStart, ActivePanel, HexPending, HiNibble
    ;Output:
    ;   Dibuja el cursor resaltando la celda actual
    DrawCursor Proc Near
        PUSHS ax, bx, cx, dx, di

        ;DI = posicion en la pagina = CursorPos - PageStart
        Mov ax, Word Ptr CursorPos
        Sub ax, Word Ptr PageStart
        Mov di, ax

        ;Calcula fila (DL) y columna relativa (CH)
        Mov cl, BYTESROW
        Div cl
        Mov dl, al
        Add dl, 5           ;fila absoluta
        Mov ch, ah          ;columna relativa

        ;Dibuja el cursor en Texto
        Mov al, ch
        Xor ah, ah
        Add al, 60
        Mov dh, al          ;columna texto
        Mov al, ' '         ;por defecto si esta vacio
        Cmp di, BytesInBuffer
        Jae DC_TextCurChar
        Mov al, PageBuffer[di]
        Call ByteToPrintable
        DC_TextCurChar:
        Mov ah, COL_CURSOR_OFF
        Cmp ActivePanel, 1
        Jne DC_PrintTextCur
        Mov ah, COL_CURSOR_ON
        DC_PrintTextCur:
        Call PutCharAttr

        ;Dibuja el cursor en Hex
        Mov al, ch
        Mov cl, 3
        Mul cl
        Add al, 2
        Mov dh, al          ;columna hex
        
        ;Determino color
        Mov bh, COL_CURSOR_OFF
        Cmp ActivePanel, 0
        Jne DC_GetHexChars
        Mov bh, COL_CURSOR_ON

        DC_GetHexChars:
        ;Si esta vacio es "__"
        Cmp di, BytesInBuffer
        Jae DC_CurHexEmpty
        Mov al, PageBuffer[di]
        Call ByteToHex      ;AH = nibble alto, AL = bajo
        Mov bl, al          ;guardo bajo en bl
        Mov al, ah          ;alto a AL para imprimir
        Jmp DC_PrintHexCur

        DC_CurHexEmpty:
        Mov al, '_'
        Mov bl, '_'

        DC_PrintHexCur:
        ;Ver si hay nibble pendiente
        Mov ah, bh          ;asumo color normal de cursor
        Cmp ActivePanel, 0
        Jne DC_PrnH1
        Cmp HexPending, 1
        Jne DC_PrnH1
        ;Si hay pendiente, el primer digito tiene color COL_PENDING
        Mov ah, COL_PENDING
        Mov al, HiNibble    ;muestro lo que digito
        
        DC_PrnH1:
        Call PutCharAttr    ;imprimo primer digito
        
        Inc dh
        Mov ah, bh          ;segundo digito con color cursor
        Mov al, bl          ;recupero nibble bajo (o '_')
        Call PutCharAttr    ;imprimo segundo digito

        POPS di, dx, cx, bx, ax
        Ret
    DrawCursor EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ReadCmdLine
    ;Input:
    ;   ES = segmento del PSP (la linea de comandos esta en ES:81h)
    ;Output:
    ;   FileName = nombre que venia en la linea de comandos (termina en 00h)
    ;   CF = 0 si habia un nombre
    ;   CF = 1 si no venia nada
    ReadCmdLine Proc Near
        PUSHS ax, cx, si, di

        Xor ch, ch
        Mov cl, es:[80h]            ;largo de la linea de comandos
        Mov si, 81h
        Mov di, Offset FileName

        ;Salto los espacios del inicio
        RCL_Skip:
            Jcxz RCL_Empty
            Cmp Byte Ptr es:[si], ' '
            Jne RCL_Copy
            Inc si
            Dec cx
        Jmp RCL_Skip

        ;Copio hasta un espacio, el Enter (0Dh) o el maximo
        RCL_Copy:
            Mov al, es:[si]
            Cmp al, ' '
            Je RCL_Done
            Cmp al, 0Dh
            Je RCL_Done
            Mov [di], al
            Inc si
            Inc di
            Dec cx
            Cmp di, Offset FileName + 126
            Jae RCL_Done
        Jcxz RCL_Done
        Jmp RCL_Copy

        RCL_Done:
        Mov Byte Ptr [di], 00h
        Clc
        Jmp RCL_End

        RCL_Empty:
        Mov FileName, 00h
        Stc

        RCL_End:
        POPS di, si, cx, ax
        Ret
    ReadCmdLine EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;AskFileName
    ;Input:
    ;Output:
    ;   FileName = nombre digitado (termina en 00h)
    ;   CF = 0 si digito un nombre y dio Enter
    ;   CF = 1 si dio Esc
    AskFileName Proc Near
        PUSHS ax, cx, dx, si, di

        ;Escribo el prompt en la fila de mensajes
        Mov dl, MSGROW
        Mov ah, COL_MSG
        Call ClearRow
        Mov dh, 0
        Mov si, Offset TxtPrompt
        Mov cx, 80
        Call PrnRot                 ;dh = columna donde empieza el nombre

        Xor di, di                  ;di = cantidad de letras digitadas
        AFN_Key:
            Xor ah, ah
            Int 16h                 ;al = tecla
            Cmp al, 0Dh
            Je AFN_Enter
            Cmp al, 1Bh
            Je AFN_Esc
            Cmp al, 08h
            Je AFN_Back
            Cmp al, 20h
            Jb AFN_Key              ;teclas raras, las ignoro
            Cmp di, 60
            Jae AFN_Key             ;ya no cabe mas

            Mov FileName[di], al
            Inc di
            Mov ah, COL_MSG
            Call PutCharAttr
            Inc dh
        Jmp AFN_Key

        ;Borrar la ultima letra
        AFN_Back:
            Or di, di
            Jz AFN_Key
            Dec di
            Dec dh
            Mov al, ' '
            Mov ah, COL_MSG
            Call PutCharAttr
        Jmp AFN_Key

        ;Enter: si no escribio nada, sigue esperando
        AFN_Enter:
            Or di, di
            Jz AFN_Key
            Mov FileName[di], 00h
            Clc
            Jmp AFN_End

        AFN_Esc:
            Stc

        AFN_End:
        POPS di, si, dx, cx, ax
        Ret
    AskFileName EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;PrepareCopy
    ;Input:
    ;   FileName = nombre del archivo original
    ;Output:
    ;   Crea la copia de trabajo (FileCopyName) con el contenido del original
    ;   Handle = handle de la copia (abierta para leer y escribir)
    ;   FileSize = tamano del archivo en bytes
    ;   CF = 0 si todo salio bien
    ;   CF = 1 si hubo error (el original no existe, no se pudo crear, etc.)
    ;   Nota: usa PageBuffer como buffer temporal para copiar
    PrepareCopy Proc Near
        PUSHS ax, bx, cx, dx

        ;Abro el original solo para leer
        Mov ax, 3D00h
        Mov dx, Offset FileName
        Int 21h
        Jnc PC_OpenOk
        Jmp PC_End
        PC_OpenOk:
        Mov SrcHandle, ax

        ;Creo la copia (si ya existe la sobreescribe)
        Mov ah, 3Ch
        Xor cx, cx
        Mov dx, Offset FileCopyName
        Int 21h
        Jnc PC_Created
        Mov ah, 3Eh                 ;no pude crearla: cierro el original
        Mov bx, SrcHandle
        Int 21h
        Stc
        Jmp PC_End
        PC_Created:
        Mov Handle, ax

        ;Copio de pedazo en pedazo hasta que lea 0 bytes
        PC_Copy:
            Mov ah, 3Fh
            Mov bx, SrcHandle
            Mov cx, BYTESPAGE
            Mov dx, Offset PageBuffer
            Int 21h
            Jc PC_Fail
            Or ax, ax
            Jz PC_Done
            Mov cx, ax              ;escribo solo lo que lei
            Mov ah, 40h
            Mov bx, Handle
            Int 21h
            Jc PC_Fail
        Jmp PC_Copy

        ;Termine: cierro el original y saco el tamano de la copia
        PC_Done:
        Mov ah, 3Eh
        Mov bx, SrcHandle
        Int 21h
        Mov ax, 4202h
        Mov bx, Handle
        Xor cx, cx
        Xor dx, dx
        Int 21h                     ;dx:ax = tamano
        Jc PC_End
        Mov Word Ptr FileSize, ax
        Mov Word Ptr FileSize+2, dx
        Clc
        Jmp PC_End

        ;Fallo a la mitad: cierro los dos archivos
        PC_Fail:
        Mov ah, 3Eh
        Mov bx, SrcHandle
        Int 21h
        Mov ah, 3Eh
        Mov bx, Handle
        Int 21h
        Stc

        PC_End:
        POPS dx, cx, bx, ax
        Ret
    PrepareCopy EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;WriteByteToCopy
    ;Input:
    ;   AL = byte a escribir en la posicion CursorPos de la copia
    ;Output:
    ;   Escribe el byte en la copia y marca Dirty = 1
    ;   CF = 1 si hubo error
    WriteByteToCopy Proc Near
        PUSHS ax, bx, cx, dx

        Mov OneByte, al

        ;Me muevo a la posicion del cursor
        Mov ax, 4200h
        Mov bx, Handle
        Mov cx, Word Ptr CursorPos+2
        Mov dx, Word Ptr CursorPos
        Int 21h
        Jc WBC_End

        ;Escribo 1 byte
        Mov ah, 40h
        Mov cx, 1
        Mov dx, Offset OneByte
        Int 21h
        Jc WBC_End

        Mov Dirty, 1
        Clc

        WBC_End:
        POPS dx, cx, bx, ax
        Ret
    WriteByteToCopy EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ApplyByte
    ;Input:
    ;   AL = byte nuevo para la posicion del cursor
    ;Output:
    ;   Lo guarda en PageBuffer y en la copia
    ApplyByte Proc Near
        PUSHS ax, di

        Mov di, Word Ptr CursorPos
        Sub di, Word Ptr PageStart      ;di = indice dentro de la pagina
        Mov PageBuffer[di], al
        Call WriteByteToCopy

        ;Si escribi al final del archivo, el tamano crece 1 byte
        Mov ax, Word Ptr CursorPos
        Mov dx, Word Ptr CursorPos+2
        Cmp dx, Word Ptr FileSize+2
        Jne AB_End
        Cmp ax, Word Ptr FileSize
        Jne AB_End
        ;Es igual: el archivo crece
        Add Word Ptr FileSize, 1
        Adc Word Ptr FileSize+2, 0
        Inc BytesInBuffer           ;hay un byte mas visible en la pagina
        Call DrawInfoLine           ;para actualizar el total de paginas

        AB_End:
        POPS di, ax
        Ret
    ApplyByte EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;HexEditKey
    ;Input:
    ;   AL = tecla digitada (panel hex activo)
    ;Output:
    ;   1er digito: queda pendiente y se dibuja en el cursor
    ;   2do digito: arma el byte, lo guarda y avanza el cursor
    ;   Si no es digito hexadecimal, cancela el pendiente
    HexEditKey Proc Near
        PUSHS ax, bx, cx

        ;Guardo el caracter en mayuscula (para dibujarlo)
        Mov bl, al
        Cmp bl, 'a'
        Jb HEK_Conv
        Sub bl, 20h
        HEK_Conv:

        Call HexCharToNibble        ;al = valor 0-15
        Jc HEK_Invalid

        Cmp HexPending, 0
        Jne HEK_Second

        ;Primer digito: lo dejo pendiente
        Mov HiNibble, bl            ;caracter para dibujar
        Mov HiValue, al             ;valor numerico
        Mov HexPending, 1
        Call DrawCursor
        Jmp HEK_End

        ;Segundo digito: byte = (alto * 16) + bajo
        HEK_Second:
        Mov cl, 4
        Mov ah, HiValue
        Shl ah, cl
        Or al, ah
        Call ApplyByte
        Mov HexPending, 0
        Mov bx, 1
        Call CursorMove             ;avanza y redibuja
        Jmp HEK_End

        ;No era hexadecimal
        HEK_Invalid:
        Cmp HexPending, 0
        Je HEK_End
        Mov HexPending, 0
        Call DrawCursor

        HEK_End:
        POPS cx, bx, ax
        Ret
    HexEditKey EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;TextEditKey
    ;Input:
    ;   AL = tecla digitada (panel texto activo)
    ;Output:
    ;   Si es imprimible (>= 20h) lo guarda en el cursor y avanza
    TextEditKey Proc Near
        PUSHS bx

        Cmp al, 20h
        Jb TEK_End
        Call ApplyByte
        Mov bx, 1
        Call CursorMove

        TEK_End:
        POPS bx
        Ret
    TextEditKey EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;LoadPage
    ;Input:
    ;   PageStart = posicion del archivo donde empieza la pagina
    ;Output:
    ;   PageBuffer = bytes de la pagina
    ;   BytesInBuffer = cuantos bytes se leyeron realmente
    ;   CF = 1 si hubo error
    LoadPage Proc Near
        PUSHS ax, bx, cx, dx

        ;Me muevo al inicio de la pagina
        Mov ax, 4200h
        Mov bx, Handle
        Mov cx, Word Ptr PageStart+2
        Mov dx, Word Ptr PageStart
        Int 21h
        Jc LP_End

        ;Leo la pagina
        Mov ah, 3Fh
        Mov bx, Handle
        Mov cx, BYTESPAGE
        Mov dx, Offset PageBuffer
        Int 21h
        Jc LP_End
        Mov BytesInBuffer, ax
        Clc

        LP_End:
        POPS dx, cx, bx, ax
        Ret
    LoadPage EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ReadKey
    ;Input:
    ;Output:
    ;   CF = 0 si es tecla normal: AL = caracter ASCII
    ;   CF = 1 si es tecla extendida (flechas, F1.., Alt-x): AH = scan code
    ReadKey Proc Near
        Xor ah, ah
        Int 16h

        ;Las extendidas vienen con AL = 0 (o 0E0h en algunos teclados)
        Cmp al, 00h
        Je RK_Ext
        Cmp al, 0E0h
        Je RK_Ext
        Clc
        Ret

        RK_Ext:
        Stc
        Ret
    ReadKey EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;SwitchPanel
    ;Input:
    ;   AL = panel nuevo (0 = hex, 1 = texto)
    ;Output:
    ;   Cambia el panel activo, cancela el digito pendiente y redibuja
    SwitchPanel Proc Near
        Mov ActivePanel, al
        Mov HexPending, 0
        Call DrawFrame
        Call DrawCursor
        Ret
    SwitchPanel EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;CursorMove
    ;Input:
    ;   BX = cuanto mover el cursor (con signo): -1, 1, -BYTESROW, etc.
    ;Output:
    ;   CursorPos movido, sin salirse del archivo (0 a FileSize-1)
    ;   Si el cursor sale de la pagina, carga la pagina nueva
    ;   Redibuja la celda vieja, la linea de informacion y el cursor
    CursorMove Proc Near
        PUSHS ax, bx, cx, dx, si, di

        Mov HexPending, 0

        ;Borro el cursor viejo redibujando su celda normal
        Mov di, Word Ptr CursorPos
        Sub di, Word Ptr PageStart
        Call DrawCell

        ;Extiendo el signo de BX hacia CX y sumo: DX:AX = CursorPos + BX
        Mov si, bx
        Xor cx, cx
        Test si, 8000h
        Jz CM_Add
        Mov cx, 0FFFFh
        CM_Add:
        Mov ax, Word Ptr CursorPos
        Mov dx, Word Ptr CursorPos+2
        Add ax, si
        Adc dx, cx

        ;Si quedo negativo, me quedo en 0
        Test dx, 8000h
        Jnz CM_Zero

        ;CX:BX = maximo cursor valido = FileSize
        Mov bx, Word Ptr FileSize
        Mov cx, Word Ptr FileSize+2

        ;Si me pase del ultimo, me quedo en el ultimo
        Cmp dx, cx
        Jb CM_Store
        Ja CM_Max
        Cmp ax, bx
        Jbe CM_Store
        CM_Max:
        Mov ax, bx
        Mov dx, cx
        Jmp CM_Store

        CM_Zero:
        Xor ax, ax
        Xor dx, dx

        CM_Store:
        Mov Word Ptr CursorPos, ax
        Mov Word Ptr CursorPos+2, dx

        ;Inicio de la pagina del cursor = (CursorPos / BYTESPAGE) * BYTESPAGE
        Mov bx, BYTESPAGE
        Call Div32By16          ;dx:ax = cociente
        Mov si, dx              ;guardo la parte alta del cociente
        Mul bx                  ;dx:ax = parte baja * BYTESPAGE
        Mov cx, ax
        Mov ax, si
        Push dx
        Mul bx                  ;ax = parte alta * BYTESPAGE
        Pop dx
        Add dx, ax
        Mov ax, cx              ;dx:ax = inicio de la pagina

        ;Si es otra pagina, la cargo y la redibujo
        Cmp dx, Word Ptr PageStart+2
        Jne CM_NewPage
        Cmp ax, Word Ptr PageStart
        Je CM_Draw
        CM_NewPage:
        Mov Word Ptr PageStart, ax
        Mov Word Ptr PageStart+2, dx
        Call LoadPage
        Call DrawPanels

        CM_Draw:
        Call DrawInfoLine
        Call DrawCursor

        POPS di, si, dx, cx, bx, ax
        Ret
    CursorMove EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;SaveScreen
    ;Input:
    ;Output:
    ;   Copia los 4000 bytes de la pantalla a ScreenSave
    SaveScreen Proc Near
        PUSHS ax, cx, si, di, ds, es

        Mov ax, 0B800h          ;origen = video
        Mov ds, ax
        Xor si, si
        Mov ax, Data            ;destino = ScreenSave
        Mov es, ax
        Mov di, Offset ScreenSave
        Mov cx, 2000            ;2000 palabras = 4000 bytes
        Cld
        Rep Movsw

        POPS es, ds, di, si, cx, ax
        Ret
    SaveScreen EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;RestoreScreen
    ;Input:
    ;   ScreenSave = pantalla guardada antes con SaveScreen
    ;Output:
    ;   Devuelve la pantalla como estaba
    RestoreScreen Proc Near
        PUSHS ax, cx, si, di, es

        Mov ax, 0B800h          ;destino = video
        Mov es, ax
        Xor di, di
        Mov si, Offset ScreenSave
        Mov cx, 2000
        Cld
        Rep Movsw

        POPS es, di, si, cx, ax
        Ret
    RestoreScreen EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ShowWindow
    ;Input:
    ;   SI = offset del texto: lineas terminadas en 00h y un 00h extra al final
    ;        (una linea vacia se escribe como " ")
    ;   CL = alto total de la ventana (lineas + 2)
    ;   CH = ancho total de la ventana
    ;Output:
    ;   Guarda la pantalla y dibuja la ventana centrada:
    ;   Quien llama debe usar RestoreScreen para quitarla.
    ShowWindow Proc Near
        PUSHS ax, bx, cx, dx, si

        Call SaveScreen

        ;Guardo las medidas y calculo la esquina superior izquierda
        Mov WinH, cl
        Mov WinW, ch

        Mov al, 25
        Sub al, cl
        Shr al, 1
        Mov WinRow, al
        Mov al, 80
        Sub al, ch
        Shr al, 1
        Mov WinCol, al

        Mov dl, WinRow
        Mov dh, WinCol
        Mov ah, COL_WIN
        
        ;Dibujo los bordes
        Call DrawBox

        ;Dibujo relleno
        Inc WinRow
        Inc WinCol
        Sub WinH, 2
        Sub WinW, 2

        Xor bl, bl                 
        SW_Row:
            Xor bh, bh              
            SW_Col:
                Mov dl, WinRow
                Add dl, bl
                Mov dh, WinCol
                Add dh, bh

                Mov al, ' '
                Mov ah, COL_WIN
            
                Call PutCharAttr

                Inc bh
                Mov al, WinW
                Cmp bh, al
            Jb SW_Col
            Inc bl
            Mov al, WinH
            Cmp bl, al
        Jb SW_Row

        ;Escribo las lineas de texto
        Mov bl, 1
        SW_Line:
            Cmp Byte Ptr [si], 00h
            Je SW_Done
            Mov dl, WinRow
            Add dl, bl
            Mov dh, WinCol
            Add dh, 2
            Mov ah, COL_WIN
            Mov cx, 60
            Call PrnRot

            ;Avanzo SI hasta el inicio de la siguiente linea
            SW_Skip:
                Cmp Byte Ptr [si], 00h
                Je SW_Next
                Inc si
            Jmp SW_Skip
            SW_Next:
            Inc si
            Inc bl
        Jmp SW_Line

        SW_Done:
        POPS si, dx, cx, bx, ax
        Ret
    ShowWindow EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;SaveToOriginal
    ;Input:
    ;   Handle = copia de trabajo
    ;Output:
    ;   Reescribe el original con el contenido de la copia y pone Dirty = 0
    ;   CF = 0 si salio bien
    ;   CF = 1 si hubo error (se muestra el mensaje y Dirty se mantiene)
    ;   Nota: usa PageBuffer para copiar, al final recarga la pagina actual
    SaveToOriginal Proc Near
        PUSHS ax, bx, cx, dx

        ;Creo el original (si ya existe lo vacia)
        Mov ah, 3Ch
        Xor cx, cx
        Mov dx, Offset FileName
        Int 21h
        Jnc STO_Created
        Jmp STO_Error               ;por ejemplo, de solo lectura
        STO_Created:
        Mov DstHandle, ax

        ;Me paro al inicio de la copia
        Mov ax, 4200h
        Mov bx, Handle
        Xor cx, cx
        Xor dx, dx
        Int 21h
        Jc STO_Fail

        ;Copio de pedazo en pedazo hasta que lea 0 bytes
        STO_Copy:
            Mov ah, 3Fh
            Mov bx, Handle
            Mov cx, BYTESPAGE
            Mov dx, Offset PageBuffer
            Int 21h
            Jc STO_Fail
            Or ax, ax
            Jz STO_Done
            Mov cx, ax
            Mov ah, 40h
            Mov bx, DstHandle
            Int 21h
            Jc STO_Fail
        Jmp STO_Copy

        ;Termine: cierro el original, limpio Dirty y recargo la pagina
        STO_Done:
        Mov ah, 3Eh
        Mov bx, DstHandle
        Int 21h
        Mov Dirty, 0
        Call LoadPage
        Clc
        Jmp STO_End

        STO_Fail:
        Mov ah, 3Eh
        Mov bx, DstHandle
        Int 21h
        Call LoadPage               ;PageBuffer quedo revuelto
        STO_Error:
        Mov si, Offset TxtErrSave
        Call ShowStatus
        Stc

        STO_End:
        POPS dx, cx, bx, ax
        Ret
    SaveToOriginal EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ConfirmDirty
    ;Input:
    ;   Usa Dirty
    ;Output:
    ;   Si no hay cambios, no pregunta nada.
    ;   Si hay cambios: S = salva, D = descarta, C o Esc = cancela
    ;   CF = 0 si se puede seguir (no habia cambios, salvo o descarto)
    ;   CF = 1 si cancelo o fallo el salvado
    ConfirmDirty Proc Near
        PUSHS ax, cx, si

        Cmp Dirty, 0
        Jne CD_Ask
        Clc
        Jmp CD_End

        CD_Ask:
        Mov si, Offset WinDirtyTxt
        Mov cl, 7
        Mov ch, 48
        Call ShowWindow

        CD_Key:
            Xor ah, ah
            Int 16h
            Cmp al, 1Bh             ;Esc
            Je CD_Cancel
            Or al, 20h              ;paso a minuscula
            Cmp al, 's'
            Je CD_Save
            Cmp al, 'd'
            Je CD_Discard
            Cmp al, 'c'
            Je CD_Cancel
        Jmp CD_Key

        CD_Save:
        Call RestoreScreen
        Call SaveToOriginal         ;deja CF listo
        Jmp CD_End

        CD_Discard:
        Call RestoreScreen
        Clc
        Jmp CD_End

        CD_Cancel:
        Call RestoreScreen
        Stc

        CD_End:
        POPS si, cx, ax
        Ret
    ConfirmDirty EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DoSave
    ;Input:
    ;Output:
    ;   F2: si hay cambios pide confirmacion y salva al original
    ;   Avisa el resultado en la fila de mensajes
    DoSave Proc Near
        PUSHS ax, cx, si

        Cmp Dirty, 0
        Jne DS_Ask
        Mov si, Offset TxtNoChanges
        Call ShowStatus
        Jmp DS_End

        DS_Ask:
        Mov si, Offset WinSaveTxt
        Mov cl, 7
        Mov ch, 48
        Call ShowWindow

        DS_Key:
            Xor ah, ah
            Int 16h
            Cmp al, 1Bh             ;Esc = no
            Je DS_No
            Or al, 20h
            Cmp al, 's'
            Je DS_Yes
            Cmp al, 'n'
            Je DS_No
        Jmp DS_Key

        DS_Yes:
        Call RestoreScreen
        Call SaveToOriginal
        Jc DS_Refresh               ;ya mostro el error
        Mov si, Offset TxtSavedOk
        Call ShowStatus
        Jmp DS_Refresh

        DS_No:
        Call RestoreScreen
        Jmp DS_End

        DS_Refresh:
        Call DrawInfoLine

        DS_End:
        POPS si, cx, ax
        Ret
    DoSave EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;AskNewFile
    ;Input:
    ;Output:
    ;   dinuja un cuadro en las pantallas para borrarlo
    ;   Y pregunta el nuevo archivo
    AskNewFile Proc Near

        Mov ah, 3Eh
                Mov bx, Handle
                Int 21h
                Mov ah, 41h
                Mov dx, Offset FileCopyName
                Int 21h

        Mov ah, 00h
        Mov al, 20h

        ;Frame izquierdo
        Mov dl, 5
        Mov dh, 1
        Mov cl, 18
        Mov ch, 55
        Call FillBox

        ;Frame derecho
        Mov dl, 5
        Mov dh, 59
        Mov cl, 18
        Mov ch, 20
        Call FillBox

        Mov dl, 0
        Mov dh, 0
        Mov cl, 1
        Mov ch, 80
        Call FillBox

        Ret
    AskNewFile EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ShowHelp
    ;Input:
    ;Output:
    ;   Abre una pantalla y escribe la ayuda del programa, espera a que se clicke cualquier tecla para salir
    SHowHelp Proc Near

        PUSHS ax, cx, si

        Mov si, Offset WinHelpTxt   ;Despliega el mensaje
        Mov cl, 25
        Mov ch, 60
        Call ShowWindow

        Xor ah, ah          ;Espera
        Int 16h

        Call RestoreScreen  ;recupera la pantalla
        POPS si, cx, ax
        Ret
    SHowHelp EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ShowAcercaDe
    ;Input:
    ;Output:
    ;   Abre una pantalla y escribe la ayuda del programa, espera a que se clicke cualquier tecla para salir
    ShowAcercaDe Proc Near

        PUSHS ax, cx, si

        Mov si, Offset WinAcercaDeTxt   ;Despliega el mensaje
        Mov cl, 18
        Mov ch, 70
        Call ShowWindow

        Xor ah, ah          ;Espera
        Int 16h

        Call RestoreScreen  ;recupera la pantalla
        POPS si, cx, ax
        Ret
    ShowAcercaDe EndP
;=========================================================================
Main:
;=========================================================================
;Protocolo de inicializacion  
    Mov ax, ds      ;Guardo la direccion del psp en es
    Mov es, ax

    Mov ax, Data 
    Mov ds, ax
    Mov ax, Pila
    Mov ss, ax
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -    

;Pantalla fija (lo que no cambia)
    Call SetVideoMode
    Call DrawFrame
    Call DrawKeysLine
    Call DrawTitle

    ;Primero intento con el nombre de la linea de comandos
    Call ReadCmdLine
    Jnc Main_Open

    ;Si no hay nombre, lo pregunto
    Main_Ask:
        Call AskFileName
        Jnc Main_Open
        Jmp EndProgram          ;Esc = salir 

    Main_Open:
        Call PrepareCopy
        Jnc Main_Opened
        Mov si, Offset TxtErrOpen
        Call ShowStatus
        Jmp Main_Ask

    Main_Opened:
    ;Cargo la primera pagina
    Mov Word Ptr PageStart, 0
    Mov Word Ptr PageStart+2, 0
    Call LoadPage
    Jnc Main_Loaded
    Mov si, Offset TxtErrRead
    Call ShowStatus
    Jmp Main_Close

    Main_Loaded:
    Mov si, Offset TxtLoaded
    Call ShowStatus
    Call DrawInfoLine
    Call DrawPanels
    Call DrawCursor

    ;Ciclo principal: leo una tecla y la atiendo
    Main_Loop:
        Call ReadKey
        Jc Main_Ext
        ;Teclas normales: las atiende el panel activo
        Cmp ActivePanel, 0
        Jne ML_TextKey
        Call HexEditKey
        Jmp Main_Loop
        ML_TextKey:
        Call TextEditKey
        Jmp Main_Loop

        ;Teclas extendidas: AH = scan code
        Main_Ext:

        Cmp ah, 59              ;F1 = Ayuda
        Jne ML_NotF1
        Call ShowHelp
        Jmp Main_Loop
        ML_NotF1:

        Cmp ah, 60              ;F2 = salvar
        Jne ML_NotF2
        Call DoSave
        Jmp Main_Loop
        ML_NotF2:

        Cmp ah, 61              ;F3 = Cargar
        Jne ML_NotF3    
            Call ConfirmDirty
            Jc ML_BackF3              ;cancelo, sigo editando
                Call AskNewFile
                Jmp Main_Ask
        ML_BackF3:
            Jmp Main_Loop
        ML_NotF3:

        Cmp ah, 67              ;F9 = Acerca de
        Jne ML_NotF9
        Call ShowAcercaDe
        Jmp Main_Loop
        ML_NotF9:

        Cmp ah, 68              ;F10 = salir (si hay cambios, pregunta)
        Jne ML_NotF10
            Call ConfirmDirty
            Jc ML_BackF10              ;cancelo, sigo editando
                Jmp Main_Close
        ML_BackF10:
        Jmp Main_Loop
        ML_NotF10:



        Cmp ah, 35              ;Alt-H = panel hex
        Jne ML_NotAltH
        Mov al, 0
        Call SwitchPanel
        Jmp Main_Loop
        ML_NotAltH:

        Cmp ah, 20              ;Alt-T = panel texto
        Jne ML_NotAltT
        Mov al, 1
        Call SwitchPanel
        Jmp Main_Loop
        ML_NotAltT:

        Cmp ah, 75              ;flecha izquierda
        Jne ML_NotLeft
        Mov bx, -1
        Jmp ML_Move
        ML_NotLeft:

        Cmp ah, 77              ;flecha derecha
        Jne ML_NotRight
        Mov bx, 1
        Jmp ML_Move
        ML_NotRight:

        Cmp ah, 72              ;flecha arriba
        Jne ML_NotUp
        Mov bx, -BYTESROW
        Jmp ML_Move
        ML_NotUp:

        Cmp ah, 80              ;flecha abajo
        Jne ML_NotDown
        Mov bx, BYTESROW
        Jmp ML_Move
        ML_NotDown:

        Cmp ah, 73              ;PgUp
        Jne ML_NotPgUp
        Mov bx, -BYTESPAGE
        Jmp ML_Move
        ML_NotPgUp:

        Cmp ah, 81              ;PgDn
        Je ML_PgDn
        Jmp Main_Loop           ;tecla que no conozco
        ML_PgDn:
        Mov bx, BYTESPAGE

        ML_Move:
        Call CursorMove
    Jmp Main_Loop

    ;Cierro la copia y la borro
    Main_Close:
    Mov ah, 3Eh
    Mov bx, Handle
    Int 21h
    Mov ah, 41h
    Mov dx, Offset FileCopyName
    Int 21h

    ;Call ClearWindow
;=========================================================================
EndProgram:
; Protocolo de finalizacion del programa
    ;Limpia la pantalla volviendo a configurar el modo de video normal
    Mov ax, 0003h
    Int 10h

    Mov ah, 01h     ;Recuperar cursor normal
    Mov cx, 0607h
    Int 10h

    Mov ax, 4C00h   
    Int 21h
;-------------------------------------------------------------------------
Code EndS
End Main
;#########################################################################

 
2