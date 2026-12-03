; Documentacion Morseador
; ITCR
; IC3101 Arquitectura de Computadores
; Segundo Semestre 2026
; Estudiante: Luis Carlos Fuentes Calvo 2026106554

; Manua de usuario:
; 1.Debe tener DOSBox instalado, al igual que una carpeta que contenga TASM.exe y TLINK.exe, en la misma carpeta donde esta guardado este archivo
; 2. En la linea de comandos de DOSBox debe usar el comando mount para montar el DOSBox en la carpeta con este archivo, Tasm y tlink
; 3. Escriba en la linea de comandos: tasm fuelui
; 4. Escriba en la linea de comandos: tlink fuelui
; 5. Ejecute el archivo: fuelui <texto a traducir>

; Analisis de resultados
;A - Concluído con éxito





Datos Segment

    Rotulo db 128 Dup ( ? ) ;Creo un espacio vacio donde guardar el string final
    MorseA db "*-"          
    MorseB db "-***"        ;Guardo en memoria las truaducciones de morse que luego seran leidas
    MorseC db "-*-*"
    MorseD db "-**"
    MorseE db "*"
    MorseF db "**-*"
    MorseG db "--*"
    MorseH db "****"
    MorseI db "**"
    MorseJ db "*---"
    MorseK db "-*-"
    MorseL db "*-**"
    MorseM db "--"
    MorseN db "-*"
    MorseEnie db "--*--"
    MorseO db "---"
    MorseP db "*--*"
    MorseQ db "--*-"
    MorseR db "*-*"
    MorseS db "***"
    MorseT db "-"
    MorseU db "**-"
    MorseV db "***-"
    MorseW db "*--"
    MorseX db "-**-"
    MorseY db "-*--"
    MorseZ db "--**"
    MorseEspacio db "  "
    MorsePunto db "*-*-*-"      ; .
    MorseComa db "--**--"       ; ,
    MorseInterr db "**--**"     ; ?
    MorseApostrofe db "*----*"  ; '
    MorseExclam db "-*-*--"     ; !
    MorseSlash db "-**-*"       ; /
    MorseParAbre db "-*--*"     ; (
    MorseParCierra db "-*--*-"  ; )
    MorseAmper db "*-***"       ; &
    MorseColon db "---***"      ; :
    MorsePuntoComa db "-*-*-*"  ; ;
    MorseIgual db "-***-"       ; = 
    MorseMas db "*-*-*"         ; +
    MorseMenos db "-****-"      ; - 
    MorseGuionBajo db "**--*-"  ; _
    MorseComillas db "*-**-*"   ; "
    MorseDolar db "***-**-"     ; $
    MorseArroba db "*--*-*"     ; @
    Morse1 db "*----"
    Morse2 db "**---"
    Morse3 db "***--"
    Morse4 db "****-"
    Morse5 db "*****"
    Morse6 db "-****"
    Morse7 db "--***"
    Morse8 db "---**"
    Morse9 db "----*"
    Morse0 db "-----"
    MorseUnknown db "*-*-"

    MsgBienvenida   db "Arquitectura de computadores, II semestre 2026, grupo 02, "
                    db "Creador: Luis Fuentes", 10, 13
                    db "Gracias por usar el morseador! "
                    db "Su traduccion:",10,13, 10, 13, '$'

    MsgAyuda        db "Llamada invalida :/", 10, 13
                    db "Como usar el morseador:", 10, 13
                    db "1. Ingrese el texto a traducir junto a la llamada", 10, 13
                    db 10, 13
                    db "   Ejemplo: <nombre del archivo> Me gustan las naranjas", 10, 13
                    db 10,13
                    db "2. Precione Enter",10, 13
                    db 10, 13
                    db "seguidamente se estara mostrando el resultado de la traduccion a morse", 10, 13
                    db "Este sistema utiliza * y - para formar cada caracter.", 10, 13
                    db "Por ejemplo, la letra 'A' se representa como *-, mientras que la 'B' se codifica como -***",10, 13
                    db '$'

    DejarEspacio db 10, 13, 10, 13, '$'


