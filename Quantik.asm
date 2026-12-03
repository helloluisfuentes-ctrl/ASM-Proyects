; Documentacion QUANTIK
; ITCR
; IC3101 Arquitectura de Computadores
; Segundo Semestre 2026
; Estudiante: Luis Carlos Fuentes Calvo 2026106554

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

;Manual de usuario:
;1. Haber ensamblado y enlazado el archivo en DOSBox (TASM FueLui.ASM, TLINK FueLui.OBJ)
;2. Ejecutar con los comandos:
;        FueLui C                 - Reinicia la partida
;        FueLui I                 - Realiza la jugada de la IA
;        FueLui J <B|N> <Pieza> <Casilla> - Jugada manual (ej: FueLui J B C A2)

; - - - - - - - -- - - - - - - - - - - - - - - - - - - - - - - - - - -  -

;Analisis de resultados
;   A - concluido con exito

; - - - - - - - -- - - - - - - - - - - - - - - - - - - - - - - - - - -  -

;Explicacion de la IA
;
;De forma general La IA sigue el siguiente camino:
;
;1. Verifica si puede ganar
;2. Verifica si tiene que hacer un bloqueo
;3. Trata de jugar de en forma de "espejo" a la pieza del rival, si no le quedan piezas para hacerlo elije otra pieza de la que tenga mas cantidad, si esta el espacio ocupado, o es una jugada suicida, pasa al siguiente.
;4. Trata de jugar una pieza, de la que mas tenga, de forma random, verifica que la casilla no este ocupada y que no sea suicida, si lo es, intenta otra posicion random.

;Funcionamiento del random:
;AIRandomize crea una semilla utilizando el tiempo, el cual se lo pide al SO mediante la interrupcion 2ch
;AIRandomRange recibe en bx el limite exclusivo del rango, y la semilla mediante una variable, esta usa Xors para crear un numero pseudoaleatorio, y lo divide entre bx, para que el residuo sea menor que bx, tambien actualiza la semilla

;BuildAIPlay se encarga de llamar los otros procedimientos en orden, y acomodar el flujo (selecciona la jugada, y la aplica)
;Se mete en AIBuscarVictoria, AIBuscarBloqueo, AIIntentarEspejo, y en AIJugadaAleatoria, si en una determina que es la jugada necesaria, activa el carry y no pasa por las siguientes
;Guarda la jugada en las variables correspondientes, como si un jugador las hubiera puesto

;#########################################################################
Data Segment
;Mini acerca de
    MsgMiniAcercaDe db "QUANTIK OFF LINE!! Un programa para jugar quantik un movimiento por llamada", 0Ah, 0Dh
                    db "Tarea para ARKY 2026 por Luis Fuentes", 0Ah, 0Dh, 0Ah, 0Dh, '$'

;HelpMsg
    HelpMsg db "MENU DE AYUDA QUANTIK:", 0Ah, 0Dh
        db "Uso del programa:", 0Ah, 0Dh
        db "  FueLui C                 - Reinicia la partida", 0Ah, 0Dh
        db "  FueLui I                 - Realiza la jugada de la IA", 0Ah, 0Dh
        db "  FueLui J <B|N> <Pieza> <Casilla> - Jugada manual (ej: FueLui J B C A2)", 0Ah, 0Dh, '$'

;Mensajes de victoria y empate
    MsgGanaronBlancas db "Las blancas han ganado la partida.", 0Ah, 0Dh, '$'
    MsgGanaronNegras   db "Las negras han ganado la partida.", 0Ah, 0Dh, '$'
    MsgEmpate         db "El juego se ha empatado.", 0Ah, 0Dh, '$'

;Textos para PrintPlay
    MsgPlayBlancas      db "Las blancas jugaron ", '$'
    MsgPlayNegras        db "Las negras jugaron ", '$'
    MsgPlayCubo         db "un cubo ", '$'
    MsgPlayCilindro     db "un cilindro ", '$'
    MsgPlayEsfera       db "una esfera ", '$'
    MsgPlayCono         db "un cono ", '$'
    MsgPlayEnPosicion   db "en la posicion ", '$'

;Textos para PrintPlay cuando juega la IA
    MsgPlayIA           db "La IA juega ", '$'
    MsgPlayElCubo       db "el cubo ", '$'
    MsgPlayElCilindro   db "el cilindro ", '$'
    MsgPlayLaEsfera     db "la esfera ", '$'
    MsgPlayElCono       db "el cono ", '$'
    MsgPlayColorBlanco  db "blanco ", '$'
    MsgPlayColorNegro   db "negro ", '$'
    MsgPlayColorBlanca  db "blanca ", '$'
    MsgPlayColorNegra   db "negra ", '$'

;Errores
    Error02h db	"Archivo no encontrado.", 0Ah, 0Dh,'$'
    Error03h db "Ruta no encontrada.", 0Ah, 0Dh,'$'
    Error05h db "Acceso al archivo denegado.", 0Ah, 0Dh,'$'

    ErrorDesconocido db "ERROR! Error desconocido :/", 0Ah, 0Dh,'$'



    ;Errores del 10 al 29
    Error10 db "Error: Comando invalido. Las opciones validas son C, J o I.", 0Ah, 0Dh, '$'
    Error11 db "Error: Cantidad de argumentos invalida para el comando.", 0Ah, 0Dh, '$'
    Error12 db "Error: Color invalido. Debe indicar B (Blancas) o N (Negras).", 0Ah, 0Dh, '$'
    Error13 db "Error: Figura invalida. Debe ser C (Cubo), D (Cilindro), E (Esfera) o V (Cono).", 0Ah, 0Dh, '$'
    Error14 db "Error: Columna invalida. Debe ser una letra entre A y D.", 0Ah, 0Dh, '$'
    Error15 db "Error: Fila invalida. Debe ser un numero de fila entre 0 y 3.", 0Ah, 0Dh, '$'
    Error16 db "Error de sintaxis: Argumentos incompletos o caracteres inesperados al final.", 0Ah, 0Dh, '$'
    Error17 db "Error: Caracter no permitido encontrado en Quantik.txt.", 0Ah, 0Dh, '$'
    Error18 db "Error: Estructura invalida en Quantik.txt (debe ser cuadricula de 4x4).", 0Ah, 0Dh, '$'
    Error19 db "Error: Numero anomalo de piezas (maximo 2 piezas de cada tipo por jugador).", 0Ah, 0Dh, '$'
    Error20 db "Error: Desbalance anomalo de piezas en el tablero (inconsistencia de turnos).", 0Ah, 0Dh, '$'
    Error21 db "Error: Tablero en estado invalido (piezas del mismo tipo de distinto color en la misma area).", 0Ah, 0Dh, '$'
    Error22 db "Error: La casilla seleccionada ya se encuentra ocupada.", 0Ah, 0Dh, '$'
    Error23 db "Error: El jugador ya no tiene piezas disponibles de esa figura.", 0Ah, 0Dh, '$'
    Error24 db "Error: Movimiento invalido (ya hay una pieza del adversario del mismo tipo en esa fila, columna o region).", 0Ah, 0Dh, '$'
    Error25 db "Las blancas no pueden jugar dos veces seguidas.", 0Ah, 0Dh, '$'
    Error26 db "Las negras no pueden jugar dos veces seguidas.", 0Ah, 0Dh, '$'
    Error27 db "", 0Ah, 0Dh, '$'
    Error28 db "", 0Ah, 0Dh, '$'
    Error29 db "", 0Ah, 0Dh, '$'

    ErrorTable dw offset Error10, offset Error11, offset Error12, offset Error13
               dw offset Error14, offset Error15, offset Error16, offset Error17
               dw offset Error18, offset Error19, offset Error20, offset Error21
               dw offset Error22, offset Error23, offset Error24, offset Error25
               dw offset Error26, offset Error27, offset Error28, offset Error29

;Datos relacionados al manejo de archivos
    Handle dw ?
    HandleBkp dw ?
    Buffy db ?
    BuffyNL db 0Dh, 0Ah
    FileName db "Quantik.txt",0
    BkpFileName db "Quantik.bkp",0 

;Mensajes de RestartGameFile
    MsgConfirmarReinicio db "Esta seguro que desea reiniciar la partida de Quantik? (s/n): $"
    MsgNoReinicio        db 0Dh, 0Ah, "No se reinicio el archivo.", 0Dh, 0Ah, '$'
    MsgSiReinicio        db 0Dh, 0Ah, "Se reinicio el archivo.", 0Dh, 0Ah, '$'

;Tablero inicial de 4x4 con saltos de linea (22 bytes exactos: 3 saltos CRLF)
    TableroInicial       db "....", 0Dh, 0Ah
                         db "....", 0Dh, 0Ah
                         db "....", 0Dh, 0Ah
                         db "...."
    TableroInicialLen  dw 22

;Datos relacionados a la IA
    isAIPlay db 0;

;flag
    PrintBoardFlag db 0

;Variable de control de fin de juego en prechequeo
    HayGanadorPorLinea db 0

;Variables de la jugada del jugador
    PlayerColor db ?       ;'B' o 'N'
    PlayerShape db ?       ;'C', 'D', 'E' o 'V'
    PlayerCell  dw ?       ;High byte = Columna (0..3), Low byte = Fila (0..3)

;Tablero en memoria (16 casillas)
    MatrixBoard db 16 Dup (?)   ;Indices 0..15 para las casillas A0..D3

;Inventario de piezas restantes (inician en 2 de cada tipo)
    WhiteE      db 2       ;Esferas blancas restantes
    WhiteC      db 2       ;Cubos blancos restantes
    WhiteV      db 2       ;Conos blancos restantes
    WhiteD      db 2       ;Cilindros blancos restantes

    BlackE      db 2       ;Esferas negras restantes
    BlackC      db 2       ;Cubos negros restantes
    BlackV      db 2       ;Conos negros restantes
    BlackD      db 2       ;Cilindros negros restantes

;Contadores de piezas colocadas en el tablero
    TotalWhite  db 0
    TotalBlack  db 0

;Turno actual determinado por la cantidad de piezas
    WhoseTurn   db ?       ;'w' (White / Blancas) o 'b' (Black / Negras)

;Posicion lineal en el tablero (0..15) de la jugada actual
    LinearPos   db ?


          
;Filas del tablero (de arriba a abajo)
    Row0        db 4 Dup (?)   ;Casillas A0, B0, C0, D0 (indices 0, 1, 2, 3)
    Row1        db 4 Dup (?)   ;Casillas A1, B1, C1, D1 (indices 4, 5, 6, 7)
    Row2        db 4 Dup (?)   ;Casillas A2, B2, C2, D2 (indices 8, 9, 10, 11)
    Row3        db 4 Dup (?)   ;Casillas A3, B3, C3, D3 (indices 12, 13, 14, 15)

;Columnas del tablero (de izquierda a derecha)
    Column0     db 4 Dup (?)   ;Columna A (indices 0, 4, 8, 12)
    Column1     db 4 Dup (?)   ;Columna B (indices 1, 5, 9, 13)
    Column2     db 4 Dup (?)   ;Columna C (indices 2, 6, 10, 14)
    Column3     db 4 Dup (?)   ;Columna D (indices 3, 7, 11, 15)

;Cuadrantes 2x2 (Izq-Arriba, Der-Arriba, Izq-Abajo, Der-Abajo)
    Quadrant0   db 4 Dup (?)   ;Cuadrante 0: A0, B0, A1, B1 (indices 0, 1, 4, 5)
    Quadrant1   db 4 Dup (?)   ;Cuadrante 1: C0, D0, C1, D1 (indices 2, 3, 6, 7)
    Quadrant2   db 4 Dup (?)   ;Cuadrante 2: A2, B2, A3, B3 (indices 8, 9, 12, 13)
    Quadrant3   db 4 Dup (?)   ;Cuadrante 3: C2, D2, C3, D3 (indices 10, 11, 14, 15)

;Tablas de apuntadores a las areas 
    TablaFilas      dw offset Row0, offset Row1, offset Row2, offset Row3
    TablaColumnas   dw offset Column0, offset Column1, offset Column2, offset Column3
    TablaCuadrantes dw offset Quadrant0, offset Quadrant1, offset Quadrant2, offset Quadrant3

;Tabla areas
    TablaAreas  dw offset Row0, offset Row1, offset Row2, offset Row3
                dw offset Column0, offset Column1, offset Column2, offset Column3
                dw offset Quadrant0, offset Quadrant1, offset Quadrant2, offset Quadrant3

;Indices lineales (0..15) de las 4 casillas de cada una de las 12 areas
    AreaIndices db  0,  1,  2,  3   ;Fila 0
                db  4,  5,  6,  7   ;Fila 1
                db  8,  9, 10, 11   ;Fila 2
                db 12, 13, 14, 15   ;Fila 3
                db  0,  4,  8, 12   ;Columna 0
                db  1,  5,  9, 13   ;Columna 1
                db  2,  6, 10, 14   ;Columna 2
                db  3,  7, 11, 15   ;Columna 3
                db  0,  1,  4,  5   ;Cuadrante 0
                db  2,  3,  6,  7   ;Cuadrante 1
                db  8,  9, 12, 13   ;Cuadrante 2
                db 10, 11, 14, 15   ;Cuadrante 3

