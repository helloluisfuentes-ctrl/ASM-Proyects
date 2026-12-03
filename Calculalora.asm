;
; Documentacion CALCULALORA
; ITCR
; IC3101 Arquitectura de Computadores
; Segundo Semestre 2026
; Estudiante: Luis Carlos Fuentes Calvo 2026106554

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

; Manual de usuario:
;1. Haber ensamblado y enlazado el archivo en DOSBox
;2. Introducir la entrada de la siguiente forma"
;
;       FueLui C PIE + D365         a: Idioma       d: Operador   
;              ^ ^ ^ ^ ^ ^          b: Base 1       e: Base 2
;              a b c d e f          c: Operando 1   f: Operando 2
;
;3. Enter
;4. Datos sobre las bases
;       
;       Decimales  (D): 0 1 2 3 4 5 6 7 8 9
;       Vocumeros  (P): O I U E A
;       Rithumeros (G): O B K T A P D G C S R L H M

; - - - - - - - -- - - - - - - - - - - - - - - - - - - - - - - - - - -  -

;Analisis de resultados
;
;   B - Concluido con problemas pequeños
;       *No me atrevi a escribir el croata con sus caracteres originales, segun entiendo si no son ascii puede que funcionen en un dispositvo de forma diferente a otro
;       *Hay una irregularidad del croata que no tome en cuenta, Dependiendo del numero en las unidades de millar se escribe "tisuća" o "tisuće" despues de este, este programa solo utiliza "tisuća"
;
;****************************************************************************************************************************************************************************************************
Datos Segment

;**Mensajes**
    MsgAyuda    db "MENU DE AYUDA:", 0Ah, 0Dh
                db "La entrada debe llamarse junto al ejecutable de la siguiente forma:", 0Ah, 0Dh
                db 0Ah, 0Dh
                db "       FueLui C PIE + D365         a: Idioma       d: Operador", 0Ah, 0Dh   
                db "              ^ ^ ^ ^ ^ ^          b: Base 1       e: Base 2", 0Ah, 0Dh
                db "              a b c d e f          c: Operando 1   f: Operando 2",0Ah, 0Dh
                db 0Ah, 0Dh
                db "Datos sobre las bases", 0Ah, 0Dh
                db 0Ah, 0Dh      
                db "      Decimales  (D): 0 1 2 3 4 5 6 7 8 9", 0Ah, 0Dh
                db "      Vocumeros  (P): O I U E A", 0Ah, 0Dh
                db "      Rithumeros (G): O B K T A P D G C S R L H M", 0Ah, 0Dh
                db 0Ah, 0Dh, '$'
    MsgMiniAcercaDe db "CALCULALORA! Una calculadora parlanchina (Version espanola y croata)", 0Ah, 0Dh
             db "Tarea para ARKY 2026 por Luis Fuentes", 0Ah, 0Dh, '$'
    ErrorIdioma db "Error! El idioma es invalido :/", '$'
    ErrorEspacio db "Error! espacio faltante :/", '$'
    ErrorBase db "Error! Base Invalida :/", '$'
    ErrorSinOperando db "Error! Falta un operando :/", '$'
    ErrorOperadorInvalido db "Error! El operador es invalido :/", '$'
    ErrorOperandoInvalido db "Error! El operando es invalido :/", '$'
    ErrorDecimalInvalido db "Error! El decimal es invalido :/", '$'
    ErrorVocumeroInvalido db "Error! El Vocumero es invalido :/", '$'
    ErrorRithumeroInvalido db "Error! El rithumero invalido :/", '$'
    ErrorDivisorCero db "Error! El divisor no puede ser cero :/", '$'
    CambioDeLinea db 0Ah, 0Dh, '$'

;**Almacenar entrada**
    Idioma db ?
    Operador db ?
    Base1 db ?
    Base2 db ?
    Operando1 db 128 Dup (?)
    Operando2 db 128 Dup (?)
    TamOp1 db 0
    TamOp2 db 0
    EsUnaria db 0       ;Sirve para un flag, si es unaria (incremento o decremento) no hay que leer el siguiente operando

;**Formas decimales de los operandos y el resultado
    Op1Dec dw ?
    Op2Dec dw ?
    ResultadoDec dw ?
    Op1DecTam dw ?
    Op2DecTam dw ?
    ResultadoDecTam dw ?

;**Output**
    Op1Ascii db 128 Dup (?)
    Op2Ascii db 128 Dup (?)
    ResultadoAscii db 128 Dup (?)   ;Se utiliza de guia para escribir en palabras
    MasToPrint db " + ", '$'
    MenosToPrint db " - ", '$'
    MulToPrint db " * ", '$'
    CocienteToPrint db " / ", '$'
    ResiduoToPrint db " % ", '$'
    IncToPrint db " ++", '$'
    DecToPrint db " --", '$'
    IgualToPrint db " = ", '$'

;**Numeros en espanol - unidades (0-29, palabras individuales)
    U00 db "cero",' ','$'
    U01 db "uno",' ','$'
    U02 db "dos",' ','$'
    U03 db "tres",' ','$'
    U04 db "cuatro",' ','$'
    U05 db "cinco",' ','$'
    U06 db "seis",' ','$'
    U07 db "siete",' ','$'
    U08 db "ocho",' ','$'
    U09 db "nueve",' ','$'
    U10 db "diez",' ','$'
    U11 db "once",' ','$'
    U12 db "doce",' ','$'
    U13 db "trece",' ','$'
    U14 db "catorce",' ','$'
    U15 db "quince",' ','$'
    U16 db "dieciseis",' ','$'
    U17 db "diecisiete",' ','$'
    U18 db "dieciocho",' ','$'
    U19 db "diecinueve",' ','$'
    U20 db "veinte",' ','$'
    U21 db "veintiuno",' ','$'
    U22 db "veintidos",' ','$'
    U23 db "veintitres",' ','$'
    U24 db "veinticuatro",' ','$'
    U25 db "veinticinco",' ','$'
    U26 db "veintiseis",' ','$'
    U27 db "veintisiete",' ','$'
    U28 db "veintiocho",' ','$'
    U29 db "veintinueve",' ','$'

    TablaUnidades dw offset U00, offset U01, offset U02, offset U03, offset U04
                  dw offset U05, offset U06, offset U07, offset U08, offset U09
                  dw offset U10, offset U11, offset U12, offset U13, offset U14
                  dw offset U15, offset U16, offset U17, offset U18, offset U19
                  dw offset U20, offset U21, offset U22, offset U23, offset U24
                  dw offset U25, offset U26, offset U27, offset U28, offset U29