Datos EndS


Pila Segment Stack 'stack'
    dw 256 Dup(?) ;Asigno el espacio en pila
Pila EndS


Codigo Segment
    Assume CS:Codigo, SS:Pila, DS:Datos


EscribirMorse Proc Near

    EscribirCharEnMorse:
        Mov ah, Byte ptr ds:[si]
        Mov Byte Ptr Rotulo[di], ah 
        Inc di
        Inc si
    Loop EscribirCharEnMorse

    ret
EscribirMorse EndP


AsignarDatosMorse Proc Near ;Traduce el char 
    
    Cmp al, '0'     ;Utilizamos la tabla ASCII para clasificar los char y brincar al lugar adecuado
    Jge aux1
    Jmp EsSimbolo 
    aux1:       
    Cmp al, '9'
    jg aux2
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
    or al, 20h      ;Cambia las mayusculas a minusculas, 'A' (0100 0001) or 20h (0010 0000) → 0110 0001 = 'a'
    Jmp EsLetra

EsLetra:

    Cmp al, 'a'     
    Jne EsB         ;Si al no contiene a 'a' salta a comprobar el siguiente char
    Mov cx, 2       ;Asigna el numero de veces que el loop en EscribirCharMorse debe repetirse (una vez por * o -)
    Lea si, MorseA   ;Direcciona si al espacio en memoria donde esta la traduccion de 'a' 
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

    cmp al, ' '
    Jne EsPunto
    mov cx, 2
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


Main: 

    Mov ax, ds      ;Guardo informacion del PSP en es (aqui esta el largo de del input del usuario <80h>, y el string <81h>
    Mov es, ax 

    Mov ax, Pila    ;Protocolo inicializacion
    Mov ss, ax 
    Mov ax, Datos 
    Mov ds, ax 

    Mov si, 80h                   
    Mov cl, Byte Ptr es:[si]    ;Asigna el largo del input a cl  guardado en es:[80h]      
    Xor ch, ch                  ;Asigna 0 a ch
    Dec cx              ;Resta 1 al counter para descontar el espacio inicial entre el nombre del programa y la entrada 
    Inc si              ;Pasamos si a 81h
    Xor di, di          ;Asigna 0 al di para que itere sobre Rotulo

    Cmp cl, 1           ;Si no hay entrada escribir mensaje de ayuda y saltarse todo
    Jl SinEntrada

    Mov ah, 09h         ;Imprimir mensaje de bienvenida
    Lea dx, MsgBienvenida
    Int 21h
  
    IterarTexto:    
        Inc si                          
        Mov al, Byte Ptr es:[si]        ;Asigno a al el char que este en es:[si] (input)        
        push cx                         ;Guardo el valor de  cx y si, porque lo utilizare en EscribirMorse
        push si
        Call AsignarDatosMorse          ;Funcion que asigna datos a cx y si segun el char para escribirMorse funcione
        Call EscribirMorse              ;Funcion que escribe en Rotulo
        Mov Byte Ptr Rotulo[di], ' '    ;Espacio despues del char
        Inc di
        pop si
        pop cx                          ;Recupero el valor de cx y si                                 
    Loop IterarTexto 


    Mov Byte Ptr Rotulo[di], "$" ;le mueve un $ para indicar su final 

    ;el 13 y el 10 juntos imprimen un cambio de línea 
    Mov dl, 13 
    Mov ah, 02h 
    Int 21h 
    Mov dl, 10 
    Int 21h 
 
    ;llama a la instrucción que despliega lo que apunta dx 
    Mov ah, 09h 
    Lea dx, Rotulo 
    Int 21h 
    Jmp Finalizar

    SinEntrada:
    Mov ah, 09h         ;Imprimir mensaje de ayuda
    Lea dx, MsgAyuda
    Int 21h
                        

    Finalizar:
    Mov ah, 09h         ;Imprimir espacio para hacerlo visible
    Lea dx, DejarEspacio
    Int 21h
    
    Mov ax, 4C00h   ; Protocolo de finalizacion del programa
    Int 21h
    

Codigo EndS

End Main