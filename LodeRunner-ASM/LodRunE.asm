; Documentacion Lode Runer editor de niveles
; ITCR
; IC3101 Arquitectura de Computadores
; Segundo Semestre 2026
; Estudiante: Luis Carlos Fuentes Calvo 2026106554

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

;Manual de usuario:
;   Al iniciar pide el numero de nivel. Si el nivel no existe se crea uno vacio con el
;   protagonista en la esquina inferior derecha.
;
;   Pantalla:
;     Fila superior   : nivel que se esta editando, si hay cambios sin
;                       salvar, posicion del cursor, cantidad de antagonistas y de protagonistas.
;     Parte de abajo  : lista de los componentes y el numero que los representa.
;
;   Componentes (se colocan digitando el numero en la posicion del cursor):
;     0 vacio   1 protagonista   2 antagonista   3 tesoro   4 ladrillo   5 cemento
;     6 ladrillo falso   7 cuerda   8 escalera   9 escalera final
;     Solo puede haber un protagonista: al digitar 1 el protagonista se mueve al cursor.
;     Los demas componentes se duplican.
;
;   Controles:
;     Flechas : Mueven el cursor por el nivel.
;     0 - 9   : Colocan el componente en la celda del cursor.
;     F1      : Muestra la ayuda.
;     F2      : Salva el nivel (pide confirmacion). Solo se salva si hay un protagonista y no mas de 6 antagonistas.
;     F3      : Carga otro nivel (si hay cambios sin salvar pregunta que hacer).
;     F4      : Limpia el nivel (pide confirmacion).
;     F9      : Acerca de...
;     F10/Esc : Salir (pide confirmacion).

;Analisis de resultados
;   A - concluido con exito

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
;Archivos
    Handle dw ?
    FileName db 'NVL001.TXT',0
    FileBuf db 512 Dup(?)       
    OutBuf db 448 Dup(?)        

;Nivel
    MAXLEVEL Equ 150            
    MAXENEM Equ 6               
    MatrixMapFile db 416 Dup (?)    
    CurrentLevel dw 1
    CurRow db 0                 
    CurCol db 0                 
    Dirty db 0                  ;1 = hay cambios sin salvar

;Pantalla del juego
    GAMECOL Equ 14
    GAMEROW Equ 4

    EMPTYCHAR Equ 20h
    PLAYERCHAR Equ 0EAh
    ENEMYCHAR  Equ 9Dh
    TREASURECHAR Equ 0ECh
    BRICKSCHAR Equ 0B0h
    CONCRETECHAR Equ 0DBh
    FAKEBRICKSCHAR Equ 0B1h
    ROPECHAR Equ 0C4h
    LADDERCHARLEFT Equ 0C3h
    LADDERCHARRIGHT Equ 0B4h

    ;Atributos
    EMPTYATTR Equ 07h
    PLAYERATTR Equ 0Fh
    ENEMYATTR Equ 0Dh
    TREASUREATTR Equ 0Eh
    BRICKSATTR Equ 9Bh    
    CONCRETEATTR Equ 09h 
    FAKEBRICKSATTR Equ 64h      
    ROPEATTR Equ 0Ch
    LADDERATTR Equ 0Ch
    FINALLADDERATTR Equ 02h     
    CURSORBG Equ 0A0h            ;fondo azul de la celda del cursor

    TileChars db EMPTYCHAR, PLAYERCHAR, ENEMYCHAR, TREASURECHAR, BRICKSCHAR
              db CONCRETECHAR, FAKEBRICKSCHAR, ROPECHAR, LADDERCHARLEFT, LADDERCHARLEFT
    TileAttrs db EMPTYATTR, PLAYERATTR, ENEMYATTR, TREASUREATTR, BRICKSATTR
              db CONCRETEATTR, FAKEBRICKSATTR, ROPEATTR, LADDERATTR, FINALLADDERATTR

;Zonas de la pantalla
    INFOROW Equ 0               ;fila de informacion
    KEYSROW Equ 1               ;fila del manual de teclas
    MSGROW Equ 2                ;fila de mensajes
    LEGROW Equ 21               ;fila del titulo de la lista de componentes
    COL_INFO Equ 0Fh            
    COL_KEYS Equ 07h           
    COL_MSG Equ 0Eh            
    COL_BAD Equ 4Fh             
    COL_LEG Equ 07h
    WINATTR Equ 1Fh             ;ventanas emergentes
    PROMPTCOL Equ 36            ;columna donde se digita el numero de nivel

    NumBuf db 3 Dup (?)         
    LvlDigits db 3 Dup (?)     
    BadLevelFlag db 0
    ScreenSave db 4000 Dup (?)  

