; Documentacion Morseador / Desmorseador (.COM)
; ITCR
; IC3101 Arquitectura de Computadores
; Segundo Semestre 2026
; Estudiante: Luis Carlos Fuentes Calvo 2026106554

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

; Manual de usuario:
; 1. Debe tener DOSBox instalado junto con TASM.exe y TLINK.exe en la
;    misma carpeta donde esta guardado este archivo.
; 2. En la linea de comandos de DOSBox monte la carpeta de trabajo.
; 3. Ensamble el archivo: tasm morcom
; 4. Enlace como .COM:     tlink /t fuelui
; 5. Ejecute segun la conversion deseada:
;    - Sin parametros:             fuelui
;      Muestra la ayuda del programa.
;    - De texto a clave morse:     fuelui Me gusta el pan
;    - De clave morse a texto:     fuelui -- *   --* **- *** - *-   * *-**   *--* *- -*
;    El programa detecta automaticamente si el input es texto o morse.

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

; Analisis de resultados:
; A - Concluido con exito

;#########################################################################
Todo Segment
    Assume cs:Todo, ds:Todo, ss:Todo

    Org 100h

Start: Jmp Inicio

;-------------------------------------------------------------------------
; Datos
;-------------------------------------------------------------------------
    ; Buffer donde se construye la cadena traducida 
    Rotulo          db 1024 Dup (?)

    ; Tabla de codigos morse 
    MorseA          db "*-"
    MorseB          db "-***"
    MorseC          db "-*-*"
    MorseD          db "-**"
    MorseE          db "*"
    MorseF          db "**-*"
    MorseG          db "--*"
    MorseH          db "****"
    MorseI          db "**"
    MorseJ          db "*---"
    MorseK          db "-*-"
    MorseL          db "*-**"
    MorseM          db "--"
    MorseN          db "-*"
    MorseEnie       db "--*--"
    MorseO          db "---"
    MorseP          db "*--*"
    MorseQ          db "--*-"
    MorseR          db "*-*"
    MorseS          db "***"
    MorseT          db "-"
    MorseU          db "**-"
    MorseV          db "***-"
    MorseW          db "*--"
    MorseX          db "-**-"
    MorseY          db "-*--"
    MorseZ          db "--**"
    MorseEspacio    db " "          
    MorsePunto      db "*-*-*-"     
    MorseComa       db "--**--"     
    MorseInterr     db "**--**"     
    MorseApostrofe  db "*----*"     
    MorseExclam     db "-*-*--"     
    MorseSlash      db "-**-*"      
    MorseParAbre    db "-*--*"      
    MorseParCierra  db "-*--*-"     
    MorseAmper      db "*-***"      
    MorseColon      db "---***"     
    MorsePuntoComa  db "-*-*-*"     
    MorseIgual      db "-***-"      
    MorseMas        db "*-*-*"      
    MorseMenos      db "-****-"     
    MorseGuionBajo  db "**--*-"    
    MorseComillas   db "*-**-*"     
    MorseDolar      db "***-**-"    
    MorseArroba     db "*--*-*"     
    Morse1          db "*----"
    Morse2          db "**---"
    Morse3          db "***--"
    Morse4          db "****-"
    Morse5          db "*****"
    Morse6          db "-****"
    Morse7          db "--***"
    Morse8          db "---**"
    Morse9          db "----*"
    Morse0          db "-----"
    MorseUnknown    db "*-*-"

    ; Arbol binario de desmorseo 
    ; Raiz = 1; '*' -> hijo izquierdo (2*bx); '-' -> hijo derecho (2*bx + 1).
    ArbolMorse      db '?', '?'                                        
                    db 'e', 't'                                        
                    db 'i', 'a', 'n', 'm'                              
                    db 's', 'u', 'r', 'w', 'd', 'k', 'g', 'o'           
                    db 'h', 'v', 'f', '?', 'l', '?', 'p', 'j'          
                    db 'b', 'x', 'c', 'y', 'z', 'q', '?', '?'         
                    db '5', '4', '?', '3', '?', '?', '?', '2'          
                    db '&', '?', '+', '?', '?', '?', '?', '1'           
                    db '6', '=', '/', '?', '?', '?', '(', '?'          
                    db '7', '?', '?', 0A4h, '8', '?', '9', '0'         
                    db 12 Dup ('?')                                    
                    db '?', '_'                                         
                    db 4 Dup ('?')                                      
                    db '"'                                              
                    db 2 Dup ('?')                                     
                    db '.'                                             
                    db 4 Dup ('?')                                     
                    db '@'                                              
                    db 3 Dup ('?')                                    
                    db "'"                                             
                    db 2 Dup ('?')                                     
                    db '-'                                             
                    db 8 Dup ('?')                                     
                    db ';', '!'                                       
                    db '?'                                             
                    db ')'                                             
                    db 5 Dup ('?')                                    
                    db ','                                              
                    db 4 Dup ('?')                                     
                    db ':'                                            
                    db 16 Dup ('?')                                    
                    db '$'                                              

    ; Mensajes
    MsgBienvenida   db "IC3101 Arquitectura de Computadores, II Semestre 2026, Grupo 02", 13, 10
                    db "Morseador y Desmorseador (.COM) - Creador: Luis Fuentes", 13, 10, 13, 10, '$'

    MsgAyuda        db "Llamada invalida :/", 13, 10
                    db "Como usar el morseador / desmorseador:", 13, 10
                    db "1. Ingrese el texto o codigo morse junto a la llamada:", 13, 10
                    db "   Texto a morse: fuelui Me gusta el pan", 13, 10
                    db "   Morse a texto: fuelui -- *   --* **- *** - *-   * *-**   *--* *- -*", 13, 10
                    db "2. Presione Enter.", 13, 10, 13, 10
                    db "El programa detecta automaticamente si la entrada es texto o morse.", 13, 10
                    db "La clave morse usa * (punto) y - (raya) para formar cada caracter,", 13, 10
                    db "1 espacio entre letras y 3 espacios para separar palabras.", 13, 10
                    db "Por ejemplo: 'A' es *- y 'B' es -***", 13, 10
                    db "Caracteres no codificados se traducen como *-*- y ? ", 13, 10, '$'

    DejarEspacio    db 13, 10, 13, 10, '$'