;**Decenas (30, 40, ... 90)
    D3 db "treinta",' ','$'
    D4 db "cuarenta",' ','$'
    D5 db "cincuenta",' ','$'
    D6 db "sesenta",' ','$'
    D7 db "setenta",' ','$'
    D8 db "ochenta",' ','$'
    D9 db "noventa",' ','$'

    TablaDecenas dw 0, 0, 0, offset D3, offset D4, offset D5, offset D6, offset D7, offset D8, offset D9

;**Centenas 
    Cien db "cien",' ','$'
    C1 db "ciento",' ','$'
    C2 db "doscientos",' ','$'
    C3 db "trescientos",' ','$'
    C4 db "cuatrocientos",' ','$'
    C5 db "quinientos",' ','$'
    C6 db "seiscientos",' ','$'
    C7 db "setecientos",' ','$'
    C8 db "ochocientos",' ','$'
    C9 db "novecientos",' ','$'

    ;TablaCentenas[0]=C1 (digito 1), por eso EsPos3 hace Dec al antes de indexar
    TablaCentenas dw offset C1, offset C2, offset C3, offset C4, offset C5, offset C6, offset C7, offset C8, offset C9

;**Miles y conectores
    Mil db "mil",' ', '$'
    UnMil db "un mil",' ', '$'
    MsgY db "y ", '$'


;**Unidades croatas, e irregulares
    CU00 db "nula",' ','$'
    CU01 db "jedan",' ','$'
    CU02 db "dva",' ','$'
    CU03 db "tri",' ','$'
    CU04 db "cetiri",' ','$'
    CU05 db "pet",' ','$'
    CU06 db "sest",' ','$'
    CU07 db "sedam",' ','$'
    CU08 db "osam",' ','$'
    CU09 db "devet",' ','$'
    CU10 db "deset",' ','$'
    CU11 db "jedanaest",' ','$'
    CU12 db "dvanaest",' ','$'
    CU13 db "trinaest",' ','$'
    CU14 db "cetrnaest",' ','$'
    CU15 db "petnaest",' ','$'
    CU16 db "sesnaest",' ','$'
    CU17 db "sedamnaest",' ','$'
    CU18 db "osamnaest",' ','$'
    CU19 db "devetnaest",' ','$'

    TablaCUnidades dw offset CU00, offset CU01, offset CU02, offset CU03, offset CU04
                   dw offset CU05, offset CU06, offset CU07, offset CU08, offset CU09
                   dw offset CU10, offset CU11, offset CU12, offset CU13, offset CU14
                   dw offset CU15, offset CU16, offset CU17, offset CU18, offset CU19

;**Decenas croatas
    CD2 db "dvadeset",' ','$'
    CD3 db "trideset",' ','$'
    CD4 db "cetrdeset",' ','$'
    CD5 db "pedeset",' ','$'
    CD6 db "sezdeset",' ','$'
    CD7 db "sedamdeset",' ','$'
    CD8 db "osamdeset",' ','$'
    CD9 db "devedeset",' ','$'

    TablaCDecenas dw 0, 0, offset CD2, offset CD3, offset CD4, offset CD5, offset CD6, offset CD7, offset CD8, offset CD9

;**centenas croatas
    CC1 db "sto",' ','$'
    CC2 db "dvjesto",' ','$'
    CC3 db "tristo",' ','$'
    CC4 db "cetristo",' ','$'
    CC5 db "petsto",' ','$'
    CC6 db "sesto",' ','$'
    CC7 db "sedamsto",' ','$'
    CC8 db "osamsto",' ','$'
    CC9 db "devetsto",' ','$'

    ;TablaCCentenas[0]=CC1 (digito 1), mismo offset por uno que en espanol
    TablaCCentenas dw offset CC1, offset CC2, offset CC3, offset CC4, offset CC5, offset CC6, offset CC7, offset CC8, offset CC9

;**conectores croatas
    CMil db "tisuca",' ', '$'
    MsgI db "i", ' ', '$'
Datos EndS
;=================================================================================



;=================================================================================
Pila Segment Stack 'stack'
    dw 256 Dup (?)
Pila EndS
;=================================================================================



;=================================================================================
Codigo Segment
    Assume DS:Datos, SS:Pila, CS:Codigo
;.................................................................................
; **Rutinas**
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
ImprimirMsg Proc Near ;Lee la variabl msg a la que apunta bx
    Mov ah, 09h         
    Lea dx, [bx]
    Int 21h
    ret
ImprimirMsg EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
ComprobarEntrada Proc Near ;Comprueba que se haya ingresado input
    Mov al, Byte Ptr es:[80h]
    Test al, al                 ;Comprueba si el largo es cero o no
    Jnz Zzz

    Lea bx, MsgAyuda            ;Si es cero
    Call ImprimirMsg
    Jmp FinalizarPrograma
Zzz:                            ;Si no es cero
    ret
ComprobarEntrada EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
ComprobarEspacio Proc Near  ;Comprueba que haya un espacio
    Cmp Byte Ptr es:[si], 20h  ;el espacio debe estar en la posicion del si
    je Yyy

    Lea bx, ErrorEspacio    ;si no hay espacio
    Call ImprimirMsg
    Jmp FinalizarPrograma
Yyy:
    ret
ComprobarEspacio EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
DeterminarIdioma Proc Near
    Mov al, Byte Ptr es:[si]    ;Mueve a al la primera letra del input
    Cmp al, 0A4h                 ; Si es ñ
    je EsEspanol
    Cmp al, 0A5h                 ; Si es Ñ
    je EsEspanol
    Cmp al, 63h                  ; Si es c
    je EsCroata
    Cmp al, 43h                  ; Si es C
    je EsCroata
    
    Lea bx, ErrorIdioma          ; Si es un caracter diferente
    Call ImprimirMsg    
    Jmp FinalizarPrograma

EsEspanol:
    Mov Idioma, 0A4h ;  ñ  
    ret
EsCroata:
    Mov Idioma, 63h ;  c
    ret
