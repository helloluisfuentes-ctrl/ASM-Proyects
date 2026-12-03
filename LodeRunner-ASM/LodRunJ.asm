; Documentacion LODE RUNNER
; ITCR
; IC3101 Arquitectura de Computadores
; Segundo Semestre 2026
; Estudiante: Luis Carlos Fuentes Calvo 2026106554

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

;Manual de usuario:
;
;   El juego despliega primero el menu, el cual al presionar cualquier tecla nos lleva al primer nivel disponible
;
;   Una vez en el juego se pueden obviamnete jugar con los respectivos controles, y hacer trampa con las teclas designadas
;
;              GUIA DE TECLAS
;
;       Flechas : mover protagonista / subir o bajar / cuerdas
;       Z       : cavar hueco a la izquierda'
;       X       : cavar hueco a la derecha'
;       Espacio : pausar o reanudar el juego'
;       H       : harakiri (reiniciar nivel, resta 1 vida)
;
;       L / K   : nivel siguiente (+1) / anterior (-1)
;       M / N   : vidas aumentar (+1) / disminuir (-1
;       S / A   : velocidad mas rapido / mas lento
;
;       F1      : ventana de ayuda (este menu)
;       F9      : acerca de... (creditos)
;       Esc     : salir del juego (con confirmacion)
;
;Al agarrar todos los tesores  parecen las escaleras que nos llevan al siguiente nivel disponible
;Los niveles funcionan de manera circular

;Analisis de resultados
;   B - Concluido con problemas pequeños
;   No se logro imitar de manera completamente correcta el algoritmo de persecucion de los enemigos
;   Estos suelen triunfar en buscar al jugador, se mueven a su misma linea y luego lo buscan moviendose por columnas
;   pero en algunos casos estos se caen de forma tonta.
;
;   Aunque es extra, no se implemento el sistema de puntos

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
    FileBuf db 512 Dup(?)       ;los archivos de nivel miden 464 bytes (a veces CR CR LF al final de cada linea)

;juego
    GAMECOL Equ 14
    GAMEROW Equ 3

    EMPTYCHAR Equ 20h
    PLAYERCHAR Equ 0EAh
    ENEMYCHAR  Equ 9Dh
    TREASURECHAR Equ 0ECh
    BRICKSCHAR Equ 0B0h
    CONCRETECHAR Equ 0DBh
    FAKEBRICKSCHAR Equ 0B0h
    ROPECHAR Equ 0C4h
    LADDERCHARLEFT Equ 0C3h
    LADDERCHARRIGHT Equ 0B4h

    EMPTYATTR Equ 07h           
    PLAYERATTR Equ 0Fh         
    ENEMYATTR Equ 0Dh         
    TREASUREATTR Equ 0Eh      
    BRICKSATTR Equ 9Bh    
    CONCRETEATTR Equ 09h       
    FAKEBRICKSATTR Equ 9Bh     
    ROPEATTR Equ 0Ch           
    LADDERATTR Equ 0Ch          

    TileChars db EMPTYCHAR, PLAYERCHAR, ENEMYCHAR, TREASURECHAR, BRICKSCHAR
              db CONCRETECHAR, FAKEBRICKSCHAR, ROPECHAR, LADDERCHARLEFT, LADDERCHARLEFT
    TileAttrs db EMPTYATTR, PLAYERATTR, ENEMYATTR, TREASUREATTR, BRICKSATTR
              db CONCRETEATTR, FAKEBRICKSATTR, ROPEATTR, LADDERATTR, LADDERATTR

    LadderRightFlag db 00h      ;0 = dibujar mitad izquierda de la escalera, 1 = mitad derecha
    WinLadderVisible db 00h     ;0 = escaleras finales ocultas, 1 = visibles

    MatrixMapFile db 416 Dup (?)        ;Matriz 26x16 con numeros que representan el mapa
    MatrixFixed db 832 Dup (?)          ; matriz 52x16
    MatrixDinamic db 832 Dup (?)     

    PlayerCol db ?   ; columna (0-51)    
    PlayerRow db ?          ; lowByte = fila (0-15) 

    ;Offsets dentro del registro de un enemigo
    E_ACTIVE   Equ 0
    E_COL      Equ 1
    E_ROW      Equ 2
    E_TREASURE Equ 3        ;Si tiene tesoro
    E_FROZEN   Equ 4
    E_DEAD     Equ 5
    E_WAIT     Equ 6        ;Pasos que espera antes de volver a recoger un tesoro
    E_SIZE     Equ 7        ;Tamano del registro en bytes
    MAXENEMIES Equ 6

    Enemy1 db 00h, ?, ?, 00h, 00h, 00h, 00h        ; isActive, col, row, hasTreasure, FrozenCounter, DeadCounter, 
    Enemy2 db 00h, ?, ?, 00h, 00h, 00h, 00h
    Enemy3 db 00h, ?, ?, 00h, 00h, 00h, 00h
    Enemy4 db 00h, ?, ?, 00h, 00h, 00h, 00h
    Enemy5 db 00h, ?, ?, 00h, 00h, 00h, 00h
    Enemy6 db 00h, ?, ?, 00h, 00h, 00h, 00h
    
    EnemyTable  dw Offset Enemy1, Offset Enemy2, Offset Enemy3
                dw Offset Enemy4, Offset Enemy5, Offset Enemy6 

    NumberOfTreasures dw 00h

    ;Reloj del juego
    TICKDELAY Equ 2             ;ticks del BIOS 18.2 por segundo
    LastTick dw 0

    ;Cavar huecos
    MAXHOLES Equ 8              ;huecos abiertos 
    HOLETIME Equ 60             ;ticks del juego que dura un hueco
    HoleActive db MAXHOLES Dup (0)
    HoleRow db MAXHOLES Dup (?)
    HoleCol db MAXHOLES Dup (?)         ;tracking de los huecos
    HoleTimer db MAXHOLES Dup (0)

    PlayerDead db 0

    ;Enemigos
    ENEMYDIV Equ 2              ;los enemigos caminan 1 de cada ENEMYDIV pasos (mayor = mas lentos)
    ENEMYTRAPTIME Equ 35        ;pasos que dura atrapado en un hueco
    ENEMYRESPAWN Equ 15         ;pasos que tarda en revivir despues de morir
    ENEMYCARRYMIN Equ 40        ;minimo de pasos que lleva un tesoro (+0 a 31 al azar)
    ENEMYPICKWAIT Equ 15        ;pasos sin poder recoger despues de soltar un tesoro
    ENEMYCARRYATTR Equ 0Eh      ;amarillo: el enemigo lleva un tesoro
    EnemyTick db 0
    EnemyActStep db 0           ;1 = en este paso los enemigos caminan
    RandSeed db 37h
    ScanMode db 0               ;variables de FindTargetCol
    ScanRow db 0
    ScanLOpen db 0
    ScanROpen db 0            

    ;Vidas, nivel y letreros
    STARTLIVES Equ 5
    MAXLEVEL Equ 150            
    MAXLIVES Equ 99
    CurrentLevel dw 1
    Lives db STARTLIVES

    HUDROW Equ 1                ;fila sobre el marco
    LEVELCOL Equ GAMECOL - 1    ;columna del letrero de nivel (esquina izquierda del marco)
    LIVESCOL Equ 56             ;columna del letrero de vidas (cerca de la esquina derecha)
    HUDATTR Equ 0Fh             ;blanco sobre negro
    GAMEOVERATTR Equ 4Fh        ;blanco sobre rojo
    LevelText db 'NIVEL: ',0
    LivesText db 'VIDAS: ',0
    GameOverText db '  GAME OVER - PRESIONE UNA TECLA  ',0
    NumBuf db 3 Dup (?)         ;digitos ASCII de DrawNumber

   
    GameDelay db TICKDELAY
    MINDELAY Equ 1
    MAXDELAY Equ 6
    SPEEDCOL Equ 34            
    SpeedText db 'VELOCIDAD: ',0

    ;Ventanas emergentes y teclas
    WINATTR Equ 1Fh             
    KEYSATTR Equ 07h
    ScreenSave db 4000 Dup (?)  

    ExitWinText db 'Desea terminar el juego?',0
                db ' ',0
                db 'S = Si    N = No',0,0

    PauseWinText db 'PAUSA',0
                 db ' ',0
                 db 'Presione una tecla para continuar',0,0

    KeysLine1 db 'Flechas: mover    Z / X: cavar izq / der    Espacio: pausa    Esc: salir',0
    KeysLine2 db 'L / K: nivel + / -    M / N: vidas + / -    S / A: velocidad + / -',0
    KeysLine3 db 'H: harakiri    F1: ayuda    F9: acerca de',0

    WinHelpTxt db '            = GUIA DE TECLAS - AYUDA =',0
               db ' ',0
               db ' Flechas : mover protagonista / subir o bajar / cuerdas',0
               db ' Z       : cavar hueco a la izquierda',0
               db ' X       : cavar hueco a la derecha',0
               db ' Espacio : pausar o reanudar el juego',0
               db ' H       : harakiri (reiniciar nivel, resta 1 vida)',0
               db ' ',0
               db ' L / K   : nivel siguiente (+1) / anterior (-1)',0
               db ' M / N   : vidas aumentar (+1) / disminuir (-1)',0
               db ' S / A   : velocidad mas rapido / mas lento',0
               db ' ',0
               db ' F1      : ventana de ayuda (este menu)',0
               db ' F9      : acerca de... (creditos)',0
               db ' Esc     : salir del juego (con confirmacion)',0
               db ' ',0
               db ' = PRESIONE CUALQUIER TECLA PARA CERRAR =',0,0

    WinAboutTxt db ' ',0
                db '    FUELUIJ - Juego LODE RUNNER',0
                db ' ',0
                db '    Proyecto para ARKY',0
                db '    ITCR - IC3101 Arquitectura de Computadores',0
                db '    II semestre 2026',0
                db ' ',0
                db '    Hecho por Luis Fuentes',0
                db ' ',0
                db ' = PRESIONE CUALQUIER TECLA PARA CERRAR =',0,0

    NoLevelsText db ' No se encontro ningun nivel  ',0

    ;Pantalla de bienvenida
    MenuTitle db 'L O D E   R U N N E R',0
    MenuLine1 db 'Proyecto para ARKY',0
    MenuLine2 db 'II semestre 2026',0
    MenuLine3 db 'Hecho por Luis Fuentes',0
    MenuLine4 db 'Presione <enter> para empezar',0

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
;BuildFixed
    ;Input:
    ;   MatrixMapFile
    ;Output
    ;   MatrixFixed
    BuildFixed Proc Near
        PUSHS ax, cx, di, si
        Lea si, MatrixMapFile
        Lea di, MatrixFixed
        Mov cx, 416
        
        BF_Loop:
            Mov al, Byte Ptr [si]

            Cmp al, 1
            Jne BF_Not1
                Mov al, 0
            BF_Not1:
            Cmp al, 2
            Jne BF_Not2
                Mov al, 0
            BF_Not2:
            Cmp al, 3
            Jne BF_Not3
                Mov [di], al
                Inc di
                Mov al, 00h
                Mov [di], al
                Inc di

                Inc NumberOfTreasures   ;Contador de tesoros
                Jmp BF_Fin
            BF_Not3:
            
            Mov [di], al
            Inc di
            Mov [di], al
            Inc di

            BF_Fin:
            Inc si
        Loop BF_Loop

        POPS si, di, cx, ax
        Ret
    BuildFixed EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
;BuildEntities
    ;Input:
    ;   MatrixMapFile
    ;Output:
    ;   PlayerRow, PlayerCol
    ;   Enemy(1,2,3,4,5,6)
    BuildEntities Proc Near         ;Asina la posicion de el jugador y los enemigos
        PUSHS ax, bx, cx, dx, di, si
        Xor si, si
        Mov cx, 416
        Mov dl, 26

        BE_Loop:

            Cmp Byte Ptr MatrixMapFile[si], 1
            Jne BE_NotPlayer
                Mov ax, si          ;Calcula la fila y columna y la guarda en ah y al
                Div dl
                Shl ah, 1
                Mov PlayerCol, ah
                Mov PlayerRow, al
                Jmp BE_LoopEnd

            BE_NotPlayer:
            Cmp Byte Ptr MatrixMapFile[si], 2
            Jne BE_NotEnemy
                Mov ax, si  ;Calcula la fila y columna y la guarda en ah y al
                Div dl
                Shl ah, 1

                Xor bx, bx                  ;Apunta di al primer enemigo disponible (que no este ya activo)
                BE_AsignEnemyNumber:
                Mov di, EnemyTable[bx]
                Add bx, 2
                Cmp Byte Ptr [di + E_ACTIVE], 00h
                Jne BE_AsignEnemyNumber
                
                Mov Byte Ptr [di + E_ACTIVE], 1                 ;Bool activo = true
                Mov Byte Ptr [di + E_COL], ah                ;columna
                Mov Byte Ptr [di + E_ROW], al                    ;Fila

            BE_NotEnemy:
                
            BE_LoopEnd:
            Inc si
        Loop BE_Loop

        POPS si, di, dx, cx, bx, ax
        Ret
    BuildEntities EndP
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
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
;-------------------------------------------------------------------------
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;**rutinas para dibujar**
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
;ClearScreen
    ;Input:
    ;Output:
    ;   Limpia toda la pantalla del juego, sirve para actualizar la pantalla con el movimiento de los enemigos y protagonista
    ClearScreen Proc Near
        PUSHS ax, cx, dx
        Mov dh, GAMECOL
        Mov dl, GAMEROW
        Mov ch, 52
        Mov cl, 16
        Mov ah, 00h
        Mov al, 20h
        Call FillBox
        POPS dx, cx, ax
        Ret
    ClearScreen EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawLevel
    ;Input:
    ;   MatrixFixed
    ;   WinLadderVisible    (0 = escaleras finales se dibujan vacias, 1 = como escalera)
    ;Output:
    ;   Dibuja los elementos estaticos y los tesoros dentro del marco
    DrawLevel Proc Near
        PUSHS ax, bx, cx, dx, si

        Lea si, MatrixFixed
        Mov dl, GAMEROW                 ;fila de pantalla

        DL_Row:
            Mov dh, GAMECOL             ;columna de pantalla
            Mov cx, 52
            Mov LadderRightFlag, 0      ;cada fila empieza en una celda izquierda

            DL_Col:
                Mov bl, Byte Ptr [si]
                Xor bh, bh

                ;Escalera final: oculta se dibuja vacia, visible se dibuja como escalera
                Cmp bl, 9
                Jne DL_NotWin
                Mov bl, 8
                Cmp WinLadderVisible, 0
                Jne DL_NotWin
                Mov bl, 0
                DL_NotWin:

                Mov al, TileChars[bx]
                Mov ah, TileAttrs[bx]

                ;Las escaleras ocupan dos celdas: izquierda y derecha
                Cmp bl, 8
                Jne DL_NotLadder
                Cmp LadderRightFlag, 0
                Je DL_NotLadder
                Mov al, LADDERCHARRIGHT
                DL_NotLadder:

                Call PutCharAttr

                Xor LadderRightFlag, 1  ;alterna izquierda/derecha en cada celda
                Inc si
                Inc dh
            Loop DL_Col

            Inc dl
            Cmp dl, GAMEROW + 16
            Jb DL_Row

        POPS si, dx, cx, bx, ax
        Ret
    DrawLevel EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawPlayer
    ;Input:
        ;PlayerCol and playerRow
    ;Output:
    DrawPlayer Proc Near
        PUSHS ax, dx

        ;Calculamos el offset real en la pantalla
        Mov dh, byte ptr PlayerCol
        Mov dl, byte ptr PlayerRow
        Add dh, GAMECOL
        Add dl, GAMEROW

        ;Atributos
        Mov ah, 0fh

        ;personaje
        Mov al, PLAYERCHAR
        Call PutCharAttr

        POPS dx, ax 
        Ret
    DrawPlayer EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;**rutinas de movimiento y reglas del juego**
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;GetCellOffset
    ;Input:
    ;   DL = fila (0-15)
    ;   DH = columna (0-51)
    ;Output:
    ;   BX = desplazamiento dentro de MatrixFixed 52x16 *2 pq son wd
    ;   CF = 1 si la posicion esta fuera de la matriz
    GetCellOffset Proc Near
        PUSHS ax, cx

        Cmp dl, 16                  ;sin signo, -1 tambien queda fuera
        Jae GCO_Fuera
        Cmp dh, 52
        Jae GCO_Fuera

        Mov al, dl
        Mov cl, 52
        Mul cl                      ;ax = fila * 52
        Mov bl, dh
        Xor bh, bh
        Add bx, ax
        Clc
        Jmp GCO_Fin

        GCO_Fuera:
        Stc

        GCO_Fin:
        POPS cx, ax                 
        Ret
    GetCellOffset EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;GetFixedCell
    ;Input:
    ;   DL = fila, DH = columna
    ;Output:
    ;   AL = elemento en esa celda de MatrixFixed
    ;        Fuera de la matriz devuelve 5 para que sea solido.
    ;        La escalera final devuelve 8 si es visible y 0 si no.
    GetFixedCell Proc Near
        PUSHS bx

        Call GetCellOffset
        Jc GFC_Solido

        Mov al, MatrixFixed[bx]
        Cmp al, 9
        Jne GFC_Fin
        Mov al, 0
        Cmp WinLadderVisible, 0
        Je GFC_Fin
        Mov al, 8
        Jmp GFC_Fin

        GFC_Solido:
        Mov al, 5

        GFC_Fin:
        POPS bx
        Ret
    GetFixedCell EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;IsBlocked
    ;Input:
    ;   AL = elemento
    ;Output:
    ;   CF = 1 si no se puede entrar a la celda (ladrillo o cemento)
    IsBlocked Proc Near
        Cmp al, 4
        Je IB_Si
        Cmp al, 5
        Je IB_Si
        Clc
        Ret
        IB_Si:
        Stc
        Ret
    IsBlocked EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;IsSupport
    ;Input:
    ;   AL = elemento
    ;Output:
    ;   CF = 1 si se puede estar parado encima (ladrillo, cemento o escalera)
    IsSupport Proc Near
        Cmp al, 4
        Je IS_Si
        Cmp al, 5
        Je IS_Si
        Cmp al, 8
        Je IS_Si
        Clc
        Ret
        IS_Si:
        Stc
        Ret
    IsSupport EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;PlayerIsFalling
    ;Input:
    ;   PlayerRow, PlayerCol
    ;Output:
    ;   CF = 1 si no esta en escalera ni cuerda
    ;        y la celda de abajo no es support
    PlayerIsFalling Proc Near
        PUSHS ax, dx

        Mov dl, PlayerRow
        Mov dh, PlayerCol
        Call GetFixedCell

        Cmp al, 8                   ;en una escalera no cae
        Je PIF_No
        Cmp al, 7                   ;colgado de una cuerda no cae
        Je PIF_No

        Inc dl                      ;celda de abajo 
        Call GetFixedCell
        Call IsSupport
        Jc PIF_No
        Call EnemyAtCell            ;tambien se puede estar parado encima de un enemigo
        Jc PIF_No

        Stc
        Jmp PIF_Fin

        PIF_No:
        Clc

        PIF_Fin:
        POPS dx, ax
        Ret
    PlayerIsFalling EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;MovePlayer
    ;Input:
    ;   AH = scan code tecla extendida 75 izq, 77 der, 72 arriba, 80 abajo
    ;Output:
    ;   Actualiza player col y row, pero esta limitao por la gravedad o bloques
    MovePlayer Proc Near
        PUSHS ax, dx

        Call PlayerIsFalling
        Jnc MP_Go
        Jmp MP_Done
        MP_Go:

        Mov dl, PlayerRow
        Mov dh, PlayerCol

        ;Izquierda
        Cmp ah, 75
        Jne MP_NotLeft
            Cmp dh, 0
            Je MP_LeftEnd
            Dec dh
            Call GetFixedCell
            Call IsBlocked
            Jc MP_LeftEnd
            Dec PlayerCol
            MP_LeftEnd:
            Jmp MP_Done
        MP_NotLeft:

        ;Derecha
        Cmp ah, 77
        Jne MP_NotRight
            Cmp dh, 51
            Je MP_RightEnd
            Inc dh
            Call GetFixedCell
            Call IsBlocked
            Jc MP_RightEnd
            Inc PlayerCol
            MP_RightEnd:
            Jmp MP_Done
        MP_NotRight:

        ;Arriba: solo si esta en una escalera
        Cmp ah, 72
        Jne MP_NotUp
            Call GetFixedCell
            Cmp al, 8
            Jne MP_UpEnd
            Cmp dl, 0
            Je MP_UpEnd
            Dec dl
            Call GetFixedCell
            Call IsBlocked
            Jc MP_UpEnd
            Dec PlayerRow
            MP_UpEnd:
            Jmp MP_Done
        MP_NotUp:

        ;Abajo: escaleras, cuerdas (se suelta) o aire
        Cmp ah, 80
        Jne MP_Done
            Cmp dl, 15
            Je MP_Done
            Inc dl
            Call GetFixedCell
            Call IsBlocked
            Jc MP_Done
            Inc PlayerRow

        MP_Done:
        POPS dx, ax
        Ret
    MovePlayer EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ApplyGravity
    ;Input:
    ;   PlayerRow, PlayerCol
    ;Output:
    ;   Si el jugador no tiene soporte baja una fila
    ApplyGravity Proc Near
        Call PlayerIsFalling
        Jnc AG_Fin
        Inc PlayerRow
        AG_Fin:
        Ret
    ApplyGravity EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;CollectTreasure
    ;Input:
    ;   PlayerRow, PlayerCol
    ;Output:
    ;   Si hay un tesoro en la celda del jugador lo recoge. 
    ;Al recoger el ultimo se activa WinLadderVisible.
    CollectTreasure Proc Near
        PUSHS ax, bx, dx

        Mov dl, PlayerRow
        Mov dh, PlayerCol
        Call GetCellOffset
        Jc CT_Fin

        Cmp Byte Ptr MatrixFixed[bx], 3
        Jne CT_Fin
        Mov Byte Ptr MatrixFixed[bx], 0

        Dec NumberOfTreasures
        Jnz CT_Fin
        Mov WinLadderVisible, 1     ;no quedan tesoros, aparecen las escaleras finales

        CT_Fin:
        POPS dx, bx, ax
        Ret
    CollectTreasure EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DigHole
    ;Input:
    ;   AL = 'z'  o 'x' 
    ;   PlayerRow, PlayerCol
    ;Output:
    ;   Abre un hueco en el ladrillo latera de abajo si se cumplen las condiciones
    ;   (el jugador esta apoyado, la celda de al lado esta vacia, la de abajo es un ladrillo normal (4) y
    ;   hay un espacio libre en la tabla de huecos)
    DigHole Proc Near
        PUSHS ax, bx, cx, dx, si

        Mov ch, al                  ;guarda la tecla
        Call PlayerIsFalling
        Jnc DH_Apoyado
        Jmp DH_Fin
        DH_Apoyado:

        Mov cl, PlayerCol
        Shr cl, 1                   ;cl = celda del jugador 

        Cmp ch, 'z'
        Jne DH_Derecha
            Cmp cl, 0
            Jne DH_IzqOk
            Jmp DH_Fin
            DH_IzqOk:
            Dec cl
            Jmp DH_Objetivo
        DH_Derecha:
            Cmp cl, 25
            Jne DH_DerOk
            Jmp DH_Fin
            DH_DerOk:
            Inc cl

        DH_Objetivo:
        Shl cl, 1                   ;cl = primera columna de la celda objetivo
        Mov dh, cl
        Mov dl, PlayerRow

        Call GetFixedCell           ;la celda de al lado debe estar vacia
        Cmp al, 0
        Je DH_LadoVacio
        Jmp DH_Fin
        DH_LadoVacio:

        Cmp dl, 15                  ;debe existir una fila abajo
        Jne DH_HayFila
        Jmp DH_Fin
        DH_HayFila:
        Inc dl
        Call GetFixedCell           ;la de abajo debe ser un ladrillo normal
        Cmp al, 4
        Je DH_EsLadrillo
        Jmp DH_Fin
        DH_EsLadrillo:

        Xor si, si                  ;busca un espacio libre en la tabla de huecos
        DH_Buscar:
            Cmp HoleActive[si], 0
            Je DH_Libre
            Inc si
            Cmp si, MAXHOLES
            Jb DH_Buscar
        Jmp DH_Fin

        DH_Libre:
        Mov HoleActive[si], 1
        Mov HoleRow[si], dl
        Mov HoleCol[si], dh
        Mov HoleTimer[si], HOLETIME

        Call GetCellOffset          ;borra las dos columnas del ladrillo
        Mov Byte Ptr MatrixFixed[bx], 0
        Mov Byte Ptr MatrixFixed[bx+1], 0

        DH_Fin:
        POPS si, dx, cx, bx, ax
        Ret
    DigHole EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;UpdateHoles
    ;Input:
    ;   Tabla de huecos
    ;Output:
    ;   Baja el contador de cada hueco abierto. Cuando llega a 0 el hueco se
    ;   rellena con ladrillo. Tambien detecta si el jugador estaba adentro, playerDead = 1
    UpdateHoles Proc Near
        PUSHS ax, bx, dx, si

        Xor si, si
        UH_Loop:
            Cmp HoleActive[si], 0
            Je UH_Next

            Dec HoleTimer[si]
            Jnz UH_Next

            ;El hueco se cierra
            Mov dl, HoleRow[si]
            Mov dh, HoleCol[si]
            Call GetCellOffset
            Mov Byte Ptr MatrixFixed[bx], 4
            Mov Byte Ptr MatrixFixed[bx+1], 4
            Mov HoleActive[si], 0
            Call CrushEnemies           ;los enemigos que estaban adentro mueren

            ;Si el jugador esta en alguna de las dos columnas del hueco, muere
            Cmp dl, PlayerRow
            Jne UH_Next
            Mov al, PlayerCol
            Cmp al, dh
            Jb UH_Next
            Inc dh
            Cmp al, dh
            Ja UH_Next
            Mov PlayerDead, 1

            UH_Next:
            Inc si
            Cmp si, MAXHOLES
            Jb UH_Loop

        POPS si, dx, bx, ax
        Ret
    UpdateHoles EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;**enemigos**
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;RandomByte
    ;Input:
    ;Output:
    ;   AL = numero pseudoaleatorio (AH sin definir)
    RandomByte Proc Near
        PUSHS cx, dx

        Mov al, RandSeed            ;congruencial lineal: x = x*5 + 3 (periodo 256)
        Mov cl, 5
        Mul cl
        Add al, 3
        Mov RandSeed, al

        Push ax                     ;se mezcla con el reloj para que cada partida sea distinta
        Xor ah, ah
        Int 1Ah
        Pop ax
        Xor al, dl

        POPS dx, cx
        Ret
    RandomByte EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;EnemyAtCell
    ;Input:
    ;   DL = fila, DH = columna
    ;Output:
    ;   CF = 1 si hay un enemigo vivo en esa celda. Uno atrapado en un hueco cuenta en las dos
    ;   columnas del hueco, asi el jugador puede cruzarlo como puente.
    EnemyAtCell Proc Near
        PUSHS ax, bx, si

        Xor bx, bx
        EAC_Loop:
            Mov si, EnemyTable[bx]
            Cmp Byte Ptr [si + E_ACTIVE], 0
            Je EAC_Next
            Cmp Byte Ptr [si + E_DEAD], 0
            Jne EAC_Next
            Mov al, Byte Ptr [si + E_ROW]
            Cmp al, dl
            Jne EAC_Next
            Mov al, Byte Ptr [si + E_COL]
            Cmp al, dh
            Je EAC_Hit
            Cmp Byte Ptr [si + E_FROZEN], 0     ;un enemigo atrapado ocupa las dos columnas del hueco
            Je EAC_Next
            And al, 0FEh
            Mov ah, dh
            And ah, 0FEh
            Cmp al, ah
            Jne EAC_Next
            EAC_Hit:
            Stc
            Jmp EAC_Fin

            EAC_Next:
            Add bx, 2
            Cmp bx, MAXENEMIES * 2
            Jb EAC_Loop
        Clc

        EAC_Fin:
        POPS si, bx, ax             ;Pop no cambia CF
        Ret
    EnemyAtCell EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;FindHoleAt
    ;Input:
    ;   DL = fila, DH = columna
    ;Output:
    ;   CF = 0 y SI = indice del hueco abierto que contiene esa celda
    ;   CF = 1 si no hay hueco ahi
    FindHoleAt Proc Near
        PUSHS ax

        Xor si, si
        FHA_Loop:
            Cmp HoleActive[si], 0
            Je FHA_Next
            Mov al, HoleRow[si]
            Cmp al, dl
            Jne FHA_Next
            Mov al, HoleCol[si]
            Cmp dh, al
            Jb FHA_Next
            Inc al
            Cmp dh, al
            Ja FHA_Next
            Clc
            Jmp FHA_Fin

            FHA_Next:
            Inc si
            Cmp si, MAXHOLES
            Jb FHA_Loop
        Stc

        FHA_Fin:
        POPS ax
        Ret
    FindHoleAt EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;CheckEnemyCollision
    ;Input:
    ;   PlayerRow, PlayerCol
    ;Output:
    ;   PlayerDead = 1 si un enemigo vivo esta en la misma celda que el jugador
    CheckEnemyCollision Proc Near
        PUSHS dx

        Mov dl, PlayerRow
        Mov dh, PlayerCol
        Call EnemyAtCell
        Jnc CEC_Fin
        Mov PlayerDead, 1

        CEC_Fin:
        POPS dx
        Ret
    CheckEnemyCollision EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;CrushEnemies
    ;Input:
    ;   DL = fila, DH = primera columna de un hueco que se acaba de cerrar
    ;Output:
    ;   Los enemigos que estaban adentro mueren y reviven despues
    CrushEnemies Proc Near
        PUSHS ax, bx, si

        Xor bx, bx
        CE_Loop:
            Mov si, EnemyTable[bx]
            Cmp Byte Ptr [si + E_ACTIVE], 0
            Je CE_Next
            Cmp Byte Ptr [si + E_DEAD], 0
            Jne CE_Next
            Mov al, Byte Ptr [si + E_ROW]
            Cmp al, dl
            Jne CE_Next
            Mov al, Byte Ptr [si + E_COL]
            Cmp al, dh
            Jb CE_Next
            Mov ah, dh
            Inc ah
            Cmp al, ah
            Ja CE_Next

            Mov Byte Ptr [si + E_DEAD], ENEMYRESPAWN
            Mov Byte Ptr [si + E_FROZEN], 0
            Mov Byte Ptr [si + E_TREASURE], 0

            CE_Next:
            Add bx, 2
            Cmp bx, MAXENEMIES * 2
            Jb CE_Loop

        POPS si, bx, ax
        Ret
    CrushEnemies EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;EnemyIsFalling
    ;Input:
    ;   DI = registro del enemigo
    ;Output:
    ;   CF = 1 si debe caer. Igual que el jugador, pero ademas puede pararse
    ;   encima de otro enemigo.
    EnemyIsFalling Proc Near
        PUSHS ax, dx

        Mov dl, Byte Ptr [di + E_ROW]
        Mov dh, Byte Ptr [di + E_COL]
        Call GetFixedCell

        Cmp al, 8
        Je EIF_No
        Cmp al, 7
        Je EIF_No

        Inc dl
        Call GetFixedCell
        Call IsSupport
        Jc EIF_No
        Call EnemyAtCell
        Jc EIF_No

        Stc
        Jmp EIF_Fin

        EIF_No:
        Clc

        EIF_Fin:
        POPS dx, ax
        Ret
    EnemyIsFalling EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;EnemyMoveH
    ;Input:
    ;   DI = registro del enemigo
    ;   AL = 0 izquierda, 1 derecha
    ;Output:
    ;   Mueve una columna si la celda no esta bloqueada. CF = 1 si se movio
    EnemyMoveH Proc Near
        PUSHS ax, dx

        Mov dl, Byte Ptr [di + E_ROW]
        Mov dh, Byte Ptr [di + E_COL]
        Cmp al, 0
        Jne EMH_Right

            Cmp dh, 0
            Je EMH_No
            Dec dh
            Call GetFixedCell
            Call IsBlocked
            Jc EMH_No
            Dec Byte Ptr [di + E_COL]
            Jmp EMH_Yes

        EMH_Right:
            Cmp dh, 51
            Je EMH_No
            Inc dh
            Call GetFixedCell
            Call IsBlocked
            Jc EMH_No
            Inc Byte Ptr [di + E_COL]

        EMH_Yes:
        Stc
        Jmp EMH_Fin

        EMH_No:
        Clc

        EMH_Fin:
        POPS dx, ax
        Ret
    EnemyMoveH EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;EnemyMoveV
    ;Input:
    ;   DI = registro del enemigo
    ;   AL = 0 arriba (solo desde una escalera), 1 abajo
    ;Output:
    ;   Mueve una fila si se puede. CF = 1 si se movio
    EnemyMoveV Proc Near
        PUSHS ax, dx

        Mov dl, Byte Ptr [di + E_ROW]
        Mov dh, Byte Ptr [di + E_COL]
        Cmp al, 0
        Jne EMV_Down

            Call GetFixedCell       ;arriba: debe estar en una escalera
            Cmp al, 8
            Jne EMV_No
            Cmp dl, 0
            Je EMV_No
            Dec dl
            Call GetFixedCell
            Call IsBlocked
            Jc EMV_No
            Dec Byte Ptr [di + E_ROW]
            Jmp EMV_Yes

        EMV_Down:
            Cmp dl, 15
            Je EMV_No
            Inc dl
            Call GetFixedCell
            Call IsBlocked
            Jc EMV_No
            Inc Byte Ptr [di + E_ROW]

        EMV_Yes:
        Stc
        Jmp EMV_Fin

        EMV_No:
        Clc

        EMV_Fin:
        POPS dx, ax
        Ret
    EnemyMoveV EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;CellScan
    ;Input:
    ;   DL = fila, DH = columna, ScanMode (0 = escalera para subir, 1 = lugar para bajar)
    ;Output:
    ;   AL = 0 la celda esta bloqueada (no se puede seguir en esa direccion)
    ;        1 la celda es lo que se busca
    ;        2 la celda es transitable pero no sirve
    CellScan Proc Near
        PUSHS dx

        Call GetFixedCell
        Call IsBlocked
        Jnc CS_Open
        Xor al, al
        Jmp CS_Fin

        CS_Open:
        Cmp ScanMode, 0
        Jne CS_Down

            Cmp al, 8               ;escalera con espacio libre arriba
            Jne CS_Neither
            Cmp dl, 0
            Je CS_Neither
            Dec dl
            Call GetFixedCell
            Call IsBlocked
            Jc CS_Neither
            Mov al, 1
            Jmp CS_Fin

        CS_Down:
            Inc dl                  ;la celda de abajo no esta bloqueada
            Call GetFixedCell
            Call IsBlocked
            Jc CS_Neither
            Mov al, 1
            Jmp CS_Fin

        CS_Neither:
        Mov al, 2

        CS_Fin:
        POPS dx
        Ret
    CellScan EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;FindTargetCol
    ;Input:
    ;   DI = registro del enemigo
    ;   AL = 0 busca la escalera mas cercana para subir, 1 el lugar mas cercano para bajar
    ;Output:
    ;   CF = 0 y BL = columna encontrada (en la misma fila del enemigo)
    ;   CF = 1 si no hay nada alcanzable. La busqueda se detiene en las paredes.
    FindTargetCol Proc Near
        PUSHS cx, dx

        Mov ScanMode, al
        Mov al, Byte Ptr [di + E_ROW]
        Mov ScanRow, al
        Mov ch, Byte Ptr [di + E_COL]
        Xor cl, cl                  ;cl = distancia
        Mov ScanLOpen, 1
        Mov ScanROpen, 1

        FTC_Loop:
            ;Hacia la izquierda
            Cmp ScanLOpen, 0
            Je FTC_Right
            Mov al, ch
            Sub al, cl
            Jnc FTC_LeftOk
            Mov ScanLOpen, 0        ;se salio de la pantalla
            Jmp FTC_Right
            FTC_LeftOk:
            Mov dh, al
            Mov dl, ScanRow
            Call CellScan
            Cmp al, 1
            Jne FTC_LeftNo
            Mov bl, dh
            Clc
            Jmp FTC_Fin
            FTC_LeftNo:
            Cmp al, 0
            Jne FTC_Right
            Mov ScanLOpen, 0

            ;Hacia la derecha (con distancia 0 es la misma celda)
            FTC_Right:
            Cmp ScanROpen, 0
            Je FTC_Next
            Cmp cl, 0
            Je FTC_Next
            Mov al, ch
            Add al, cl
            Cmp al, 51
            Jbe FTC_RightOk
            Mov ScanROpen, 0
            Jmp FTC_Next
            FTC_RightOk:
            Mov dh, al
            Mov dl, ScanRow
            Call CellScan
            Cmp al, 1
            Jne FTC_RightNo
            Mov bl, dh
            Clc
            Jmp FTC_Fin
            FTC_RightNo:
            Cmp al, 0
            Jne FTC_Next
            Mov ScanROpen, 0

            FTC_Next:
            Mov al, ScanLOpen
            Or al, ScanROpen
            Jz FTC_None
            Inc cl
            Cmp cl, 52
            Jae FTC_None
        Jmp FTC_Loop

        FTC_None:
        Stc

        FTC_Fin:
        POPS dx, cx
        Ret
    FindTargetCol EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;EnemyThinkMove
    ;Input:
    ;   DI = registro del enemigo
    ;Output:
    ;   Da un paso para acercarse al jugador:
    ;   - misma fila: camina hacia el jugador
    ;   - jugador arriba: sube si esta en una escalera, si no camina a la escalera mas cercana
    ;   - jugador abajo: baja si puede, si no camina al hueco o borde mas cercano
    EnemyThinkMove Proc Near
        PUSHS ax, bx

        Mov al, PlayerRow
        Cmp al, Byte Ptr [di + E_ROW]
        Je ETM_ToPlayer
        Ja ETM_Below

        ;El jugador esta arriba
        Xor al, al
        Call EnemyMoveV
        Jc ETM_Fin
        Xor al, al
        Call FindTargetCol
        Jc ETM_ToPlayer
        Jmp ETM_Toward

        ETM_Below:
        Mov al, 1
        Call EnemyMoveV
        Jc ETM_Fin
        Mov al, 1
        Call FindTargetCol
        Jnc ETM_Toward

        ETM_ToPlayer:
        Mov bl, PlayerCol

        ETM_Toward:                 ;BL = columna a la que hay que ir
        Mov al, Byte Ptr [di + E_COL]
        Cmp bl, al
        Je ETM_Fin
        Jb ETM_Left
        Mov al, 1
        Call EnemyMoveH
        Jmp ETM_Fin

        ETM_Left:
        Xor al, al
        Call EnemyMoveH

        ETM_Fin:
        POPS bx, ax
        Ret
    EnemyThinkMove EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;EnemyTreasure
    ;Input:
    ;   DI = registro del enemigo
    ;Output:
    ;   Sin tesoro: recoge el que este en su celda (solo uno a la vez).
    ;   Con tesoro: E_TREASURE cuenta pasos y al llegar a 0 lo suelta si hay
    ;   una celda libre con suelo, si no lo reintenta.
    EnemyTreasure Proc Near
        PUSHS ax, bx, dx

        Cmp Byte Ptr [di + E_TREASURE], 0
        Jne ETR_Carry

        ;Recoger
        Cmp Byte Ptr [di + E_WAIT], 0
        Jne ETR_Fin
        Mov dl, Byte Ptr [di + E_ROW]
        Mov dh, Byte Ptr [di + E_COL]
        Call GetCellOffset
        Jc ETR_Fin
        Cmp Byte Ptr MatrixFixed[bx], 3
        Jne ETR_Fin
        Mov Byte Ptr MatrixFixed[bx], 0
        Call RandomByte
        And al, 1Fh
        Add al, ENEMYCARRYMIN
        Mov Byte Ptr [di + E_TREASURE], al
        Jmp ETR_Fin

        ;Soltar
        ETR_Carry:
        Dec Byte Ptr [di + E_TREASURE]
        Jnz ETR_Fin
        Mov dl, Byte Ptr [di + E_ROW]
        Mov dh, Byte Ptr [di + E_COL]
        And dh, 0FEh                ;el tesoro vive en la columna izquierda de la celda
        Call GetCellOffset
        Cmp Byte Ptr MatrixFixed[bx], 0
        Jne ETR_Retry
        Inc dl                      ;debe haber suelo debajo
        Call GetFixedCell
        Call IsSupport
        Jnc ETR_Retry
        Mov Byte Ptr MatrixFixed[bx], 3
        Mov Byte Ptr [di + E_WAIT], ENEMYPICKWAIT
        Jmp ETR_Fin

        ETR_Retry:
        Mov Byte Ptr [di + E_TREASURE], 1

        ETR_Fin:
        POPS dx, bx, ax
        Ret
    EnemyTreasure EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;EnemyCheckTrap
    ;Input:
    ;   DI = registro del enemigo
    ;Output:
    ;   Si el enemigo esta dentro de un hueco queda atrapado (E_FROZEN) y
    ;   suelta el tesoro que llevaba en la celda de arriba del hueco
    EnemyCheckTrap Proc Near
        PUSHS ax, bx, dx, si

        Cmp Byte Ptr [di + E_FROZEN], 0
        Jne ECT_Fin
        Mov dl, Byte Ptr [di + E_ROW]
        Mov dh, Byte Ptr [di + E_COL]
        Call FindHoleAt
        Jc ECT_Fin

        Mov Byte Ptr [di + E_FROZEN], ENEMYTRAPTIME

        Cmp Byte Ptr [di + E_TREASURE], 0
        Je ECT_Fin
        Dec dl                      ;celda de arriba, columna izquierda del par
        And dh, 0FEh
        Call GetCellOffset
        Jc ECT_Fin
        Cmp Byte Ptr MatrixFixed[bx], 0
        Jne ECT_Fin
        Mov Byte Ptr MatrixFixed[bx], 3
        Mov Byte Ptr [di + E_TREASURE], 0
        Mov Byte Ptr [di + E_WAIT], ENEMYPICKWAIT

        ECT_Fin:
        POPS si, dx, bx, ax
        Ret
    EnemyCheckTrap EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ReleaseEnemy
    ;Input:
    ;   DI = registro del enemigo atrapado cuyo tiempo se acabo
    ;Output:
    ;   Sale del hueco a la fila de arriba, a un lado del hueco (primero el
    ;   lado donde esta el jugador). Si los dos lados estan bloqueados espera
    ;   unos pasos mas.
    ReleaseEnemy Proc Near
        PUSHS ax, bx, dx, si

        Mov dl, Byte Ptr [di + E_ROW]
        Mov dh, Byte Ptr [di + E_COL]
        Call FindHoleAt
        Jnc REL_Found
        Dec Byte Ptr [di + E_ROW]   ;ya no hay hueco: solo sube
        Jmp REL_Fin

        REL_Found:
        Mov bl, HoleCol[si]         ;primera columna del hueco
        Dec dl                      ;fila de arriba

        Mov al, PlayerCol
        Cmp al, Byte Ptr [di + E_COL]
        Jb REL_LeftFirst

        ;Primero a la derecha, luego a la izquierda
        Mov dh, bl
        Add dh, 2
        Cmp dh, 51
        Ja REL_R2
        Call GetFixedCell
        Call IsBlocked
        Jnc REL_Place
        REL_R2:
        Mov dh, bl
        Cmp dh, 0
        Je REL_Fail
        Dec dh
        Call GetFixedCell
        Call IsBlocked
        Jc REL_Fail
        Jmp REL_Place

        ;Primero a la izquierda, luego a la derecha
        REL_LeftFirst:
        Mov dh, bl
        Cmp dh, 0
        Je REL_L2
        Dec dh
        Call GetFixedCell
        Call IsBlocked
        Jnc REL_Place
        REL_L2:
        Mov dh, bl
        Add dh, 2
        Cmp dh, 51
        Ja REL_Fail
        Call GetFixedCell
        Call IsBlocked
        Jc REL_Fail

        REL_Place:
        Mov Byte Ptr [di + E_ROW], dl
        Mov Byte Ptr [di + E_COL], dh
        Jmp REL_Fin

        REL_Fail:
        Mov Byte Ptr [di + E_FROZEN], 3

        REL_Fin:
        POPS si, dx, bx, ax
        Ret
    ReleaseEnemy EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;RespawnEnemy
    ;Input:
    ;   DI = registro del enemigo
    ;Output:
    ;   Lo coloca en la fila de arriba en una columna al azar que no este bloqueada
    RespawnEnemy Proc Near
        PUSHS ax, bx, cx, dx

        Mov cx, 30                  ;intentos al azar
        RSP_Try:
            Call RandomByte
            Xor ah, ah
            Mov bl, 26
            Div bl                  ;ah = celda al azar (0-25)
            Mov dh, ah
            Shl dh, 1
            Xor dl, dl
            Call GetFixedCell
            Call IsBlocked
            Jnc RSP_Place
        Loop RSP_Try

        Xor dh, dh                  ;si no hubo suerte, la primera columna libre
        RSP_Scan:
            Xor dl, dl
            Call GetFixedCell
            Call IsBlocked
            Jnc RSP_Place
            Inc dh
            Cmp dh, 52
            Jb RSP_Scan
        Xor dh, dh

        RSP_Place:
        Mov Byte Ptr [di + E_ROW], 0
        Mov Byte Ptr [di + E_COL], dh
        Mov Byte Ptr [di + E_FROZEN], 0
        Mov Byte Ptr [di + E_TREASURE], 0
        Mov Byte Ptr [di + E_WAIT], 0

        POPS dx, cx, bx, ax
        Ret
    RespawnEnemy EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;UpdateOneEnemy
    ;Input:
    ;   DI = registro del enemigo
    ;Output:
    ;   Un paso de logica: revivir, salir del hueco, caer, caminar,
    ;   quedar atrapado y recoger o soltar tesoro
    UpdateOneEnemy Proc Near
        PUSHS ax, bx, cx, dx, si

        Cmp Byte Ptr [di + E_ACTIVE], 0
        Jne UOE_Active
        Jmp UOE_Fin
        UOE_Active:

        ;Muerto: espera para revivir
        Cmp Byte Ptr [di + E_DEAD], 0
        Je UOE_Alive
        Dec Byte Ptr [di + E_DEAD]
        Jnz UOE_Fin
        Call RespawnEnemy
        Jmp UOE_Fin

        ;Atrapado: cuenta el tiempo y despues sale
        UOE_Alive:
        Cmp Byte Ptr [di + E_FROZEN], 0
        Je UOE_Free
        Dec Byte Ptr [di + E_FROZEN]
        Jnz UOE_Fin
        Call ReleaseEnemy
        Jmp UOE_Fin

        UOE_Free:
        Cmp Byte Ptr [di + E_WAIT], 0
        Je UOE_NoWait
        Dec Byte Ptr [di + E_WAIT]
        UOE_NoWait:

        Call EnemyIsFalling         ;cae a la velocidad normal
        Jnc UOE_Walk
        Inc Byte Ptr [di + E_ROW]
        Jmp UOE_After

        UOE_Walk:                   ;camina mas lento que el jugador
        Cmp EnemyActStep, 0
        Je UOE_After
        Call EnemyThinkMove

        UOE_After:
        Call EnemyCheckTrap
        Call EnemyTreasure

        UOE_Fin:
        POPS si, dx, cx, bx, ax
        Ret
    UpdateOneEnemy EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;UpdateEnemies
    ;Input:
    ;Output:
    ;   Actualiza a todos los enemigos. Caminan 1 de cada ENEMYDIV pasos (caer es a la velocidad normal).
    UpdateEnemies Proc Near
        PUSHS ax, bx, di

        Mov EnemyActStep, 0
        Inc EnemyTick
        Cmp EnemyTick, ENEMYDIV
        Jb UE_Go
        Mov EnemyTick, 0
        Mov EnemyActStep, 1
        UE_Go:

        Xor bx, bx
        UE_Loop:
            Mov di, EnemyTable[bx]
            Call UpdateOneEnemy
            Add bx, 2
            Cmp bx, MAXENEMIES * 2
            Jb UE_Loop

        POPS di, bx, ax
        Ret
    UpdateEnemies EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawEnemies
    ;Input:
    ;Output:
    ;   Dibuja los enemigos vivos. Los que llevan tesoro se ven de otro color.
    DrawEnemies Proc Near
        PUSHS ax, bx, dx, si

        Xor bx, bx
        DE_Loop:
            Mov si, EnemyTable[bx]
            Cmp Byte Ptr [si + E_ACTIVE], 0
            Je DE_Next
            Cmp Byte Ptr [si + E_DEAD], 0
            Jne DE_Next

            Mov dl, Byte Ptr [si + E_ROW]
            Add dl, GAMEROW
            Mov dh, Byte Ptr [si + E_COL]
            Add dh, GAMECOL
            Mov ah, ENEMYATTR
            Cmp Byte Ptr [si + E_TREASURE], 0
            Je DE_Draw
            Mov ah, ENEMYCARRYATTR
            DE_Draw:
            Mov al, ENEMYCHAR
            Call PutCharAttr

            DE_Next:
            Add bx, 2
            Cmp bx, MAXENEMIES * 2
            Jb DE_Loop

        POPS si, dx, bx, ax
        Ret
    DrawEnemies EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;PollKey
    ;Input:
    ;Output:
    ;   AX = ultima tecla pulsada (AH = scan code, AL = ASCII) o 0 si no hay
    ;   No espera. Vacia el buffer del teclado para que mantener una tecla no acumule movimientos.
    PollKey Proc Near
        PUSHS bx
        Xor bx, bx

        PK_Loop:
            Mov ah, 01h             ;hay tecla? (ZF = 1 si no hay)
            Int 16h
            Jz PK_Fin
            Xor ah, ah              ;la saca del buffer
            Int 16h
            Mov bx, ax
            Jmp PK_Loop

        PK_Fin:
        Mov ax, bx
        POPS bx
        Ret
    PollKey EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;WaitTick
    ;Input:
    ;   LastTick, TICKDELAY
    ;Output:
    ;   Espera hasta que pasen TICKDELAY ticks del reloj (18.2 por
    ;   segundo) desde la ultima vez y actualiza LastTick
    WaitTick Proc Near
        PUSHS ax, cx, dx

        WT_Wait:
            Xor ah, ah
            Int 1Ah                 ;CX:DX = contador de ticks
            Mov ax, dx
            Sub ax, LastTick        ;la resta con signo envuelto sirve si el contador da la vuelta
            Mov cl, GameDelay
            Xor ch, ch
            Cmp ax, cx
            Jb WT_Wait

        Mov LastTick, dx

        POPS dx, cx, ax
        Ret
    WaitTick EndP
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
;DrawHUD
    ;Input:
    ;   CurrentLevel, Lives
    ;Output:
    ;   Escribe el nivel y las vidas sobre el marco del juego
    DrawHUD Proc Near
        PUSHS ax, bx, dx, si

        ;Nivel
        Mov ah, HUDATTR
        Mov dl, HUDROW
        Mov dh, LEVELCOL
        Lea si, LevelText
        Call DrawString
        Mov ax, CurrentLevel
        Mov bl, HUDATTR
        Mov bh, 3
        Mov dl, HUDROW
        Mov dh, LEVELCOL + 7
        Call DrawNumber

        ;Vidas
        Mov ah, HUDATTR
        Mov dl, HUDROW
        Mov dh, LIVESCOL
        Lea si, LivesText
        Call DrawString
        Mov al, Lives
        Xor ah, ah
        Mov bl, HUDATTR
        Mov bh, 2
        Mov dl, HUDROW
        Mov dh, LIVESCOL + 7
        Call DrawNumber

        ;Velocidad: 1 (lenta) a 6 (rapida)
        Mov ah, HUDATTR
        Mov dl, HUDROW
        Mov dh, SPEEDCOL
        Lea si, SpeedText
        Call DrawString
        Mov al, MAXDELAY + 1
        Sub al, GameDelay
        Xor ah, ah
        Mov bl, HUDATTR
        Mov bh, 1
        Mov dl, HUDROW
        Mov dh, SPEEDCOL + 11
        Call DrawNumber

        POPS si, dx, bx, ax
        Ret
    DrawHUD EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;InitLevel
    ;Input:
    ;   CurrentLevel
    ;Output:
    ;   reinicia todo y carga el nuevo nivel.
    ;   CF = 1 si el archivo del nivel no existe 
    InitLevel Proc Near
        PUSHS ax, bx, cx, di

        Mov ax, CurrentLevel
        Call BuildFileName
        Call LoadLevel
        Jc IL_Fin

        ;Reinicia
        Mov NumberOfTreasures, 0
        Mov WinLadderVisible, 0
        Mov PlayerDead, 0

        Cld
        Lea di, HoleActive          ;sin huecos abiertos
        Mov cx, MAXHOLES
        Xor al, al
        Rep Stosb

        Xor bx, bx                  ;todos los enemigos inactivos
        IL_Enemies:
            Mov di, EnemyTable[bx]
            Mov cx, E_SIZE
            Xor al, al
            Rep Stosb
            Add bx, 2
            Cmp bx, MAXENEMIES * 2
            Jb IL_Enemies

        Call BuildFixed             ;cuenta los tesoros
        Call BuildEntities

        Cmp NumberOfTreasures, 0    ;un nivel sin tesoros muestra las escaleras de una vez
        Jne IL_ConTesoros
        Mov WinLadderVisible, 1
        IL_ConTesoros:

        Call DrawHUD
        Clc

        IL_Fin:
        POPS di, cx, bx, ax         
        Ret
    InitLevel EndP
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
    ;   SI = offset del texto: lineas terminadas en 00h y un 00h extra al final
    ;        (una linea vacia se escribe como " ")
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
;ShowHelp
    ;Input:
    ;Output:
    ;   Abre la ventana de ayuda y espera una tecla
    ShowHelp Proc Near
        PUSHS ax, cx, si

        Lea si, WinHelpTxt
        Mov cl, 19
        Mov ch, 64
        Call ShowWindow

        Xor ah, ah
        Int 16h

        Call RestoreScreen
        Call ResetTick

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
        Call ResetTick

        POPS si, cx, ax
        Ret
    ShowAbout EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ResetTick
    ;Input:
    ;Output:
    ;   LastTick = hora actual. Se usa al volver de una pausa o ventana para
    ;   que el juego no intente recuperar el tiempo perdido.
    ResetTick Proc Near
        PUSHS ax, cx, dx

        Xor ah, ah
        Int 1Ah
        Mov LastTick, dx

        POPS dx, cx, ax
        Ret
    ResetTick EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawCentered
    ;Input:
    ;   SI = cadena terminada en 0
    ;   DL = fila
    ;   AH = atributos
    ;Output:
    ;   Escribe la cadena centrada horizontalmente en la pantalla de 80 columnas
    DrawCentered Proc Near
        PUSHS ax, bx, cx, dx

        Xor cx, cx                  ;cx = largo de la cadena
        Mov bx, si
        DC_Len:
            Cmp Byte Ptr [bx], 0
            Je DC_Got
            Inc bx
            Inc cx
        Jmp DC_Len
        DC_Got:

        Mov al, 80
        Sub al, cl
        Shr al, 1
        Mov dh, al
        Call DrawString

        POPS dx, cx, bx, ax
        Ret
    DrawCentered EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ShowMainMenu
    ;Input:
    ;Output:
    ;   Muestra la pantalla de bienvenida y espera Enter
    ShowMainMenu Proc Near
        PUSHS ax, cx, dx, si

        Mov ah, 0Eh
        Mov dl, 5
        Mov dh, 17
        Mov cl, 15
        Mov ch, 46
        Call DrawBox

        Mov ah, 0Eh
        Mov dl, 8
        Lea si, MenuTitle
        Call DrawCentered

        Mov ah, 0Fh
        Mov dl, 11
        Lea si, MenuLine1
        Call DrawCentered

        Mov ah, 07h
        Mov dl, 12
        Lea si, MenuLine2
        Call DrawCentered

        Mov ah, 0Bh
        Mov dl, 14
        Lea si, MenuLine3
        Call DrawCentered

        Mov ah, 0Ah
        Mov dl, 17
        Lea si, MenuLine4
        Call DrawCentered

        MM_Key:
            Xor ah, ah
            Int 16h
            Cmp al, 13              ;Enter
        Jne MM_Key

        POPS si, dx, cx, ax
        Ret
    ShowMainMenu EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DrawKeyMenu
    ;Input:
    ;Output:
    ;   Escribe debajo del marco la lista de teclas del juego
    DrawKeyMenu Proc Near
        PUSHS ax, dx, si

        Mov ah, KEYSATTR
        Mov dh, 3

        Mov dl, 21
        Lea si, KeysLine1
        Call DrawString
        Mov dl, 22
        Lea si, KeysLine2
        Call DrawString
        Mov dl, 23
        Lea si, KeysLine3
        Call DrawString

        POPS si, dx, ax
        Ret
    DrawKeyMenu EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;LoadNextLevel
    ;Input:
    ;   AL = 0 avanza al siguiente nivel, 1 retrocede al anterior
    ;   CurrentLevel
    ;Output:
    ;   CF = 1 si no se pudo cargar ningun nivel
    LoadNextLevel Proc Near
        PUSHS ax, cx

        Mov cx, MAXLEVEL
        LNL_Try:
            Cmp al, 0
            Jne LNL_Back

            Inc CurrentLevel
            Cmp CurrentLevel, MAXLEVEL
            Jbe LNL_Go
            Mov CurrentLevel, 1
            Jmp LNL_Go

            LNL_Back:
            Dec CurrentLevel
            Jnz LNL_Go
            Mov CurrentLevel, MAXLEVEL

            LNL_Go:
            Call InitLevel          ;no cambia AL
            Jnc LNL_End
        Loop LNL_Try
        Stc

        LNL_End:
        POPS cx, ax                
        Ret
    LoadNextLevel EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;NewGame
    ;Input:
    ;Output:
    ;   Vidas iniciales y carga el primer nivel que exista (empezando en 1)
    ;   CF = 1 si no hay ningun nivel
    NewGame Proc Near
        PUSHS ax

        Mov Lives, STARTLIVES
        Mov CurrentLevel, MAXLEVEL  ;el "siguiente" del ultimo es el 1
        Xor al, al
        Call LoadNextLevel

        POPS ax
        Ret
    NewGame EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;LevelComplete
    ;Input:
    ;Output:
    ;   Suma una vida y pasa al siguiente nivel que exista
    LevelComplete Proc Near
        PUSHS ax

        Cmp Lives, MAXLIVES
        Jae LC_Next
        Inc Lives
        LC_Next:
        Xor al, al
        Call LoadNextLevel

        POPS ax
        Ret
    LevelComplete EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;HandleKey
    ;Input:
    ;   AL = tecla ASCII (no extendida)
    ;Output:
    ;   CF = 1 si el jugador confirmo que quiere salir del juego
    ;   Esc , Espacio , Z/X , H ,
    ;   L/K , M/N , S/A 
    HandleKey Proc Near
        PUSHS ax, bx, cx, dx, si

        ;Esc: salir con confirmacion
        Cmp al, 27
        Jne HK_NotEsc
            Lea si, ExitWinText
            Mov cl, 5
            Mov ch, 36
            Call AskYesNo
            Jc HK_NoSalir
            Stc                     ;confirmo
            Jmp HK_Fin
            HK_NoSalir:
            Call ResetTick
            Jmp HK_Done
        HK_NotEsc:

        Or al, 20h                  ;pasa a minuscula

        ;Espacio: pausa
        Cmp al, ' '
        Jne HK_NotPause
            Lea si, PauseWinText
            Mov cl, 5
            Mov ch, 40
            Call ShowWindow
            Xor ah, ah
            Int 16h
            Call RestoreScreen
            Call ResetTick
            Jmp HK_Done
        HK_NotPause:

        ;? : ayuda
        Cmp al, '?'
        Jne HK_NotHelp
            Call ShowHelp
            Jmp HK_Done
        HK_NotHelp:

        ;Z y X: cavar
        Cmp al, 'z'
        Je HK_DoDig
        Cmp al, 'x'
        Jne HK_NotDig
            HK_DoDig:
            Call DigHole
            Jmp HK_Done
        HK_NotDig:

        ;H: harakiri
        Cmp al, 'h'
        Jne HK_NotH
            Mov PlayerDead, 1
            Jmp HK_Done
        HK_NotH:

        ;L: siguiente nivel
        Cmp al, 'l'
        Jne HK_NotL
            Xor al, al
            Call LoadNextLevel
            Jmp HK_Done
        HK_NotL:

        ;K: nivel anterior
        Cmp al, 'k'
        Jne HK_NotK
            Mov al, 1
            Call LoadNextLevel
            Jmp HK_Done
        HK_NotK:

        ;M: una vida mas
        Cmp al, 'm'
        Jne HK_NotM
            Cmp Lives, MAXLIVES
            Jae HK_Done
            Inc Lives
            Call DrawHUD
            Jmp HK_Done
        HK_NotM:

        ;N: una vida menos, nunca baja de 1
        Cmp al, 'n'
        Jne HK_NotN
            Cmp Lives, 1
            Jbe HK_Done
            Dec Lives
            Call DrawHUD
            Jmp HK_Done
        HK_NotN:

        ;S: mas rapido 
        Cmp al, 's'
        Jne HK_NotS
            Cmp GameDelay, MINDELAY
            Jbe HK_Done
            Dec GameDelay
            Call DrawHUD
            Jmp HK_Done
        HK_NotS:

        ;A: mas lento
        Cmp al, 'a'
        Jne HK_Done
            Cmp GameDelay, MAXDELAY
            Jae HK_Done
            Inc GameDelay
            Call DrawHUD

        HK_Done:
        Clc

        HK_Fin:
        POPS si, dx, cx, bx, ax     
        Ret
    HandleKey EndP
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
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -    

    Call SetVideoMode

    Call ShowMainMenu               ;pantalla de bienvenida, espera Enter
    Call SetVideoMode               ;limpia la pantalla

    ;Dibujar frame
    Mov ah, 0Fh             
    Mov dh, GAMECOL-1       
    Mov dl, GAMEROW-1
    Mov ch, 54
    Mov cl, 18
    Call DrawBox

    Call DrawKeyMenu                ;lista de teclas debajo del marco

    Call NewGame                    ;vidas iniciales y primer nivel que exista
    Jnc Main_LevelOk
    Mov ah, GAMEOVERATTR            ;no hay ningun nivel: avisa y termina
    Mov dl, GAMEROW + 8
    Mov dh, GAMECOL + 4
    Lea si, NoLevelsText
    Call DrawString
    Call ReadKey
    Jmp Main_Close
    Main_LevelOk:

    Call ResetTick                  ;hora inicial para el reloj del juego

    ;Ciclo principal: cada GameDelay ticks leo la tecla, muevo, aplico gravedad y dibujo
    Main_Loop:
        Call WaitTick   ;delay
        Call PollKey    ;obtiene tecla, sin pausar el juego
        Cmp ax, 0
        Je ML_NoKey

        Cmp al, 00h                 ;tecla extendida (flechas)
        Je ML_Ext
        Cmp al, 0E0h
        Je ML_Ext

        Call HandleKey              
        Jnc ML_NoKey
        Jmp Main_Close              ;el jugador confirmo que quiere salir

        ML_Ext:
        Cmp ah, 59                  ;F1 = ayuda
        Jne ML_NotF1
        Call ShowHelp
        Jmp ML_NoKey
        ML_NotF1:
        Cmp ah, 67                  ;F9 = acerca de
        Jne ML_NotF9
        Call ShowAbout
        Jmp ML_NoKey
        ML_NotF9:
        Call MovePlayer
        Call CollectTreasure        ;recoge al llegar a la celda

        ML_NoKey:
        Call UpdateHoles            ;los huecos se van cerrando
        Call ApplyGravity
        Call CollectTreasure
        Call CheckEnemyCollision    ;el jugador pudo caminar hacia un enemigo
        Call UpdateEnemies
        Call CheckEnemyCollision    ;o un enemigo hacia el jugador

        ;Si el jugador murio 
        Cmp PlayerDead, 0
        Je ML_Alive
        Dec Lives
        Jz ML_GameOver
        Call InitLevel              ;reinicia el nivel actual
        Jmp ML_Alive

        ML_GameOver:
        Mov ah, GAMEOVERATTR
        Mov dl, GAMEROW + 8
        Mov dh, GAMECOL + 9
        Lea si, GameOverText
        Call DrawString
        Call PollKey                ;vacia el teclado para no saltarse el letrero
        Call ReadKey                ;espera una tecla
        Call NewGame                ;nuevo juego
        Call ResetTick

        ML_Alive:

        ;Llego a la fila de arriba con las escaleras finales
        Cmp PlayerRow, 0
        Jne ML_NoWin
        Cmp WinLadderVisible, 0
        Je ML_NoWin
        Call LevelComplete
        ML_NoWin:

        Call DrawLevel
        Call DrawEnemies
        Call DrawPlayer
        Jmp Main_Loop

    Main_Close:
    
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

 