;Textos
    TxtKeys db 'F1 Ayuda F2 Salvar F3 Cargar F4 Limpiar F9 Acerca F10 Salir  0-9 Colocar',0
    TxtNivel db 'NIVEL: ',0
    TxtDirty db '[Modificado]',0
    TxtFila db 'Fila:',0
    TxtCol db 'Col:',0
    TxtEnem db 'Enemigos:',0
    TxtOf6 db '/6',0
    TxtJug db 'Jugador:',0
    TxtLegend db ' Componentes: digite el numero para colocarlo en el cursor',0

    TxtPromptLevel db ' Digite el numero de nivel (1-150): ',0
    TxtBadLevel db ' Debe estar entre 1 y 150',0
    TxtLoaded db ' Nivel cargado',0
    TxtNew db ' Nivel nuevo (no existia): vacio, con el protagonista abajo a la derecha',0
    TxtSavedOk db ' Nivel salvado',0
    TxtNoChanges db ' No hay cambios que salvar',0
    TxtErrSave db ' Error: no se pudo salvar el nivel',0
    TxtNoPlayer db ' Error: el nivel necesita un protagonista (digito 1)',0
    TxtManyPlayers db ' Error: solo puede haber un protagonista',0
    TxtManyEnem db ' Error: hay mas de 6 antagonistas (digito 2)',0
    TxtCancel db ' Cancelado',0
    TxtCleared db ' Nivel limpiado',0

    Lg0 db 'Vacio',0
    Lg1 db 'Protagonista',0
    Lg2 db 'Antagonista',0
    Lg3 db 'Tesoro',0
    Lg4 db 'Ladrillo',0
    Lg5 db 'Cemento',0
    Lg6 db 'Falso',0
    Lg7 db 'Cuerda',0
    Lg8 db 'Escalera',0
    Lg9 db 'Esc. final',0
    LegendNames dw Offset Lg0, Offset Lg1, Offset Lg2, Offset Lg3, Offset Lg4
                dw Offset Lg5, Offset Lg6, Offset Lg7, Offset Lg8, Offset Lg9

