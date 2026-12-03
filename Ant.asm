; Documentacion Tarea Pequena Recursividad: Hormiguero
; ITCR
; IC3101 Arquitectura de Computadores
; Segundo Semestre 2026

; Estudiante: Luis Carlos Fuentes Calvo 2026106554

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

;Manual de usuario:
;   Objetivo del Juego:
;   - La hormigainicia en la esquina superior izquierda
;     y debe recorrer el hormiguero
;     buscando las 26 letras del abecedario en orden alfabetico:
;   - El laberinto cuenta con un muro exterior  y un pasillo
;   - Cuando la hormiga alcanza la letra
;     objetivo del turno actual, esta se resalta.
;   - Al alcanzar la letra 'Z', el juego se detiene y muestra un mensaje de
;     victoria en la barra inferior.
;
;   Controles:
;     Barra Espaciadora : Avanzar la hormiga.
;     A                 : Acerca de
;     X                 : Salir 

;Analisis de resultados:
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

;#########################################################################

;#########################################################################
Datos Segment

  ;Constantes de Dimensiones
  FilMax      EQU 24          
  ColMax      EQU 54          
  TotalCeldas EQU 1296        
  OffsetCol   EQU 13          
  NUMWALL     EQU 300         

  ;Caracteres y Atributos de Video 0B800h
  CHAR_MURO   EQU 177         
  CHAR_VACIO  EQU 178         
  ATTR_CAFE   EQU 06h         
  ATTR_NORMAL EQU 0Fh         
  ATTR_HORM   EQU 04h         
  ATTR_META   EQU 0Eh        
  ATTR_WIN    EQU 1Fh        
  COL_WIN     EQU 0Fh         
  ATTR_STATUS EQU 1Eh        
  ATTR_WINMSG EQU 2Fh         

  ;Variables de Tiempo y Aleatoriedad
  Pausa1      dw 1000
  Pausa2      dw 100          ; En total hace de pausa 1000x100=100 000 de nops
  Semilla     dw ?
  Over        dw 0            ; Contador de seguridad para ciclos aleatorios

  ;Estructuras del Laberinto y Pantalla
  Hormiguero  db TotalCeldas dup(' ') ;Matriz logica del laberinto 
  Visitados   db TotalCeldas dup(0)   ;Matriz de control 0=Libre, 1=Visitado
  ScreenSave  dw 2000 dup(?)           

  ;Variables de Ventana Emergente
  WinRow      db ?
  WinCol      db ?
  WinH        db ?
  WinW        db ?

  ;Estado del Juego y la Hormiga 
  Fil         dw ?            
  Col         dw ?            
  FilMeta     dw ?            
  ColMeta     dw ?            
  Letra       db 'A'          ;objetivo actual 
  Encontrado  db 0            
  SalirJuego  db 0            
  HHH         db '*', ATTR_HORM 

  ;Textos
  TxtStatus   db " Letra objetivo: [A] | ESPACIO: Paso a paso | A: Acerca de | X: Salir     ", 00h
  TxtVictoria db "  !FELICIDADES! La hormiga recorrio de la A a la Z con exito (Presione tecla) ", 00h

  WinAcercaDeTxt db "                                                             ", 00h
                 db "  EL HORMIGUERO                          ,                   ", 00h
                 db "  IC3101 Arq. Computadores  ,-.       _,---._ __  / \        ", 00h
                 db "                           /  )    .-'       `./ /   \       ", 00h
                 db "                          (  (   ,'            `/    /|      ", 00h
                 db "  Hecho por:               \  `-'             \'\   / |      ", 00h
                 db "  Luis Fuentes              `.              ,  \ \ /  |      ", 00h
                 db "                             /`.          ,'-`----Y   |      ", 00h
                 db "                            (            ;        |   '      ", 00h
                 db "  ITCR - II Semestre 2026   |  ,-.    ,-'         |  /       ", 00h
                 db "                            |  | (   |       ARKY | /        ", 00h
                 db "                            )  |  \  `.___________|/         ", 00h
                 db "                            `--'   `--'                      ", 00h
                 db "         [ Presione cualquier tecla para continuar ]         ", 00h
                 db 00h, 00h