;-------------------------------------------------------------------------
; Rutinas
;-------------------------------------------------------------------------

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;EscribirMorse
    ;Input:
    ;   si <- direccion del codigo morse a copiar
    ;   cx <- cantidad de caracteres del codigo
    ;   di <- indice actual de escritura en Rotulo
    ;Output:
    ;   Copia cx caracteres desde ds:[si] hacia Rotulo[di] y avanza di
    EscribirMorse Proc Near
    EscribirCharEnMorse:
        Mov ah, Byte Ptr [si]
        Mov Byte Ptr Rotulo[di], ah
        Inc di
        Inc si
        Loop EscribirCharEnMorse
        Ret
    EscribirMorse EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;AsignarDatosMorse
    ;Input:
    ;   al <- caracter ASCII (o 0A4h/0A5h para enie) a traducir
    ;Output:
    ;   si <- direccion de la secuencia morse correspondiente
    ;   cx <- longitud de dicha secuencia
    AsignarDatosMorse Proc Near
        Cmp al, '0'     ; Clasificacion ASCII por rangos
        Jge aux1
        Jmp EsSimbolo
    aux1:
        Cmp al, '9'
        Jg aux2
        Jmp EsNumero
    aux2:
        Cmp al, 'A'
        Jge aux3
        Jmp EsSimbolo
    aux3:
        Cmp al, 'Z'
        Jle EsMayuscula
        Cmp al, 'a'
        Jge aux4
        Jmp EsSimbolo
    aux4:
        Cmp al, 'z'
        Jle EsLetra
        Jmp EsSimbolo

    EsMayuscula:
        Or al, 20h      ; Normaliza mayusculas a minusculas ('A' -> 'a')
        Jmp EsLetra

    EsLetra:
        Cmp al, 'a'
        Jne EsB
        Mov cx, 2
        Lea si, MorseA
        Jmp FinAsignacion
    EsB:
        Cmp al, 'b'
        Jne EsCe
        Mov cx, 4
        Lea si, MorseB
        Jmp FinAsignacion
    EsCe:
        Cmp al, 'c'
        Jne EsD
        Mov cx, 4
        Lea si, MorseC
        Jmp FinAsignacion
    EsD:
        Cmp al, 'd'
        Jne EsE
        Mov cx, 3
        Lea si, MorseD
        Jmp FinAsignacion
    EsE:
        Cmp al, 'e'
        Jne EsF
        Mov cx, 1
        Lea si, MorseE
        Jmp FinAsignacion
    EsF:
        Cmp al, 'f'
        Jne EsG
        Mov cx, 4
        Lea si, MorseF
        Jmp FinAsignacion
    EsG:
        Cmp al, 'g'
        Jne EsH
        Mov cx, 3
        Lea si, MorseG
        Jmp FinAsignacion
    EsH:
        Cmp al, 'h'
        Jne EsIi
        Mov cx, 4
        Lea si, MorseH
        Jmp FinAsignacion
    EsIi:
        Cmp al, 'i'
        Jne EsJ
        Mov cx, 2
        Lea si, MorseI
        Jmp FinAsignacion
    EsJ:
        Cmp al, 'j'
        Jne EsK
        Mov cx, 4
        Lea si, MorseJ
        Jmp FinAsignacion
    EsK:
        Cmp al, 'k'
        Jne EsL
        Mov cx, 3
        Lea si, MorseK
        Jmp FinAsignacion
    EsL:
        Cmp al, 'l'
        Jne EsM
        Mov cx, 4
        Lea si, MorseL
        Jmp FinAsignacion
    EsM:
        Cmp al, 'm'
        Jne EsN
        Mov cx, 2
        Lea si, MorseM
        Jmp FinAsignacion
    EsN:
        Cmp al, 'n'
        Jne EsO
        Mov cx, 2
        Lea si, MorseN
        Jmp FinAsignacion
    EsO:
        Cmp al, 'o'
        Jne EsPe
        Mov cx, 3
        Lea si, MorseO
        Jmp FinAsignacion
    EsPe:
        Cmp al, 'p'
        Jne EsQ
        Mov cx, 4
        Lea si, MorseP
        Jmp FinAsignacion
    EsQ:
        Cmp al, 'q'
        Jne EsR
        Mov cx, 4
        Lea si, MorseQ
        Jmp FinAsignacion
    EsR:
        Cmp al, 'r'
        Jne EsS
        Mov cx, 3
        Lea si, MorseR
        Jmp FinAsignacion
    EsS:
        Cmp al, 's'
        Jne EsT
        Mov cx, 3
        Lea si, MorseS
        Jmp FinAsignacion
    EsT:
        Cmp al, 't'
        Jne EsU
        Mov cx, 1
        Lea si, MorseT
        Jmp FinAsignacion
    EsU:
        Cmp al, 'u'
        Jne EsV
        Mov cx, 3
        Lea si, MorseU
        Jmp FinAsignacion
    EsV:
        Cmp al, 'v'
        Jne EsW
        Mov cx, 4
        Lea si, MorseV
        Jmp FinAsignacion
    EsW:
        Cmp al, 'w'
        Jne EsX
        Mov cx, 3
        Lea si, MorseW
        Jmp FinAsignacion
    EsX:
        Cmp al, 'x'
        Jne EsY
        Mov cx, 4
        Lea si, MorseX
        Jmp FinAsignacion
    EsY:
        Cmp al, 'y'
        Jne EsZ
        Mov cx, 4
        Lea si, MorseY
        Jmp FinAsignacion
    EsZ:
        Mov cx, 4
        Lea si, MorseZ
        Jmp FinAsignacion

    EsNumero:
        Cmp al, '1'
        Jne Es2
        Mov cx, 5
        Lea si, Morse1
        Jmp FinAsignacion
    Es2:
        Cmp al, '2'
        Jne Es3
        Mov cx, 5
        Lea si, Morse2
        Jmp FinAsignacion
    Es3:
        Cmp al, '3'
        Jne Es4
        Mov cx, 5
        Lea si, Morse3
        Jmp FinAsignacion
    Es4:
        Cmp al, '4'
        Jne Es5
        Mov cx, 5
        Lea si, Morse4
        Jmp FinAsignacion
    Es5:
        Cmp al, '5'
        Jne Es6
        Mov cx, 5
        Lea si, Morse5
        Jmp FinAsignacion
    Es6:
        Cmp al, '6'
        Jne Es7
        Mov cx, 5
        Lea si, Morse6
        Jmp FinAsignacion
    Es7:
        Cmp al, '7'
        Jne Es8
        Mov cx, 5
        Lea si, Morse7
        Jmp FinAsignacion
    Es8:
        Cmp al, '8'
        Jne Es9
        Mov cx, 5
        Lea si, Morse8
        Jmp FinAsignacion
    Es9:
        Cmp al, '9'
        Jne Es0
        Mov cx, 5
        Lea si, Morse9
        Jmp FinAsignacion
    Es0:
        Mov cx, 5
        Lea si, Morse0
        Jmp FinAsignacion

    EsSimbolo:
        Cmp al, ' '
        Jne EsPunto
        Mov cx, 1       ; 1 espacio aqui + 1 separador de letra + 1 previo = 3 espacios
        Lea si, MorseEspacio
        Jmp FinAsignacion
    EsPunto:
        Cmp al, '.'
        Jne EsComa
        Mov cx, 6
        Lea si, MorsePunto
        Jmp FinAsignacion
    EsComa:
        Cmp al, ','
        Jne EsInterr
        Mov cx, 6
        Lea si, MorseComa
        Jmp FinAsignacion
    EsInterr:
        Cmp al, '?'
        Jne EsApostrofe
        Mov cx, 6
        Lea si, MorseInterr
        Jmp FinAsignacion
    EsApostrofe:
        Cmp al, "'"
        Jne EsExclam
        Mov cx, 6
        Lea si, MorseApostrofe
        Jmp FinAsignacion
    EsExclam:
        Cmp al, '!'
        Jne EsSlash
        Mov cx, 6
        Lea si, MorseExclam
        Jmp FinAsignacion
    EsSlash:
        Cmp al, '/'
        Jne EsParAbre
        Mov cx, 5
        Lea si, MorseSlash
        Jmp FinAsignacion
    EsParAbre:
        Cmp al, '('
        Jne EsParCierra
        Mov cx, 5
        Lea si, MorseParAbre
        Jmp FinAsignacion
    EsParCierra:
        Cmp al, ')'
        Jne EsAmper
        Mov cx, 6
        Lea si, MorseParCierra
        Jmp FinAsignacion
    EsAmper:
        Cmp al, '&'
        Jne EsColon
        Mov cx, 5
        Lea si, MorseAmper
        Jmp FinAsignacion
    EsColon:
        Cmp al, ':'
        Jne EsPuntoComa
        Mov cx, 6
        Lea si, MorseColon
        Jmp FinAsignacion
    EsPuntoComa:
        Cmp al, ';'
        Jne EsIgual
        Mov cx, 6
        Lea si, MorsePuntoComa
        Jmp FinAsignacion
    EsIgual:
        Cmp al, '='
        Jne EsMas
        Mov cx, 5
        Lea si, MorseIgual
        Jmp FinAsignacion
    EsMas:
        Cmp al, '+'
        Jne EsMenos
        Mov cx, 5
        Lea si, MorseMas
        Jmp FinAsignacion
    EsMenos:
        Cmp al, '-'
        Jne EsGuionBajo
        Mov cx, 6
        Lea si, MorseMenos
        Jmp FinAsignacion
    EsGuionBajo:
        Cmp al, '_'
        Jne EsComillas
        Mov cx, 6
        Lea si, MorseGuionBajo
        Jmp FinAsignacion
    EsComillas:
        Cmp al, '"'
        Jne EsDolar
        Mov cx, 6
        Lea si, MorseComillas
        Jmp FinAsignacion
    EsDolar:
        Cmp al, '$'
        Jne EsArroba
        Mov cx, 7
        Lea si, MorseDolar
        Jmp FinAsignacion
    EsArroba:
        Cmp al, '@'
        Jne EsEnieMin
        Mov cx, 6
        Lea si, MorseArroba
        Jmp FinAsignacion
    EsEnieMin:
        Cmp al, 0A4h
        Jne EsEnieMayu
        Mov cx, 5
        Lea si, MorseEnie
        Jmp FinAsignacion
    EsEnieMayu:
        Cmp al, 0A5h
        Jne EsUnknown
        Mov cx, 5
        Lea si, MorseEnie
        Jmp FinAsignacion
    EsUnknown:
        Mov cx, 4
        Lea si, MorseUnknown

    FinAsignacion:
        Ret
    AsignarDatosMorse EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DetectarModo
    ;Input:
    ;   si <- inicio del texto de entrada en el PSP (82h)
    ;   cx <- cantidad de caracteres a analizar 
    ;Output:
    ;   al <- 0 si solo contiene espacios
    ;         1 si es clave morse 
    ;         2 si es texto normal
    DetectarModo Proc Near
        Push si
        Push cx
        Xor dl, dl              ; dl = 1 cuando se detecta al menos un '*' o '-'
    DM_Ciclo:
        Mov al, Byte Ptr [si]
        Inc si
        Cmp al, ' '
        Je DM_Siguiente
        Cmp al, '*'
        Je DM_EsSigno
        Cmp al, '-'
        Je DM_EsSigno
        Mov al, 2               ; Cualquier otro caracter indica texto normal
        Jmp DM_Fin
    DM_EsSigno:
        Mov dl, 1
    DM_Siguiente:
        Loop DM_Ciclo

        Cmp dl, 0
        Je DM_SoloEspacios
        Mov al, 1
        Jmp DM_Fin
    DM_SoloEspacios:
        Xor al, al
    DM_Fin:
        Pop cx
        Pop si
        Ret
    DetectarModo EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;EmitirNodoArbol
    ;Input:
    ;   bx <- indice actual en ArbolMorse
    ;   di <- indice actual de escritura en Rotulo
    ;Output:
    ;   Escribe el caracter correspondiente de ArbolMorse[bx] (o '?' si bx > 137)
    ;   en Rotulo[di] e incrementa di
    EmitirNodoArbol Proc Near
        Cmp bx, 137
        Ja ENA_Invalido
        Mov al, Byte Ptr ArbolMorse[bx]
        Jmp ENA_Guardar
    ENA_Invalido:
        Mov al, '?'
    ENA_Guardar:
        Mov Byte Ptr Rotulo[di], al
        Inc di
        Ret
    EmitirNodoArbol EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;Desmorsear
    ;Input:
    ;   si <- inicio de la secuencia morse en el PSP (82h)
    ;   cx <- cantidad de caracteres de entrada
    ;Output:
    ;   Rotulo contiene el texto decodificado y di indica su longitud
    Desmorsear Proc Near
        Xor di, di
        Mov bx, 1               ; Comenzamos en la raiz del arbol (indice 1)
        Xor dh, dh              ; Contador de espacios consecutivos
    DMo_Ciclo:
        Mov al, Byte Ptr [si]
        Inc si

        Cmp al, '*'             ; Punto -> hijo izquierdo (2*bx)
        Jne DMo_CheckGuion
        Xor dh, dh
        Cmp bx, 138
        Jae DMo_Siguiente
        Shl bx, 1
        Jmp DMo_Siguiente

    DMo_CheckGuion:
        Cmp al, '-'             ; Raya -> hijo derecho (2*bx + 1)
        Jne DMo_EsEspacio
        Xor dh, dh
        Cmp bx, 138
        Jae DMo_Siguiente
        Shl bx, 1
        Inc bx
        Jmp DMo_Siguiente

    DMo_EsEspacio:
        Cmp bx, 1               ; Fin de un simbolo morse: emitimos su caracter
        Jbe DMo_EspacioExtra
        Call EmitirNodoArbol
        Mov bx, 1
        Mov dh, 1               ; 1er espacio: separador de letra
        Jmp DMo_Siguiente

    DMo_EspacioExtra:
        Cmp di, 0               ; Ignoramos espacios iniciales antes del primer simbolo
        Je DMo_Siguiente
        Inc dh
        Cmp dh, 2               ; 2do espacio: separador de palabra en texto
        Jne DMo_CheckTres
        Mov Byte Ptr Rotulo[di], ' '
        Inc di
        Jmp DMo_Siguiente

    DMo_CheckTres:
        Cmp dh, 3               ; 3er espacio: completa el grupo de 3 espacios por palabra
        Jne DMo_Siguiente
        Mov dh, 1

    DMo_Siguiente:
        Loop DMo_Ciclo

        Cmp bx, 1               ; Emitimos el ultimo simbolo si quedo pendiente
        Jbe DMo_Fin
        Call EmitirNodoArbol

    DMo_Fin:
        Ret
    Desmorsear EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ImprimirRotulo
    ;Input:
    ;   di <- cantidad de caracteres almacenados en Rotulo
    ;Output:
    ;   Despliega en pantalla los di caracteres de Rotulo (permite imprimir '$')
    ImprimirRotulo Proc Near
        Cmp di, 0
        Je IR_Fin
        Mov cx, di
        Xor si, si
        Mov ah, 02h
    IR_Ciclo:
        Mov dl, Byte Ptr Rotulo[si]
        Int 21h
        Inc si
        Loop IR_Ciclo
    IR_Fin:
        Ret
    ImprimirRotulo EndP