DeterminarIdioma EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
DeterminarOperador Proc Near    ;Determina el operador y lo guarda en Operador
    Mov al, Byte Ptr es:[si]    ;Mueve a al el al que apunta si char 
    Cmp al, '+'                
    je ComprobarEsIncrementoOSuma ; llama para ver si es + o ++
    Cmp al, '-'                 
    je ComprobarEsDecrementoOResta ; llama para ver si es - o --
    Cmp al, '*'                 
    je EsMul
    Cmp al, '/'                  
    je EsDiv
    Cmp al, '%'                  
    je EsModulo

    Jmp OperadorInvalido

ComprobarEsIncrementoOSuma:
    Inc si
    Mov al, Byte Ptr es:[si]    
    Cmp al, '+'
    je EsIncremento ;si es ++

    Dec si
    Mov Operador, '+'
    ret
EsIncremento:
    Mov Operador, 'i'
    Add EsUnaria, 1
    ret

ComprobarEsDecrementoOResta:
    Inc si
    Mov al, Byte Ptr es:[si] 
    Cmp al, '-'
    je EsDecremento     ;si es --

    Dec si 
    Mov Operador, '-'
    ret
EsDecremento:
    Mov Operador, 'd'
    Add EsUnaria, 1
    ret

EsMul:
    Mov Operador, '*'
    ret

EsDiv:
    Mov Operador, '/'
    ret

EsModulo:              
    Mov Operador, '%'
    ret

OperadorInvalido:
    Lea bx, ErrorOperadorInvalido
    Call ImprimirMsg
    Jmp FinalizarPrograma
DeterminarOperador EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
DeterminarBase Proc Near            ;Determina la base y la guarda en Base1 o Base2 (a la que apunte bx)
    Mov al, Byte Ptr es:[si] 
    or al, 20h                      ;Cambia las mayusculas a minusculas, 'A' (0100 0001) or 20h (0010 0000) → 0110 0001 = 'a'
    Cmp al, 'd'                    ; Si es d (decimal)
    je EsBaseValida
    Cmp al, 'p'                    ; Si es p (pequena: vocumeros)
    je EsBaseValida
    Cmp al, 'g'                    ; Si es g (grande: rithumeros)
    je EsBaseValida

    Lea bx, ErrorBase          ; Si es un caracter diferente
    Call ImprimirMsg    
    Jmp FinalizarPrograma

EsBaseValida:
    Mov Byte Ptr [bx], al       ; en bx esta guardado base1 o base1
    ret
DeterminarBase EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
GuardarOperando Proc Near           ;Determina el operando, lo guarda en Operando1 o Operando2 (bx), y su tamano en TamOp1 o TamOp2 (bp)
www:Mov al, Byte Ptr es:[si] ;Muevo a al el siguiente digito
    Cmp al, ' '
    je FinOperando          ;si llega a espacio es porque termino el operando
    Cmp al, 0Dh             ; tambien termina si llega al final de la linea (Enter)
    je FinOperando

    Mov Byte Ptr ds:[bx+di], al  ;en bx esta operando1 o operando2, usamos su offset mas di
    Inc si
    Inc di
    Jmp www

FinOperando:
    Cmp di, 0   
    je SinOperando      ;Si no se conto ningun digito

    Mov ax, di
    Mov Byte Ptr ds:[bp], al    ; en bp esta guardado TamOp1 o TamOp2
    ret

SinOperando:
    Lea bx, ErrorSinOperando
    Call ImprimirMsg
    Jmp FinalizarPrograma
GuardarOperando EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
TraducirOperando Proc Near  ;Basado en la base (dl), llama al procedimiento de traduccion pertinente
    Cmp dl, 'd'                 ;decimal ascii a decimal natural
    Jne ttt

    Call TraducirDecimal
    ret
ttt:
    Cmp dl, 'p'                 ;Vocumero a decimal
    Jne sss

    Call TraducirVocumero
    ret
sss:                        ;Rithumero a decimal
    Call TraducirRithumero  ;La base ya fue previamente comprobada, entonces solo puede tener 3 posibles valores
    ret
TraducirOperando EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
TraducirDecimal Proc Near   ;Traduce el input de numeros ascii (bx) a numeros enteros en decimal, los guarda en Op1Dec o Op2Dec (ds:[bp])
    Xor ax, ax                      ; ax = acumulador, empieza en 0
    Xor si, si                      ; si = indice dentro del buffer

LoopTraduccionDecimal:              ;El largo del numero fue guardado en cx
    Mov dx, 10
    Mul dx                ; ax = ax * 10  (dx:ax = ax * 10) Multiplico ax por 10 para agregar el espacio de mi nuevo numero

    Mov dl, Byte Ptr ds:[bx+si]     ;Guarda el caracter en dl

    Cmp dl, 30h                     ;Comprueba que sea un numero ascii
    jb DecimalInvalido
    Cmp dl, 39h
    ja DecimalInvalido

    Sub dl, '0'                     ;Traduce el caracter a decimal

    Xor dh, dh                      
    Add ax, dx                      ; Suma el nuevo digito a ax

    Inc si
Loop LoopTraduccionDecimal
    Mov Word Ptr ds:[bp], ax        ;Lo guarda en Op1Dec o Op2Dec 
    ret
DecimalInvalido:
    Lea bx, ErrorDecimalInvalido
    Call ImprimirMsg
    Jmp FinalizarPrograma
TraducirDecimal EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
TraducirVocumero Proc Near  ;Traduce el input de vocumeros a numeros enteros en decimal, los guarda en Op1Dec o Op2Dec (ds:[bp])
    Xor ax, ax                      ; ax = acumulador, empieza en 0
    Xor si, si                      ; si = indice dentro del buffer