Datos EndS
;#########################################################################

;#########################################################################
Pila Segment Stack 'stack'
   dw 4096 Dup (?)             ;8192 bytes para soportar la recursividad profunda
Pila EndS
;#########################################################################

;#########################################################################
Codigo Segment
;-------------------------------------------------------------------------
Assume cs:Codigo, ds:Datos, ss:Pila
;-------------------------------------------------------------------------
;***RUTINAS***
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;SetVideoMode
    ;Input:
    ;
    ;Output:
    ;   Configura el modo video 80x25, limpia pantalla y esconde el cursor
    SetVideoMode Proc Near
        PUSHS ax, bx, cx

        ;Empieza modo video y limpia la pantalla
        Mov ah, 00h
        Mov al, 03h
        Int 10h

        ;Usar bit 7 como fondo claro, no como blinking
        Mov ax, 1003h
        Mov bl, 00h
        Int 10h

        ;Esconder el cursor
        Mov ah, 01h
        Mov cx, 2000h
        Int 10h

        POPS cx, bx, ax
        Ret
    SetVideoMode EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;CamLin
    CamLin Proc Near
        PUSHS ax, dx
        Mov dl, 13
        Mov ah, 02h
        Int 21h
        Mov dl, 10
        Int 21h
        POPS dx, ax
        Ret
    CamLin EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;Pausa
    Pausa Proc Near
        Push cx
        Mov cx, Pausa1       ; Hacemos una pausa de 100 x 1000 nops
    P1: Push cx
        Mov cx, Pausa2
    P2: Nop
        Loop P2
        Pop cx
        Loop P1
        Pop cx
        Ret
    Pausa EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;Randomize
    ;Esta rutina es la que inicializa la semilla para pedir numeros seudoaleatorios.
    Randomize Proc Near
        PUSHS ax, cx, dx

        Mov ah, 2Ch          ; Solicitamos el tiempo del sistema. En dh seg y en dl centesimas
        Int 21h

        Mov ah, dl           ; Generamos semilla de 16 bits concatenando seg y centesimas
        Mov al, dh

        Mov Word Ptr Semilla, ax

        POPS dx, cx, ax
        Ret
    Randomize EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;Random
    ;Esta rutina genera un numero aleatorio entre 0 y (bx - 1)
    ;Supone que en la variable Semilla se conserva la semilla con la que se debe trabajar.
    Random Proc Near
        PUSHS cx, dx, di

        Mov ax, Semilla      ; Calculamos la nueva semilla

        ;Trabajo de random de xor de 16 bits
        Mov cl, 7            ; Shift izq de 7
        Shl ax, cl
        Xor ax, Semilla      ; Xor con el original
        Mov di, ax           ; Guardamos el resultado temporal
        Mov cl, 9            ; Shift der de 9
        Shr ax, cl
        Xor ax, di
        Mov di, ax           ; Guardamos el resultado temporal
        Mov cl, 8            ; Shift izq de 8
        Shl ax, cl
        Xor ax, di

        Mov Semilla, ax      ; Almacenamos la semilla para el siguiente numero

        Xor dx, dx           ; Normalizamos el random al rango que nos indican en bx
        Div bx

        Mov ax, dx

        POPS di, dx, cx
        Ret
    Random EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;PonerUno
    ;Input:
    ;   CL = fila del laberinto 
    ;   CH = columna del laberinto 
    ;   DX = dl atributo, dh caracter
    ;Output:
    ;   Pone el caracter en pantalla sumando OffsetCol para centrar
    PonerUno Proc Near
        PUSHS ax, bx, cx, dx

        Mov al, 160
        Mov bl, cl
        Mul bl
        Mov bl, ch
        Xor bh, bh
        Add bx, OffsetCol    ; Centrado horizontal en pantalla (80x25)
        Shl bx, 1
        Add bx, ax

        Mov Word Ptr es:[bx], dx ; Lo ponemos en pantalla

        POPS dx, cx, bx, ax
        Ret
    PonerUno EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;GetUno
    ;Input:
    ;   CL = fila del laberinto (0..23)
    ;   CH = columna del laberinto (0..53)
    ;Output:
    ;   DX = dl atributo, dh caracter
    GetUno Proc Near
        PUSHS ax, bx, cx

        Mov al, 160
        Mov bl, cl
        Mul bl
        Mov bl, ch
        Xor bh, bh
        Add bx, OffsetCol    ; Centrado horizontal en pantalla (80x25)
        Shl bx, 1
        Add bx, ax

        Mov dx, Word Ptr es:[bx] ; Extraemos lo que hay en pantalla

        POPS cx, bx, ax
        Ret
    GetUno EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;PutCharAttr
    ;Input:
    ;   DL = fila (0-24)
    ;   DH = columna (0-79)
    ;   AL = caracter (ASCII)
    ;   AH = atributos
    ;Output:
    ;   Escribe el caracter dado en la posicion absoluta de pantalla
    PutCharAttr Proc Near
        PUSHS ax, bx, cx, dx, di, es

        ;Pone el es a apuntar al segmento de video
        Mov bx, 0B800h
        Mov es, bx

        ;Calcular desplazamiento
        Push ax
        Mov al, dl
        Mov cl, 80
        Mul cl
        Mov cl, dh
        Xor ch, ch
        Add ax, cx
        Shl ax, 1
        Mov di, ax
        Pop ax

        ;Escribo en el segmento de video
        Mov Word Ptr es:[di], ax

        POPS es, di, dx, cx, bx, ax
        Ret
    PutCharAttr EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawBox
    ;Input:
    ;   DL = fila de esquina izquierda superior (0-24)
    ;   DH = columna esquina izquierda superior (0-79)
    ;   CL = Altura
    ;   CH = Ancho
    ;   AH = Atributos
    ;Output:
    ;   Dibuja un marco de borde doble 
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
;PrnRot
    ;Input:
    ;   SI = offset del texto (termina en 00h)
    ;   DL = fila
    ;   DH = columna donde empieza
    ;   AH = atributos
    ;   CX = maximo de caracteres a escribir
    ;Output:
    ;   Escribe el texto con color
    PrnRot Proc Near
        PUSHS ax, cx, si

        PR_Next:
            Jcxz PR_End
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
;SaveScreen
    ;Input:
    ;Output:
    ;   Copia los 4000 bytes (2000 palabras) de 0B800h a ScreenSave
    SaveScreen Proc Near
        PUSHS ax, cx, si, di, ds, es

        Mov ax, 0B800h
        Mov ds, ax
        Xor si, si
        Mov ax, Datos           
        Mov es, ax
        Mov di, Offset ScreenSave
        Mov cx, 2000            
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
    ;   Devuelve los 4000 bytes a la memoria de video 0B800h
    RestoreScreen Proc Near
        PUSHS ax, cx, si, di, es

        Mov ax, 0B800h          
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
    ;   CL = alto total de la ventana
    ;   CH = ancho total de la ventana
    ;Output:
    ;   Guarda la pantalla y dibuja la ventana 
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
            Mov cx, 62
            Call PrnRot

            ;Avanzo si hasta el inicio de la siguiente linea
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
;ShowAcercaDe
    ;Input:
    ;Output:
    ;   Muestra la ventana Acerca de, espera una tecla y restaura la pantalla
    ShowAcercaDe Proc Near
        PUSHS ax, cx, si

        Mov si, Offset WinAcercaDeTxt
        Mov cl, 18
        Mov ch, 68
        Call ShowWindow

        Xor ah, ah              ; Espera cualquier tecla
        Int 16h

        Call RestoreScreen      ; Recupera la pantalla intacta
        POPS si, cx, ax
        Ret
    ShowAcercaDe EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawStatus
    ;Input:
    ;   Usa Letra y TxtStatus
    ;Output:
    ;   Actualiza y dibuja la barra de estado en la fila 24
    DrawStatus Proc Near
        PUSHS ax, cx, dx, si

        Mov al, Letra
        Mov Byte Ptr TxtStatus[18], al

        Mov dl, 24
        Mov ah, ATTR_STATUS
        Call ClearRow

        Mov dh, 3
        Mov si, Offset TxtStatus
        Mov cx, 76
        Call PrnRot

        POPS si, dx, cx, ax
        Ret
    DrawStatus EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;EsperarPaso
    ;Input:
    ;Output:
    ;   a
    ;   x
    ;   espacio
    EsperarPaso Proc Near
        PUSHS ax

        EP_WaitKey:
            Xor ah, ah
            Int 16h

            Cmp al, ' '
            Je EP_Done

            Cmp al, 'a'
            Je EP_Acerca
            Cmp al, 'A'
            Je EP_Acerca

            Cmp al, 'x'
            Je EP_Salir
            Cmp al, 'X'
            Je EP_Salir

        Jmp EP_WaitKey

        EP_Acerca:
            Call ShowAcercaDe
            Jmp EP_WaitKey

        EP_Salir:
            Mov SalirJuego, 1

        EP_Done:
        POPS ax
        Ret
    EsperarPaso EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DespHormiguero
    ;Input:
    ;   Usa la matriz Hormiguero (24x54)
    ;Output:
    ;   Despliega el hormiguero directamente en memoria de video 0B800h
    DespHormiguero Proc Near
        PUSHS ax, cx, dx, si

        Xor si, si
        Xor cl, cl           ; Indice para las filas (0..23)
        Cic_DH1:
            Cmp cl, FilMax
            Je SalirDH
            Xor ch, ch       ; Indice para las columnas (0..53)
        Cic_DH2:
            Cmp ch, ColMax
            Je SalirCol
            Mov dl, Byte Ptr Hormiguero[si]
            Mov dh, ATTR_CAFE
            Cmp dl, 'A'
            Jb DH_Poner
            Cmp dl, 'Z'
            Ja DH_Poner
            Mov dh, ATTR_NORMAL
        DH_Poner:
            Call PonerUno
            Inc si
            Inc ch
            Jmp Cic_DH2
        SalirCol:
            Inc cl
            Jmp Cic_DH1

        SalirDH:
        POPS si, dx, cx, ax
        Ret
    DespHormiguero EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;CreaHormiguero
    ;Construye el hormiguero de 24x54:
    ;  1. Limpia las celdas
    ;  2. Coloca el muro exterior 
    ;  3. Coloca las letras ('A'..'Z') al azar en el interior 
    ;  4. Coloca muros al azar en el interior 
    CreaHormiguero Proc Near
        PUSHS ax, bx, cx, dx, si

        ;limpiar
        Xor si, si
        Mov cx, TotalCeldas
        CH_Limpia:
            Mov Byte Ptr Hormiguero[si], CHAR_VACIO
            Inc si
        Loop CH_Limpia

        ;Muro exterior superior 
        Xor si, si
        Mov cx, ColMax
        CH_MuroHoriz:
            Mov Byte Ptr Hormiguero[si], CHAR_MURO
            Mov Byte Ptr Hormiguero[si + (23 * ColMax)], CHAR_MURO
            Inc si
        Loop CH_MuroHoriz

        ;Muro izquierdo y derecho 
        Xor si, si
        Mov cx, FilMax
        CH_MuroVert:
            Mov Byte Ptr Hormiguero[si], CHAR_MURO
            Mov Byte Ptr Hormiguero[si + (ColMax - 1)], CHAR_MURO
            Add si, ColMax
        Loop CH_MuroVert

        ;Distribuir las 26 letras en el area interior 
        Call Randomize
        Mov cx, 26
        Mov Over, 0
        CreaHCic:
            Cmp Over, 2000
            Je CreaCicM2
            Inc Over

            Mov bx, 20               ; 20 filas interiores
            Call Random              ; ax = 0..19
            Add ax, 2                ; ax = 2..21
            Mov Fil, ax

            Mov bx, 50               ; 50 columnas interiores
            Call Random              ; ax = 0..49
            Add ax, 2                ; ax = 2..51
            Mov Col, ax

            Mov si, Fil
            Mov ax, ColMax
            Mul si
            Add ax, Col
            Mov si, ax
            Cmp Byte Ptr Hormiguero[si], CHAR_VACIO
            Jne CreaHCic
            Mov Byte Ptr Hormiguero[si], 64  ; La @
            Add Byte Ptr Hormiguero[si], cl  ; Le sumamos la letra por la que vamos
        Loop CreaHCic

        ;colocar muros
        CreaCicM2:
        Mov Over, 0
        Mov cx, NUMWALL
        CreaCicM:
            Cmp Over, 5000
            Je SalirCH
            Inc Over

            Mov bx, 20               ; 20 filas interiores
            Call Random              ; ax = 0..19
            Add ax, 2                ; ax = 2..21
            Mov Fil, ax

            Mov bx, 50               ; 50 columnas interiores
            Call Random              ; ax = 0..49
            Add ax, 2                ; ax = 2..51
            Mov Col, ax

            Mov si, Fil
            Mov ax, ColMax
            Mul si
            Add ax, Col
            Mov si, ax
            Cmp Byte Ptr Hormiguero[si], CHAR_VACIO
            Jne CreaCicM
            Mov Byte Ptr Hormiguero[si], CHAR_MURO ; Ponemos un muro
        Loop CreaCicM

        SalirCH:
        POPS si, dx, cx, bx, ax
        Ret
    CreaHormiguero EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;LimpiaVisitados
    ;Input:
    ;Output:
    ;   Reinicia en 0 las 1296 celdas de la matriz Visitados
    LimpiaVisitados Proc Near
        PUSHS cx, si

        Xor si, si
        Mov cx, TotalCeldas
        LV_Loop:
            Mov Byte Ptr Visitados[si], 0
            Inc si
        Loop LV_Loop

        POPS si, cx
        Ret
    LimpiaVisitados EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;Hormiga
    ;Procedimiento recursivo 
    ;Input:
    ;   Fil, Col = posicion 
    ;   Letra    =  objetivo actual ('A'..'Z')
    ;Output:
    ;   Encontrado = 1 si hallo la Letra objetivo 
    ;   SalirJuego = 1 si el usuario presiono 'x' o 'X'
    Hormiga Proc Near
        Push bp
        Mov bp, sp
        PUSHS ax, cx, dx, si

        ;Si ya encontramos la letra o el usuario pidio salir, cortar recursion
        Cmp Encontrado, 1
        Je H_SalirTemprano
        Cmp SalirJuego, 1
        Je H_SalirTemprano

        ;Caso Base: Verificar limites del laberinto 
        Cmp Fil, 0
        Jl H_SalirTemprano
        Cmp Fil, FilMax
        Jge H_SalirTemprano
        Cmp Col, 0
        Jl H_SalirTemprano
        Cmp Col, ColMax
        Jge H_SalirTemprano

        ;Calcular indice lineal en matrices: si = (Fil * ColMax) + Col
        Mov ax, ColMax
        Mul Fil
        Add ax, Col
        Mov si, ax

        ;Caso Base: Verificar si la celda ya fue visitada en esta busqueda
        Cmp Byte Ptr Visitados[si], 1
        Je H_SalirTemprano

        ;Leer el caracter y atributo actual en pantalla (cl = Fil, ch = Col)
        Mov cl, Byte Ptr Fil
        Mov ch, Byte Ptr Col
        Call GetUno                  

        ;Caso Base: Verificar si es un muro 
        Cmp dl, CHAR_MURO
        Jne H_EvaluarCelda

        H_SalirTemprano:
            Jmp H_Fin

        H_EvaluarCelda:
        ;Marcar la celda actual como visitada en esta busqueda
        Mov Byte Ptr Visitados[si], 1

        ;Caso Base 4: Verificar si encontramos la Letra objetivo
        Cmp dl, Letra
        Jne H_Recursivo
        Jmp H_Encontre

        H_Recursivo:

        ;Caso Recursivo: Celda caminable (' ' u otra letra que no toca aun)
        ;Guardamos dx (contenido original de la celda) y dibujamos la hormiga '*'
        Push dx
        Mov dx, Word Ptr HHH
        Call PonerUno

        ;Esperar barra espaciadora (permite 'A' para Acerca de y 'X' para Salir)
        Call EsperarPaso

        ;Restauramos el espacio o letra original antes de movernos a la siguiente celda
        Pop dx
        Call PonerUno

        Cmp SalirJuego, 1
        Je H_Fin

        ;Explorar Norte
        Dec Fil
        Call Hormiga
        Inc Fil
        Cmp Encontrado, 1
        Je H_Fin
        Cmp SalirJuego, 1
        Je H_Fin

        ;Explorar Este
        Inc Col
        Call Hormiga
        Dec Col
        Cmp Encontrado, 1
        Je H_Fin
        Cmp SalirJuego, 1
        Je H_Fin

        ;Explorar Sur
        Inc Fil
        Call Hormiga
        Dec Fil
        Cmp Encontrado, 1
        Je H_Fin
        Cmp SalirJuego, 1
        Je H_Fin

        ;Explorar Oeste
        Dec Col
        Call Hormiga
        Inc Col
        Jmp H_Fin

        ;Exito: Resaltar la letra encontrada
        H_Encontre:
            Mov dl, Letra
            Mov dh, ATTR_META
            Call PonerUno

            ;Guardar la posicion donde se encontro para iniciar desde aqui la siguiente
            Mov ax, Fil
            Mov FilMeta, ax
            Mov ax, Col
            Mov ColMeta, ax

            Mov Encontrado, 1

        H_Fin:
        POPS si, dx, cx, ax
        Pop bp
        Ret
    Hormiga EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawVictoria
    ;Input:
    ;   Usa TxtVictoria
    ;Output:
    ;   Muestra el banner de victoria en la fila 24 y espera una tecla
    DrawVictoria Proc Near
        PUSHS ax, cx, dx, si

        Mov dl, 24
        Mov ah, ATTR_WINMSG
        Call ClearRow

        Mov dh, 1
        Mov si, Offset TxtVictoria
        Mov cx, 78
        Call PrnRot

        Xor ah, ah
        Int 16h

        POPS si, dx, cx, ax
        Ret
    DrawVictoria EndP