;-------------------------------------------------------------------------
; Programa principal
;-------------------------------------------------------------------------
Inicio:
    ; En un .COM, CS = DS = ES = SS apuntan al mismo segmento (PSP + codigo + datos)
    Mov si, 80h
    Mov cl, Byte Ptr [si]       ; Largo del input del psp
    Xor ch, ch
    Cmp cx, 1                   ; Sin parametros mostrar ayuda
    Jle SinEntrada

    Dec cx                      ; Descontamos el espacio separador en 81h
    Mov si, 82h                 ; Primer caracter de la entrada del usuario

    Call DetectarModo           ; al: 0 = solo espacios, 1 = morse, 2 = texto
    Cmp al, 0
    Je SinEntrada

    Push ax                     ; Guardamos el modo mientras imprimimos el acerca de
    Mov ah, 09h
    Lea dx, MsgBienvenida
    Int 21h
    Pop ax

    Cmp al, 1
    Je ModoMorseATexto

ModoTextoAMorse:
    Xor di, di
IterarTexto:
    Mov al, Byte Ptr [si]
    Inc si
    Push cx
    Push si
    Call AsignarDatosMorse
    Call EscribirMorse
    Mov Byte Ptr Rotulo[di], ' '
    Inc di
    Pop si
    Pop cx
    Loop IterarTexto
    Jmp MostrarResultado

ModoMorseATexto:
    Call Desmorsear

MostrarResultado:
    Call ImprimirRotulo
    Jmp Finalizar

SinEntrada:
    Mov ah, 09h
    Lea dx, MsgAyuda
    Int 21h

Finalizar:
    Mov ah, 09h
    Lea dx, DejarEspacio
    Int 21h

    Mov ax, 4C00h               ; Protocolo de finalizacion del programa
    Int 21h

Todo EndS

End Start