LoopTraduccionVocumero:
    Mov dx, 5                       ;Los vocumeros son como contar en base 5
    Mul dx                          ; ax = ax * 5  (dx:ax = ax * 5) Multiplico ax por 5 (la base)

    Mov dl, Byte Ptr ds:[bx+si]

    or dl, 20h                      ;Cambia las mayusculas a minusculas, 'A' (0100 0001) or 20h (0010 0000) → 0110 0001 = 'a'
    Cmp dl, 'o'                     ;Traduzco los vocumeros
    Jne ProbarI
    Mov dl, 0
    Jmp FinTraducirVocumero
    ProbarI:
    Cmp dl, 'i'
    Jne ProbarU
    Mov dl, 1
    Jmp FinTraducirVocumero
    ProbarU:
    Cmp dl, 'u'
    Jne ProbarE
    Mov dl, 2
    Jmp FinTraducirVocumero
    ProbarE:
    Cmp dl, 'e'
    Jne ProbarA
    Mov dl, 3
    Jmp FinTraducirVocumero
    ProbarA:
    Cmp dl, 'a'
    Jne VocumeroInvalido
    Mov dl, 4

    FinTraducirVocumero:
    Xor dh, dh                      
    Add ax, dx                      ; Suma el nuevo digito a ax

    Inc si
Loop LoopTraduccionVocumero
    Mov Word Ptr ds:[bp], ax        ;Lo guarda en Op1Dec o Op2Dec 
    ret
VocumeroInvalido:
    Lea bx, ErrorVocumeroInvalido
    Call ImprimirMsg
    Jmp FinalizarPrograma
TraducirVocumero EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
; o b k   t a p    d g c   s r l   h m
TraducirRithumero Proc Near ;Traduce el input de rithumeros a numeros enteros en decimal, los guarda en Op1Dec o Op2Dec
    Xor ax, ax                      ; ax = acumulador, empieza en 0
    Xor si, si                      ; si = indice dentro del buffer

LoopTraduccionRithumero:
    Mov dx, 14                       ;Los rithumeros son como contar en base 14
    Mul dx                          ; ax = ax * 14  (dx:ax = ax * 14) Multiplico ax por 14 (la base)

    Mov dl, Byte Ptr ds:[bx+si]

    or dl, 20h                      ;Cambia las mayusculas a minusculas, 'A' (0100 0001) or 20h (0010 0000) → 0110 0001 = 'a'
    Cmp dl, 'o'                     ;Traduzco los rithumeros
    Jne TestB
    Mov dl, 0
    Jmp FinTraducirRithumero
    TestB:
    Cmp dl, 'b'
    Jne TestK
    Mov dl, 1
    Jmp FinTraducirRithumero
    TestK:
    Cmp dl, 'k'
    Jne TestT
    Mov dl, 2
    Jmp FinTraducirRithumero
    TestT:
    Cmp dl, 't'
    Jne TestA
    Mov dl, 3
    Jmp FinTraducirRithumero
    TestA:
    Cmp dl, 'a'
    Jne TestP
    Mov dl, 4
    Jmp FinTraducirRithumero
    TestP:
    Cmp dl, 'p'
    Jne TestD
    Mov dl, 5
    Jmp FinTraducirRithumero
    TestD:
    Cmp dl, 'd'
    Jne TestG
    Mov dl, 6
    Jmp FinTraducirRithumero
    TestG:
    Cmp dl, 'g'
    Jne TestC
    Mov dl, 7
    Jmp FinTraducirRithumero
    TestC:
    Cmp dl, 'c'
    Jne TestS
    Mov dl, 8
    Jmp FinTraducirRithumero
    TestS:
    Cmp dl, 's'
    Jne TestR
    Mov dl, 9
    Jmp FinTraducirRithumero
    TestR:
    Cmp dl, 'r'
    Jne TestL
    Mov dl, 10
    Jmp FinTraducirRithumero
    TestL:
    Cmp dl, 'l'
    Jne TestH
    Mov dl, 11
    Jmp FinTraducirRithumero
    TestH:
    Cmp dl, 'h'
    Jne TestM
    Mov dl, 12
    Jmp FinTraducirRithumero
    TestM:
    Cmp dl, 'm'
    Jne RithumeroInvalido
    Mov dl, 13
    
    FinTraducirRithumero:
    Xor dh, dh                      
    Add ax, dx                      ; Suma el nuevo digito a ax

    Inc si

    Dec cx
    Cmp cx, 0
    Jna ppp
    Jmp LoopTraduccionRithumero

ppp:
    Mov Word Ptr ds:[bp], ax        ;Lo guarda en Op1Dec o Op2Dec 
    ret
RithumeroInvalido:
    Lea bx, ErrorRithumeroInvalido
    Call ImprimirMsg
    Jmp FinalizarPrograma
TraducirRithumero EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
CalcularResultado Proc Near
    Mov ax, Op1Dec

    Mov bl, Operador
    Cmp bl, '+'
    je Sumar
    Cmp bl, '-'
    je Restar
    Cmp bl, '*'
    je Multiplicar
    Cmp bl, '/'
    je Cociente
    Cmp bl, '%'
    je Residuo
    Cmp bl, 'i'
    je Incrementar
    Cmp bl, 'd'
    je Decrementar

Sumar:
    Add ax, Op2Dec           ;Op1 + Op2
    Mov ResultadoDec, ax
    ret
Restar:
    Sub ax, Op2Dec           ;Op1 - Op2
    Mov ResultadoDec, ax
    ret
Multiplicar:
    Mov bx, Op2Dec
    Mul bx                      ; ax (op1) * bx (Op2)
    Mov ResultadoDec, ax
    ret
Cociente:
    Mov bx, Op2Dec
    Cmp bx, 0 
    je DivisorCero
    Xor dx, dx
    Div bx                      ; ax (op1) / bx (Op2)           cociente -> ax
    Mov ResultadoDec, ax
    ret
Residuo:
    Mov bx, Op2Dec
    Cmp bx, 0 
    je DivisorCero
    Xor dx, dx
    Div bx                      ; ax (op1) / bx (Op2)           Residuo -> dx
    Mov ResultadoDec, dx
    ret
Incrementar:
    Inc ax  
    Mov ResultadoDec, ax        ;Op1++
    ret
Decrementar:
    Dec ax  
    Mov ResultadoDec, ax        ;Op1--
    ret
DivisorCero:
    Lea bx, ErrorDivisorCero
    Call ImprimirMsg
    Jmp FinalizarPrograma
CalcularResultado EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
DecimalToAscii Proc Near    ;Recibe un numero decimal (ax), lo convierte en ascii y lo guarda a lo que apunte bx, ademas guarda su tamano en donde apunte bp
    Mov cx, 10              ;Ocupo dividir entre 10, para aislar en el residuo el digito menos significativo
    Xor di, di              ;di va a contar los digitos