;Variables auxiliares de la IA
    Semilla             dw ?
    AITargetShape       db ?
    AICandidateShapes   db 4 Dup (?)
    AICandidateCount    db ?
    AITempPiece         db ?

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
;**Rutinas auxiliares**
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;Print:
    ;Input:
    ;   SI <- Offset del mensaje a m
    ;Output:
    ;   Imprime mensaje el el CLI
    Print Proc Near 
        Push ax
        Push dx

        Mov ah, 09h         
        Lea dx, [si]
        Int 21h

        Pop dx
        Pop ax
        ret
    Print EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;Error
    ;ax <- codigo de error
    Error Proc Near

        Cmp ax, 02h
        je ImpErr_02h
        Cmp ax, 03h
        je ImpErr_03h
        Cmp ax, 05h
        je ImpErr_05h

        Jmp ImpErr_Next

        ImpErr_02h:
            Lea si, Error02h
            Call Print
            Jmp EndProgram
        ImpErr_03h:
            Lea si, Error03h
            Call Print
            Jmp EndProgram
        ImpErr_05h:
            Lea si, Error05h
            Call Print
            Jmp EndProgram

        ImpErr_Next:

        Cmp ax, 10
        jb Err_Desconocido
        Cmp ax, 29
        ja Err_Desconocido

        Mov si, ax
        Sub si, 10
        Shl si, 1

        Mov si, ds:[ErrorTable+si]
        Call Print
        Jmp EndProgram

        Err_Desconocido:
            Lea si, ErrorDesconocido
            Call Print
            Jmp EndProgram
    Error EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;**Rutinas para manejar archivos**
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;CreateBackUp
    ;Input:
        ;Filename <- Nombre Archivo a hacer backup
        ;BkpFileName <- Nombre del archivo que contendra el backup
    ;Output:
    ;
    CreateBackUp Proc Near
        Push ax
        Push bx
        Push cx
        Push dx

        ;Abro el archivo
        Lea dx, FileName        ;Archivo a abrir
        Mov ah, 3Dh           
        Mov al, 00h             ;Modo solo lectura
        Int 21h
        jnc CBKP_Next           ;El carry marca si hay error, devuelve el error en ax
            Call Error
        CBKP_Next:
        Mov Handle, ax          ;Si no hay error el handler se devuelve en ax

        ;Creo el archivo que contendra el back up
        Mov ah,3Ch 
        Xor cx, cx
        Lea dx, BkpFileName
        Int 21h         
        Jnc CBKP_Next1
           Call Error
        CBKP_Next1:
        Mov HandleBkp, ax

        ;Loop para leer un byte del archivo y copiarlo en el otro archivo
        mov cx, 1
        lea dx, Buffy
        CKBP_Loop:
            Mov ah, 3Fh
            Mov bx, Handle
            Int 21h
            Jnc CBKP_Next2
                Call Error

            CBKP_Next2:
            Cmp ax, 0
            je CBKP_CloseFiles

            Mov ah, 40h 
            Mov bx, HandleBkp
            Int 21h
        Jmp CKBP_Loop

        CBKP_CloseFiles:
        ;Cierro los archivos
        mov bx, Handle 
        mov ah, 3Eh
        int 21h
        mov bx, HandleBkp
        int 21h
 
        Pop dx
        Pop cx
        Pop bx
        Pop ax
        Ret
    CreateBackUp EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;RestartGameFile
    ;Input:
    ;   Ninguno
    ;Output:
    ;   Pide confirmacion al usuario.
    ;   Si responde 'y': Crea/sobrescribe Quantik.txt con una cuadricula 4x4 de '.'
    ;   Si responde 'n': Cancela la operacion y no modifica nada.
    ;   Ambos casos finalizan el programa.
    RestartGameFile Proc Near

        ;1. Preguntar confirmacion al usuario
        Lea si, MsgConfirmarReinicio
        Call Print

        ;2. Leer un caracter del teclado con eco en pantalla (devuelve en AL)
        Mov ah, 01h
        Int 21h

        ;Convertir a minuscula para aceptar 's', 'S', 'y', 'Y'
        Or al, 20h
        Cmp al, 's'
        Je RGF_ProcederReinicio
        Cmp al, 'y'
        Je RGF_ProcederReinicio

        ;--- Caso 'n' o cualquier otra tecla: Cancelar ---
        Lea si, MsgNoReinicio
        Call Print
        Jmp EndProgram

        ;--- Caso confirmacion afirmativa: Reiniciar archivo ---
        RGF_ProcederReinicio:
        Lea si, MsgSiReinicio
        Call Print

        ;3. Crear o sobrescribir Quantik.txt (modo escritura)
        Mov ah, 3Ch
        Xor cx, cx                      ;Atributo de archivo normal (00h)
        Lea dx, FileName
        Int 21h
        Jnc RGF_ArchivoCreado
            ;Si hubo error creando el archivo, ax trae el codigo de error de DOS
            Call Error
            Jmp EndProgram

        RGF_ArchivoCreado:
        Mov Handle, ax                  ;Guardamos el handle devuelto

        ;4. Escribir la cuadricula de puntos (longitud exacta)
        Mov ah, 40h
        Mov bx, Handle
        Mov cx, TableroInicialLen
        Lea dx, TableroInicial
        Int 21h
        Jnc RGF_CerrarArchivo
            Call Error
            Jmp EndProgram

        ;5. Cerrar el archivo
        RGF_CerrarArchivo:
        Mov ah, 3Eh
        Mov bx, Handle
        Int 21h

        Jmp EndProgram
    RestartGameFile EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;GetMatrix
    ;Input:
    ;   FileName <- Nombre del archivo ("Quantik.txt", 0)
    ;Output:
    ;   MatrixBoard <- Arreglo de 16 bytes con el tablero validado
    ;   Valida que hayan exactamente 4 filas de 4 caracteres validos (., E, e, C, c, V, v, D, d)
    ;   Valida los saltos de linea (0Ah, 0Dh) y que no hayan filas de mas ni de menos.
    GetMatrix Proc Near
        Push ax
        Push bx
        Push cx
        Push dx
        Push di
        Push si

        ;-----------------------------------------------------------------
        ; 1. ABRIR EL ARCHIVO EN MODO SOLO LECTURA
        ;-----------------------------------------------------------------
        Lea dx, FileName
        Mov ah, 3Dh
        Mov al, 00h                     ;Modo solo lectura
        Int 21h
        Jnc GM_ArchivoAbierto
            ;Si hubo error al abrir (ej. archivo no existe), Error maneja 02h
            Call Error
            Jmp EndProgram

        GM_ArchivoAbierto:
        Mov Handle, ax                  ;Guardar handle
        Xor di, di                      ;di = indice en MatrixBoard (0..15)

        ;-----------------------------------------------------------------
        ; 2. LEER Y VALIDAR LAS 4 FILAS
        ;-----------------------------------------------------------------
        Xor ch, ch                      ;ch = contador de filas (0..3)
        GM_LoopFila:
            Mov cl, 4                   ;cl = contador de 4 caracteres por fila

            ;--- Leer las 4 casillas de la fila actual ---
            GM_LoopColumna:
                Call GM_LeerByte        ;Guarda el caracter en Buffy
                Cmp ax, 0               ;ax = 0 significa fin inesperado del archivo (EOF)
                    Je GM_TrampolinEst

                ;Validar si el caracter leido en Buffy es legal
                Mov al, Buffy

                ;Es casilla vacia '.'?
                Cmp al, '.'
                Je GM_CaracterValido

                ;Es pieza valida? (E, e, C, c, V, v, D, d)
                Mov bl, al
                Or bl, 20h              ;Convertir temporalmente a minuscula
                Cmp bl, 'e'             ;Esfera
                Je GM_CaracterValido
                Cmp bl, 'c'             ;Cubo
                Je GM_CaracterValido
                Cmp bl, 'v'             ;Cono
                Je GM_CaracterValido
                Cmp bl, 'd'             ;Cilindro
                Je GM_CaracterValido

                    ;Si no fue '.' ni una pieza valida
                    Jmp GM_ErrorCaracter

            GM_CaracterValido:
                ;Guardar el caracter original en MatrixBoard (mantiene mayuscula/minuscula)
                Mov MatrixBoard[di], al
                Inc di
                Dec cl
                Jnz GM_LoopColumna

                ;--- Validar fin de la fila actual ---
                    Cmp ch, 3                   ;Es la ultima fila (fila 3)?
                    Je GM_ValidarFinUltimaFila

                ;Filas 0, 1 y 2 DEBEN terminar en cambio de linea (0Ah y 0Dh)
                Call GM_LeerByte
                Cmp ax, 0
                Je GM_TrampolinEst

                Mov al, Buffy
                Cmp al, 0Ah
                Je GM_PrimerNL_Ok
                Cmp al, 0Dh
                Je GM_PrimerNL_Ok
                Jmp GM_TrampolinEst

                GM_PrimerNL_Ok:
                    Call GM_LeerByte
                    Cmp ax, 0
                    Je GM_TrampolinEst
                    Mov al, Buffy
                    Cmp al, 0Ah
                    Je GM_SegundoNL_Ok
                    Cmp al, 0Dh
                    Je GM_SegundoNL_Ok
                    Jmp GM_TrampolinEst

                GM_SegundoNL_Ok:
                    Inc ch                      ;Siguiente fila
                    Cmp ch, 4
                    Jb GM_LoopFila
                    Jmp GM_ValidarFinUltimaFila

                GM_TrampolinEst:
                    Jmp GM_ErrorEstructura

        ;-----------------------------------------------------------------
        ; 3. VALIDAR EL FINAL DE LA ULTIMA FILA (Fila 3)
        ;    (Puede terminar en EOF, 00h, o cambio de linea)
        ;-----------------------------------------------------------------
        GM_ValidarFinUltimaFila:
            Call GM_LeerByte
            Cmp ax, 0                   ;Termino exactamente al final de la fila 4 (EOF)
            Je GM_CerrarYSalir
            Mov al, Buffy
            Cmp al, 00h                 ;Termino en 00h
            Je GM_VerificarNoMasDatos
            Cmp al, 0Ah                 ;Termino en cambio de linea
            Je GM_SaltarPosibleSegundoNL
            Cmp al, 0Dh
            Je GM_SaltarPosibleSegundoNL
                ;Cualquier otro caracter despues de los 4 elementos de la fila 4 es error
                Jmp GM_ErrorEstructura

        GM_SaltarPosibleSegundoNL:
            Call GM_LeerByte
            Cmp ax, 0
            Je GM_CerrarYSalir
            Mov al, Buffy
            Cmp al, 0Ah
            Je GM_VerificarNoMasDatos
            Cmp al, 0Dh
            Je GM_VerificarNoMasDatos
            Cmp al, 00h
            Je GM_CerrarYSalir
                Jmp GM_ErrorEstructura

        ;Asegurarse de que no hayan mas datos en el archivo (mas de 4 filas)
        GM_VerificarNoMasDatos:
            Call GM_LeerByte
            Cmp ax, 0
            Je GM_CerrarYSalir

            Cmp Byte Ptr Buffy, 00h
            Je GM_CerrarYSalir
                ;Si aun hay caracteres distintos de nulo en el archivo
                Jmp GM_ErrorEstructura

        ;-----------------------------------------------------------------
        ; CIERRE EXITOSO
        ;-----------------------------------------------------------------
        GM_CerrarYSalir:
            Mov ah, 3Eh
            Mov bx, Handle
            Int 21h
            Pop si
            Pop di
            Pop dx
            Pop cx
            Pop bx
            Pop ax
            Ret

        ;-----------------------------------------------------------------
        ; MANEJO DE ERRORES
        ;-----------------------------------------------------------------
        GM_ErrorCaracter:
            Mov ah, 3Eh                 ;Cerrar archivo antes de abortar
            Mov bx, Handle
            Int 21h

            Mov ax, 17                  ;Error 17: Caracter no permitido
            Call Error
            Jmp EndProgram
        GM_ErrorEstructura:
            Mov ah, 3Eh                 ;Cerrar archivo antes de abortar
            Mov bx, Handle
            Int 21h

            Mov ax, 18                  ;Error 18: Estructura invalida
            Call Error
            Jmp EndProgram
    GetMatrix EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;GM_LeerByte (Auxiliar interna de GetMatrix)
    ;Output:
    ;   AX <- 1 si leyo byte, 0 si llego al fin del archivo (EOF)
    ;   Buffy <- Caracter leido
    ;   Si ocurre error de lectura de DOS, dispara Error y termina
    GM_LeerByte Proc Near
        Push cx
        Push dx

        Mov ah, 3Fh
        Mov bx, Handle
        Mov cx, 1
        Lea dx, Buffy
        Int 21h
        Jc GMLB_Error

        Pop dx
        Pop cx
        Ret

        GMLB_Error:
        Pop dx
        Pop cx
        Call Error
        Jmp EndProgram
    GM_LeerByte EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;WriteMatrix
    ;Input:
    ;   MatrixBoard <- Arreglo de 16 casillas en memoria
    ;   FileName    <- Nombre del archivo ("Quantik.txt", 0)
    ;Output:
    ;   Sobrescribe Quantik.txt con las 4 filas de 4 casillas mas salto de linea
    WriteMatrix Proc Near
        Push ax
        Push bx
        Push cx
        Push dx
        Push si

        ;1. Crear o truncar Quantik.txt (modo escritura)
        Mov ah, 3Ch
        Xor cx, cx                      ;Atributos normales (00h)
        Lea dx, FileName
        Int 21h
        Jnc WM_ArchivoAbierto
            Call Error
            Jmp EndProgram

        WM_ArchivoAbierto:
        Mov Handle, ax

        ;2. Escribir las 4 filas de 4 caracteres con su salto de linea (0Dh, 0Ah)
        Xor si, si                      ;si = indice en MatrixBoard (0, 4, 8, 12)

        WM_LoopFila:
            ;Escribir los 4 caracteres de la fila actual
            Mov ah, 40h
            Mov bx, Handle
            Mov cx, 4
            Lea dx, MatrixBoard[si]
            Int 21h
            Jc WM_ErrorEscritura

            ;Escribir el salto de linea (0Dh, 0Ah) en las filas 0, 1 y 2 (si < 12)
            Cmp si, 12
            Jae WM_SaltarNLFinal

            Mov ah, 40h
            Mov bx, Handle
            Mov cx, 2
            Lea dx, BuffyNL
            Int 21h
            Jc WM_ErrorEscritura

            WM_SaltarNLFinal:
            Add si, 4
            Cmp si, 16
            Jb WM_LoopFila

        ;3. Cerrar el archivo
        Mov ah, 3Eh
        Mov bx, Handle
        Int 21h

        Pop si
        Pop dx
        Pop cx
        Pop bx
        Pop ax
        Ret

        ;--- Manejo de error al escribir ---
        WM_ErrorEscritura:
            Mov ah, 3Eh                 ;Cerrar archivo antes de abortar
            Mov bx, Handle
            Int 21h
            Call Error
            Jmp EndProgram

    WriteMatrix EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;**Rutinas para leer el input del PSP**
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;GetInput
    ;Input:
    ;   ES:80h <- Longitud del input ingresado en el PSP
    ;   ES:81h <- Texto del input
    ;Output:
    ;   Bifurca segun el comando ingresado ('c', 'i', 'j') o reporta error
    GetInput Proc Near
        Push ax
        Push bx
        Push cx
        Push dx

        ;1. Verificar si hay entrada en el PSP
        Cmp Byte Ptr es:[80h], 0
        Jne GI_HayEntrada

            Lea si, HelpMsg     ;Si no hay entrada, mostrar ayuda y terminar el programa
            Call Print
            Jmp EndProgram

        GI_HayEntrada:
        Mov si, 81h
        Mov cl, Byte Ptr es:[80h]       ;Guardamos el largo en cl para manipularlo

        ;2. Saltar el espacio inicial (20h)
        GI_SaltarEspacio:
            Cmp Byte Ptr es:[si], 20h
            Jne GI_LeerComando
            Inc si
            Dec cl                      ;Descontamos el 20h
            Jmp GI_SaltarEspacio

        GI_LeerComando:
            Mov al, Byte Ptr es:[si]
            Or al, 20h                  ;Convertir a minuscula ('C'->'c', 'J'->'j', 'I'->'i')
            Cmp al, 'c'
            Je GI_ComandoC
            Cmp al, 'i'
            Je GI_ComandoI
            Cmp al, 'j'
            Je GI_ComandoJ

                ;Si no coincide con 'c', 'i' o 'j', disparar Error 10 (Comando invalido)
                Mov ax, 10
                Call Error

        ;--- Manejo de Comando C ---
        GI_ComandoC:
            Cmp cl, 1                   ;El largo restante debe ser exactamente 1
            Je GI_EjecutarC
                Mov ax, 11                  ;Error 11: Cantidad de argumentos invalida
                Call Error
                
            GI_EjecutarC:
            Call RestartGameFile
            Jmp GI_Fin

        ;--- Manejo de Comando I ---
        GI_ComandoI:
            Cmp cl, 1                   ;El largo restante debe ser exactamente 1
            Je GI_EjecutarI
                Mov ax, 11                  ;Error 11: Cantidad de argumentos invalida
                Call Error

            GI_EjecutarI:
            Mov isAIPlay, 1 
            Jmp GI_Fin

        ;--- Manejo de Comando J ---
        GI_ComandoJ:
            ;ProcessPlayerPlay se encargara de validar el resto de parametros
            Mov isAIPlay, 0
            Call ProcessPlayerPlay
            Jmp GI_Fin

        GI_Fin:
        Pop dx
        Pop cx
        Pop bx
        Pop ax
        Ret
    GetInput EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ProcessPlayerPlay
    ;Input:
    ;   ES:SI <- Apunta al caracter 'j'/'J' en el PSP
    ;Output:
    ;   PlayerColor <- 'B' o 'N'
    ;   PlayerShape <- 'C', 'D', 'E' o 'V'
    ;   PlayerCell  <- Word: High byte = Col (0..3), Low byte = Row (0..3)
    ;   Reporta error mediante Error y termina si hay fallos de sintaxis o formato.
    ProcessPlayerPlay Proc Near
        Push ax
        Push bx
        Push dx

        ;-----------------------------------------------------------------
        ; 1. OBTENER Y VALIDAR EL COLOR (B / N)
        ;-----------------------------------------------------------------
        ;Avanzamos despues de la 'j' saltando espacios
        PPP_BuscarColor:
            Inc si
            Cmp Byte Ptr es:[si], 20h
            Je PPP_BuscarColor
            Cmp Byte Ptr es:[si], 09h
            Je PPP_BuscarColor

        ;Verificar que no haya terminado el input
        Cmp Byte Ptr es:[si], 0Dh
        Je PPP_TrampolinSintaxis

        Mov al, Byte Ptr es:[si]
        Or al, 20h                      ;Convertir a minuscula para comparar

        Cmp al, 'b'
        Je PPP_ColorBlanco
        Cmp al, 'n'
        Je PPP_ColorNegro

            ;Si no es 'b' ni 'n', color invalido
            Mov ax, 12
            Call Error
            Jmp EndProgram

        PPP_ColorBlanco:
            Mov PlayerColor, 'B'
            Jmp PPP_FinColor

        PPP_ColorNegro:
            Mov PlayerColor, 'N'

        PPP_FinColor:

        ;-----------------------------------------------------------------
        ; 2. OBTENER Y VALIDAR LA FIGURA (C / D / E / V)
        ;-----------------------------------------------------------------
        ;Avanzamos despues del color saltando espacios
        PPP_BuscarFigura:
            Inc si
            Cmp Byte Ptr es:[si], 20h
            Je PPP_BuscarFigura
            Cmp Byte Ptr es:[si], 09h
            Je PPP_BuscarFigura

        Cmp Byte Ptr es:[si], 0Dh
        Je PPP_TrampolinSintaxis

        Mov al, Byte Ptr es:[si]
        Or al, 20h                      ;A minuscula para comparar

        Cmp al, 'c'                     ;Cubo
        Je PPP_FiguraC
        Cmp al, 'd'                     ;Cilindro
        Je PPP_FiguraD
        Cmp al, 'e'                     ;Esfera
        Je PPP_FiguraE
        Cmp al, 'v'                     ;Cono
        Je PPP_FiguraV

            ;Si no coincide con ninguna figura valida
            Mov ax, 13
            Call Error
            Jmp EndProgram

        PPP_FiguraC:
            Mov PlayerShape, 'C'
            Jmp PPP_FinFigura
        PPP_FiguraD:
            Mov PlayerShape, 'D'
            Jmp PPP_FinFigura
        PPP_FiguraE:
            Mov PlayerShape, 'E'
            Jmp PPP_FinFigura
        PPP_FiguraV:
            Mov PlayerShape, 'V'
            Jmp PPP_FinFigura

        PPP_TrampolinSintaxis:
            Jmp PPP_ErrorSintaxis

        PPP_FinFigura:

        ;-----------------------------------------------------------------
        ; 3. OBTENER Y VALIDAR LA CASILLA (Columna A..D, Fila 0..3)
        ;-----------------------------------------------------------------
        ;Avanzamos despues de la figura saltando espacios
        PPP_BuscarCasilla:
            Inc si
            Cmp Byte Ptr es:[si], 20h
            Je PPP_BuscarCasilla
            Cmp Byte Ptr es:[si], 09h
            Je PPP_BuscarCasilla

        Cmp Byte Ptr es:[si], 0Dh
        Je PPP_ErrorSintaxis

        ;--- Validar Columna (Letra) ---
        Mov al, Byte Ptr es:[si]
        Or al, 20h                      ;A minuscula ('a'..'d')

        Cmp al, 'a'
        Jb PPP_ErrorColumna
        Cmp al, 'd'
        Ja PPP_ErrorColumna

        Sub al, 'a'                     ;'a'->0, 'b'->1, 'c'->2, 'd'->3
        Mov ah, al                      ;Guardamos la columna en AH (High byte)

        ;--- Validar Fila (Digito inmediatamente siguiente) ---
        Inc si
        Cmp Byte Ptr es:[si], 0Dh
        Je PPP_ErrorSintaxis

        Mov al, Byte Ptr es:[si]
        Cmp al, '0'
        Jb PPP_ErrorFila
        Cmp al, '3'
        Ja PPP_ErrorFila

        Sub al, '0'                     ;'0'->0, '1'->1, '2'->2, '3'->3 (Low byte en AL)

        ;Guardar en PlayerCell (Word: AH = Columna, AL = Fila)
        Mov PlayerCell, ax

        ;-----------------------------------------------------------------
        ; 4. VERIFICAR QUE NO HAYA CARACTERES INESPERADOS AL FINAL
        ;-----------------------------------------------------------------
        PPP_EspaciosFinales:
            Inc si
            Cmp Byte Ptr es:[si], 20h
            Je PPP_EspaciosFinales
            Cmp Byte Ptr es:[si], 09h
            Je PPP_EspaciosFinales

        ;Al terminar de saltar espacios solo debe quedar el retorno de carro (0Dh) o nulo
        Cmp Byte Ptr es:[si], 0Dh
        Je PPP_Exito
        Cmp Byte Ptr es:[si], 00h
        Je PPP_Exito

            ;Si hay cualquier otro caracter despues de la casilla
            Jmp PPP_ErrorSintaxis

        ;-----------------------------------------------------------------
        ; Manejo de Errores y Salida
        ;-----------------------------------------------------------------
        PPP_ErrorColumna:
            Mov ax, 14
            Call Error
            Jmp EndProgram

        PPP_ErrorFila:
            Mov ax, 15
            Call Error
            Jmp EndProgram

        PPP_ErrorSintaxis:
            Mov ax, 16
            Call Error
            Jmp EndProgram

        PPP_Exito:
        Pop dx
        Pop bx
        Pop ax
        Ret
    ProcessPlayerPlay EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;**Rutinas para valorar el tablero**
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;AnalyzeBoardGeneral
    ;Input:
    ;   MatrixBoard <- Tablero de 16 casillas cargado en memoria
    ;Output:
    ;   WhiteE..WhiteD, BlackE..BlackD <- Cantidad de piezas restantes en mano
    ;   TotalWhite, TotalBlack        <- Cantidad de piezas colocadas
    ;   WhoseTurn                     <- 'w' si turno de Blancas, 'b' si turno de Negras
    ;   Valida que ningun tipo exceda las 2 piezas y que no haya desbalance de turnos
    AnalyzeBoardGeneral Proc Near
        Push ax
        Push bx
        Push cx
        Push di

        ;-----------------------------------------------------------------
        ; 1. REINICIALIZAR VARIABLES DE INVENTARIO Y CONTEOS
        ;-----------------------------------------------------------------
        Mov WhiteE, 2
        Mov WhiteC, 2
        Mov WhiteV, 2
        Mov WhiteD, 2

        Mov BlackE, 2
        Mov BlackC, 2
        Mov BlackV, 2
        Mov BlackD, 2

        Mov TotalWhite, 0
        Mov TotalBlack, 0

        ;-----------------------------------------------------------------
        ; 2. RECORRER LAS 16 CASILLAS DE MATRIXBOARD
        ;-----------------------------------------------------------------
        Xor di, di                      ;di = indice de 0 a 15
        Mov cx, 16

        ABG_LoopTablero:
            Mov al, MatrixBoard[di]

            Cmp al, '.'                 ;Casilla vacia: nada que restar
            Je ABG_SiguienteCasilla

            ;--- Identificar Piezas Blancas ---
            Cmp al, 'E'
            Jne ABG_CheckC
            Lea bx, WhiteE
            Jmp ABG_RestaBlanca

        ABG_CheckC:
            Cmp al, 'C'
            Jne ABG_CheckV
            Lea bx, WhiteC
            Jmp ABG_RestaBlanca

        ABG_CheckV:
            Cmp al, 'V'
            Jne ABG_CheckD
            Lea bx, WhiteV
            Jmp ABG_RestaBlanca

        ABG_CheckD:
            Cmp al, 'D'
            Jne ABG_Check_e
            Lea bx, WhiteD
            Jmp ABG_RestaBlanca

            ;--- Identificar Piezas Negras ---
        ABG_Check_e:
            Cmp al, 'e'
            Jne ABG_Check_c
            Lea bx, BlackE
            Jmp ABG_RestaNegra

        ABG_Check_c:
            Cmp al, 'c'
            Jne ABG_Check_v
            Lea bx, BlackC
            Jmp ABG_RestaNegra

        ABG_Check_v:
            Cmp al, 'v'
            Jne ABG_Check_d
            Lea bx, BlackV
            Jmp ABG_RestaNegra

        ABG_Check_d:
            Cmp al, 'd'
            Jne ABG_SiguienteCasilla
            Lea bx, BlackD

        ABG_RestaNegra:
            Inc TotalBlack
            Jmp ABG_AplicarResta

        ABG_RestaBlanca:
            Inc TotalWhite

        ABG_AplicarResta:
            Cmp Byte Ptr [bx], 0
            Je ABG_TrampolinErrorPieza   ;Si ya era 0, hay mas de 2 piezas
            Dec Byte Ptr [bx]
            Jmp ABG_SiguienteCasilla

        ABG_TrampolinErrorPieza:
            Jmp ABG_ErrorPiezaAnomala    ;Jmp de 16 bits sin limite de distancia

        ABG_SiguienteCasilla:
            Inc di
            Dec cx
            Jz ABG_FinLoopTablero        ;Si cx llego a 0, termina el loop
            Jmp ABG_LoopTablero          ;Jmp evita el "relative jump out of range"

        ;-----------------------------------------------------------------
        ; 3. VALIDAR BALANCE DE TURNOS
        ;-----------------------------------------------------------------
        ABG_FinLoopTablero:
            Mov al, TotalBlack
            Cmp al, TotalWhite
            Ja ABG_ErrorDesbalance       ;Negras nunca pueden tener mas que Blancas

            Mov al, TotalWhite
            Sub al, TotalBlack

            Cmp al, 0
            Je ABG_TurnoBlancas          ;Diferencia 0 (par) -> Blancas ('w')
            Cmp al, 1
            Je ABG_TurnoNegras           ;Diferencia 1 (impar) -> Negras ('b')
            Jmp ABG_ErrorDesbalance      ;Diferencia >= 2 -> Desbalance anomalo

        ABG_TurnoBlancas:
            Mov WhoseTurn, 'w'
            Jmp ABG_Exito

        ABG_TurnoNegras:
            Mov WhoseTurn, 'b'
            Jmp ABG_Exito

        ;-----------------------------------------------------------------
        ; MANEJO DE ERRORES
        ;-----------------------------------------------------------------
        ABG_ErrorPiezaAnomala:
            Mov ax, 19
            Call Error
            Jmp EndProgram

        ABG_ErrorDesbalance:
            Mov ax, 20
            Call Error
            Jmp EndProgram

        ABG_Exito:
        Pop di
        Pop cx
        Pop bx
        Pop ax
        Ret
    AnalyzeBoardGeneral EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ObtainBoardAreas
    ;Input:
    ;   MatrixBoard <- Tablero de 16 casillas cargado en memoria
    ;Output:
    ;   Row0..Row3           <- Filas de arriba a abajo
    ;   Column0..Column3     <- Columnas de izquierda a derecha
    ;   Quadrant0..Quadrant3 <- Cuadrantes (Izq-Arr, Der-Arr, Izq-Abj, Der-Abj)
    ObtainBoardAreas Proc Near
        Push ax

        ;-----------------------------------------------------------------
        ; 1. EXTRAER FILAS (MatrixBoard ya esta ordenado por filas)
        ;-----------------------------------------------------------------
        ;--- Fila 0 (indices 0..3) ---
        Mov ax, Word Ptr MatrixBoard[0]
        Mov Word Ptr Row0[0], ax
        Mov ax, Word Ptr MatrixBoard[2]
        Mov Word Ptr Row0[2], ax

        ;--- Fila 1 (indices 4..7) ---
        Mov ax, Word Ptr MatrixBoard[4]
        Mov Word Ptr Row1[0], ax
        Mov ax, Word Ptr MatrixBoard[6]
        Mov Word Ptr Row1[2], ax

        ;--- Fila 2 (indices 8..11) ---
        Mov ax, Word Ptr MatrixBoard[8]
        Mov Word Ptr Row2[0], ax
        Mov ax, Word Ptr MatrixBoard[10]
        Mov Word Ptr Row2[2], ax

        ;--- Fila 3 (indices 12..15) ---
        Mov ax, Word Ptr MatrixBoard[12]
        Mov Word Ptr Row3[0], ax
        Mov ax, Word Ptr MatrixBoard[14]
        Mov Word Ptr Row3[2], ax

        ;-----------------------------------------------------------------
        ; 2. EXTRAER COLUMNAS (Indices: Col + 0, Col + 4, Col + 8, Col + 12)
        ;-----------------------------------------------------------------
        ;--- Columna 0 (A) ---
        Mov al, MatrixBoard[0]
        Mov Column0[0], al
        Mov al, MatrixBoard[4]
        Mov Column0[1], al
        Mov al, MatrixBoard[8]
        Mov Column0[2], al
        Mov al, MatrixBoard[12]
        Mov Column0[3], al

        ;--- Columna 1 (B) ---
        Mov al, MatrixBoard[1]
        Mov Column1[0], al
        Mov al, MatrixBoard[5]
        Mov Column1[1], al
        Mov al, MatrixBoard[9]
        Mov Column1[2], al
        Mov al, MatrixBoard[13]
        Mov Column1[3], al

        ;--- Columna 2 (C) ---
        Mov al, MatrixBoard[2]
        Mov Column2[0], al
        Mov al, MatrixBoard[6]
        Mov Column2[1], al
        Mov al, MatrixBoard[10]
        Mov Column2[2], al
        Mov al, MatrixBoard[14]
        Mov Column2[3], al

        ;--- Columna 3 (D) ---
        Mov al, MatrixBoard[3]
        Mov Column3[0], al
        Mov al, MatrixBoard[7]
        Mov Column3[1], al
        Mov al, MatrixBoard[11]
        Mov Column3[2], al
        Mov al, MatrixBoard[15]
        Mov Column3[3], al

        ;-----------------------------------------------------------------
        ; 3. EXTRAER CUADRANTES 2x2
        ;-----------------------------------------------------------------
        ;--- Cuadrante 0: Izquierda Arriba (A0, B0, A1, B1 -> 0, 1, 4, 5) ---
        Mov al, MatrixBoard[0]
        Mov Quadrant0[0], al
        Mov al, MatrixBoard[1]
        Mov Quadrant0[1], al
        Mov al, MatrixBoard[4]
        Mov Quadrant0[2], al
        Mov al, MatrixBoard[5]
        Mov Quadrant0[3], al

        ;--- Cuadrante 1: Derecha Arriba (C0, D0, C1, D1 -> 2, 3, 6, 7) ---
        Mov al, MatrixBoard[2]
        Mov Quadrant1[0], al
        Mov al, MatrixBoard[3]
        Mov Quadrant1[1], al
        Mov al, MatrixBoard[6]
        Mov Quadrant1[2], al
        Mov al, MatrixBoard[7]
        Mov Quadrant1[3], al

        ;--- Cuadrante 2: Izquierda Abajo (A2, B2, A3, B3 -> 8, 9, 12, 13) ---
        Mov al, MatrixBoard[8]
        Mov Quadrant2[0], al
        Mov al, MatrixBoard[9]
        Mov Quadrant2[1], al
        Mov al, MatrixBoard[12]
        Mov Quadrant2[2], al
        Mov al, MatrixBoard[13]
        Mov Quadrant2[3], al

        ;--- Cuadrante 3: Derecha Abajo (C2, D2, C3, D3 -> 10, 11, 14, 15) ---
        Mov al, MatrixBoard[10]
        Mov Quadrant3[0], al
        Mov al, MatrixBoard[11]
        Mov Quadrant3[1], al
        Mov al, MatrixBoard[14]
        Mov Quadrant3[2], al
        Mov al, MatrixBoard[15]
        Mov Quadrant3[3], al

        Pop ax
        Ret
    ObtainBoardAreas EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;PGC_TieneJugadasValidas (Auxiliar de PreGameCheck)
    ;Output:
    ;   CF = 1 si el jugador en turno (WhoseTurn) tiene al menos 1 jugada legal
    ;   CF = 0 si no tiene jugadas validas posibles en todo el tablero
    PGC_TieneJugadasValidas Proc Near
        Push ax
        Push bx
        Push cx
        Push di
        Push si

        Xor di, di                      ;di = casilla en MatrixBoard (0..15)

        PGC_TJV_LoopCasilla:
            Cmp MatrixBoard[di], '.'    ;Solo casillas vacias son candidatas
            Jne PGC_TJV_SiguienteCasilla

            ;Probar las figuras que le quedan en mano al jugador en turno
            Cmp WhoseTurn, 'w'
            Je PGC_TJV_ProbarBlancas

            ;--- Probar figuras negras disponibles (busca si hay pieza blanca rival en lineas) ---
            Cmp BlackE, 0
            Jle PGC_TJV_N_C
            Mov ah, 'E'
            Call PGC_TJV_EsValido
            Jc PGC_TJV_SiHayJugada

        PGC_TJV_N_C:
            Cmp BlackC, 0
            Jle PGC_TJV_N_V
            Mov ah, 'C'
            Call PGC_TJV_EsValido
            Jc PGC_TJV_SiHayJugada

        PGC_TJV_N_V:
            Cmp BlackV, 0
            Jle PGC_TJV_N_D
            Mov ah, 'V'
            Call PGC_TJV_EsValido
            Jc PGC_TJV_SiHayJugada

        PGC_TJV_N_D:
            Cmp BlackD, 0
            Jle PGC_TJV_SiguienteCasilla
            Mov ah, 'D'
            Call PGC_TJV_EsValido
            Jc PGC_TJV_SiHayJugada
            Jmp PGC_TJV_SiguienteCasilla

            ;--- Probar figuras blancas disponibles (busca si hay pieza negra rival en lineas) ---
        PGC_TJV_ProbarBlancas:
            Cmp WhiteE, 0
            Jle PGC_TJV_W_C
            Mov ah, 'e'
            Call PGC_TJV_EsValido
            Jc PGC_TJV_SiHayJugada

        PGC_TJV_W_C:
            Cmp WhiteC, 0
            Jle PGC_TJV_W_V
            Mov ah, 'c'
            Call PGC_TJV_EsValido
            Jc PGC_TJV_SiHayJugada

        PGC_TJV_W_V:
            Cmp WhiteV, 0
            Jle PGC_TJV_W_D
            Mov ah, 'v'
            Call PGC_TJV_EsValido
            Jc PGC_TJV_SiHayJugada

        PGC_TJV_W_D:
            Cmp WhiteD, 0
            Jle PGC_TJV_SiguienteCasilla
            Mov ah, 'd'
            Call PGC_TJV_EsValido
            Jc PGC_TJV_SiHayJugada

        PGC_TJV_SiguienteCasilla:
            Inc di
            Cmp di, 16
            Jae PGC_TJV_FinLoopCasilla
            Jmp PGC_TJV_LoopCasilla     ;Jmp para evitar error de salto fuera de rango

        PGC_TJV_FinLoopCasilla:
            Clc                         ;CF = 0 (No hay jugadas validas)
            Jmp PGC_TJV_Fin

        PGC_TJV_SiHayJugada:
            Stc                         ;CF = 1 (Si hay al menos una jugada valida)

        PGC_TJV_Fin:
            Pop si
            Pop di
            Pop cx
            Pop bx
            Pop ax
            Ret
    PGC_TieneJugadasValidas EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;PGC_TJV_EsValido
    ;Input:
    ;   DI <- Casilla destino (0..15)
    ;   AH <- Pieza rival a buscar ('E','C','V','D' o 'e','c','v','d')
    ;Output:
    ;   CF = 1 si la jugada es legal (no existe la pieza rival en fila, col ni cuadrante)
    ;   CF = 0 si es ilegal (la pieza rival ya esta presente)
    PGC_TJV_EsValido Proc Near
        Push bx
        Push cx
        Push si

        ;1. Revisar Fila = di / 4
        Mov bx, di
        Shr bx, 2                       ;bx = Fila (0..3)
        Shl bx, 1                       ;bx * 2 (para offset en words)
        Mov si, ds:[TablaAreas + bx]

        Mov cx, 4
        PGC_EV_LoopFila:
            Cmp Byte Ptr ds:[si], ah
            Je PGC_EV_Invalido
            Inc si
            Loop PGC_EV_LoopFila

        ;2. Revisar Columna = di % 4
        Mov bx, di
        And bx, 3                       ;bx = Columna (0..3)
        Add bx, 4                       ;Columnas empiezan en indice 4 de TablaAreas
        Shl bx, 1
        Mov si, ds:[TablaAreas + bx]

        Mov cx, 4
        PGC_EV_LoopCol:
            Cmp Byte Ptr ds:[si], ah
            Je PGC_EV_Invalido
            Inc si
            Loop PGC_EV_LoopCol

        ;3. Revisar Cuadrante = (Fila / 2) * 2 + (Col / 2)
        Mov bx, di
        Shr bx, 2                       ;Fila
        Shr bx, 1                       ;Fila / 2
        Shl bx, 1                       ;(Fila / 2) * 2

        Mov cx, di
        And cx, 3                       ;Col
        Shr cx, 1                       ;Col / 2
        Add bx, cx                      ;Cuadrante (0..3)
        Add bx, 8                       ;Cuadrantes empiezan en indice 8 de TablaAreas
        Shl bx, 1
        Mov si, ds:[TablaAreas + bx]

        Mov cx, 4
        PGC_EV_LoopCuad:
            Cmp Byte Ptr ds:[si], ah
            Je PGC_EV_Invalido
            Inc si
            Loop PGC_EV_LoopCuad

        ;No se encontro la pieza adversaria en ninguna de las 3 lineas:
        Stc                             ;CF = 1 (Legal)
        Jmp PGC_EV_Fin

        PGC_EV_Invalido:
        Clc                             ;CF = 0 (Ilegal)

        PGC_EV_Fin:
        Pop si
        Pop cx
        Pop bx
        Ret
    PGC_TJV_EsValido EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ValidatePlayerMove
    ;Input:
    ;   PlayerColor <- 'B' (Blancas) o 'N' (Negras)
    ;   PlayerShape <- 'C', 'D', 'E' o 'V'
    ;   PlayerCell  <- Word: High byte = Columna (0..3), Low byte = Fila (0..3)
    ;   WhoseTurn   <- 'w' (Blancas) o 'b' (Negras)
    ;Output:
    ;   LinearPos   <- Indice lineal en MatrixBoard (0..15)
    ;   Si pasa las 4 validaciones: Ret limpio
    ;   Si falla alguna: Reporta error y termina el programa sin tocar archivos
    ValidatePlayerMove Proc Near
        Push ax
        Push bx
        Push cx
        Push dx
        Push si

        ;-----------------------------------------------------------------
        ; 1. VALIDACION DE TURNO
        ;-----------------------------------------------------------------
        Cmp WhoseTurn, 'w'
        Je VPM_TurnoEsBlancas

        ;Si WhoseTurn == 'b', le toca a Negras ('N')
        Cmp PlayerColor, 'N'
        Je VPM_TurnoCorrecto
            ;Blancas intentan jugar cuando toca Negras -> Error 25
            Mov ax, 25
            Call Error

        VPM_TurnoEsBlancas:
        Cmp PlayerColor, 'B'
        Je VPM_TurnoCorrecto
            ;Negras intentan jugar cuando toca Blancas -> Error 26
            Mov ax, 26
            Call Error

        VPM_TurnoCorrecto:

        ;-----------------------------------------------------------------
        ; 2. CALCULAR POSICION LINEAL Y VALIDAR CASILLA DESOCUPADA
        ;-----------------------------------------------------------------
        Mov al, Byte Ptr PlayerCell     ;AL = Fila (0..3)
        Mov ah, Byte Ptr PlayerCell+1   ;AH = Columna (0..3)

        Mov bl, al
        Shl bl, 2                       ;Fila * 4
        Add bl, ah                      ;Posicion = Fila * 4 + Col (0..15)
        Mov LinearPos, bl

        Xor bh, bh
        Cmp MatrixBoard[bx], '.'
        Je VPM_CasillaLibre

            ;Casilla ocupada -> Error 22
            Mov ax, 22
            Call Error

        VPM_CasillaLibre:

        ;-----------------------------------------------------------------
        ; 3. VALIDAR INVENTARIO DISPONIBLE (Quedan piezas en mano?)
        ;-----------------------------------------------------------------
        Cmp PlayerColor, 'B'
        Je VPM_InvBlancas

        ;--- Inventario Negras ---
        Cmp PlayerShape, 'E'
        Jne VPM_InvN_C
        Cmp BlackE, 0
        Jle VPM_TrampolinSinPiezas
        Jmp VPM_InvOk

        VPM_InvN_C:
        Cmp PlayerShape, 'C'
        Jne VPM_InvN_V
        Cmp BlackC, 0
        Jle VPM_TrampolinSinPiezas
        Jmp VPM_InvOk

        VPM_InvN_V:
        Cmp PlayerShape, 'V'
        Jne VPM_InvN_D
        Cmp BlackV, 0
        Jle VPM_TrampolinSinPiezas
        Jmp VPM_InvOk

        VPM_InvN_D:
        Cmp BlackD, 0
        Jle VPM_TrampolinSinPiezas
        Jmp VPM_InvOk

        ;--- Inventario Blancas ---
        VPM_InvBlancas:
        Cmp PlayerShape, 'E'
        Jne VPM_InvW_C
        Cmp WhiteE, 0
        Jle VPM_TrampolinSinPiezas
        Jmp VPM_InvOk

        VPM_InvW_C:
        Cmp PlayerShape, 'C'
        Jne VPM_InvW_V
        Cmp WhiteC, 0
        Jle VPM_TrampolinSinPiezas
        Jmp VPM_InvOk

        VPM_InvW_V:
        Cmp PlayerShape, 'V'
        Jne VPM_InvW_D
        Cmp WhiteV, 0
        Jle VPM_TrampolinSinPiezas
        Jmp VPM_InvOk

        VPM_InvW_D:
        Cmp WhiteD, 0
        Jle VPM_TrampolinSinPiezas
        Jmp VPM_InvOk

        VPM_TrampolinSinPiezas:
        Jmp VPM_ErrorSinPiezas

        VPM_InvOk:
        ;-----------------------------------------------------------------
        ; 4. VALIDAR REGLA DEL ADVERSARIO (Fila, Columna, Cuadrante)
        ;-----------------------------------------------------------------
        ;Determinar la pieza del adversario a buscar
        Mov al, PlayerShape
        Cmp PlayerColor, 'B'
        Jne VPM_RivalEsMayuscula

        ;Si jugador es Blanco, la pieza del rival es minuscula ('e','c','v','d')
        Or al, 20h
        Mov dl, al
        Jmp VPM_ChequearLineas

        VPM_RivalEsMayuscula:
        ;Si jugador es Negro, la pieza del rival es mayuscula ('E','C','V','D')
        Mov dl, al

        VPM_ChequearLineas:
        ;--- 4.1 Revisar Fila ---
        Mov al, Byte Ptr PlayerCell     ;Fila (0..3)
        Xor ah, ah
        Shl ax, 1                       ;Fila * 2 para offset de words
        Mov si, ax
        Mov si, ds:[TablaAreas + si]    ;Offset de la fila actual

        Mov cx, 4
        VPM_LoopFila:
            Cmp Byte Ptr ds:[si], dl
            Je VPM_TrampolinReglaAdversario
            Inc si
            Loop VPM_LoopFila

        ;--- 4.2 Revisar Columna ---
        Mov al, Byte Ptr PlayerCell+1   ;Columna (0..3)
        Xor ah, ah
        Add ax, 4                       ;Columnas empiezan en indice 4 de TablaAreas
        Shl ax, 1
        Mov si, ax
        Mov si, ds:[TablaAreas + si]    ;Offset de la columna actual

        Mov cx, 4
        VPM_LoopCol:
            Cmp Byte Ptr ds:[si], dl
            Je VPM_TrampolinReglaAdversario
            Inc si
            Loop VPM_LoopCol

        ;--- 4.3 Revisar Cuadrante: (Fila / 2) * 2 + (Col / 2) ---
        Mov al, Byte Ptr PlayerCell     ;Fila
        Shr al, 1                       ;Fila / 2
        Shl al, 1                       ;(Fila / 2) * 2
        Mov bl, Byte Ptr PlayerCell+1   ;Col
        Shr bl, 1                       ;Col / 2
        Add al, bl                      ;Cuadrante (0..3)
        Xor ah, ah
        Add ax, 8                       ;Cuadrantes empiezan en indice 8 de TablaAreas
        Shl ax, 1
        Mov si, ax
        Mov si, ds:[TablaAreas + si]    ;Offset del cuadrante actual

        Mov cx, 4
        VPM_LoopCuad:
            Cmp Byte Ptr ds:[si], dl
            Je VPM_TrampolinReglaAdversario
            Inc si
            Loop VPM_LoopCuad

        ;Todas las validaciones superadas con exito
        Pop si
        Pop dx
        Pop cx
        Pop bx
        Pop ax
        Ret

        ;-----------------------------------------------------------------
        ; MANEJO DE ERRORES
        ;-----------------------------------------------------------------
        VPM_ErrorSinPiezas:
            Mov ax, 23                  ;Error 23: No quedan piezas de esa figura
            Call Error

        VPM_TrampolinReglaAdversario:
            Mov ax, 24                  ;Error 24: Regla del adversario violada
            Call Error

    ValidatePlayerMove EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ApplyPlayerMove
    ;Input:
    ;   LinearPos   <- Posicion calculada (0..15)
    ;   PlayerColor <- 'B' o 'N'
    ;   PlayerShape <- 'C', 'D', 'E' o 'V'
    ;Output:
    ;   MatrixBoard modificado con la pieza (Mayuscula para B, Minuscula para N)
    ;   Inventario descontado
    ;   ObtainBoardAreas llamado para refrescar filas, columnas y cuadrantes
    ApplyPlayerMove Proc Near
        Push ax
        Push bx

        ;1. Determinar el caracter exacto (Mayuscula = Blancas, Minuscula = Negras)
        Mov al, PlayerShape
        Cmp PlayerColor, 'B'
        Je APM_EsBlanca
        Or al, 20h                      ;Negras van en minuscula
        Jmp APM_GuardarEnMatriz

        APM_EsBlanca:
        ;Blancas ya estan en mayuscula

        APM_GuardarEnMatriz:
        Mov bl, LinearPos
        Xor bh, bh
        Mov MatrixBoard[bx], al         ;Escribir la pieza en el tablero

        ;2. Descontar del inventario
        Cmp PlayerColor, 'B'
        Je APM_DescBlancas

        ;--- Descontar Negras ---
        Cmp PlayerShape, 'E'
        Jne APM_N_C
        Dec BlackE
        Jmp APM_FinDescuento
        APM_N_C:
        Cmp PlayerShape, 'C'
        Jne APM_N_V
        Dec BlackC
        Jmp APM_FinDescuento
        APM_N_V:
        Cmp PlayerShape, 'V'
        Jne APM_N_D
        Dec BlackV
        Jmp APM_FinDescuento
        APM_N_D:
        Dec BlackD
        Jmp APM_FinDescuento

        ;--- Descontar Blancas ---
        APM_DescBlancas:
        Cmp PlayerShape, 'E'
        Jne APM_W_C
        Dec WhiteE
        Jmp APM_FinDescuento
        APM_W_C:
        Cmp PlayerShape, 'C'
        Jne APM_W_V
        Dec WhiteC
        Jmp APM_FinDescuento
        APM_W_V:
        Cmp PlayerShape, 'V'
        Jne APM_W_D
        Dec WhiteV
        Jmp APM_FinDescuento
        APM_W_D:
        Dec WhiteD

        APM_FinDescuento:
        ;3. Actualizar conteos totales y turno
        Cmp PlayerColor, 'B'
        Jne APM_SumarNegra
        Inc TotalWhite
        Mov WhoseTurn, 'b'              ;Ahora le toca a Negras
        Jmp APM_End
        APM_SumarNegra:
        Inc TotalBlack
        Mov WhoseTurn, 'w'              ;Ahora le toca a Blancas

        APM_End:

        Pop bx
        Pop ax
        Ret
    ApplyPlayerMove EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;CheckGameStatus
    ;Input:
    ;   Row0..Row3, Column0..Column3, Quadrant0..Quadrant3
    ;   WhoseTurn, TotalWhite, TotalBlack
    ;Output:
    ;   - Si hay conflicto ilegal: Dispara Error 21 y sale
    ;   - Si hay victoria: Imprime mensaje de victoria, PrintBoard y sale
    ;   - Si hay empate: Imprime mensaje de empate, PrintBoard y sale
    ;   - Si el juego sigue activo: Ret (continua normalmente)
    CheckGameStatus Proc Near
        Push ax
        Push bx
        Push cx
        Push dx
        Push di
        Push si

        Mov HayGanadorPorLinea, 0

        Mov PrintBoardFlag, 0

        ;-----------------------------------------------------------------
        ; 1. REVISAR LAS 12 AREAS (Conflicto ilegal y 4 figuras distintas)
        ;-----------------------------------------------------------------
        Xor di, di                      ;Indice en TablaAreas (0, 2, .. 22)
        Mov dx, 12                      ;12 areas

        CGS_LoopAreas:
            Mov si, ds:[TablaAreas+di]  ;si apunta al area de 4 bytes
            Xor bl, bl
            Mov cx, 4

            CGS_ScanArea:
                Mov al, Byte Ptr ds:[si]
                Inc si

                Cmp al, 'E'
                Je CGS_SetE
                Cmp al, 'e'
                Je CGS_Set_e
                Cmp al, 'C'
                Je CGS_SetC
                Cmp al, 'c'
                Je CGS_Set_c
                Cmp al, 'V'
                Je CGS_SetV
                Cmp al, 'v'
                Je CGS_Set_v
                Cmp al, 'D'
                Je CGS_SetD
                Cmp al, 'd'
                Je CGS_Set_d
                Jmp CGS_NextChar

                CGS_SetE:   Or bl, 01h
                            Jmp CGS_NextChar
                CGS_Set_e:  Or bl, 02h
                            Jmp CGS_NextChar
                CGS_SetC:   Or bl, 04h
                            Jmp CGS_NextChar
                CGS_Set_c:  Or bl, 08h
                            Jmp CGS_NextChar
                CGS_SetV:   Or bl, 10h
                            Jmp CGS_NextChar
                CGS_Set_v:  Or bl, 20h
                            Jmp CGS_NextChar
                CGS_SetD:   Or bl, 40h
                            Jmp CGS_NextChar
                CGS_Set_d:  Or bl, 80h

                CGS_NextChar:
                    Dec cx
                    Jnz CGS_ScanArea

            ;--- Validar conflicto de adversario ---
            Mov al, bl
            And al, 03h
            Cmp al, 03h
            Je CGS_TrampolinErrorIlegal
            Mov al, bl
            And al, 0Ch
            Cmp al, 0Ch
            Je CGS_TrampolinErrorIlegal
            Mov al, bl
            And al, 30h
            Cmp al, 30h
            Je CGS_TrampolinErrorIlegal
            Mov al, bl
            And al, 0C0h
            Cmp al, 0C0h
            Je CGS_TrampolinErrorIlegal

            ;--- Verificar si completo 4 figuras distintas ---
            Test bl, 03h
            Jz CGS_AreaNoCompleta
            Test bl, 0Ch
            Jz CGS_AreaNoCompleta
            Test bl, 30h
            Jz CGS_AreaNoCompleta
            Test bl, 0C0h
            Jz CGS_AreaNoCompleta

            Mov HayGanadorPorLinea, 1

            CGS_AreaNoCompleta:
                Add di, 2
                Dec dx
                Jz CGS_FinAreas
                Jmp CGS_LoopAreas

            CGS_TrampolinErrorIlegal:
                Jmp CGS_ErrorIlegal

        CGS_FinAreas:
        ;-----------------------------------------------------------------
        ; 2. SI HUBO VICTORIA POR LINEA COMPLETA
        ;-----------------------------------------------------------------
        Cmp HayGanadorPorLinea, 1
        Jne CGS_VerificarEmpate

        Cmp WhoseTurn, 'b'
        Je CGS_GananBlancas
        Jmp CGS_GananNegras

        CGS_VerificarEmpate:
        ;-----------------------------------------------------------------
        ; 3. SI HUBO EMPATE (16 casillas llenas sin ganador)
        ;-----------------------------------------------------------------
        Mov al, TotalWhite
        Add al, TotalBlack
        Cmp al, 16
        Je CGS_HayEmpate

        ;-----------------------------------------------------------------
        ; 4. SI EL JUGADOR EN TURNO TIENE JUGADAS VALIDAS
        ;-----------------------------------------------------------------
        Call PGC_TieneJugadasValidas
        Jc CGS_ContinuarJuego       ;CF = 1 -> si hay jugadas, el juego sigue

        ;Si no tiene jugadas, pierde por bloqueo y gana el rival:
        Cmp WhoseTurn, 'w'
        Je CGS_GananNegras          ;Blancas bloqueadas -> Ganan Negras
        Jmp CGS_GananBlancas        ;Negras bloqueadas -> Ganan Blancas

        ;-----------------------------------------------------------------
        ; SALIDAS TERMINALES Y CONTINUACION
        ;-----------------------------------------------------------------
        CGS_GananBlancas:
            Lea si, MsgGanaronBlancas
            Call Print
            Call PrintBoard
            Jmp EndProgram

        CGS_GananNegras:
            Lea si, MsgGanaronNegras
            Call Print
            Call PrintBoard
            Jmp EndProgram

        CGS_HayEmpate:
            Lea si, MsgEmpate
            Call Print
            Call PrintBoard
            Jmp EndProgram

        CGS_ErrorIlegal:
            Mov ax, 21
            Call Error
            Jmp EndProgram

        CGS_ContinuarJuego:
            Pop si
            Pop di
            Pop dx
            Pop cx
            Pop bx
            Pop ax

            Mov PrintBoardFlag, 1
            Ret
    CheckGameStatus EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;**Rutinas de la IA**
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;AIRandomize
    ;Input:
    ;   Ninguno (consulta reloj del sistema con INT 21h AH=2Ch)
    ;Output:
    ;   Semilla <- Inicializada con centesimas y segundos del sistema
    AIRandomize Proc Near
        Push ax
        Push cx
        Push dx

        Mov ah, 2Ch                     ;Solicitar hora del sistema (DH = seg, DL = centesimas)
        Int 21h
        Cmp dx, 0                       ;Evitar semilla cero para el algoritmo xorshift
        Jne AIR_SemillaValida
        Mov dx, 0ACE1h                  ;Valor por defecto no nulo si el reloj retorna 0
        AIR_SemillaValida:
        Mov Semilla, dx

        Pop dx
        Pop cx
        Pop ax
        Ret
    AIRandomize EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;AIRandomRange
    ;Input:
    ;   BX <- Limite superior exclusivo (ej: BX=4 genera valores entre 0 y 3)
    ;   Semilla <- Semilla pseudoaleatoria actual
    ;Output:
    ;   AX <- Numero pseudoaleatorio en el rango 0 .. BX-1
    ;   Semilla <- Semilla actualizada para la siguiente llamada
    AIRandomRange Proc Near
        Push cx
        Push dx

        Cmp bx, 1
        Jg AIRR_Generar
        Xor ax, ax                      ;Si BX <= 1, retornar 0
        Jmp AIRR_Fin

        AIRR_Generar:
        Mov ax, Semilla
        Cmp ax, 0
        Jne AIRR_NoZero
        Mov ax, 0ACE1h                  ;Proteccion contra semilla nula

        AIRR_NoZero:
        ;Operaciones XorShift de 16 bits basadas en Random.ASM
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

        Mov Semilla, ax                 ;Guardar nueva semilla

        Xor dx, dx                      ;Normalizar el resultado al rango de BX
        Div bx                          ;DX = residuo entre 0 y BX-1
        Mov ax, dx

        AIRR_Fin:
        Pop dx
        Pop cx
        Ret
    AIRandomRange EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;AIGetAIInventoryForShape
    ;Input:
    ;   AL <- Figura a consultar ('C', 'D', 'E', 'V' en mayuscula o minuscula)
    ;   PlayerColor <- Color de la IA ('B' o 'N')
    ;Output:
    ;   AL <- Cantidad de piezas disponibles en mano (0..2)
    AIGetAIInventoryForShape Proc Near
        Push bx

        And al, 0DFh                    ;Convertir a mayuscula
        Cmp PlayerColor, 'B'
        Je GAIS_Blancas

        ;--- Inventario de Negras ---
        Cmp al, 'E'
        Jne GAIS_N_C
        Mov al, BlackE
        Jmp GAIS_Fin
        GAIS_N_C:
        Cmp al, 'C'
        Jne GAIS_N_V
        Mov al, BlackC
        Jmp GAIS_Fin
        GAIS_N_V:
        Cmp al, 'V'
        Jne GAIS_N_D
        Mov al, BlackV
        Jmp GAIS_Fin
        GAIS_N_D:
        Cmp al, 'D'
        Jne GAIS_Cero
        Mov al, BlackD
        Jmp GAIS_Fin

        ;--- Inventario de Blancas ---
        GAIS_Blancas:
        Cmp al, 'E'
        Jne GAIS_W_C
        Mov al, WhiteE
        Jmp GAIS_Fin
        GAIS_W_C:
        Cmp al, 'C'
        Jne GAIS_W_V
        Mov al, WhiteC
        Jmp GAIS_Fin
        GAIS_W_V:
        Cmp al, 'V'
        Jne GAIS_W_D
        Mov al, WhiteV
        Jmp GAIS_Fin
        GAIS_W_D:
        Cmp al, 'D'
        Jne GAIS_Cero
        Mov al, WhiteD
        Jmp GAIS_Fin

        GAIS_Cero:
        Xor al, al

        GAIS_Fin:
        Pop bx
        Ret
    AIGetAIInventoryForShape EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;AIGetOpponentInventoryForShape
    ;Input:
    ;   AL <- Figura a consultar ('C', 'D', 'E', 'V')
    ;   PlayerColor <- Color de la IA ('B' o 'N')
    ;Output:
    ;   AL <- Cantidad de piezas restantes que le quedan al adversario (0..2)
    AIGetOpponentInventoryForShape Proc Near
        Push bx

        And al, 0DFh                    ;Convertir a mayuscula
        Cmp PlayerColor, 'B'
        Je GOIS_RivalNegras

        ;Si IA es Negra ('N'), el adversario es Blanco
        Cmp al, 'E'
        Jne GOIS_W_C
        Mov al, WhiteE
        Jmp GOIS_Fin
        GOIS_W_C:
        Cmp al, 'C'
        Jne GOIS_W_V
        Mov al, WhiteC
        Jmp GOIS_Fin
        GOIS_W_V:
        Cmp al, 'V'
        Jne GOIS_W_D
        Mov al, WhiteV
        Jmp GOIS_Fin
        GOIS_W_D:
        Cmp al, 'D'
        Jne GOIS_Cero
        Mov al, WhiteD
        Jmp GOIS_Fin

        ;Si IA es Blanca ('B'), el adversario es Negro
        GOIS_RivalNegras:
        Cmp al, 'E'
        Jne GOIS_N_C
        Mov al, BlackE
        Jmp GOIS_Fin
        GOIS_N_C:
        Cmp al, 'C'
        Jne GOIS_N_V
        Mov al, BlackC
        Jmp GOIS_Fin
        GOIS_N_V:
        Cmp al, 'V'
        Jne GOIS_N_D
        Mov al, BlackV
        Jmp GOIS_Fin
        GOIS_N_D:
        Cmp al, 'D'
        Jne GOIS_Cero
        Mov al, BlackD
        Jmp GOIS_Fin

        GOIS_Cero:
        Xor al, al

        GOIS_Fin:
        Pop bx
        Ret
    AIGetOpponentInventoryForShape EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;AIGetMaxInventoryShape
    ;Input:
    ;   Inventario de la IA (White o Black segun PlayerColor)
    ;Output:
    ;   AL <- Figura ('C', 'D', 'E' o 'V') con mayor cantidad disponible
    ;   CF = 1 si se encontro alguna figura con cantidad > 0
    ;   CF = 0 si ya no quedan figuras disponibles
    AIGetMaxInventoryShape Proc Near
        Push bx
        Push cx
        Push dx
        Push si

        ;1. Determinar el numero maximo de piezas disponibles
        Mov ah, 0                       ;AH = maximo encontrado

        ;Revisar 'C'
        Mov al, 'C'
        Call AIGetAIInventoryForShape
        Cmp al, ah
        Jbe GMIS_CheckD
        Mov ah, al

        GMIS_CheckD:
        ;Revisar 'D'
        Mov al, 'D'
        Call AIGetAIInventoryForShape
        Cmp al, ah
        Jbe GMIS_CheckE
        Mov ah, al

        GMIS_CheckE:
        ;Revisar 'E'
        Mov al, 'E'
        Call AIGetAIInventoryForShape
        Cmp al, ah
        Jbe GMIS_CheckV
        Mov ah, al

        GMIS_CheckV:
        ;Revisar 'V'
        Mov al, 'V'
        Call AIGetAIInventoryForShape
        Cmp al, ah
        Jbe GMIS_ComprobarMaximo
        Mov ah, al

        GMIS_ComprobarMaximo:
        ;Si el maximo es 0, no hay figuras disponibles
        Cmp ah, 0
        Jne GMIS_RecolectarCandidatos
        Clc
        Jmp GMIS_Fin

        GMIS_RecolectarCandidatos:
        ;2. Guardar en AICandidateShapes todas las figuras que empatan en el maximo
        Mov AICandidateCount, 0
        Xor si, si

        Mov al, 'C'
        Call AIGetAIInventoryForShape
        Cmp al, ah
        Jne GMIS_FiltroD
        Mov AICandidateShapes[si], 'C'
        Inc si

        GMIS_FiltroD:
        Mov al, 'D'
        Call AIGetAIInventoryForShape
        Cmp al, ah
        Jne GMIS_FiltroE
        Mov AICandidateShapes[si], 'D'
        Inc si

        GMIS_FiltroE:
        Mov al, 'E'
        Call AIGetAIInventoryForShape
        Cmp al, ah
        Jne GMIS_FiltroV
        Mov AICandidateShapes[si], 'E'
        Inc si

        GMIS_FiltroV:
        Mov al, 'V'
        Call AIGetAIInventoryForShape
        Cmp al, ah
        Jne GMIS_CandidatosCompletos
        Mov AICandidateShapes[si], 'V'
        Inc si

        GMIS_CandidatosCompletos:
        Mov ax, si
        Mov AICandidateCount, al

        ;3. Si solo hay 1 candidato, seleccionarlo de una vez
        Cmp si, 1
        Jne GMIS_DesempateAleatorio
        Mov al, AICandidateShapes[0]
        Stc
        Jmp GMIS_Fin

        GMIS_DesempateAleatorio:
        ;En caso de empate en cantidad, elegir aleatoriamente segun especificacion
        Mov bx, si                      ;BX = cantidad de candidatos empatados
        Call AIRandomRange              ;AX = numero aleatorio entre 0 y SI-1
        Mov si, ax
        Mov al, AICandidateShapes[si]
        Stc

        GMIS_Fin:
        Pop si
        Pop dx
        Pop cx
        Pop bx
        Ret
    AIGetMaxInventoryShape EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;AIEsMovimientoLegal
    ;Input:
    ;   DI <- Indice de la casilla en MatrixBoard (0..15)
    ;   AL <- Figura mayuscula ('C', 'D', 'E', 'V')
    ;   PlayerColor <- Color de la IA ('B' o 'N')
    ;Output:
    ;   CF = 1 si la casilla esta libre y cumple la regla del adversario de Quantik
    ;   CF = 0 si la casilla esta ocupada o viola la regla
    AIEsMovimientoLegal Proc Near
        Push ax
        Push bx

        ;1. Validar rango de la casilla (0..15)
        Cmp di, 15
        Ja EML_Ilegal

        ;2. Validar que la casilla este desocupada
        Cmp MatrixBoard[di], '.'
        Jne EML_Ilegal

        ;3. Preparar en AH la pieza rival correspondiente
        And al, 0DFh
        Cmp PlayerColor, 'B'
        Je EML_IA_EsBlanca

        ;Si la IA es Negra ('N'), la pieza rival en el tablero es Mayuscula
        Mov ah, al
        Jmp EML_ComprobarRegla

        EML_IA_EsBlanca:
        ;Si la IA es Blanca ('B'), la pieza rival en el tablero es Minuscula
        Or al, 20h
        Mov ah, al

        EML_ComprobarRegla:
        ;Llamar a PGC_TJV_EsValido (espera DI = casilla, AH = pieza rival a buscar)
        ;Retorna CF=1 si no esta presente (legal), CF=0 si esta presente (invalido)
        Call PGC_TJV_EsValido
        Jmp EML_Fin

        EML_Ilegal:
        Clc

        EML_Fin:
        Pop bx
        Pop ax
        Ret
    AIEsMovimientoLegal EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;AIOpponentPuedeJugar
    ;Input:
    ;   DI <- Indice de la casilla en MatrixBoard (0..15)
    ;   AL <- Figura mayuscula ('C', 'D', 'E', 'V')
    ;   PlayerColor <- Color de la IA ('B' o 'N')
    ;Output:
    ;   CF = 1 si el adversario tiene piezas disponibles y puede jugarla legalmente en DI
    ;   CF = 0 si no tiene piezas, la casilla esta ocupada o violaria la regla
    AIOpponentPuedeJugar Proc Near
        Push ax
        Push bx

        ;1. Comprobar si al rival le quedan piezas de esta figura
        Call AIGetOpponentInventoryForShape
        Cmp al, 0
        Jle OPJ_NoPuede

        ;2. Comprobar que la casilla este libre
        Cmp di, 15
        Ja OPJ_NoPuede
        Cmp MatrixBoard[di], '.'
        Jne OPJ_NoPuede

        ;3. Recuperar la figura original de la pila
        Mov bx, sp
        Mov al, ss:[bx+2]
        And al, 0DFh

        ;4. Preparar en AH la pieza de la IA a buscar en las areas
        ;Si el oponente es Blanco (IA = 'N'), la pieza de la IA es minuscula
        ;Si el oponente es Negro (IA = 'B'), la pieza de la IA es mayuscula
        Cmp PlayerColor, 'B'
        Je OPJ_OponenteEsNegro

        ;Oponente es Blanco -> pieza de IA es minuscula
        Or al, 20h
        Mov ah, al
        Jmp OPJ_ValidarRegla

        OPJ_OponenteEsNegro:
        ;Oponente es Negro -> pieza de IA es mayuscula
        Mov ah, al

        OPJ_ValidarRegla:
        Call PGC_TJV_EsValido
        Jmp OPJ_Fin

        OPJ_NoPuede:
        Clc

        OPJ_Fin:
        Pop bx
        Pop ax
        Ret
    AIOpponentPuedeJugar EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;AIAnalizarAreaParaAmenaza
    ;Input:
    ;   SI <- Offset del area en AreaIndices (0, 4, 8, ... 44)
    ;   MatrixBoard <- Tablero actual en memoria
    ;Output:
    ;   CF = 1 si el area contiene exactamente 3 figuras distintas y 1 casilla libre ('.')
    ;       AL <- Caracter de la figura faltante ('C', 'D', 'E' o 'V')
    ;       AH <- Indice lineal (0..15) de la casilla vacia
    ;   CF = 0 si el area no representa una amenaza de victoria
    AIAnalizarAreaParaAmenaza Proc Near
        Push bx
        Push cx
        Push dx
        Push di

        Xor bx, bx                      ;BL = mascara de figuras presentes, BH = contador de casillas '.'
        Xor dx, dx                      ;DH = indice de casilla vacia encontrada
        Mov cx, 4                       ;4 casillas por area

        AAPA_LoopCasillas:
        Mov di, si                      ;Offset base del area en AreaIndices
        Add di, 4
        Sub di, cx                      ;DI = SI + (4 - CX)
        Mov al, AreaIndices[di]         ;Indice lineal de la casilla (0..15)
        Mov dl, al                      ;Guardar indice en DL
        Xor ah, ah
        Mov di, ax                      ;DI = indice lineal

        Mov al, MatrixBoard[di]         ;Caracter en el tablero
        Cmp al, '.'
        Jne AAPA_EsFigura

        ;Es casilla vacia '.'
        Inc bh                          ;Contar casilla vacia
        Mov dh, dl                      ;DH = indice de la casilla vacia
        Jmp AAPA_Siguiente

        AAPA_EsFigura:
        ;Mapear tipo de figura a mascara de bits (E=1, C=2, V=4, D=8)
        And al, 0DFh
        Cmp al, 'E'
        Jne AAPA_NoE
        Mov ah, 01h
        Jmp AAPA_AplicarMascara
        AAPA_NoE:
        Cmp al, 'C'
        Jne AAPA_NoC
        Mov ah, 02h
        Jmp AAPA_AplicarMascara
        AAPA_NoC:
        Cmp al, 'V'
        Jne AAPA_NoV
        Mov ah, 04h
        Jmp AAPA_AplicarMascara
        AAPA_NoV:
        Cmp al, 'D'
        Jne AAPA_Siguiente
        Mov ah, 08h

        AAPA_AplicarMascara:
        ;Si la figura ya estaba presente en esta area (duplicada), no se puede ganar
        Test bl, ah
        Jnz AAPA_NoAmenaza
        Or bl, ah

        AAPA_Siguiente:
        Loop AAPA_LoopCasillas

        ;Condiciones para amenaza: exactamente 1 casilla vacia y 3 figuras distintas
        Cmp bh, 1
        Jne AAPA_NoAmenaza

        ;Comprobar cual es la figura faltante segun la mascara
        Cmp bl, 0Eh                     ;Faltan Esferas (bit 0 en 0)
        Je AAPA_FaltaE
        Cmp bl, 0Dh                     ;Faltan Cubos (bit 1 en 0)
        Je AAPA_FaltaC
        Cmp bl, 0Bh                     ;Faltan Conos (bit 2 en 0)
        Je AAPA_FaltaV
        Cmp bl, 07h                     ;Faltan Cilindros (bit 3 en 0)
        Je AAPA_FaltaD

        AAPA_NoAmenaza:
        Clc
        Jmp AAPA_Fin

        AAPA_FaltaE:
        Mov al, 'E'
        Mov ah, dh                      ;AH = indice de la casilla vacia
        Stc
        Jmp AAPA_Fin

        AAPA_FaltaC:
        Mov al, 'C'
        Mov ah, dh
        Stc
        Jmp AAPA_Fin

        AAPA_FaltaV:
        Mov al, 'V'
        Mov ah, dh
        Stc
        Jmp AAPA_Fin

        AAPA_FaltaD:
        Mov al, 'D'
        Mov ah, dh
        Stc

        AAPA_Fin:
        Pop di
        Pop dx
        Pop cx
        Pop bx
        Ret
    AIAnalizarAreaParaAmenaza EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;AIEsMovimientoSuicida
    ;Input:
    ;   DI <- Indice de la casilla propuesta para la IA (0..15)
    ;   AL <- Figura mayuscula propuesta ('C', 'D', 'E', 'V')
    ;   PlayerColor <- Color de la IA ('B' o 'N')
    ;Output:
    ;   CF = 1 si la jugada es SUICIDA (el rival ganaria en su siguiente turno)
    ;   CF = 0 si la jugada es SEGURA
    AIEsMovimientoSuicida Proc Near
        Push ax
        Push bx
        Push cx
        Push dx
        Push si
        Push di

        ;1. Guardar la figura propuesta
        And al, 0DFh
        Mov AITempPiece, al

        ;2. Colocar temporalmente la pieza simulada en el tablero
        Cmp PlayerColor, 'B'
        Je EMS_PiezaBlanca
        Or al, 20h                      ;Negras van en minuscula
        EMS_PiezaBlanca:
        Mov MatrixBoard[di], al

        ;3. Descontar temporalmente del inventario de la IA
        Mov al, AITempPiece
        Cmp PlayerColor, 'B'
        Je EMS_DecBlancas

        ;Descuento para Negras
        Cmp al, 'E'
        Jne EMS_DN_C
        Dec BlackE
        Jmp EMS_ActualizarTablero
        EMS_DN_C:
        Cmp al, 'C'
        Jne EMS_DN_V
        Dec BlackC
        Jmp EMS_ActualizarTablero
        EMS_DN_V:
        Cmp al, 'V'
        Jne EMS_DN_D
        Dec BlackV
        Jmp EMS_ActualizarTablero
        EMS_DN_D:
        Dec BlackD
        Jmp EMS_ActualizarTablero

        ;Descuento para Blancas
        EMS_DecBlancas:
        Cmp al, 'E'
        Jne EMS_DW_C
        Dec WhiteE
        Jmp EMS_ActualizarTablero
        EMS_DW_C:
        Cmp al, 'C'
        Jne EMS_DW_V
        Dec WhiteC
        Jmp EMS_ActualizarTablero
        EMS_DW_V:
        Cmp al, 'V'
        Jne EMS_DW_D
        Dec WhiteV
        Jmp EMS_ActualizarTablero
        EMS_DW_D:
        Dec WhiteD

        EMS_ActualizarTablero:
        ;4. Refrescar las areas del tablero con la jugada simulada
        Call ObtainBoardAreas

        ;5. Revisar si con esta jugada el oponente obtiene una victoria inmediata
        Xor si, si                      ;Offset en AreaIndices
        Mov cx, 12                      ;12 areas

        EMS_LoopAreas:
        Call AIAnalizarAreaParaAmenaza
        Jnc EMS_SiguienteArea

        ;Area con amenaza detectada: AL = figura faltante, AH = casilla vacia
        Push di
        Push ax
        Xor dx, dx
        Mov dl, ah
        Mov di, dx                      ;DI = casilla vacia
        Call AIOpponentPuedeJugar       ;AL = figura faltante
        Pop ax
        Pop di
        Jnc EMS_SiguienteArea

        ;El rival puede jugar esa figura y ganaria -> Es jugada suicida!
        Mov dl, 1                       ;DL = 1 (suicida)
        Jmp EMS_Restaurar

        EMS_SiguienteArea:
        Add si, 4
        Loop EMS_LoopAreas

        ;No se detecto ninguna victoria inmediata del rival -> Jugada segura
        Mov dl, 0                       ;DL = 0 (segura)

        EMS_Restaurar:
        ;6. Desocupar la casilla simulada en el tablero (recuperar DI de la pila)
        Mov bx, sp
        Mov di, ss:[bx]                 ;DI original en el tope de la pila
        Mov MatrixBoard[di], '.'

        ;7. Restaurar inventario de la IA
        Mov al, AITempPiece
        Cmp PlayerColor, 'B'
        Je EMS_IncBlancas

        ;Incrementar Negras
        Cmp al, 'E'
        Jne EMS_IN_C
        Inc BlackE
        Jmp EMS_FinRestaurar
        EMS_IN_C:
        Cmp al, 'C'
        Jne EMS_IN_V
        Inc BlackC
        Jmp EMS_FinRestaurar
        EMS_IN_V:
        Cmp al, 'V'
        Jne EMS_IN_D
        Inc BlackV
        Jmp EMS_FinRestaurar
        EMS_IN_D:
        Inc BlackD
        Jmp EMS_FinRestaurar

        ;Incrementar Blancas
        EMS_IncBlancas:
        Cmp al, 'E'
        Jne EMS_IW_C
        Inc WhiteE
        Jmp EMS_FinRestaurar
        EMS_IW_C:
        Cmp al, 'C'
        Jne EMS_IW_V
        Inc WhiteC
        Jmp EMS_FinRestaurar
        EMS_IW_V:
        Cmp al, 'V'
        Jne EMS_IW_D
        Inc WhiteV
        Jmp EMS_FinRestaurar
        EMS_IW_D:
        Inc WhiteD

        EMS_FinRestaurar:
        Call ObtainBoardAreas           ;Restaurar areas limpias

        ;8. Retornar bandera de suicida en CF
        Cmp dl, 1
        Je EMS_RetSuicida
        Clc                             ;CF = 0 (Segura)
        Jmp EMS_Fin

        EMS_RetSuicida:
        Stc                             ;CF = 1 (Suicida)

        EMS_Fin:
        Pop di
        Pop si
        Pop dx
        Pop cx
        Pop bx
        Pop ax
        Ret
    AIEsMovimientoSuicida EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;AIBuscarVictoria
    ;Input:
    ;   MatrixBoard, AreaIndices, PlayerColor
    ;Output:
    ;   CF = 1 si se encontro una jugada ganadora inmediata
    ;       PlayerShape <- Figura ganadora
    ;       LinearPos   <- Casilla ganadora (0..15)
    ;   CF = 0 si no hay victoria inmediata disponible
    AIBuscarVictoria Proc Near
        Push ax
        Push bx
        Push cx
        Push dx
        Push si
        Push di

        Xor si, si                      ;Offset en AreaIndices (0, 4, 8, ... 44)
        Mov cx, 12                      ;12 areas por revisar

        ABV_LoopAreas:
        Call AIAnalizarAreaParaAmenaza
        Jnc ABV_SiguienteArea

        ;Area con 3 figuras y 1 vacia detectada:
        ;AL = figura faltante ('C', 'D', 'E', 'V')
        ;AH = casilla vacia (0..15)
        Mov AITargetShape, al
        Xor bh, bh
        Mov bl, ah
        Mov di, bx                      ;DI = casilla vacia (0..15)

        ;1. La IA tiene esa figura en su inventario?
        Call AIGetAIInventoryForShape
        Cmp al, 0
        Jle ABV_SiguienteArea

        ;2. Es legal colocar esa figura en esa casilla?
        Mov al, AITargetShape
        Call AIEsMovimientoLegal
        Jnc ABV_SiguienteArea

        ;JUGADA GANADORA ENCONTRADA!
        Mov al, AITargetShape
        Mov PlayerShape, al
        Mov ax, di
        Mov LinearPos, al
        Stc
        Jmp ABV_Fin

        ABV_SiguienteArea:
        Add si, 4
        Loop ABV_LoopAreas

        ;No se encontro jugada de victoria en ninguna de las 12 areas
        Clc

        ABV_Fin:
        Pop di
        Pop si
        Pop dx
        Pop cx
        Pop bx
        Pop ax
        Ret
    AIBuscarVictoria EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;AIBuscarBloqueo
    ;Input:
    ;   MatrixBoard, AreaIndices, PlayerColor
    ;Output:
    ;   CF = 1 si se encontro y efectuo un bloqueo a una amenaza rival
    ;       PlayerShape <- Figura utilizada para bloquear
    ;       LinearPos   <- Casilla bloqueada (0..15)
    ;   CF = 0 si no hay amenazas rivales o no fue posible bloquear
    AIBuscarBloqueo Proc Near
        Push ax
        Push bx
        Push cx
        Push dx
        Push si
        Push di

        Xor si, si                      ;SI = offset en AreaIndices (0, 4, ... 44)
        Mov cx, 12                      ;12 areas por revisar

        ABB_LoopAreas:
        Call AIAnalizarAreaParaAmenaza
        Jnc ABB_SiguienteAreaTrampolin

        ;Area con 3 figuras y 1 vacia:
        ;AL = figura faltante, AH = casilla vacia (0..15)
        Xor bh, bh
        Mov bl, ah
        Mov di, bx                      ;DI = casilla vacia a bloquear

        ;El oponente PUEDE jugar esa figura faltante y ganar?
        Call AIOpponentPuedeJugar
        Jnc ABB_SiguienteAreaTrampolin  ;Si el rival no puede jugarla, no hay amenaza inmediata

        ;AMENAZA CONFIRMADA! Debemos bloquear la casilla DI.
        ;Intentar bloquear con la figura de mayor inventario disponible primero
        Call AIGetMaxInventoryShape     ;Retorna figura en AL
        Jc ABB_TieneMaxInv

        ABB_SiguienteAreaTrampolin:
        Jmp ABB_SiguienteArea

        ABB_TieneMaxInv:
        ;Probar si colocar AL en DI es legal y no suicida
        Call AIEsMovimientoLegal
        Jnc ABB_ProbarOtrasFiguras
        Call AIEsMovimientoSuicida
        Jc ABB_ProbarOtrasFiguras

        ;Bloqueo exitoso con la figura preferida
        Mov PlayerShape, al
        Mov ax, di
        Mov LinearPos, al
        Stc
        Jmp ABB_Fin

        ABB_ProbarOtrasFiguras:
        ;Si la figura preferida no sirve, probar sistematicamente con las demas ('C', 'D', 'E', 'V')
        ;Probar 'C'
        Mov al, 'C'
        Call AIGetAIInventoryForShape
        Cmp al, 0
        Jle ABB_TryD
        Mov al, 'C'
        Call AIEsMovimientoLegal
        Jnc ABB_TryD
        Call AIEsMovimientoSuicida
        Jc ABB_TryD
        Mov PlayerShape, 'C'
        Mov ax, di
        Mov LinearPos, al
        Stc
        Jmp ABB_Fin

        ABB_TryD:
        ;Probar 'D'
        Mov al, 'D'
        Call AIGetAIInventoryForShape
        Cmp al, 0
        Jle ABB_TryE
        Mov al, 'D'
        Call AIEsMovimientoLegal
        Jnc ABB_TryE
        Call AIEsMovimientoSuicida
        Jc ABB_TryE
        Mov PlayerShape, 'D'
        Mov ax, di
        Mov LinearPos, al
        Stc
        Jmp ABB_Fin

        ABB_TryE:
        ;Probar 'E'
        Mov al, 'E'
        Call AIGetAIInventoryForShape
        Cmp al, 0
        Jle ABB_TryV
        Mov al, 'E'
        Call AIEsMovimientoLegal
        Jnc ABB_TryV
        Call AIEsMovimientoSuicida
        Jc ABB_TryV
        Mov PlayerShape, 'E'
        Mov ax, di
        Mov LinearPos, al
        Stc
        Jmp ABB_Fin

        ABB_TryV:
        ;Probar 'V'
        Mov al, 'V'
        Call AIGetAIInventoryForShape
        Cmp al, 0
        Jle ABB_SiguienteArea
        Mov al, 'V'
        Call AIEsMovimientoLegal
        Jnc ABB_SiguienteArea
        Call AIEsMovimientoSuicida
        Jc ABB_SiguienteArea
        Mov PlayerShape, 'V'
        Mov ax, di
        Mov LinearPos, al
        Stc
        Jmp ABB_Fin

        ABB_SiguienteArea:
        Add si, 4
        Dec cx
        Jz ABB_FinLoopAreas
        Jmp ABB_LoopAreas

        ABB_FinLoopAreas:
        ;No se encontro ninguna amenaza que bloquear
        Clc

        ABB_Fin:
        Pop di
        Pop si
        Pop dx
        Pop cx
        Pop bx
        Pop ax
        Ret
    AIBuscarBloqueo EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;AIIntentarEspejo
    ;Input:
    ;   MatrixBoard, PlayerColor
    ;Output:
    ;   CF = 1 si se encontro una jugada espejo valida y no suicida
    ;       PlayerShape <- Figura seleccionada
    ;       LinearPos   <- Casilla seleccionada (0..15)
    ;   CF = 0 si no fue posible realizar jugada espejo
    AIIntentarEspejo Proc Near
        Push ax
        Push bx
        Push cx
        Push dx
        Push si
        Push di

        ;Recorrer el tablero buscando piezas del adversario (0..15)
        Xor di, di                      ;DI = indice en MatrixBoard (0..15)

        AIE_LoopBuscarRival:
        Mov al, MatrixBoard[di]
        Cmp al, '.'
        Je AIE_SiguienteCasilla

        ;Verificar si la pieza pertenece al rival
        Cmp PlayerColor, 'B'
        Je AIE_IA_EsBlanca

        ;IA es Negra ('N') -> Rival es Blanco (piezas mayusculas 'A'..'Z')
        Cmp al, 'A'
        Jb AIE_SiguienteCasilla
        Cmp al, 'Z'
        Ja AIE_SiguienteCasilla
        Jmp AIE_PiezaRivalEncontrada

        AIE_IA_EsBlanca:
        ;IA es Blanca ('B') -> Rival es Negro (piezas minusculas 'a'..'z')
        Cmp al, 'a'
        Jb AIE_SiguienteCasilla
        Cmp al, 'z'
        Ja AIE_SiguienteCasilla

        AIE_PiezaRivalEncontrada:
        ;AL tiene la pieza del rival. Guardar figura mayuscula en BL
        And al, 0DFh
        Mov bl, al                      ;BL = figura del rival en mayuscula ('C','D','E','V')

        ;Calcular casilla reflejada por simetria central: MirrorPos = 15 - DI
        Mov ax, 15
        Sub ax, di
        Mov dx, ax                      ;DX = MirrorPos (0..15)
        Xor dh, dh

        ;Verificar si la casilla reflejada esta vacia ('.')
        Push di
        Mov di, dx
        Cmp MatrixBoard[di], '.'
        Pop di
        Jne AIE_SiguienteCasilla

        ;1. Intentar reflejar con la MISMA figura que uso el rival (BL)
        Mov al, bl
        Call AIGetAIInventoryForShape
        Cmp al, 0
        Jle AIE_ProbarMayorInventario

        ;Tiene la misma figura. Verificar si es legal y no suicida en DX
        Push di
        Mov di, dx
        Mov al, bl
        Call AIEsMovimientoLegal
        Jnc AIE_MismaFiguraNoSirve
        Call AIEsMovimientoSuicida
        Jc AIE_MismaFiguraNoSirve

        ;Movimiento espejo con misma figura es legal y no suicida!
        Pop di
        Mov PlayerShape, bl
        Mov ax, dx
        Mov LinearPos, al
        Stc
        Jmp AIE_Fin

        AIE_MismaFiguraNoSirve:
        Pop di

        AIE_ProbarMayorInventario:
        ;2. Si no tiene la misma figura o no fue valida/segura,
        ;usar la figura con mayor cantidad disponible
        Call AIGetMaxInventoryShape     ;Retorna figura en AL
        Jnc AIE_SiguienteCasilla        ;No quedan figuras

        ;Si la figura elegida es igual a la que ya probo (BL), saltar
        Cmp al, bl
        Je AIE_SiguienteCasilla

        Push di
        Mov di, dx
        Call AIEsMovimientoLegal
        Jnc AIE_MayorInvNoSirve
        Call AIEsMovimientoSuicida
        Jc AIE_MayorInvNoSirve

        ;Movimiento espejo con figura de mayor inventario es legal y seguro!
        Pop di
        Mov PlayerShape, al
        Mov ax, dx
        Mov LinearPos, al
        Stc
        Jmp AIE_Fin

        AIE_MayorInvNoSirve:
        Pop di

        AIE_SiguienteCasilla:
        Inc di
        Cmp di, 15
        Ja AIE_NoHayEspejo
        Jmp AIE_LoopBuscarRival

        AIE_NoHayEspejo:
        ;No se pudo realizar jugada espejo
        Clc

        AIE_Fin:
        Pop di
        Pop si
        Pop dx
        Pop cx
        Pop bx
        Pop ax
        Ret
    AIIntentarEspejo EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;AIJugadaAleatoria
    ;Input:
    ;   MatrixBoard, PlayerColor
    ;Output:
    ;   PlayerShape <- Figura seleccionada
    ;   LinearPos   <- Casilla seleccionada (0..15)
    ;   CF = 1
    AIJugadaAleatoria Proc Near
        Push ax
        Push bx
        Push cx
        Push dx
        Push si
        Push di

        ;1. Elegir la figura con mayor cantidad disponible (desempate aleatorio si hay empate)
        Call AIGetMaxInventoryShape
        Jc AJA_FiguraElegida
        Mov al, 'C'                     ;Fallback por seguridad
        AJA_FiguraElegida:
        Mov PlayerShape, al

        ;2. Probar hasta 32 casillas aleatorias buscando una libre, legal y no suicida
        Mov cx, 32

        AJA_LoopAleatorio:
        Mov bx, 16
        Call AIRandomRange              ;AX = 0..15
        Mov di, ax

        ;Casilla libre y legal?
        Mov al, PlayerShape
        Call AIEsMovimientoLegal
        Jnc AJA_SiguienteAleatorio

        ;Movimiento no suicida?
        Call AIEsMovimientoSuicida
        Jc AJA_SiguienteAleatorio

        ;Casilla aleatoria valida y segura encontrada!
        Mov ax, di
        Mov LinearPos, al
        Stc
        Jmp AJA_Fin

        AJA_SiguienteAleatorio:
        Loop AJA_LoopAleatorio

        ;3. Si en 32 intentos aleatorios no encontro, hacer barrido secuencial seguro
        Xor di, di
        Mov cx, 16

        AJA_LoopBarridoSeguro:
        Mov al, PlayerShape
        Call AIEsMovimientoLegal
        Jnc AJA_NextBarridoSeguro
        Call AIEsMovimientoSuicida
        Jc AJA_NextBarridoSeguro

        ;Casilla segura encontrada en barrido secuencial
        Mov ax, di
        Mov LinearPos, al
        Stc
        Jmp AJA_Fin

        AJA_NextBarridoSeguro:
        Inc di
        Loop AJA_LoopBarridoSeguro

        ;4. Si todas las casillas para PlayerShape fueran suicidas, probar con las otras figuras
        Lea si, AICandidateShapes
        Mov Byte Ptr [si], 'C'
        Mov Byte Ptr [si+1], 'D'
        Mov Byte Ptr [si+2], 'E'
        Mov Byte Ptr [si+3], 'V'
        Xor bx, bx                      ;BX = indice de figura (0..3)

        AJA_LoopOtrasFiguras:
        Mov al, [si+bx]
        Cmp al, PlayerShape
        Je AJA_NextFigura               ;Ya probamos PlayerShape

        Call AIGetAIInventoryForShape
        Cmp al, 0
        Jle AJA_NextFigura

        ;Probar barrido secuencial seguro con esta figura
        Mov al, [si+bx]
        Push bx
        Xor di, di
        Mov cx, 16

        AJA_LoopBarridoOtraFig:
        Push ax
        Call AIEsMovimientoLegal
        Jnc AJA_NextOtraFig
        Call AIEsMovimientoSuicida
        Jc AJA_NextOtraFig

        ;Encontrada jugada segura con otra figura
        Pop ax
        Pop bx
        Mov PlayerShape, al
        Mov ax, di
        Mov LinearPos, al
        Stc
        Jmp AJA_Fin

        AJA_NextOtraFig:
        Pop ax
        Inc di
        Loop AJA_LoopBarridoOtraFig

        Pop bx

        AJA_NextFigura:
        Inc bx
        Cmp bx, 4
        Jb AJA_LoopOtrasFiguras

        ;5. Ultimo recurso: Si todas las jugadas posibles son suicidas (zugzwang forzado),
        ;jugar la primera casilla legal disponible aunque sea suicida (evitar congelar el juego)
        Xor di, di
        Mov cx, 16

        AJA_LoopForzado:
        Mov al, PlayerShape
        Call AIEsMovimientoLegal
        Jc AJA_ForzadoEncontrado
        Inc di
        Loop AJA_LoopForzado

        AJA_ForzadoEncontrado:
        Mov ax, di
        Mov LinearPos, al
        Stc

        AJA_Fin:
        Pop di
        Pop si
        Pop dx
        Pop cx
        Pop bx
        Pop ax
        Ret
    AIJugadaAleatoria EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;BuildAIPlay
    ;Input:
    ;   WhoseTurn ('w' o 'b')
    ;   MatrixBoard (tablero actual de 16 casillas)
    ;Output:
    ;   PlayerColor <- 'B' o 'N'
    ;   PlayerShape <- 'C', 'D', 'E' o 'V'
    ;   PlayerCell  <- High byte = Columna (0..3), Low byte = Fila (0..3)
    ;   LinearPos   <- Indice lineal en MatrixBoard (0..15)
    BuildAIPlay Proc Near
        Push ax

        ;1. Inicializar semilla pseudoaleatoria con el reloj del sistema
        Call AIRandomize

        ;2. Determinar color de la IA segun el turno determinado por el tablero
        Cmp WhoseTurn, 'w'
        Jne BAI_ColorNegro
        Mov PlayerColor, 'B'
        Jmp BAI_ColorListo

        BAI_ColorNegro:
        Mov PlayerColor, 'N'

        BAI_ColorListo:
        ;3. Prioridad 1: Buscar jugada ganadora inmediata
        Call AIBuscarVictoria
        Jc BAI_CalcularPosicion

        ;4. Prioridad 2: Buscar bloqueo de amenaza del adversario
        Call AIBuscarBloqueo
        Jc BAI_CalcularPosicion

        ;5. Prioridad 3: Intentar jugada en espejo (simetria central)
        Call AIIntentarEspejo
        Jc BAI_CalcularPosicion

        ;6. Prioridad 4: Jugada aleatoria con figura de mayor inventario
        Call AIJugadaAleatoria

        BAI_CalcularPosicion:
        ;7. Calcular PlayerCell (Fila en Low byte, Columna en High byte) a partir de LinearPos
        ;Fila = LinearPos / 4 (LinearPos >> 2)
        ;Columna = LinearPos % 4 (LinearPos & 3)
        Mov al, LinearPos
        Shr al, 2
        Mov Byte Ptr PlayerCell, al       ;Fila (0..3)
        Mov al, LinearPos
        And al, 3
        Mov Byte Ptr PlayerCell+1, al     ;Columna (0..3)

        Pop ax
        Ret
    BuildAIPlay EndP