;Ventanas emergentes
    WinDirtyTxt db 'Hay cambios sin salvar.',0
                db ' ',0
                db 'S = Salvar   D = Descartar   C = Cancelar',0,0

    WinSaveTxt db 'Salvar los cambios del nivel?',0
               db ' ',0
               db 'S = Si    N = No',0,0

    WinClearTxt db 'Limpiar el nivel?',0
                db ' ',0
                db 'S = Si    N = No',0,0

    WinExitTxt db 'Desea salir del editor?',0
               db ' ',0
               db 'S = Si    N = No',0,0

    WinHelpTxt db '       = MENU DE AYUDA =',0
               db ' ',0
               db ' Flechas : mover el cursor',0
               db ' 0 - 9   : colocar el componente en el cursor',0
               db ' ',0
               db ' ',0
               db ' 0 vacio       1 protagonista   2 antagonista',0
               db ' 3 tesoro      4 ladrillo       5 cemento',0
               db ' 6 ladr. falso 7 cuerda         8 escalera',0
               db ' 9 escalera final',0
               db ' ',0
               db ' F1  : ayuda',0
               db ' F2  : salvar ',0
               db ' F3  : cargar un nivel, si no existe se crea vacio',0
               db ' F4  : limpiar el nivel',0
               db ' F9  : acerca de...',0
               db ' F10 : salir ',0
               db ' ',0
               db ' = PRESIONE CUALQUIER TECLA PARA CERRAR =',0,0

    WinAboutTxt db ' ',0
                db '    FUELUIE - Editor de niveles de LODE RUNNER',0
                db ' ',0
                db '    Proyecto para ARKY',0
                db '    ITCR - IC3101 Arquitectura de Computadores',0
                db '    II semestre 2026',0
                db ' ',0
                db '    Hecho por Luis Fuentes',0
                db ' ',0
                db ' = PRESIONE CUALQUIER TECLA PARA CERRAR =',0,0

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
;ReadKey
    ;Input:
    ;Output:
    ;   CF = 0 si es tecla normal: AL = caracter ASCII
    ;   CF = 1 si es tecla extendida (flechas, F1.., Alt-x): AH = scan code
    ReadKey Proc Near
        Xor ah, ah
        Int 16h

        ;Las extendidas vienen con AL = 0 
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
;LoadLevel
    ;Input:
    ;   FileName
    ;Output:
    ;   MatrixMapFile
    ;   CF = 1 No existe
    LoadLevel Proc Near
        PUSHS ax, bx, cx, dx, di, si
        

        ;Abrir archivo solo lectura
        Mov ah, 3Dh
        Mov al, 0
        Lea dx, FileName
        Int 21h
        jc LL_NoExiste
        Mov Handle, ax

        ;Guardo el contenido de el archivo en FileBuf
        Mov ah, 3Fh
        Mov bx, Handle
        Mov cx, 512
        Lea dx, FileBuf
        Int 21h

        ;Caracteres leidos
        Mov cx, ax

        ;cierro el archivo
        Mov bx, Handle
        Mov ah, 3Eh
        Int 21h

        ;Guardo la matriz sin los cambios de linea
        Lea si, FileBuf
        Lea di, MatrixMapFile
        Cld 
        Xor bx, bx                  ;cantidad de digitos guardados
        Jcxz LL_Listo               ;archivo vacio

        LL_PasarFila:
            LodSB

            Cmp al, '0'                 ;ignora los cambios de linea
            Jb LL_Next
            Cmp al, '9'
            Ja LL_Next

            Sub al, '0'
            StoSB
            Inc bx
            Cmp bx, 416                 ;ya esta toda la matriz de 16x26
            Jae LL_Listo
        
            LL_Next:
        Loop LL_PasarFila

        LL_Listo:
        Cmp bx, 416                 ;si faltan digitos el nivel no es valido
        Jb LL_NoExiste
        Clc
        Jmp LL_Fin

        LL_NoExiste:
            Stc

        LL_Fin:
        POPS si, di, dx, cx, bx, ax
        Ret
    LoadLevel EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;BuildFileName
    ;Input:
    ;   ax      <-Numero del nivel
    ;Output:
    ;   FileName
    BuildFileName Proc Near
        PUSHS ax, bx, cx, dx, di

        Lea di, Filename+5
        Mov bx, 10
        Mov cx, 3

        BFN_Loop:
            Xor dx, dx
            Div bx          ;El residuo queda en dl
            Add dl, '0'
            Mov Byte Ptr [di], dl
            Dec di
        Loop BFN_Loop

        POPS di, dx, cx, bx, ax
        Ret  
    BuildFileName EndP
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
;DrawString
    ;Input:
    ;   SI = offset de una cadena terminada en 0
    ;   DL = fila, DH = columna de la primera letra
    ;   AH = atributos
    ;Output:
    ;   Escribe la cadena en pantalla
    DrawString Proc Near
        PUSHS ax, dx, si

        DS_Loop:
            Mov al, Byte Ptr [si]
            Cmp al, 0
            Je DS_Fin
            Call PutCharAttr
            Inc dh
            Inc si
            Jmp DS_Loop

        DS_Fin:
        POPS si, dx, ax
        Ret
    DrawString EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawNumber
    ;Input:
    ;   AX = numero 
    ;   BL = atributos
    ;   BH = cantidad de digitos a mostrar para calcular los ceros
    ;   DL = fila, DH = columna del primer digito
    ;Output:
    ;   Escribe el numero en pantalla
    DrawNumber Proc Near
        PUSHS ax, bx, cx, dx, si

        ;Convierte a 3 digitos ASCII en NumBuf
        Mov cl, 10
        Mov si, 2
        DN_Conv:
            Div cl                  ;al = cociente, ah = residuo
            Add ah, '0'
            Mov NumBuf[si], ah
            Xor ah, ah
            Dec si
            Jns DN_Conv

        ;Muestra solo los ultimos BH digitos
        Mov ah, bl
        Mov cl, bh
        Xor ch, ch
        Mov si, 3
        Sub si, cx
        DN_Draw:
            Mov al, NumBuf[si]
            Call PutCharAttr
            Inc dh
            Inc si
        Loop DN_Draw

        POPS si, dx, cx, bx, ax
        Ret
    DrawNumber EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;SaveScreen
    ;Input:
    ;Output:
    ;   Copia los 4000 bytes de la pantalla a ScreenSave
    SaveScreen Proc Near
        PUSHS ax, cx, si, di, ds, es

        Mov ax, 0B800h              
        Mov ds, ax
        Xor si, si
        Mov ax, Data                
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
    ;   Devuelve la pantalla como estaba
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
    ;   SI = offset del texto
    ;   CL = alto total de la ventana (lineas + 2)
    ;   CH = ancho total de la ventana
    ;Output:
    ;   Guarda la pantalla y dibuja la ventana centrada.
    ;   Quien llama debe usar RestoreScreen para quitarla.
    ShowWindow Proc Near
        PUSHS ax, bx, cx, dx, si

        Call SaveScreen

        ;Esquina superior izquierda para que quede centrada
        Mov al, 25
        Sub al, cl
        Shr al, 1
        Mov dl, al
        Mov al, 80
        Sub al, ch
        Shr al, 1
        Mov dh, al

        Mov ah, WINATTR
        Call DrawBox

        ;Relleno del interior
        Push cx
        Push dx
        Inc dl
        Inc dh
        Sub cl, 2
        Sub ch, 2
        Mov al, ' '
        Call FillBox
        Pop dx
        Pop cx

        ;Lineas de texto
        Inc dl
        Add dh, 2
        SW_Line:
            Cmp Byte Ptr [si], 00h
            Je SW_Done
            Mov ah, WINATTR
            Call DrawString         
            Inc dl

            SW_Skip:                ;avanza SI hasta la siguiente linea
                Cmp Byte Ptr [si], 00h
                Je SW_Next
                Inc si
            Jmp SW_Skip
            SW_Next:
            Inc si
        Jmp SW_Line

        SW_Done:
        POPS si, dx, cx, bx, ax
        Ret
    ShowWindow EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;AskYesNo
    ;Input:
    ;   SI, CL, CH = igual que ShowWindow
    ;Output:
    ;   Muestra la ventana y espera S o N (Esc cuenta como N)
    ;   CF = 0 si contesto S, CF = 1 si contesto N
    AskYesNo Proc Near
        PUSHS ax

        Call ShowWindow

        AYN_Key:
            Xor ah, ah
            Int 16h
            Cmp al, 1Bh             ;Esc
            Je AYN_No
            Or al, 20h              ;paso a minuscula
            Cmp al, 's'
            Je AYN_Yes
            Cmp al, 'n'
            Je AYN_No
        Jmp AYN_Key

        AYN_Yes:
        Call RestoreScreen
        Clc
        Jmp AYN_End

        AYN_No:
        Call RestoreScreen
        Stc

        AYN_End:
        POPS ax                     ;Pop no cambia CF
        Ret
    AskYesNo EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ClearRow
    ;Input:
    ;   DL = fila
    ;   AH = atributos
    ;Output:
    ;   Llena la fila con espacios
    ClearRow Proc Near
        PUSHS ax, cx, dx

        Mov dh, 0
        Mov cl, 1
        Mov ch, 80
        Mov al, ' '
        Call FillBox

        POPS dx, cx, ax
        Ret
    ClearRow EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ShowStatus
    ;Input:
    ;   SI = texto (termina en 0)
    ;Output:
    ;   Escribe el mensaje en la fila de mensajes
    ShowStatus Proc Near
        PUSHS ax, dx

        Mov dl, MSGROW
        Mov ah, COL_MSG
        Call ClearRow
        Mov dh, 0
        Call DrawString

        POPS dx, ax
        Ret
    ShowStatus EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawKeysLine
    ;Input:
    ;Output:
    ;   Escribe el manual de teclas
    DrawKeysLine Proc Near
        PUSHS ax, dx, si

        Mov dl, KEYSROW
        Mov ah, COL_KEYS
        Call ClearRow
        Mov dh, 1
        Lea si, TxtKeys
        Call DrawString

        POPS si, dx, ax
        Ret
    DrawKeysLine EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawGlyph
    ;Input:
    ;   DL = fila de pantalla, DH = columna de pantalla
    ;   SI = elemento (0-9)
    ;   CL = 1 si es la celda del cursor (fondo azul), 0 si no
    ;Output:
    ;   Dibuja el elemento en dos caracteres. El protagonista, los antagonistas y
    ;   los tesoros solo usan el primero.
    DrawGlyph Proc Near
        PUSHS ax, dx

        Mov al, TileChars[si]
        Mov ah, TileAttrs[si]
        Cmp cl, 0
        Je DG_Draw1
        And ah, 0Fh
        Or ah, CURSORBG
        DG_Draw1:
        Call PutCharAttr

        Inc dh
        Cmp si, 3
        Ja DG_NotSmall
        Mov al, ' '                 ;vacio, protagonista, antagonista y tesoro: un solo caracter
        Jmp DG_Draw2
        DG_NotSmall:
        Cmp si, 8
        Jb DG_Draw2                 ;4 a 7: el mismo caracter dos veces
        Mov al, LADDERCHARRIGHT     ;escaleras: mitad izquierda y mitad derecha
        DG_Draw2:
        Call PutCharAttr

        POPS dx, ax
        Ret
    DrawGlyph EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawCell
    ;Input:
    ;   DL = fila (0-15), DH = columna (0-25) de la matriz
    ;   CL = 1 si es la celda del cursor, 0 si no
    ;Output:
    ;   Dibuja la celda
    DrawCell Proc Near
        PUSHS ax, bx, dx, si

        Mov al, dl
        Mov bl, 26
        Mul bl                      ;ax = fila * 26
        Mov bl, dh
        Xor bh, bh
        Add bx, ax
        Mov al, MatrixMapFile[bx]
        Xor ah, ah
        Mov si, ax

        Shl dh, 1                   ;cada celda mide 2 caracteres
        Add dh, GAMECOL
        Add dl, GAMEROW
        Call DrawGlyph

        POPS si, dx, bx, ax
        Ret
    DrawCell EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawMap
    ;Input:
    ;   MatrixMapFile
    ;Output:
    ;   Dibuja todo el nivel 
    DrawMap Proc Near
        PUSHS cx, dx

        Xor dl, dl
        DM_Row:
            Xor dh, dh
            DM_Col:
                Xor cl, cl
                Call DrawCell
                Inc dh
                Cmp dh, 26
                Jb DM_Col
            Inc dl
            Cmp dl, 16
            Jb DM_Row

        POPS dx, cx
        Ret
    DrawMap EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawCursor
    ;Input:
    ;   CL = 1 dibuja la celda del cursor resaltada, 0 la dibuja normal
    ;Output:
    ;   Redibuja la celda donde esta el cursor
    DrawCursor Proc Near
        PUSHS dx

        Mov dl, CurRow
        Mov dh, CurCol
        Call DrawCell

        POPS dx
        Ret
    DrawCursor EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawLegend
    ;Input:
    ;Output:
    ;   Dibuja la lista de componentes con el numero que representa a cada uno
    DrawLegend Proc Near
        PUSHS ax, bx, cx, dx, si

        Mov dl, LEGROW
        Mov dh, 0
        Mov ah, COL_LEG
        Lea si, TxtLegend
        Call DrawString

        Xor bx, bx                  ;bx = elemento (0-9)
        DLG_Loop:
            Mov ax, bx              ;5 por fila, cada uno ocupa 16 columnas
            Mov cl, 5
            Div cl                  ;al = fila, ah = posicion en la fila
            Add al, LEGROW + 1
            Mov dl, al
            Mov al, ah
            Mov cl, 16
            Mul cl
            Add al, 1
            Mov dh, al

            Mov al, bl              ;el digito
            Add al, '0'
            Mov ah, COL_INFO
            Call PutCharAttr

            Add dh, 2               ;el dibujo
            Mov si, bx
            Xor cl, cl
            Call DrawGlyph

            Add dh, 3               ;el nombre
            Mov si, bx
            Shl si, 1
            Mov si, LegendNames[si]
            Mov ah, COL_LEG
            Call DrawString

            Inc bx
            Cmp bx, 10
            Jb DLG_Loop

        POPS si, dx, cx, bx, ax
        Ret
    DrawLegend EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;CountTile
    ;Input:
    ;   AL = elemento a contar
    ;Output:
    ;   AX = cuantas veces aparece en el nivel
    CountTile Proc Near
        PUSHS bx, cx, dx, si

        Mov dl, al
        Xor bx, bx
        Lea si, MatrixMapFile
        Mov cx, 416
        CT_Loop:
            Cmp Byte Ptr [si], dl
            Jne CT_Next
            Inc bx
            CT_Next:
            Inc si
        Loop CT_Loop
        Mov ax, bx

        POPS si, dx, cx, bx
        Ret
    CountTile EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawInfoLine
    ;Input:
    ;   CurrentLevel, Dirty, CurRow, CurCol y el nivel
    ;Output:
    ;   Escribe nivel, estado, posicion del cursor y cantidad de antagonistas y protagonistas
    DrawInfoLine Proc Near
        PUSHS ax, bx, cx, dx, si

        Mov dl, INFOROW
        Mov ah, COL_INFO
        Call ClearRow

        ;Nivel
        Mov ah, COL_INFO
        Mov dh, 1
        Lea si, TxtNivel
        Call DrawString
        Mov ax, CurrentLevel
        Mov bl, COL_INFO
        Mov bh, 3
        Mov dh, 8
        Call DrawNumber

        ;Cambios sin salvar
        Cmp Dirty, 0
        Je DI_NoDirty
        Mov ah, COL_MSG
        Mov dh, 13
        Lea si, TxtDirty
        Call DrawString
        DI_NoDirty:

        ;Posicion del cursor (se muestra desde 1)
        Mov ah, COL_INFO
        Mov dh, 27
        Lea si, TxtFila
        Call DrawString
        Mov al, CurRow
        Inc al
        Xor ah, ah
        Mov bl, COL_INFO
        Mov bh, 2
        Mov dh, 33
        Call DrawNumber

        Mov ah, COL_INFO
        Mov dh, 37
        Lea si, TxtCol
        Call DrawString
        Mov al, CurCol
        Inc al
        Xor ah, ah
        Mov bl, COL_INFO
        Mov bh, 2
        Mov dh, 42
        Call DrawNumber

        ;Antagonistas (en rojo si hay mas de 6)
        Mov ah, COL_INFO
        Mov dh, 47
        Lea si, TxtEnem
        Call DrawString
        Mov al, 2
        Call CountTile
        Mov bl, COL_INFO
        Cmp ax, MAXENEM
        Jbe DI_EnemOk
        Mov bl, COL_BAD
        DI_EnemOk:
        Mov bh, 2
        Mov dh, 57
        Call DrawNumber
        Mov ah, COL_INFO
        Mov dh, 59
        Lea si, TxtOf6
        Call DrawString

        ;Protagonistas (en rojo si no hay exactamente uno)
        Mov ah, COL_INFO
        Mov dh, 63
        Lea si, TxtJug
        Call DrawString
        Mov al, 1
        Call CountTile
        Mov bl, COL_INFO
        Cmp ax, 1
        Je DI_PlayerOk
        Mov bl, COL_BAD
        DI_PlayerOk:
        Mov bh, 1
        Mov dh, 72
        Call DrawNumber

        POPS si, dx, cx, bx, ax
        Ret
    DrawInfoLine EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;SetDefaultLevel
    ;Input:
    ;Output:
    ;   MatrixMapFile = nivel vacio con el protagonista en la esquina inferior derecha
    SetDefaultLevel Proc Near
        PUSHS ax, cx, di

        Cld
        Lea di, MatrixMapFile
        Mov cx, 416
        Xor al, al
        Rep Stosb
        Mov Byte Ptr MatrixMapFile + 415, 1     ;fila 15, columna 25

        POPS di, cx, ax
        Ret
    SetDefaultLevel EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;OpenLevel
    ;Input:
    ;   AX = numero de nivel (1-150)
    ;Output:
    ;   Carga el nivel. Si no existe crea uno vacio (marcado como modificado para
    ;   poder salvarlo). Deja el cursor arriba a la izquierda y redibuja todo.
    OpenLevel Proc Near
        PUSHS ax, cx, si

        Mov CurrentLevel, ax
        Call BuildFileName
        Call LoadLevel
        Jnc OL_Loaded

        Call SetDefaultLevel
        Mov Dirty, 1
        Lea si, TxtNew
        Jmp OL_Show

        OL_Loaded:
        Mov Dirty, 0
        Lea si, TxtLoaded

        OL_Show:
        Mov CurRow, 0
        Mov CurCol, 0
        Call DrawMap
        Mov cl, 1
        Call DrawCursor
        Call DrawInfoLine
        Call ShowStatus

        POPS si, cx, ax
        Ret
    OpenLevel EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;AskLevel
    ;Input:
    ;Output:
    ;   CF = 0 y AX = numero de nivel (1-150) digitado
    ;   CF = 1 si dio Esc
    AskLevel Proc Near
        PUSHS bx, cx, dx, si

        AL_Restart:
        Mov dl, MSGROW
        Mov ah, COL_MSG
        Call ClearRow
        Mov dh, 0
        Lea si, TxtPromptLevel
        Call DrawString
        Cmp BadLevelFlag, 0
        Je AL_NoBad
        Mov BadLevelFlag, 0
        Mov dh, PROMPTCOL + 6
        Lea si, TxtBadLevel
        Call DrawString
        AL_NoBad:

        Xor cx, cx                  ;cx = digitos digitados
        AL_Key:
            Xor ah, ah
            Int 16h
            Cmp al, 0Dh
            Je AL_Enter
            Cmp al, 1Bh
            Je AL_Esc
            Cmp al, 08h
            Je AL_Back
            Cmp al, '0'
            Jb AL_Key
            Cmp al, '9'
            Ja AL_Key
            Cmp cx, 3
            Jae AL_Key

            Mov si, cx
            Mov LvlDigits[si], al
            Inc cx
            Mov dl, MSGROW
            Mov dh, PROMPTCOL
            Add dh, cl
            Dec dh
            Mov ah, COL_MSG
            Call PutCharAttr
        Jmp AL_Key

        AL_Back:
            Or cx, cx
            Jz AL_Key
            Dec cx
            Mov dl, MSGROW
            Mov dh, PROMPTCOL
            Add dh, cl
            Mov al, ' '
            Mov ah, COL_MSG
            Call PutCharAttr
        Jmp AL_Key

        AL_Enter:
            Or cx, cx
            Jz AL_Key

            Xor ax, ax              ;convierte los digitos a numero
            Xor si, si
            AL_Conv:
                Mov dx, 10
                Mul dx
                Xor bh, bh
                Mov bl, LvlDigits[si]
                Sub bl, '0'
                Add ax, bx
                Inc si
                Cmp si, cx
                Jb AL_Conv

            Cmp ax, 0
            Je AL_Invalid
            Cmp ax, MAXLEVEL
            Ja AL_Invalid
            Clc
            Jmp AL_End

            AL_Invalid:
            Mov BadLevelFlag, 1
            Jmp AL_Restart

        AL_Esc:
        Stc

        AL_End:
        POPS si, dx, cx, bx
        Ret
    AskLevel EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;PlaceTile
    ;Input:
    ;   AL = tecla ASCII '0' a '9'
    ;Output:
    ;   Pone ese componente en la celda del cursor. El 1 (protagonista) se mueve:
    ;   se borra el anterior. Los demas componentes se duplican.
    PlaceTile Proc Near
        PUSHS ax, bx, cx, si

        Sub al, '0'
        Mov cl, al                  ;cl = componente

        Cmp cl, 1
        Jne PT_Place
        Lea si, MatrixMapFile       ;quita el protagonista anterior
        Mov bx, 416
        PT_Find:
            Cmp Byte Ptr [si], 1
            Jne PT_Next
            Mov Byte Ptr [si], 0
            PT_Next:
            Inc si
            Dec bx
            Jnz PT_Find

        PT_Place:
        Mov al, CurRow
        Mov bl, 26
        Mul bl
        Mov bl, CurCol
        Xor bh, bh
        Add bx, ax
        Mov MatrixMapFile[bx], cl
        Mov Dirty, 1

        Call DrawMap
        Mov cl, 1
        Call DrawCursor
        Call DrawInfoLine

        POPS si, cx, bx, ax
        Ret
    PlaceTile EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;MoveCursor
    ;Input:
    ;   AH = scan code de una flecha (75 izq, 77 der, 72 arriba, 80 abajo)
    ;Output:
    ;   Mueve el cursor sin salirse del nivel
    MoveCursor Proc Near
        PUSHS ax, cx

        Xor cl, cl
        Call DrawCursor             ;borra el resaltado anterior

        Cmp ah, 75
        Jne MC_NotLeft
        Cmp CurCol, 0
        Je MC_Draw
        Dec CurCol
        Jmp MC_Draw
        MC_NotLeft:

        Cmp ah, 77
        Jne MC_NotRight
        Cmp CurCol, 25
        Je MC_Draw
        Inc CurCol
        Jmp MC_Draw
        MC_NotRight:

        Cmp ah, 72
        Jne MC_NotUp
        Cmp CurRow, 0
        Je MC_Draw
        Dec CurRow
        Jmp MC_Draw
        MC_NotUp:

        Cmp ah, 80
        Jne MC_Draw
        Cmp CurRow, 15
        Je MC_Draw
        Inc CurRow

        MC_Draw:
        Mov cl, 1
        Call DrawCursor
        Call DrawInfoLine

        POPS cx, ax
        Ret
    MoveCursor EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ValidateLevel
    ;Input:
    ;   MatrixMapFile
    ;Output:
    ;   CF = 0 si el nivel es consistente (un protagonista y a lo sumo 6 antagonistas)
    ;   CF = 1 si no, y SI = mensaje de error
    ValidateLevel Proc Near
        PUSHS ax

        Mov al, 1
        Call CountTile
        Cmp ax, 0
        Jne VL_HasPlayer
        Lea si, TxtNoPlayer
        Stc
        Jmp VL_End
        VL_HasPlayer:
        Cmp ax, 1
        Je VL_OnePlayer
        Lea si, TxtManyPlayers
        Stc
        Jmp VL_End
        VL_OnePlayer:

        Mov al, 2
        Call CountTile
        Cmp ax, MAXENEM
        Jbe VL_Ok
        Lea si, TxtManyEnem
        Stc
        Jmp VL_End

        VL_Ok:
        Clc

        VL_End:
        POPS ax                     ;Pop no cambia CF
        Ret
    ValidateLevel EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;SaveLevel
    ;Input:
    ;   MatrixMapFile, FileName
    ;Output:
    ;   Verifica el nivel y lo escribe en el archivo (16 lineas de 26 digitos).
    ;   CF = 0 si se salvo, CF = 1 si el nivel no es valido o hubo un error
    ;   (en los dos casos se muestra el mensaje)
    SaveLevel Proc Near
        PUSHS ax, bx, cx, dx, si, di

        Call ValidateLevel
        Jnc SL_Valid
        Call ShowStatus
        Stc
        Jmp SL_End

        SL_Valid:
        Lea si, MatrixMapFile       ;arma el texto: digitos y fin de linea
        Lea di, OutBuf
        Cld
        Mov dl, 16
        SL_Row:
            Mov cx, 26
            SL_Col:
                LodSB
                Add al, '0'
                StoSB
            Loop SL_Col
            Mov al, 0Dh
            StoSB
            Mov al, 0Ah
            StoSB
            Dec dl
            Jnz SL_Row

        Mov ah, 3Ch                 ;crea (o reemplaza) el archivo
        Xor cx, cx
        Lea dx, FileName
        Int 21h
        Jc SL_Err
        Mov Handle, ax

        Mov ah, 40h                 ;escribe los 448 bytes
        Mov bx, Handle
        Mov cx, 448
        Lea dx, OutBuf
        Int 21h
        Jc SL_ErrClose
        Cmp ax, 448
        Jne SL_ErrClose

        Mov ah, 3Eh
        Mov bx, Handle
        Int 21h

        Mov Dirty, 0
        Lea si, TxtSavedOk
        Call ShowStatus
        Call DrawInfoLine
        Clc
        Jmp SL_End

        SL_ErrClose:
        Mov ah, 3Eh
        Mov bx, Handle
        Int 21h

        SL_Err:
        Lea si, TxtErrSave
        Call ShowStatus
        Stc

        SL_End:
        POPS di, si, dx, cx, bx, ax
        Ret
    SaveLevel EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DoSave
    ;Input:
    ;Output:
    ;   F2: si no hay cambios avisa, si el nivel no es valido muestra el error y si
    ;   lo es pide confirmacion y lo salva
    DoSave Proc Near
        PUSHS ax, cx, si

        Cmp Dirty, 0
        Jne DSV_Changes
        Lea si, TxtNoChanges
        Call ShowStatus
        Jmp DSV_End

        DSV_Changes:
        Call ValidateLevel
        Jnc DSV_Ask
        Call ShowStatus
        Jmp DSV_End

        DSV_Ask:
        Lea si, WinSaveTxt
        Mov cl, 5
        Mov ch, 40
        Call AskYesNo
        Jnc DSV_Do
        Lea si, TxtCancel
        Call ShowStatus
        Jmp DSV_End

        DSV_Do:
        Call SaveLevel

        DSV_End:
        POPS si, cx, ax
        Ret
    DoSave EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ConfirmDirty
    ;Input:
    ;   Dirty
    ;Output:
    ;   Si no hay cambios no pregunta nada.
    ;   Si hay: S = salva, D = descarta, C o Esc = cancela
    ;   CF = 0 si se puede seguir (no habia cambios, salvo o descarto)
    ;   CF = 1 si cancelo o fallo el salvado
    ConfirmDirty Proc Near
        PUSHS ax, cx, si

        Cmp Dirty, 0
        Jne CD_Ask
        Clc
        Jmp CD_End

        CD_Ask:
        Lea si, WinDirtyTxt
        Mov cl, 5
        Mov ch, 46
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
        Call SaveLevel              ;deja CF listo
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
;ConfirmExit
    ;Input:
    ;Output:
    ;   CF = 0 si se puede salir. Con cambios sin salvar pregunta que hacer con ellos,
    ;   sin cambios pide confirmar la salida.
    ;   CF = 1 si cancelo
    ConfirmExit Proc Near
        PUSHS cx, si

        Cmp Dirty, 0
        Jne CX_Dirty
        Lea si, WinExitTxt
        Mov cl, 5
        Mov ch, 40
        Call AskYesNo
        Jmp CX_End

        CX_Dirty:
        Call ConfirmDirty

        CX_End:
        POPS si, cx
        Ret
    ConfirmExit EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ShowHelp
    ;Input:
    ;Output:
    ;   Abre la ventana de ayuda y espera una tecla
    ShowHelp Proc Near
        PUSHS ax, cx, si

        Lea si, WinHelpTxt
        Mov cl, 22
        Mov ch, 64
        Call ShowWindow

        Xor ah, ah
        Int 16h

        Call RestoreScreen

        POPS si, cx, ax
        Ret
    ShowHelp EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ShowAbout
    ;Input:
    ;Output:
    ;   Abre la ventana de Acerca de y espera una tecla
    ShowAbout Proc Near
        PUSHS ax, cx, si

        Lea si, WinAboutTxt
        Mov cl, 12
        Mov ch, 58
        Call ShowWindow

        Xor ah, ah
        Int 16h

        Call RestoreScreen

        POPS si, cx, ax
        Ret
    ShowAbout EndP