rrr:
    Xor dx, dx
    Div cx              ; ax / 10
    Add dl, '0'         ; residuo -> dl, traduzco dl a ascii
    Push dx             ; Lo guardo en la pila para sacar los menos significativos de ultimo
    Inc di              ; Tam++
    Test ax, ax         ;Si ax llega a cero, termina
    Jnz rrr

    Mov Word Ptr ds:[bp], di ;Guardo el largo

qqq:                    ;Escribo los numero en ascii en la variable, del mas significativo al menos.
    Pop dx              
    Mov Byte Ptr [bx], dl
    Inc bx              ;Muevo el offset
    Dec di              ;Disminuyo di
    Jnz qqq             ; si di = 0 termina

    Mov Byte Ptr [bx], '$'  ;"$" para imprimirlo
    ret
DecimalToAscii EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
ImprimirOperador Proc Near ;Asigna a bx el texto apropiado
    Cmp Operador, '+'
    je PrintMas
    Cmp Operador, '-'
    je PrintMenos
    Cmp Operador, '*'
    je PrintMul
    Cmp Operador, '/'
    je PrintCociente
    Cmp Operador, '%'
    je PrintResiduo
    Cmp Operador, 'i'
    je PrintInc
    Cmp Operador, 'd'
    je PrintDec

PrintMas:
    Lea bx, MasToPrint
    ret
PrintMenos:
    Lea bx, MenosToPrint
    ret
PrintMul:
    Lea bx, MulToPrint
    ret
PrintCociente:
    Lea bx, CocienteToPrint
    ret
PrintResiduo:
    Lea bx, ResiduoToPrint
    ret
PrintInc:
    Lea bx, IncToPrint
    ret
PrintDec:
    Lea bx, DecToPrint
    ret
ImprimirOperador EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
EscribirEspanol Proc Near ;Determina donde empezar a escribir
    Xor si, si          ;Lo usaremos para leer ResultadoAscii

    Mov cx, ResultadoDecTam ;Dependiendo del tamano
    Cmp cl, 5
    je LlamarEsPos5
    Cmp cl, 4
    je LlamarEsPos4
    Cmp cl, 3
    je LlamarEsPos3
    Cmp cl, 2
    je LlamarEsPos2
    Cmp cl, 1
    je LlamarEsPos1

    LlamarEsPos5:
        Call EsPos5
        Ret
    LlamarEsPos4:
        Call EsPos4
        Ret
    LlamarEsPos3:
        Call EsPos3
        Ret
    LlamarEsPos2:
        Call EsPos2
        Ret
    LlamarEsPos1:
        Call EsPos1
        Ret
EscribirEspanol EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
Busca10a29 Proc Near    ;Asigna a bx un valor del 10 al 29 para luego imprimirlo
    Cmp ax, '01'
    Jne C11
    Lea bx, U10         ;AX = word ptr ResultadoAscii[si] (AL=decenas digito, AH=unidades digito)
    ret
C11:
    Cmp ax, '11'        ;Todo parece estar al revez, pero es solo el little-Endian order
    Jne C12
    Lea bx, U11
    ret
C12:
    Cmp ax, '21'
    Jne C13
    Lea bx, U12
    ret
C13:
    Cmp ax, '31'
    Jne C14
    Lea bx, U13
    ret
C14:
    Cmp ax, '41'
    Jne C15
    Lea bx, U14
    ret
C15:
    Cmp ax, '51'
    Jne C16
    Lea bx, U15
    ret
C16:
    Cmp ax, '61'
    Jne C17
    Lea bx, U16
    ret
C17:
    Cmp ax, '71'
    Jne C18
    Lea bx, U17
    ret
C18:
    Cmp ax, '81'
    Jne C19
    Lea bx, U18
    ret
C19:
    Cmp ax, '91'
    Jne C20
    Lea bx, U19
    ret
C20:
    Cmp ax, '02'
    Jne C21
    Lea bx, U20
    ret
C21:
    Cmp ax, '12'
    Jne C22
    Lea bx, U21
    ret
C22:
    Cmp ax, '22'
    Jne C23
    Lea bx, U22
    ret
C23:
    Cmp ax, '32'
    Jne C24
    Lea bx, U23
    ret
C24:
    Cmp ax, '42'
    Jne C25
    Lea bx, U24
    ret
C25:
    Cmp ax, '52'
    Jne C26
    Lea bx, U25
    ret
C26:
    Cmp ax, '62'
    Jne C27
    Lea bx, U26
    ret
C27:
    Cmp ax, '72'
    Jne C28
    Lea bx, U27
    ret
C28:
    Cmp ax, '82'
    Jne C29
    Lea bx, U28
    ret
C29:
    Lea bx, U29        ; unico caso restante en el rango 10-29
    ret
Busca10a29 EndP
; -------------------------------------------------------------
EsPos5 Proc Near
    Mov ah, Byte Ptr ResultadoAscii[si] ;Carga la posicion 5
    Cmp ah, '3'
    Jl EsPos5_10a29
    Jmp EsPos5_30a99

EsPos5_10a29:                           ;Del 10 al 29 los numeros son irregulares
    Mov ax, Word Ptr ResultadoAscii[si] ;Carga la posicion 4 y la 5
    Call Busca10a29
    Call ImprimirMsg                    ;Imprime el diez, once..., veintinueve

    Lea bx, Mil
    Call ImprimirMsg                    ;imprime el mil             

    Add si, 2
    Call EsPos3                         ;Ya leimos la posicion 5 y 4 saltamos a la 3 
    ret

EsPos5_30a99:
    Mov al, ah
    Sub al, '0'                 ;Guardo la forma decimal en al, para usarla para indexar en TablaDecenas
    Xor ah, ah
    Shl ax, 1                   ;Lo multiplicamos por 2, porque Tabladecenas usa words (porque alamcena offsets), no bytes
    Mov bx, ax                  ;lo Muevo a bx, porque no puedo indexar con ax
    Mov bx, TablaDecenas[bx]    ;Indexo en tablaDecenas
    Call ImprimirMsg            ; imprimo el treinta, cuarenta, ... noventa

    Mov al, Byte Ptr ResultadoAscii[si+1] ;Comparo la posicion 4
    Cmp al, '0'
    Je EsPos5_DecenaExacta

    Lea bx, MsgY
    Call ImprimirMsg        ;Imprimo y
    Add si, 1
    Call EsPos4             ;Imprimo el uno, dos, tres..., nueve
    ret