;**Rutinas para imprimir el resultado**
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;PrintBoard
    ;Input:
    ;   MatrixBoard <- Arreglo de 16 casillas en memoria
    ;Output:
    ;   Imprime en la consola las 4 filas de 4 caracteres, cada una con su cambio de linea
    PrintBoard Proc Near
        Push ax
        Push cx
        Push dx
        Push si

        Xor si, si                      ;si = indice en MatrixBoard (0..15)
        Mov ch, 4                       ;ch = contador de 4 filas

        PB_LoopFila:
            Mov cl, 4                   ;cl = contador de 4 caracteres por fila

            PB_LoopColumna:
                Mov dl, MatrixBoard[si] ;Caracter a imprimir ('.', 'E', 'c', etc.)
                Mov ah, 02h             ;Servicio DOS para imprimir un caracter
                Int 21h

                Inc si
                Dec cl
                Jnz PB_LoopColumna

            ;Al terminar cada fila de 4 caracteres, imprimir retorno de carro y salto de linea
            Mov ah, 02h
            Mov dl, 0Dh                 ;Retorno de carro (CR)
            Int 21h
            Mov dl, 0Ah                 ;Salto de linea (LF)
            Int 21h

            Dec ch
            Jnz PB_LoopFila

        Pop si
        Pop dx
        Pop cx
        Pop ax
        Ret
    PrintBoard EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;PrintPlay
    ;Input:
    ;   PlayerColor, PlayerShape, PlayerCell, isAIPlay
    ;Output:
    ;   Imprime en pantalla la jugada realizada segun el formato del PDF
    PrintPlay Proc Near
        Push ax
        Push dx
        Push si

        ;Verificar si la jugada fue realizada por la IA
        Cmp isAIPlay, 1
        Je PP_JuegaIA

        ;1. Imprimir "Las blancas jugaron " o "Las negras jugaron "
        Cmp PlayerColor, 'B'
        Jne PP_Negras
        Lea si, MsgPlayBlancas
        Jmp PP_PrintColor
        PP_Negras:
        Lea si, MsgPlayNegras
        PP_PrintColor:
        Call Print

        ;2. Imprimir figura ("un cubo ", "un cilindro ", "una esfera ", "un cono ")
        Cmp PlayerShape, 'C'
        Jne PP_CheckD
        Lea si, MsgPlayCubo
        Jmp PP_PrintFigura
        PP_CheckD:
        Cmp PlayerShape, 'D'
        Jne PP_CheckE
        Lea si, MsgPlayCilindro
        Jmp PP_PrintFigura
        PP_CheckE:
        Cmp PlayerShape, 'E'
        Jne PP_CheckV
        Lea si, MsgPlayEsfera
        Jmp PP_PrintFigura
        PP_CheckV:
        Lea si, MsgPlayCono

        PP_PrintFigura:
        Call Print
        Jmp PP_PrintPosicion

        ;--- Rama de impresion cuando juega la IA ---
        PP_JuegaIA:
        ;1. Imprimir "La IA juega "
        Lea si, MsgPlayIA
        Call Print

        ;2. Imprimir la figura ("el cubo ", "el cilindro ", "la esfera ", "el cono ")
        Cmp PlayerShape, 'C'
        Jne PP_IA_CheckD
        Lea si, MsgPlayElCubo
        Jmp PP_IA_PrintFigura
        PP_IA_CheckD:
        Cmp PlayerShape, 'D'
        Jne PP_IA_CheckE
        Lea si, MsgPlayElCilindro
        Jmp PP_IA_PrintFigura
        PP_IA_CheckE:
        Cmp PlayerShape, 'E'
        Jne PP_IA_CheckV
        Lea si, MsgPlayLaEsfera
        Jmp PP_IA_PrintFigura
        PP_IA_CheckV:
        Lea si, MsgPlayElCono

        PP_IA_PrintFigura:
        Call Print

        ;3. Imprimir el color ("blanco " o "negro ", o "blanca " / "negra " si es esfera)
        Cmp PlayerShape, 'E'
        Je PP_IA_ColorEsfera

        Cmp PlayerColor, 'B'
        Jne PP_IA_ColorNegro
        Lea si, MsgPlayColorBlanco
        Jmp PP_IA_PrintColor
        PP_IA_ColorNegro:
        Lea si, MsgPlayColorNegro
        Jmp PP_IA_PrintColor

        PP_IA_ColorEsfera:
        Cmp PlayerColor, 'B'
        Jne PP_IA_ColorNegra
        Lea si, MsgPlayColorBlanca
        Jmp PP_IA_PrintColor
        PP_IA_ColorNegra:
        Lea si, MsgPlayColorNegra

        PP_IA_PrintColor:
        Call Print

        PP_PrintPosicion:
        ;4. Imprimir "en la posicion "
        Lea si, MsgPlayEnPosicion
        Call Print

        ;5. Imprimir Letra de Columna (A..D)
        Mov dl, Byte Ptr PlayerCell+1   ;Columna (0..3)
        Add dl, 'A'                     ;'A', 'B', 'C', 'D'
        Mov ah, 02h
        Int 21h

        ;6. Imprimir Numero de Fila (0..3)
        Mov dl, Byte Ptr PlayerCell     ;Fila (0..3)
        Add dl, '0'                     ;'0', '1', '2', '3'
        Mov ah, 02h
        Int 21h

        ;Salto de linea al final (CRLF)
        Mov dl, 0Dh
        Mov ah, 02h
        Int 21h
        Mov dl, 0Ah
        Int 21h

        Pop si
        Pop dx
        Pop ax
        Ret
    PrintPlay EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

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

;Guardar datos de entrada
    Call GetInput

    Lea si, MsgMiniAcercaDe
    Call Print

;Analizar tablero
    Call GetMatrix
    Call AnalyzeBoardGeneral
    Call ObtainBoardAreas

    Call CheckGameStatus

    ;Verificar si juega la IA o un jugador humano
    Cmp isAIPlay, 1
    Jne Main_MovimientoHumano

    ;La IA calcula su jugada segun prioridades y llena las variables de la jugada
    Call BuildAIPlay
    Jmp Main_EjecutarMovimiento

    Main_MovimientoHumano:
    Call ValidatePlayerMove

    Main_EjecutarMovimiento:
    Call ApplyPlayerMove
    Call ObtainBoardAreas

;Crear backup
    Call CreateBackUp

    Call WriteMatrix


    Call PrintPlay
    
    Call CheckGameStatus

    Cmp PrintBoardFlag, 0
    je Main_NotPrintBoard
        Call PrintBoard

    Main_NotPrintBoard:

;=========================================================================
EndProgram:
; Protocolo de finalizacion del programa
    Mov ax, 4C00h   
    Int 21h
;-------------------------------------------------------------------------
Code EndS
End Main
;#########################################################################