;=========================================================================
Main:
;=========================================================================
;Protocolo de inicializacion
    Mov ax, Data
    Mov ds, ax
    Mov es, ax
    Mov ax, Pila
    Mov ss, ax
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

    Call SetVideoMode

    ;Pantalla fija
    Mov ah, 0Fh
    Mov dh, GAMECOL - 1
    Mov dl, GAMEROW - 1
    Mov ch, 54
    Mov cl, 18
    Call DrawBox
    Call DrawKeysLine
    Call DrawLegend

    ;Pido el nivel
    Main_Ask:
        Call AskLevel
        Jnc Main_Open
        Jmp EndProgram              ;Esc = salir

    Main_Open:
        Call OpenLevel

    ;Ciclo principal: leo una tecla y la atiendo
    Main_Loop:
        Call ReadKey
        Jc Main_Ext

        ;Teclas normales
        Cmp al, 27                  ;Esc = salir
        Jne ML_NotEsc
        Call ConfirmExit
        Jc ML_BackEsc
        Jmp EndProgram
        ML_BackEsc:
        Jmp Main_Loop
        ML_NotEsc:

        Cmp al, '0'                 ;0-9 = colocar componente
        Jb ML_Ignore
        Cmp al, '9'
        Ja ML_Ignore
        Call PlaceTile
        ML_Ignore:
        Jmp Main_Loop

        ;Teclas extendidas: AH = scan code
        Main_Ext:

        Cmp ah, 59                  ;F1 = ayuda
        Jne ML_NotF1
        Call ShowHelp
        Jmp Main_Loop
        ML_NotF1:

        Cmp ah, 60                  ;F2 = salvar
        Jne ML_NotF2
        Call DoSave
        Jmp Main_Loop
        ML_NotF2:

        Cmp ah, 61                  ;F3 = cargar otro nivel
        Jne ML_NotF3
        Call ConfirmDirty
        Jc ML_BackF3                ;cancelo, sigo editando
        Call AskLevel
        Jc ML_CancelF3
        Call OpenLevel
        Jmp Main_Loop
        ML_CancelF3:
        Lea si, TxtCancel
        Call ShowStatus
        ML_BackF3:
        Jmp Main_Loop
        ML_NotF3:

        Cmp ah, 62                  ;F4 = limpiar el nivel
        Jne ML_NotF4
        Lea si, WinClearTxt
        Mov cl, 5
        Mov ch, 40
        Call AskYesNo
        Jc ML_BackF4
        Call SetDefaultLevel
        Mov Dirty, 1
        Mov CurRow, 0
        Mov CurCol, 0
        Call DrawMap
        Mov cl, 1
        Call DrawCursor
        Call DrawInfoLine
        Lea si, TxtCleared
        Call ShowStatus
        ML_BackF4:
        Jmp Main_Loop
        ML_NotF4:

        Cmp ah, 67                  ;F9 = acerca de
        Jne ML_NotF9
        Call ShowAbout
        Jmp Main_Loop
        ML_NotF9:

        Cmp ah, 68                  ;F10 = salir
        Jne ML_NotF10
        Call ConfirmExit
        Jc ML_BackF10
        Jmp EndProgram
        ML_BackF10:
        Jmp Main_Loop
        ML_NotF10:

        Cmp ah, 75                  ;flechas
        Je ML_Arrow
        Cmp ah, 77
        Je ML_Arrow
        Cmp ah, 72
        Je ML_Arrow
        Cmp ah, 80
        Je ML_Arrow
        Jmp Main_Loop               ;tecla que no conozco

        ML_Arrow:
        Call MoveCursor
        Jmp Main_Loop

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