EsPos5_DecenaExacta:
    Lea bx, Mil             ;imprimo el mil
    Call ImprimirMsg
    Add si, 2
    Call EsPos3             ;ya leimos 5 y 4 pasamos a la 3
    ret
EsPos5 EndP

; -------------------------------------------------------------
EsPos4 Proc Near
    Mov ah, Byte Ptr ResultadoAscii[si] ;cargo posicion 4
    Cmp ah, '1'
    Je EsPos4_Es1

    Mov al, ah                  ;Indexo en la tabla de unidades
    Sub al, '0'
    Xor ah, ah
    Shl ax, 1
    Mov bx, ax
    Mov bx, TablaUnidades[bx]  
    Call ImprimirMsg            ;uno, dos, ..., nueve

    Lea bx, Mil 
    Call ImprimirMsg            ; mil

    Add si, 1
    Call EsPos3                 ; ya leimos 4 pasamos a 3
    ret

EsPos4_Es1:         
    Cmp cx, 5               ;Imprime un mil
    Jne EsPos4_CheckCX4
    Lea bx, UnMil       
    Jmp EsPos4_Imprimir
EsPos4_CheckCX4:            ;imprime mil
    Lea bx, Mil
EsPos4_Imprimir:
    Call ImprimirMsg
    Add si, 1
    Call EsPos3             ;Ya leimos la pos 4 pasamos a 3
    ret
EsPos4 EndP

; -------------------------------------------------------------
EsPos3 Proc Near
    Mov ah, Byte Ptr ResultadoAscii[si]     ;leemos pos 3
    Cmp ah, '0'
    Je EsPos3_Cero
    Cmp ah, '1'
    Je EsPos3_Uno
    Jmp EsPos3_MayorUno

EsPos3_Cero:
    Add si, 1           ;Si es cero no se escribe nada
    Call EsPos2
    ret

EsPos3_Uno:
    Mov al, Byte Ptr ResultadoAscii[si+1]   ;Leemos la posicion 2
    Cmp al, '0'
    Jne EsPos3_CientoConDecenas

    Mov al, Byte Ptr ResultadoAscii[si+2]   ;leemos las posicion 1
    Cmp al, '0'
    Jne EsPos3_CientoConUnidad

    Lea bx, Cien                            ;Imprime 100
    Call ImprimirMsg
    ret                                     ;Ya leimos 3, 2 y 1, entonces retornamos

EsPos3_CientoConDecenas:
    Lea bx, C1                              ;Imprime ciento
    Call ImprimirMsg
    Add si, 1           
    Call EsPos2                             ; ya leimos pos 3, pasamos a la 2
    ret

EsPos3_CientoConUnidad:
    Lea bx, C1                              ;Imprime ciento
    Call ImprimirMsg
    Add si, 2
    Call EsPos1                             ;Ya leimos 3 y 2, pasamos a 1
    ret

EsPos3_MayorUno:
    Mov al, ah              ;Indexamos en la tabla de centenas
    Sub al, '0'             ;traducimos a decimal
    Dec al                  ; TablaCentenas[0] = C1 (digito 1), asi que el indice es digito-1
    Xor ah, ah
    Shl ax, 1               ;Multiplicamos por 2 porse se indexan words (porque son offsets)
    Mov bx, ax              ;Usamos bx porque no se puede indexar con ax
    Mov bx, TablaCentenas[bx]
    Call ImprimirMsg        ;Imprimos trescientos, cuatrocientos, ... novecientos
    Add si, 1
    Call EsPos2             ;Ya leimos pos 3, pasamos a la 2
    ret
EsPos3 EndP

; -------------------------------------------------------------
EsPos2 Proc Near
    Mov ah, Byte Ptr ResultadoAscii[si] ;cargamos posicion 2
    Cmp ah, '0'
    Je EsPos2_Cero
    Cmp ah, '3'
    Jl EsPos2_10a29
    Jmp EsPos2_30a99

EsPos2_Cero:
    Mov al, Byte Ptr ResultadoAscii[si+1] ; cargamos pos 1
    Cmp al, '0'
    Je EsPos2_Fin
    Add si, 1
    Call EsPos1         ;Ya leimos pos 2, no se escribio nada, vamos a pos 1
    ret
EsPos2_Fin:
    ret         ;no se escribio nada, leimos 2 y 1, retornamos

EsPos2_10a29:
    Mov ax, Word Ptr ResultadoAscii[si]
    Call Busca10a29
    Call ImprimirMsg        ;Imprime diez, once ... veintinueve
    ret                     ;Ya leimos 2 y 1 retornamos

EsPos2_30a99:
    Mov al, ah              ;indexo tabladecenas para imprimir
    Sub al, '0'
    Xor ah, ah
    Shl ax, 1
    Mov bx, ax
    Mov bx, TablaDecenas[bx]
    Call ImprimirMsg

    Mov al, Byte Ptr ResultadoAscii[si+1]
    Cmp al, '0'
    Je EsPos2_Fin2
    Lea bx, MsgY        ;Imprimo y
    Call ImprimirMsg
    Add si, 1
    Call EsPos1         ; ya leimos la pos 2 vamos a la 1
    ret
EsPos2_Fin2:
    ret                 ;leimo pos 2 y pos 1 retornamos
EsPos2 EndP

; -------------------------------------------------------------
EsPos1 Proc Near
    Mov ah, Byte Ptr ResultadoAscii[si] ;Cargamos la posicion 1
    Mov al, ah                          ;Indexamos en tablaUnidades
    Sub al, '0'
    Xor ah, ah
    Shl ax, 1
    Mov bx, ax
    Mov bx, TablaUnidades[bx]
    Call ImprimirMsg
    ret                                 ;ya leimos la posicion 1 retornamos