;-------------------------------------------------------------------------
;=========================================================================
Main:
;=========================================================================
    Mov ax, Pila
    Mov ss, ax

    Mov ax, Datos
    Mov ds, ax

    Mov ax, 0B800h
    Mov es, ax

    Call SetVideoMode
    Call CreaHormiguero
    Call DespHormiguero

    ;Posicion inicial de la hormiga
    Mov Fil, 1
    Mov Col, 1
    Mov Letra, 'A'

    ;Ciclo que busca desde la 'A' hasta la 'Z'
    CicloLetras:
        Call DrawStatus
        Call LimpiaVisitados
        Mov Encontrado, 0

        Call Hormiga

        ;Si el usuario presiono 'x' salir
        Cmp SalirJuego, 1
        Je SalirAll

        ;Si encontro la letra objetivo, la siguiente busqueda parte de esa celda
        Cmp Encontrado, 1
        Jne CL_Siguiente
        Mov ax, FilMeta
        Mov Fil, ax
        Mov ax, ColMeta
        Mov Col, ax

    CL_Siguiente:
        Inc Letra
        Cmp Letra, 'Z'
        Jbe CicloLetras

    ;Al completar de la 'A' a la 'Z', mostrar mensaje de victoria
    Call DrawVictoria

SalirAll:
    ;Limpiar pantalla
    Mov ax, 0003h
    Int 10h

    Mov ax, 4C00h
    Int 21h 

Codigo EndS

End Main
;#########################################################################