EsPos1 EndP
; -------------------------------------------------------------
EscribirCroata Proc Near ;Determina donde empezar a escribir
    Xor si, si

    Mov cx, ResultadoDecTam
    Cmp cl, 5
    je CLlamarEsPos5
    Cmp cl, 4
    je CLlamarEsPos4
    Cmp cl, 3
    je CLlamarEsPos3
    Cmp cl, 2
    je CLlamarEsPos2
    Cmp cl, 1
    je CLlamarEsPos1

    CLlamarEsPos5:
        Call CEsPos5
        Ret
    CLlamarEsPos4:
        Call CEsPos4
        Ret
    CLlamarEsPos3:
        Call CEsPos3
        Ret
    CLlamarEsPos2:
        Call CEsPos2
        Ret
    CLlamarEsPos1:
        Call CEsPos1
        Ret
EscribirCroata EndP
; -------------------------------------------------------------
BuscaC10a19 Proc Near   ;Asigna a bx un valor del 10 al 19 (unico rango irregular en croata)
    Cmp ax, '01'
    Jne CT11
    Lea bx, CU10        ;AX = word ptr ResultadoAscii[si] (AL=decenas digito, AH=unidades digito)
    ret
CT11:
    Cmp ax, '11'        ;Little-endian, por eso se ve desordenado
    Jne CT12
    Lea bx, CU11
    ret
CT12:
    Cmp ax, '21'
    Jne CT13
    Lea bx, CU12
    ret
CT13:
    Cmp ax, '31'
    Jne CT14
    Lea bx, CU13
    ret
CT14:
    Cmp ax, '41'
    Jne CT15
    Lea bx, CU14
    ret
CT15:
    Cmp ax, '51'
    Jne CT16
    Lea bx, CU15
    ret
CT16:
    Cmp ax, '61'
    Jne CT17
    Lea bx, CU16
    ret
CT17:
    Cmp ax, '71'
    Jne CT18
    Lea bx, CU17
    ret
CT18:
    Cmp ax, '81'
    Jne CT19
    Lea bx, CU18
    ret
CT19:
    Lea bx, CU19        ;unico caso restante en el rango 10-19
    ret
BuscaC10a19 EndP

; -------------------------------------------------------------
CEsPos5 Proc Near
    Mov ah, Byte Ptr ResultadoAscii[si]  ;Carga la posicion 5
    Cmp ah, '2'                          ;en croata solo el 10-19 es irregular
    Jl CEsPos5_10a19
    Jmp CEsPos5_20a99

CEsPos5_10a19:
    Mov ax, Word Ptr ResultadoAscii[si]  ;Carga la posicion 4 y la 5
    Call BuscaC10a19
    Call ImprimirMsg                     ;Imprime deset, jedanaest, ..., devetnaest

    Lea bx, CMil
    Call ImprimirMsg                     ;imprime tisuca

    Add si, 2
    Call CEsPos3                         ;Ya leimos la posicion 5 y 4, saltamos a la 3
    ret

CEsPos5_20a99:
    Mov al, ah
    Sub al, '0'                 ;Guardo la forma decimal en al, para indexar en TablaCDecenas
    Xor ah, ah
    Shl ax, 1                   ;Multiplicamos por 2, porque TablaCDecenas usa words (offsets)
    Mov bx, ax                  ;lo movemos a bx, porque no se puede indexar con ax
    Mov bx, TablaCDecenas[bx]
    Call ImprimirMsg            ;imprime dvadeset, trideset, ..., devedeset

    Mov al, Byte Ptr ResultadoAscii[si+1]  ;Comparo la posicion 4
    Cmp al, '0'
    Je CEsPos5_DecenaExacta

    Lea bx, MsgI
    Call ImprimirMsg            ;Imprimo i 
    Add si, 1
    Call CEsPos4                ;Imprimo jedan, dva, tri..., devet
    ret

CEsPos5_DecenaExacta:
    Lea bx, CMil                ;imprimo tisuca
    Call ImprimirMsg
    Add si, 2
    Call CEsPos3                ;ya leimos 5 y 4, pasamos a la 3
    ret
CEsPos5 EndP

; -------------------------------------------------------------
CEsPos4 Proc Near
    Mov ah, Byte Ptr ResultadoAscii[si]  ;cargo posicion 4
    Cmp ah, '1'
    Je CEsPos4_Es1

    Mov al, ah                  ;Indexo en la tabla de unidades
    Sub al, '0'
    Xor ah, ah
    Shl ax, 1
    Mov bx, ax
    Mov bx, TablaCUnidades[bx]
    Call ImprimirMsg            ;jedan, dva, ..., devet

    Lea bx, CMil
    Call ImprimirMsg            ;tisuca

    Add si, 1
    Call CEsPos3                ;ya leimos 4, pasamos a 3
    ret

CEsPos4_Es1:
    Lea bx, CMil                ;tisuca
    Call ImprimirMsg
    Add si, 1
    Call CEsPos3                ;ya leimos la pos 4, pasamos a 3
    ret
CEsPos4 EndP

; -------------------------------------------------------------
CEsPos3 Proc Near
    Mov ah, Byte Ptr ResultadoAscii[si]  ;leemos pos 3
    Cmp ah, '0'
    Je CEsPos3_Cero

    Mov al, ah               ;Indexamos en la tabla de centenas
    Sub al, '0'               ;traducimos a decimal
    Dec al                    ;TablaCCentenas[0] = CC1 (digito 1), por eso decrementamos
    Xor ah, ah
    Shl ax, 1                 ;Multiplicamos por 2 porque son words (offsets)
    Mov bx, ax                ;Usamos bx porque no se puede indexar con ax
    Mov bx, TablaCCentenas[bx]
    Call ImprimirMsg          ;Imprime sto, dvjesto, tristo, ..., devetsto
                              
    Add si, 1
    Call CEsPos2               ;Ya leimos pos 3, pasamos a la 2
    ret

CEsPos3_Cero:
    Add si, 1           ;Si es cero no se escribe nada
    Call CEsPos2
    ret
CEsPos3 EndP

; -------------------------------------------------------------
CEsPos2 Proc Near
    Mov ah, Byte Ptr ResultadoAscii[si]  ;cargamos posicion 2
    Cmp ah, '0'
    Je CEsPos2_Cero
    Cmp ah, '2'
    Jl CEsPos2_10a19
    Jmp CEsPos2_20a99

CEsPos2_Cero:
    Mov al, Byte Ptr ResultadoAscii[si+1]  ;cargamos pos 1
    Cmp al, '0'
    Je CEsPos2_Fin
    Add si, 1
    Call CEsPos1        ;Ya leimos pos 2, no se escribio nada, vamos a pos 1
    ret
CEsPos2_Fin:
    ret                 ;no se escribio nada, leimos 2 y 1, retornamos

CEsPos2_10a19:
    Mov ax, Word Ptr ResultadoAscii[si]
    Call BuscaC10a19
    Call ImprimirMsg        ;Imprime deset, jedanaest ... devetnaest
    ret                      ;Ya leimos 2 y 1, retornamos

CEsPos2_20a99:
    Mov al, ah              ;indexo TablaCDecenas para imprimir
    Sub al, '0'
    Xor ah, ah
    Shl ax, 1
    Mov bx, ax
    Mov bx, TablaCDecenas[bx]
    Call ImprimirMsg

    Mov al, Byte Ptr ResultadoAscii[si+1]
    Cmp al, '0'
    Je CEsPos2_Fin2
    Lea bx, MsgI         ;Imprimo i
    Call ImprimirMsg
    Add si, 1
    Call CEsPos1         ;ya leimos la pos 2, vamos a la 1
    ret
CEsPos2_Fin2:
    ret                  ;leimos pos 2 y pos 1, retornamos
CEsPos2 EndP

; -------------------------------------------------------------
CEsPos1 Proc Near
    Mov ah, Byte Ptr ResultadoAscii[si]  ;Cargamos la posicion 1
    Mov al, ah                            ;Indexamos en TablaCUnidades
    Sub al, '0'
    Xor ah, ah
    Shl ax, 1
    Mov bx, ax
    Mov bx, TablaCUnidades[bx]
    Call ImprimirMsg
    ret                                    ;ya leimos la posicion 1, retornamos
CEsPos1 EndP
;.................................................................................
Main:
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Mov ax, ds ;Guardar la direccion del input
    Mov es, ax
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Mov ax, Datos ;Protocolo de inicializacion
    Mov ds, ax
    Mov ax, Pila
    Mov ss, ax
;.................................................................................
; **Main**
    Call ComprobarEntrada       ;Si no hay entrada imprime mensaje de ayuda y finaliza el programa
    ;---
    Lea bx, MsgMiniAcercaDe     ;Imprimi miniacercade
    Call ImprimirMsg
    Lea bx, CambioDeLinea
    Call ImprimirMsg
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
; *** PROCESO DE ALMACENAR LA ENTRADA ***
    Mov si, 82h                 ; Aqui empieza la entrada
    Call DeterminarIdioma       ;Determino idioma
    ;---
    Inc si 
    Call ComprobarEspacio       ;Debe haber un espacio entre el idioma y el primer op
    ;---
    Inc si
    Lea bx, Base1
    Call DeterminarBase         ;Determina la base y la guarda en base1
    ;---
    Inc si                      ;Guardo el operando en Operando1 , su tamano en TamOp1
    Xor di, di
    Lea bx, Operando1
    Lea bp, TamOp1
    Call GuardarOperando
    ;---
    Inc si 
    Call DeterminarOperador     ;Determina el operador y lo guarda en Operador
    ;---
    Cmp EsUnaria, 0             
    je EsBinaria

    Mov Base2, 'd'              ; Si es unaria autocompleta el segundo operando
    Mov Operando2, '1'
    Mov TamOp2, 1
    Jmp TraducirInput

EsBinaria:
    Inc si 
    Call ComprobarEspacio       ;Debe haber un espacion entre el operador y el segundo operando
    ;---
    Inc si  
    Lea bx, Base2
    Call DeterminarBase         ;Determina la base del operando 2 y lo guarda en Base2
    ;---
    Inc si                      ;Guardo el operando en Operando2 , su tamano en TamOp2
    Xor di, di
    Lea bx, Operando2
    Lea bp, TamOp2
    Call GuardarOperando
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;**Traduce los operandos a decimal y los opera**
TraducirInput:
    Xor cx, cx          ;Determino la forma decimal del primer operando y lo guardo en Op1Dec
    Mov cl, TamOp1
    Xor dx, dx 
    Mov dl, Base1
    Lea bx, Operando1 
    Lea bp, Op1Dec
    Call TraducirOperando
    ;---
    Xor cx, cx          ;Determino la forma decimal del segundo operando y lo guardo en Op2Dec
    Mov cl, TamOp2
    Xor dx, dx 
    Mov dl, Base2
    Lea bx, Operando2
    Lea bp, Op2Dec
    Call TraducirOperando
    ;---
    Call CalcularResultado      ;Opera los Operandos y guarda en resultado en ResultadoDec

;**Decimal to ASCII**
    Mov ax, Op1Dec          ;Traduzco primer operando
    Lea bx, Op1Ascii
    Lea bp, Op1DecTam
    Call DecimalToAscii
    ;---
    Mov ax, Op2Dec          ;Traduzco segundo operando
    Lea bx, Op2Ascii
    Lea bp, Op2DecTam
    Call DecimalToAscii
    ;--                     ;Traduzco resultado
    Mov ax, ResultadoDec
    Lea bx, ResultadoAscii
    Lea bp, ResultadoDecTam
    Call DecimalToAscii
    ;--

;**Imprimir operacion y resultado
    Lea bx, Op1Ascii
    Call ImprimirMsg        ;Imprime el operando 1
    ;--
    Call ImprimirOperador ;Asigna a bx el valor apropiado
    Call ImprimirMsg
    ;--
    Cmp EsUnaria, 0        ;Si es unaria no imprime el segundo operando
    Jne ImprimirResultado

    Lea bx, Op2Ascii        ;Imprime el operando 2
    Call ImprimirMsg
    ;--
ImprimirResultado:          
    Lea bx, IgualToPrint    ;Imprime = 
    Call ImprimirMsg

    Cmp Idioma, 0A4h   ;ñ          ;Dependiendo del idioma llama a la funcion que lo imprime
    Jne EscribaCroata
    Call EscribirEspanol
    Jmp FinalizarPrograma

EscribaCroata:
    Call EscribirCroata
;.................................................................................
FinalizarPrograma:
    Lea bx, CambioDeLinea
    Call ImprimirMsg

    Mov ax, 4C00h   ; Protocolo de finalizacion del programa
    Int 21h
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
Codigo EndS
End Main
;=================================================================================