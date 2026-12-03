;
; Documentacion TerraSet
; ITCR
; IC3101 Arquitectura de Computadores
; Segundo Semestre 2026
; Estudiante: Luis Carlos Fuentes Calvo 2026106554

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

; Manual de usuario:
;1. Haber ensamblado y enlazado el archivo en DOSBox
;2. Ejecutar en archivo FueLui junto al nombre del archivo que contiene el codigo
;
;   FueLui codigo.txt

; - - - - - - - -- - - - - - - - - - - - - - - - - - - - - - - - - - -  -

;Analisis de resultados
;
;   A - concluido con exito


;==============================================================================================================================
Datos Segment 

;Mini acerca de
    MsgMiniAcercaDe db "TerraSet!! Un mininterprete para un minilenguage de miniconjuntos", 0Ah, 0Dh
                    db "Tarea para ARKY 2026 por Luis Fuentes", 0Ah, 0Dh, 0Ah, 0Dh, '$'

;Msg Ayuda
    MsgAyuda        db "Error! Llamada invalida del programa :/", 0Ah, 0Dh
                    db "Asegurese de indicar el archivo a interpretar junto a la llamada del programa", 0Ah, 0Dh
                    db "de la siguente manera:", 0Ah, 0Dh, 0Ah, 0Dh
                    db "    FueLui miArchivo.txt", 0Ah, 0Dh, '$'

;Errores
    ErrorEnLinea db "Error en la linea ", '$'
    ErrorDesconocido db "ERROR! Error desconocido :/", 0Ah, 0Dh,'$'
    CambiarLinea db 0Ah, 0Dh, '$'

    Error02h db	"Archivo no encontrado.", 0Ah, 0Dh,'$'
    Error03h db "Ruta no encontrada.", 0Ah, 0Dh,'$'
    Error05h db "Acceso denegado al archivo.", 0Ah, 0Dh,'$'

    Error10 db "El mnemonico de isntruccion es invalido.", 0Ah, 0Dh,'$'
    Error11 db "Instruccion no reconocida en el lenguaje TerraSet.", 0Ah, 0Dh,'$'
    Error12 db "El operando destino (izquierda), no puede ser un literal, debe ser una variable.", 0Ah, 0Dh,'$'
    Error13 db "Se encontraron operandos o caracteres inesperados al final de la linea.", 0Ah, 0Dh,'$'
    Error14 db	"Literal de string inválido: comillas dobles sin cerrar.", 0Ah, 0Dh,'$'
    Error15 db "Literal numerico fuera de rango: debe ser entre 0 y 255.", 0Ah, 0Dh,'$'
    Error16 db "Caracter no numerico encontrado dentro de un numero.", 0Ah, 0Dh,'$'
    Error17 db "Formato de operando no reconocido.", 0Ah, 0Dh,'$'
    Error18 db "Nombre de variable no valido (use K0..K9, C0..C9, S0..S9, N0..N9).", 0Ah, 0Dh,'$'
    Error19 db "La operacion requiere menos operandos de los suministrados", 0Ah, 0Dh,'$'
    Error20 db "Tipos incompatibles: no se pueden mezclar tipos en la operacion.", 0Ah, 0Dh,'$'
    Error21 db "La operacion requiere operandos de tipo conjunto (K).", 0Ah, 0Dh,'$'
    Error22 db "No se permite insertar o manipular conjuntos dentro de conjuntos.", 0Ah, 0Dh,'$'
    Error23 db "El destino de la instruccion Len debe ser una variable numerica (N).", 0Ah, 0Dh,'$'
    Error24 db "La instruccion requiere mas operandos de los suministrados.", 0Ah, 0Dh,'$'
    Error25 db "El Primer operando debe ser un conjunto.", 0Ah, 0Dh,'$'
    Error26 db "El segundo operando no puede ser un conjunto.", 0Ah, 0Dh,'$'
    Error27 db "El Segundo operando debe ser un conjunto.", 0Ah, 0Dh,'$'
    TablaDeErrores      dw offset Error10, offset Error11, offset Error12, offset Error13, offset Error14
                        dw offset Error15, offset Error16, offset Error17, offset Error18, offset Error19
                        dw offset Error20, offset Error21, offset Error22, offset Error23, offset Error24
                        dw offset Error25, offset Error26, offset Error27
    
;Datos relacionados a las funciones sobre conjuntos
    StartBrackets    db '{','$'
    EndBrackets      db '}','$'
    StartParenthesis db '(','$'
    EndParenthesis   db ')','$'
    Coma             db ', ','$'
    ComaPO           db ', ', '$'
    HexDigits        db "0123456789ABCDEF"
    MsgTrue db "True", 0Ah, 0Dh, '$'
    MsgFalse db "False", 0Ah, 0Dh, '$'
    ComaFlag db 0
    TipoA    db 0
    TipoB    db 0
    ElemA    db 0
    ElemB    db 0

;Variables
    ;Conjuntos
    k0 db 32 Dup (0)
    k1 db 32 Dup (0)
    k2 db 32 Dup (0)
    k3 db 32 Dup (0)
    k4 db 32 Dup (0)
    k5 db 32 Dup (0)
    k6 db 32 Dup (0)
    k7 db 32 Dup (0)
    k8 db 32 Dup (0)
    k9 db 32 Dup (0)
    TablaConjuntos  dw offset k0, offset k1, offset k2, offset k3, offset k4
                    dw offset k5, offset k6, offset k7, offset k8, offset k9
    ;Strings
    s0 db 128 Dup (0)
    s1 db 128 Dup (0)
    s2 db 128 Dup (0)
    s3 db 128 Dup (0)
    s4 db 128 Dup (0)
    s5 db 128 Dup (0)
    s6 db 128 Dup (0)
    s7 db 128 Dup (0)
    s8 db 128 Dup (0)
    s9 db 128 Dup (0)
    TablaStrings    dw offset s0, offset s1, offset s2, offset s3, offset s4
                    dw offset s5, offset s6, offset s7, offset s8, offset s9
    ;Caracteres
    c0 db 20h
    c1 db 20h
    c2 db 20h
    c3 db 20h
    c4 db 20h
    c5 db 20h
    c6 db 20h
    c7 db 20h
    c8 db 20h
    c9 db 20h
    ;Numeros naturales
    n0 db 00h
    n1 db 00h
    n2 db 00h
    n3 db 00h
    n4 db 00h
    n5 db 00h
    n6 db 00h
    n7 db 00h
    n8 db 00h
    n9 db 00h
    



;Datos relacionados con el archivo
    NombreArchivo db 129 Dup (0);
    Buffy db ?
    Handle dw ?
    ContadorLineas dw 0
    LineasExitosas dw 0
    LineaActual db 256 Dup (0);
    LineaLimpia db 256 Dup (0);

;Datos relacionados al interprete
    Instruccion db 0
        ;01 Mov
        ;02 Prn
        ;03 Prc
        ;04 Ins
        ;05 Del
        ;06 Hay
        ;07 Equ
        ;08 Len
        ;09 Sub
        ;10 Sbp
        ;11 Uni
        ;12 Int
        ;13 Dif
        ;14 Sim
        ;15 Cmp
        ;16 Car
    OffsetVariable1 dw ?
    OffsetVariable2 dw ?
    StringLiteral db 129 Dup (0)
    NumLiteral db ?
    CaracterLiteral db ?

    TipoOp1 db ? 
    TipoOp2 db ?
    EsLiteralOp2 db ? ;0 si es variable, 1 si es literal
    HayOp2 db ?

    BufferIns db 3 Dup (?)
    StrInstrucciones db "mov","prn","prc","ins","del","hay","equ","len"
                     db "sub","sbp","uni","int","dif","sim","cmp","car"

    MsgLineasEjecutadas1 db "Se ejcutaron correctamente ", '$'
    MsgLineasEjecutadas2 db " Lineas :)",0Ah, 0Dh,'$'

Datos Ends
;==============================================================================================================================



;==============================================================================================================================
Pila Segment Stack 'stack'
    dw 256 Dup (?)
Pila EndS
;==============================================================================================================================



;==============================================================================================================================
Codigo Segment
Assume DS:Datos, SS:Pila, CS:Codigo
;--------------------------------------------------------------------------------
;***RUTINAS DEL SETBRARY***

;**RUTINAS AUXILIARES**
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;Imprimir:
    ;Input:
    ;   SI <- Offset del mensaje a m
    ;Output:
    ;   Imprime mensaje el el CLI
    Imprimir Proc Near 
        Push ax
        Push dx

        Mov ah, 09h         
        Lea dx, [si]
        Int 21h

        Pop dx
        Pop ax
        ret
    Imprimir EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ImprimirNoImprimible
    ;Input:
    ;   DI <- numero a imprimir en hex
    ;Output:
    ;   Imprime en CLI
    ImprimirNoImprimible Proc Near
        Push ax
        Push bx
        Push cx
        Push dx

        Mov ah, 02h     ;Imprimo #         
        Mov dl, '#'
        Int 21h

        Mov bx, di      ;Imprimo el primer nible
        Mov cl, 4
        Shr bx, cl       ;Aislo el primer nible
        Mov dl, HexDigits[bx]
        Mov ah, 02h             
        Int 21h

        Mov bx, di      ;Imprimo el segundo nible
        And bx, 000Fh   ;Aislo el segundo nible  
        Mov dl, HexDigits[bx]
        Mov ah, 02h             
        Int 21h

        Pop dx
        Pop cx
        Pop bx
        Pop ax
        ret
    ImprimirNoImprimible EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ImprimirNumero
    ;Input:
    ;   DI <- Numero en binario
    ;Output:
    ;   Imprime el numero en la CLI
    ImprimirNumero Proc Near
        Push ax
        Push bx
        Push cx
        Push dx

        Mov ax, di      ;El ax contiene el dividendo
        Mov bx, 10      ;se dividira entre 10
        Xor cx, cx      ;contador
        Xor dx, dx

        Cmp ax, 0       ;excepcion di sea 0
        Jne IN_Loop

        Mov ah, 02h     ;Imprimo 0 en caso de que di lo sea         
        Mov dl, '0'
        Int 21h
        Jmp IN_Fin
        
        IN_Loop:        ;Aislo el decimal menos significativo, lo traduzco a ascii y lo guardo en pila
            Xor ah, ah
            Div bl      ;Guardar el residuo en ascci en la pila
            Add ah, '0'
            Mov dl, ah
            Push dx

            Inc cx      ;contador

            Cmp al, 0
            Jne IN_Loop ;Dividir hasta llegar a cero

        IN_Imprimir:
            Pop dx          ;Saca el numero de la pila y lo imprime
            Mov ah, 02h
            Int 21h
            Loop IN_Imprimir

        IN_Fin:
        Pop dx
        Pop cx
        Pop bx
        Pop ax
        ret
    ImprimirNumero EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ImprimirElemento
    ;Input:
    ;   al <- Elemento
    ;   ah <- Tipo (0 = int, 1 = string)
    ;Output:
    ;   Imprime en terminal
    ImprimirElemento Proc Near
        Push ax
        Push dx
        Push di

        Xor di, di                          ;Muevo al a di, Las impresiones funcionan con di
        Mov di, ax
        And di, 00FFh                       ; quito el byte high a di     

        Cmp ah, 0
        je IE_Numero                        ;Es caracter o numero
        Jmp IE_String

        IE_Numero:                          ;Imprimo el numero
        Call ImprimirNumero
        Jmp IE_Fin

        IE_String:                          ;A es caracter imprimible o no
        Cmp al, 20h
        jb IE_StringNoImprimible

        Mov ah, 02h                         ;Imprimo el caracter
        Mov dx, di
        Int 21h
        Jmp IE_Fin           

        IE_StringNoImprimible:             ;Imprimo El caracter no imprimible
        Call ImprimirNoImprimible
        
        IE_Fin:
        Pop di
        Pop dx
        Pop ax
        Ret
    ImprimirElemento EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ImprimirParOrdenado
    ;Input:
    ;   AH <- Elemento de A
    ;   AL <- Elemento de B
    ;   DH <- Tipo conjunto A (0 = int, 1 = string)
    ;   DL <- Tipo conjunto B (0 = int, 1 = string)
    ;Output:
    ;   Imprime el par ordenado en la terminal
    ImprimirParOrdenado Proc Near
        Push ax
        Push bx
        Push dx

        Lea bx, StartParenthesis; (
        Call Imprimir

        Push ax
        Mov al, ah              ; AH <- Tipo A  AL Elemento A
        Mov ah, dh
        Call ImprimirElemento
        Pop ax

        Lea bx, ComaPO          ; ,
        Call Imprimir

        Push ax
        Mov ah, dl          
        Call ImprimirElemento   ; AH <- Tipo B  AL Elemento B
        Pop ax
        
        Lea bx, EndParenthesis  ; )
        Call Imprimir

        Pop dx
        Pop bx
        Pop ax
        Ret
    ImprimirParOrdenado EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ImprimirASCIIZ
    ;Input
    ;   si <- offset string
    ImprimirASCIIZ Proc Near
        Push ax
        Push dx
        Push si

        IASCIIZ_Loop:
            Cmp Byte Ptr ds:[si], 00h
            je IASCIIZ_Fin
                mov dl, byte ptr ds:[si]
                Mov ah, 02h
                Int 21h
                Inc si
            Jmp IASCIIZ_Loop


        IASCIIZ_Fin:
        Pop si
        Pop dx
        Pop ax
        Ret
    ImprimirASCIIZ EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ImprimirBooleano
    ;Input:
    ;   cf 0 false 1 true
    ImprimirBooleano Proc Near
        jc IB_true
            Lea bx, MsgFalse
            Call Imprimir
            
            Ret
        IB_true:
            Lea bx, MsgTrue
            Call Imprimir
            Ret
    ImprimirBooleano EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;**RUTINAS PRINCIPALES**
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;CrearConjuntoVacio
    ;Input:
    ;      DI <- offset conjunto destino
    ;Output:
    ;   ES:DI <- nuevo Conjunto vacio
    CrearConjuntoVacio Proc Near
        Push ax
        Push cx

        Cld             ;   DF = 0: ---->
        Mov cx, 32      ;   Repetirlo en los 32 bytes del conjunto
        Mov al, 00h                
        Rep StoSB       ;   ES:DI <- al, DI++, CX--

        Pop cx
        Pop ax
        ret
    CrearConjuntoVacio EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;EsConjuntoVacio
    ;Input:
    ;   DI <- Offset del conjunto a evaluar
    ;Output:
    ;   CF = 1 si el conjunto es vacío (True)
    ;   CF = 0 si el conjunto NO es vacío (False)
    EsConjuntoVacio Proc Near
        Push ax
        Push cx
        Push di

        xor ax, ax          ;ScaSB compara ES:DI con AL, AL tiene que ser 0
        Mov cx, 32          ;ScaSB scaneara tantos bytes como le diga cx

        Cld
        Repe ScaSB         ; Encuentra elemento: Zf = 0          No encuentra elemento: zf = 1
        Je ECV_STC          ;Jump si todos los elementos son cero

        Clc                 ;cf = 0     si no es vacio
        Jmp ECV_Fin

        ECV_STC:
        Stc                 ;cf = 1     si es vacio

        ECV_Fin:
        Pop di
        Pop cx
        Pop ax
        Ret
    EsConjuntoVacio EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;CopiarConjunto
    ;Input:
    ;   SI <- Offset conjunto a copiar
    ;   DI <- Offset del destino de la copia del conjunto
    ;output:
    ;   ES:DI <- Copia del conjunto
    CopiarConjunto Proc Near
        Push cx
        Push di 
        Push si

        Mov cx, 32      ; Copie y peque los 32 bytes
        Cld             ; df = 0 ---->

        Rep MovSB       ; ES:SI -> ES:DI, Si++ di++

        Pop si
        Pop di
        Pop cx
        ret
    CopiarConjunto EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ImprimirConjuntoNumeros
    ;Input:
    ;   SI  <- Offset del conjunto a imprimir
    ;Output:
    ;   CLI <- Impresion del conjunto
    ImprimirConjuntoNumeros Proc Near
        Push ax
        Push bx
        Push cx
        Push dx
        Push di 
        Push si    

        Lea bx, StartBrackets
        Call Imprimir

        Mov cx, 32      ;Bytes
        Xor di, di      ;di <- cuenta los de Index bits
        Cld             ; Df = 0 --->
        Mov ComaFlag, 0  ;El primer elemento no tiene coma al frente

        ICN_LoopByte:
            Push cx     ;guarda el contador de bytes

            LodSB       ;Guarda el byte en al, aqui se usa el offset que guarda SI

            Mov cx, 8   ;Bits
            ICN_LoopBit:
                Shl al, 1  ;Muevo el bit mas significativo al carryflag
                Jnc ICN_FinImpresion    ;Si no hay carry salta al final
                
                Cmp ComaFlag, 0         ;Todos los elementos menos el primero tienen coma al frente
                je ICN_SinComa

                Lea bx, Coma            ;imprimo coma
                Call Imprimir

                ICN_SinComa:
                Mov ComaFlag, 1         ;Despues del primero activo la coma
                
                Call ImprimirNumero

                ICN_FinImpresion:
                Inc di                  ;Incremento el contador de bits
                Loop ICN_LoopBit
            Pop cx                      ;Recupero el contador de bytes
            Loop ICN_LoopByte

        Lea bx, EndBrackets
        Call Imprimir

        Pop si
        Pop di
        Pop dx
        Pop cx
        Pop bx
        Pop ax
        ret
    ImprimirConjuntoNumeros EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ImprimirConjuntoCaracteres
    ;Input:
    ;   SI  <- Offset del conjunto a imprimir
    ;Output:
    ;   CLI <- Impresion del conjunto
    ImprimirConjuntoCaracteres Proc Near
        Push ax
        Push bx
        Push cx
        Push dx
        Push di 
        Push si    

        Lea bx, StartBrackets
        Call Imprimir

        Mov cx, 32      ;Bytes
        Xor di, di      ;di <- cuenta los de Index bits
        Cld             ; Df = 0 --->
        Mov ComaFlag, 0  ;El primer elemento no tiene coma al frente

        ICC_LoopByte:
            Push cx     ;guarda el contador de bytes

            LodSB       ;Guarda el byte en al, aqui se usa el offset que guarda SI

            Mov cx, 8   ;Bits
            ICC_LoopBit:
                Shl al, 1  ;Muevo el bit mas significativo al carryflag
                Jnc ICC_FinImpresion    ;Si no hay carry salta al final
                
                Cmp ComaFlag, 0         ;Todos los elementos menos el primero tienen coma al frente
                je ICC_SinComa
                Lea bx, Coma            ;imprimo coma
                Call Imprimir

                ICC_SinComa:
                Mov ComaFlag, 1         ;Despues del primero activo la coma
                Push ax                 ; guardo al (guarda el byte)
                
                Cmp di, 20h             ;Comprueba si es un caracter imprimible
                Jae ICC_Imprimir
                Call ImprimirNoImprimible   ; imprime forma #0A
                Pop ax                  ; recupero al (guarda el byte)
                Jmp ICC_FinImpresion

                ICC_Imprimir:
                Mov ah, 02h             ;Imprimo el caracter
                Mov dx, di
                Int 21h

                Pop ax                  ; recupero al (guarda el byte)
                ICC_FinImpresion:
                Inc di                  ;Incremento el contador de bits
                Loop ICC_LoopBit
            Pop cx                      ;Recupero el contador de bytes
            Loop ICC_LoopByte

        Lea bx, EndBrackets
        Call Imprimir

        Pop si
        Pop di
        Pop dx
        Pop cx
        Pop bx
        Pop ax
        ret
    ImprimirConjuntoCaracteres EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;AgregarElemento
    ;Input:
    ;   DI <- Ofset del conjunto
    ;   AL <- Elemento a agregar
    ;Output:
    ;   Prende el bit en ES:DI segun la posicion que contenga AL
    AgregarElemento Proc Near
        Push ax
        Push bx
        Push cx
        Push dx
        Push di

        Mov bx, 8       ;Dividimos al entre 8       al <- cociente/bytes offset     ah <- residuo/bits offset
        Xor ah, ah
        Div bl

        Mov cl, ah      ;Guardo el residuo en cl, y dejo solo al cociente en ax
        Xor ah, ah

        Add di, ax      ;Muevo di al byte correspondiente

        Mov dl, 80h     ;Creo una mascara (1000 0000)
        Shr dl, cl      ; 1000 0000 -> 

        or Byte Ptr es:[di], dl    ;Prendo el bit correspondiente

        Pop di
        Pop dx
        Pop cx
        Pop bx 
        Pop ax
        Ret
    AgregarElemento EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;EliminarElemento
    ;   DI <- Ofset del conjunto
    ;   AL <- Elemento a eliminar
    ;Output:
    ;   Apaga el bit en ES:DI segun la posicion que contenga AL
    EliminarElemento Proc Near
        Push ax
        Push bx
        Push cx
        Push dx
        Push di

        Mov bx, 8       ;Dividimos al entre 8       al <- cociente/bytes offset     ah <- residuo/bits offset
        Xor ah, ah
        Div bl

        Mov cl, ah      ;Guardo el residuo en cl, y dejo solo al cociente en ax
        Xor ah, ah

        Add di, ax      ;Muevo di al byte correspondiente

        Mov dl, 80h     ;Creo una mascara (1000 0000)
        Shr dl, cl      ; 1000 0000 ->
        Not dl          ; 1000 0000 -> 0111 1111
              

        And Byte Ptr es:[di], dl    ;Apago el bit correspondiente

        Pop di
        Pop dx
        Pop cx
        Pop bx 
        Pop ax
        Ret 
    EliminarElemento EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;EstaElementoEnConjunto
    ;   SI <- Ofset del conjunto
    ;   AL <- Elemento a buscar
    ;Output:
    ;   CF = 1 si el conjunto contiene el elemento (True)
    ;   CF = 0 si el conjunto NO contiene el elemento (False)
    EstaElementoEnConjunto Proc Near
        Push ax
        Push bx
        Push cx
        Push si

        Mov bx, 8       ;Dividimos al entre 8       al <- cociente/bytes offset     ah <- residuo/bits offset
        Xor ah, ah
        Div bl

        Mov cl, ah      ;Guardo el residuo en cl, y dejo solo al cociente en ax
        Xor ah, ah

        Add si, ax      ;Muevo si al byte correspondiente
        Xor ax, ax

        Cld
        LodSB           ;Muevo el byte a al

        Inc cl
        Shl al, cl      ;El bit correspondiente cae al carryflag
        
        Pop si
        Pop cx
        Pop bx 
        Pop ax
        Ret
    EstaElementoEnConjunto EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;CompararConjuntos
    ;Input:
    ;   Si <- offset conjunto 1
    ;   DI <- offset conjunto 2
    ;Output:
    ;   CF = 1 si los conjuntos son iguales (True)
    ;   CF = 0 si los conjuntos son diferentes (False)
    CompararConjuntos Proc Near
        Push cx
        Push di
        Push si

        Mov cx, 32
        Cld
        Repe CmpSB          ;compara los 32 bytes
        Je CC_SonIguales

        Clc                 ; cf = 0
        Jmp CC_Fin

        CC_SonIguales:
        Stc                 ; cf = 1

        CC_Fin:
        Pop si  
        Pop di
        Pop cx
        Ret
    CompararConjuntos EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;CardinalidadConjunto
    ;Input:
    ;   si <- offset del conjunto\
    ;Output:
    ;   ax <- Cardinalidad
    CardinalidadConjunto Proc Near
        Push cx
        Push dx
        Push si

        Xor dx, dx              ; dx contara los elementos y luego se lo pasa a ax    
        Cld   

        Mov cx, 32
        CA_ByteLoop:            ;recorro los 32 bytes
            
            LodSB               ;Carga el byte en al

            Cmp al, 0
            je CA_ByteVacio     ;Si el byte esta vacion no lo analizo

            Push cx

            Mov cx, 8
            CA_BitLoop:         ;Recorro los 8 bits
                Shl al, 1
                Adc dx, 0          ;Sumo el carry a dx
            Loop CA_BitLoop

            Pop cx

            CA_ByteVacio:
        Loop CA_ByteLoop

        Mov ax, dx              ;Muevo la cardinalidad a dx

        Pop si
        Pop dx
        Pop cx
        Ret
    CardinalidadConjunto EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;EsSubconjunto
    ;Input:
    ;   DI <- Conjunto
    ;   SI <- Posible subconjunto
    ;Output:
    ;   CF = 1 si es subconjunto (True)
    ;   CF = 0 si NO es subconjunto (False)
    EsSubconjunto Proc Near
        Push ax
        Push cx
        Push di
        Push si


        Cld
        Xor ax, ax

        Mov cx, 32
        SC_ByteLoop:

            LodSB           ; al <- byte del posible subconjunto            
            Mov ah, es:[di] ; ah <- byte del conjunto
            Inc di

            ;Para que sea subconjunto al no debe tener ningun bit encendido que no tenga ah

            And ah, al      ;Elimino de ah todos los bits encendidos que no esten en al
            Cmp ah, al      ;Si son iguales entonces se sigue cumpliendo que al no tiene elementos que no tiene ah
            Jne SC_NoEsSubconjunto

        Loop SC_ByteLoop

        Stc                 ;Si se cumple la condicion en todos los bytes, cf = 1
        Jmp SC_Fin

        SC_NoEsSubconjunto:
        Clc                 ;Si no se cumple en algun byte, cf = 0

        SC_Fin:
        Pop si
        Pop di
        Pop cx
        Pop ax
        Ret
    EsSubconjunto EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;EsSubconjuntoPropio
    ;Input:
    ;   DI <- Conjunto
    ;   SI <- Posible subconjunto propio
    ;Output:
    ;   CF = 1 si es subconjunto propio (True)
    ;   CF = 0 si NO es subconjunto propio (False)
    EsSubconjuntoPropio Proc Near
        Push di
        Push si

        Call EsSubconjunto              ;Verificamos que sea subconjunto
        Jnc SCP_NoEsSubconjuntoPropio

        Call CompararConjuntos          ;Verficamos que no sean iguales para que sea propio
        Jc SCP_NoEsSubconjuntoPropio

        Stc                             ;Si pasa los 2 filtros, cf = 1
        Jmp SCP_Fin

        SCP_NoEsSubconjuntoPropio:      ;Si no pasa algun filtro, cf = 0
        Clc

        SCP_Fin:
        Pop si
        Pop di
        Ret
    EsSubconjuntoPropio EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;UnionConjuntos
    ;Input:
    ;   SI <- Offset Conjunto A
    ;   BX <- Offset Conjunto B
    ;   DI <- Offset del resultado de la union
    ;Output:
    ;   ES:[DI] <- Resultado de la union
    UnionConjuntos Proc Near
        Push ax
        Push bx
        Push cx
        Push di
        Push si

        Xor ax, ax
        Cld             ; df ----->

        Mov cx, 32
        UC_LoopByte:

            LodSB                           ;Guardo el byte del conjunto A en al
            Or al, Byte Ptr es:[bx]         ;hago la union (or) de ambos conjuntos y lo guardo en al
            Inc bx
            StoSB                           ;Escribo al (union de los bytes) en es:di (conjunto resultado)

        Loop UC_LoopByte

        Pop si
        Pop di
        Pop cx
        Pop bx
        Pop ax
        Ret
    UnionConjuntos EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;InterseccionConjuntos
    ;Input:
    ;   SI <- Offset Conjunto A
    ;   BX <- Offset Conjunto B
    ;   DI <- Offset del resultado de la interseccion
    ;Output:
    ;   ES:[DI] <- Resultado de la interseccion
    InterseccionConjuntos Proc Near
        Push ax
        Push bx
        Push cx
        Push di
        Push si

        Xor ax, ax
        Cld             ; df ----->

        Mov cx, 32
        IC_LoopByte:

            LodSB                           ;Guardo el byte del conjunto A en al
            And al, Byte Ptr es:[bx]         ;hago la interseccion (And) de ambos conjuntos y lo guardo en al
            Inc bx
            StoSB                           ;Escribo al (interseccion de los bytes) en es:di (conjunto resultado)

        Loop IC_LoopByte

        Pop si
        Pop di
        Pop cx
        Pop bx
        Pop ax
        Ret
    InterseccionConjuntos EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DiferenciaConjuntos
    ;
    ;       A - B
    ;
    ;Input:
    ;   SI <- Offset Conjunto A
    ;   BX <- Offset Conjunto B
    ;   DI <- Offset del resultado de la Diferencia
    ;Output:
    ;   ES:[DI] <- Resultado de la Diferencia
    DiferenciaConjuntos Proc Near
        Push ax
        Push bx
        Push cx
        Push di
        Push si

        Xor ax, ax
        Cld             ; df ----->

        Mov cx, 32
        DC_LoopByte:

            LodSB                           ;Guardo el byte del conjunto A en al
            Mov ah, Byte Ptr es:[bx]        ;Guardo en ah el byte del conjunto B


            ; A - B = Tods los elementos de A que no esten en B
            ; Si hago not al byte de B, y luego un and con el byte de A, todos los bytes de A que coincidan con un 0 del B seran cero, los demas quedaran como en al

            Not ah
            And al, AH                       ;hago la Diferencia (And) de ambos conjuntos y lo guardo en al
            Inc bx
            StoSB                           ;Escribo al (Diferencia de los bytes) en es:di (conjunto resultado)

        Loop DC_LoopByte

        Pop si
        Pop di
        Pop cx
        Pop bx
        Pop ax
        Ret
    DiferenciaConjuntos EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;DiferenciaSimetricaConjuntos
    ;Input:
    ;   SI <- Offset Conjunto A
    ;   BX <- Offset Conjunto B
    ;   DI <- Offset del resultado de la Diferencia Simetrica
    ;Output:
    ;   ES:[DI] <- Resultado de la Diferencia Simetrica
    DiferenciaSimetricaConjuntos Proc Near
        Push ax
        Push bx
        Push cx
        Push di
        Push si

        Xor ax, ax
        Cld             ; df ----->

        Mov cx, 32
        DSC_LoopByte:

            LodSB                           ;Guardo el byte del conjunto A en al
            Xor al, Byte Ptr es:[bx]         ;hago la Diferencia Simetrica (Xor) de ambos conjuntos y lo guardo en al
            Inc bx
            StoSB                           ;Escribo al (Diferencia Simetrica de los bytes) en es:di (conjunto resultado)

        Loop DSC_LoopByte

        Pop si
        Pop di
        Pop cx
        Pop bx
        Pop ax
        Ret
    DiferenciaSimetricaConjuntos EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ComplementoConjunto
    ;Input:
    ;   SI <- Offset Conjunto A
    ;   DI <- Offset del resultado del complemento del conjunto A
    ;Output:
    ;   ES:[DI] <- complemento del conjunto A
    ComplementoConjunto Proc Near
        Push ax
        Push cx
        Push di
        Push si

        Xor ax, ax
        Cld             ; df ----->

        Mov cx, 32
        COMC_LoopByte:

            LodSB                           ;Guardo el byte del conjunto A en al
            Not al                          ;Saco el complemento del byte
            StoSB                           ;Guardo el complemento en es:[di]

        Loop COMC_LoopByte

        Pop si
        Pop di
        Pop cx
        Pop ax
        Ret
    ComplementoConjunto EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ImprimirProductoCartesiano
    ;Input:
    ;   SI <- offset conjunto A
    ;   DI <- offset conjunto B
    ;   AH <- Tipo conjunto A (0 = int, 1 = string)
    ;   AL <- Tipo conjunto B (0 = int, 1 = string)
    ;Output:
    ;   Imprime el prodano en la terminal
    ImprimirProductoCartesiano Proc Near
        Push ax
        Push bx
        Push di
        Push si
        
        ;Guardo los tipos de los conjuntos
        Mov TipoA, ah      ;Tipo A           
        Mov TipoB, al      ;Tipo B
        Xor ax, ax

        Lea bx, StartBrackets       ; {
        Call Imprimir 

        Mov ComaFlag, 0
        
        Mov ElemA, 0
        IPC_BitLoopA:

            Mov al, ElemA                     ; Busco los elementos de A
            Call EstaElementoEnConjunto           
            Jnc IPC_FinBitLoopA

            ;Cuando encuentre un elemento de a:        

            Mov ElemB, 0
            IPC_BitLoopB:

                Push si

                Mov si, di                  ; Busco los elementos de B
                Mov al, ElemB
                Call EstaElementoEnConjunto
                Jnc IPC_FinBitLoopB

                ;Cuando encuentre un elemento de b

                Cmp ComaFlag, 0     ;Imprimo o no la coma
                je IPC_NoComa

                Lea bx, Coma
                Call Imprimir

                IPC_NoComa:
                Mov ComaFlag, 1
                

                ; ah <- Elemento de A       al <- Elemento de B
                ; dh <- Tipo de A           dl <- Tipo de B

                Mov ah, ElemA
                Mov al, ElemB
                Mov dh, TipoA
                Mov dl, TipoB

                Call ImprimirParOrdenado    ;Imprimo par ordenado

                IPC_FinBitLoopB:
                Pop si

                Cmp ElemB, 255
                Inc ElemB
            JB IPC_BitLoopB

            IPC_FinBitLoopA:
            Cmp ElemA, 255
            Inc ElemA
        Jb IPC_BitLoopA

        Lea bx, EndBrackets     ; }
        Call Imprimir

        
        Pop si
        Pop di
        Pop bx
        Pop ax
        Ret
    ImprimirProductoCartesiano Endp
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;AgregarString
    ;Input:
    ;   DI <- Ofset del conjunto
    ;   SI <- Offset del string
    ;Output:
    ;   Añade los caracteres del string al conjunto
    ;
    ;       NOTA: usa ASCIIZ
    ;
    AgregarString Proc Near
        Push ax
        Push di
        Push si

        Cld         ; df --->

        AS_LoopString:
            LodSB               ;Cargo a al el char de string

            Cmp al, 0           ;Estoy usando ASCIIZ entonces un 00h marca el final del string
            Je AS_Fin

            Call AgregarElemento    ;Anado el contenido de al

        Jmp AS_LoopString

        AS_Fin:
        Pop si
        Pop di
        Pop ax
        Ret
    AgregarString EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;EliminarString
    ;Input:
    ;   DI <- Ofset del conjunto
    ;   SI <- Offset del string
    ;Output:
    ;   elimina los caracteres del string al conjunto
    ;
    ;       NOTA: usa ASCIIZ
    ;
    EliminarString Proc Near
        Push ax
        Push di
        Push si

        Cld         ; df --->

        ElS_LoopString:
            LodSB               ;Cargo a al el char de string

            Cmp al, 0           ;Estoy usando ASCIIZ entonces un 00h marca el final del string
            Je ElS_Fin

            Call EliminarElemento    ;Anado el contenido de al

        Jmp ElS_LoopString

        ElS_Fin:
        Pop si
        Pop di
        Pop ax
        Ret
    EliminarString EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;AgregarVectorNumeros
    ;Input:
    ;   DI <- Ofset del conjunto
    ;   SI <- Offset del vector
    ;   cx <- tamaño del vector
    ;Output:
    ;   Añade los numeros del vector al conjunto
    AgregarVectorNumeros Proc Near
        Push ax
        Push cx
        Push di
        Push si

        Cld         ; df --->

        Xor ax, ax

        Cmp cx, 0
        je AVC_Fin              ;Si es de tamaño 0 se salta el loop

        AVC_LoopVector:

            LodSB               ;Cargo a al el char del vector

            Call AgregarElemento    ;Anado el contenido de al

        Loop AVC_LoopVector

        AVC_Fin:
        Pop si
        Pop di
        Pop cx
        Pop ax
        Ret
    AgregarVectorNumeros EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;EstaStringEnConjunto
    ;EstaStringEnConjunto
    ;Input:
    ;   DI <- Ofset del conjunto
    ;   SI <- Offset del string
    ;Output:
    ;   CF = 1 si el conjunto contiene el string (True)
    ;   CF = 0 si el conjunto NO contiene el string (False)
    ;
    ;       NOTA: usa ASCIIZ
    ;
    EstaStringEnConjunto Proc Near
        Push ax
        Push di
        Push si
        Cld                     ; df --->
        ESC_LoopString:
            LodSB               ;Cargo a al el char de string
            Cmp al, 0           ;Estoy usando ASCIIZ entonces un 00h marca el final del string
            Je ESC_STC
            Push si
            Mov si, di                      ;Cambio di a si, porque en la funcion EstaElementoEnConjunto si contiene el offset del comjunto
            Call EstaElementoEnConjunto     ;Compruebo si al esta en el conjunto
            Pop si
            Jnc ESC_NoTieneElemento
        Jmp ESC_LoopString
        ESC_NoTieneElemento:
        Clc                     ; si hay algun elemento que no este cf = 0
        Jmp ESC_Fin
        ESC_STC:
        Stc                     ; si estan todos los elementos del string cf = 1
        ESC_Fin:
        Pop si
        Pop di
        Pop ax
        Ret
    EstaStringEnConjunto EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -


;**Auxiliares archivos**
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;ImprimirError
    ;ax <- codigo de error
    ImprimirError Proc Near

        Lea bx, ErrorEnLinea
        Call Imprimir
        Mov di, ContadorLineas
        Call ImprimirNumero
        Lea bx, CambiarLinea
        Call Imprimir

        
        Cmp ax, 02h
        je ImpErr_02h
        Cmp ax, 03h
        je ImpErr_03h
        Cmp ax, 05h
        je ImpErr_05h

        Jmp ImpErr_Next

        ImpErr_02h:
            Lea bx, Error02h
            Call Imprimir
            ret
        ImpErr_03h:
            Lea bx, Error03h
            Call Imprimir
            ret
        ImpErr_05h:
            Lea bx, Error05h
            Call Imprimir
            ret

        ImpErr_Next:

        Cmp ax, 10
        jb ImpErr_Desconocido
        Cmp ax, 27
        ja ImpErr_Desconocido

        Mov bx, ax
        Sub bx, 10
        Shl bx, 1

        Mov bx, ds:[TablaDeErrores+bx]
        Call Imprimir
        ret

        ImpErr_Desconocido:
            Lea bx, ErrorDesconocido
            Call Imprimir 
            ret
    ImprimirError EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;EjecutarArchivo
    ;Input:
    ;   Handle
    ;Output:
    ;   Lee el archivo y ejecuta las instrucciones
    EjecutarArchivo Proc Near

        EA_Loop:
            Inc ContadorLineas      ;Incremento el contador de lineas

            Call LeerLinea
                jc EA_FinArchivo    ;Cf = 1 cuando llega al final del archivo
    

            Call LimpiarLinea
                Cmp Byte Ptr LineaLimpia, 00h
                je EA_Loop

            Call InterpretarLinea
            Call EjecutarInstruccion

            Inc LineasExitosas

            Jmp EA_Loop

        EA_FinArchivo:
            Ret

    EjecutarArchivo EndP

;***Rutinas para interpretar una linea***

;LeerLinea
    ;Input:
    ;   Handle      
    ;   FilePointer
    ;Output:
    ;   LineaActual <- Se escribe lo que se leyo de la linea del archivo
    ;   CF = 0
    ;   CF = 1 <- Se llego al fin del archivo
    LeerLinea Proc Near
        Push ax
        Push bx
        Push cx
        Push dx
        Push di
        Push si

        Clc
        Lea di, LineaActual

        LL_Loop:
            Mov bx, handle      ;Archivo a leer
            Mov cx, 1           ;Numero de caracteres a leer
            Lea dx, Buffy       ;Aqui se guardara el caracter leido
            Mov ah, 3Fh
            Int 21h             ;Se pasa el caracter a buffy y se autoincrementa el file pointer

            jc LL_Error            ; Si cf = 1, ocurrio un error

            Cmp ax, 00h         ;La cantidad de caracteres leidos se devuelve en ax ( ax = 1 -> Leyo ) ( ax = 0 -> se acabo el archivo )
            je LL_FinDelArchivo

            Cmp Byte Ptr Buffy, 0Dh ;Nos saltamos la vuelta de carril
            Je LL_Loop

            Cmp Byte Ptr Buffy, 0Ah ; 0Ah representa el fin de la linea
            je LL_FinDeLinea

            Lea si, Buffy           ;Muevo el byte de buffy al byte al qeu apunta di dentro de LineaActual
            MovSB
        Jmp LL_Loop

        LL_FinDelArchivo:
            Stc
            Jmp LL_Salir

        LL_FinDeLinea:
            Clc 
            Jmp LL_Salir

        LL_Salir:
            mov byte ptr [di], 00h  ;Marca el final del asciiz

            Pop si
            Pop di
            Pop dx
            Pop cx
            Pop bx
            Pop ax
            Ret 

        LL_Error:
            Call ImprimirError
            Jmp FinalizarPrograma
    LeerLinea EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;LimpiarLinea
    ;Input:
    ;   LineaActual <- Linea a limpiar de comentarios y espacios en blanco inecesarios
    ;Output:
    ;   LineaLimpia <- Linea limpia, lista para ser interpretada
    LimpiarLinea Proc Near
        Push ax
        Push di
        Push si

        Cld

        Lea si, LineaActual                 ;Cargo los offsets
        Lea di, LineaLimpia

        Dec si
        LimpL_PreInstruccion:               ;Limpiar espacios en blanco antes de la instruccion
            Inc si
            Cmp Byte Ptr ds:[si], 20h
            je LimpL_PreInstruccion
            Cmp Byte Ptr ds:[si], 09h
            je LimpL_PreInstruccion

        LimpL_Instruccion:
            Cmp Byte Ptr ds:[si], '#'       ;Corta al llegar a un comentario
            je LimpL_PosInstruccion

            Cmp Byte Ptr ds:[si], 00h       ;Corta al llegar al final de la linea
            je LimpL_PosInstruccion

            Cmp Byte Ptr ds:[si], 20h       ;Si es espacio o tab, solo escribe un espacio
            je LimpL_Espacio
            Cmp Byte Ptr ds:[si], 09h
            je LimpL_Espacio

            Cmp Byte Ptr ds:[si], '"'
            je LimpL_String

            MovSB                           ;Escribo el caracter en LineaLimpia, 

        Jmp LimpL_Instruccion

        LimpL_Espacio:                      ;Si es espacio o tab, solo escribe un espacio
            Mov Byte Ptr ds:[di], 20h                ;Escribo el espacio en blanco en LineaLimpia
            Inc di
            LimpL_EspacioLoop:              ;Incremento si hasta que apunte a algo que no sea espacio en blanco
                Inc si

                Cmp Byte Ptr ds:[si], 20h
                je LimpL_EspacioLoop
                Cmp Byte Ptr ds:[si], 09h
                je LimpL_EspacioLoop

                Jmp LimpL_Instruccion

        LimpL_String:                       ;Escribo TODO lo que este dentro de comillas
            MovSB                           ;Escribo el caracter en LineaLimpia,     
            Cmp Byte Ptr ds:[si], '"'       ;Si llega al final
            je LimpL_FinString
            Cmp Byte Ptr ds:[si], 00h       ;Si llega al final
            jne LimpL_String
                Mov ax, 14
                Jmp LimpL_Error

            LimpL_FinString:
                MovSB
                Jmp LimpL_Instruccion

        LimpL_PosInstruccion:
            Cmp di, offset LineaLimpia      ;Si la linea no tuvo codigo
            je LimpL_Fin

            Cmp Byte Ptr ds:[di-1], 20h
            Jne LimpL_Fin

            Dec di                          ;Si queda un espacio en blanco despues de la instruccion lo elimino (es imposible que haya mas de uno pues ya debio haber sido transformado a solo 1)

        LimpL_Fin:
            Mov Byte Ptr ds:[di], 00h       ;Escribo el 00h que marca el final

            Pop si
            Pop di
            Pop ax
            Ret

        LimpL_Error:
            Call ImprimirError
            Jmp FinalizarPrograma
    LimpiarLinea EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;InterpretarLinea
    ;Input:
    ;   LineaLimpia <- Contiene la instruccion y los operadores
    ;Output:
    ;   Instruccion <- Numero qu representa la instruccion
    ;   OffsetVariable1 <- Direccion del offset del operando 1
    ;   OffsetVariable2 <- Direccion del offset del operando 2
    ;   StringLiteral <- Literal de string
    ;   NumLiteral <- Literal de Numero
    ;   CaracterLiteral <- 
    ;   EsLiteralOp2 <- 1 verdadero     0 falso
    InterpretarLinea Proc Near
        Push ax
        Push bx
        Push cx
        Push dx
        Push di
        Push si

        Call InterpretarInstruccion     ;Guardo la intruccion en Instruccion

        Lea si, ds:[LineaLimpia + 3]    ;Direccion antes del operando
        Cmp Byte Ptr ds:[si], 00h
        Jne ILin_Next
            Mov ax, 24                  ;Si no hay operando 1
            Jmp ILin_Error

        ILin_Next:
        Inc si
        Call InterpretarOperando
        
            Cmp ah, 1               ;ah = 0: variable       ah = 1: literal
            Jne ILin_Op1NoEsLit
                Mov ax, 12
                Jmp ILin_Error

            ILin_Op1NoEsLit:
                Mov TipoOp1, al
                Mov Word Ptr OffsetVariable1, bx

        Cmp Byte Ptr ds:[si], 00h
        je ILin_SoloUnOperando

        Mov HayOp2,1

        Inc si
        Call InterpretarOperando
            Mov TipoOp2, al
            Mov Word Ptr OffsetVariable2, bx
            Mov EsLiteralOp2, ah

        Cmp Byte Ptr ds:[si], 00h
        Je Ilin_Fin

            Mov ax, 13             ;No puede haber un tercer operando
            Jmp ILin_Error

        ILin_SoloUnOperando:
            Mov HayOp2, 0
            Jmp Ilin_Fin

        Ilin_Fin:
            Pop si
            Pop di
            Pop dx
            Pop cx
            Pop bx
            Pop ax
            Ret

        ILin_Error:
        Call ImprimirError
        Jmp FinalizarPrograma
    InterpretarLinea EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;InterpretarInstruccion
    ;Input:
    ;   LineaLimpia <- Contiene la instruccion en los primero 3 espacios
    ;OutPut:
    ;   Instruccion <- Codigo que representa la instruccion leida
    InterpretarInstruccion Proc Near
        Push ax
        Push bx
        Push cx
        Push di
        Push si


        Lea si, LineaLimpia
        Lea di, BufferIns

        Mov cx, 3
        IIns_Loop:                      ;Escribo la instruccion en el buffer en minuscula
            Mov al, Byte Ptr ds:[si] 
            Or al, 20h
            Mov Byte Ptr ds:[di], al
            Inc si
            Inc di
        Loop IIns_Loop 

        Cmp Byte Ptr ds:[si], 20h       ;Me aseguro que la instruccion sea solamente de 3 caracteres
        je IIns_DesignarCodigo

        Mov ax, 10                    ;Si la instruccion tiene mas de 3 caracteres
        Jmp IIns_Error

        IIns_DesignarCodigo:            ;Busco un codigo para asignarle
            Cld
            Lea bx, StrInstrucciones
            Xor ax, ax                  ;contador      

            IIns_Comparar:
                Lea si, BufferIns       ;asigno las casillas
                Mov di, bx
                Inc ax                  ;Incremento contador
                
                Mov cx, 3               ;Leo los 3 bits
                Rep CmpSB
                je IIns_DarCodigo       ;Si son iguales

                Add bx, 3               ;Muevo bx al proximo codigo

                Cmp ax, 16              ;repito hasta 16
                jb IIns_Comparar

                Mov ax, 11             ;Si llega a 16 y no encontro
                Jmp IIns_Error

            IIns_DarCodigo:
                Mov Instruccion, al     ;Asigno el codigo (Como estan continuas en memoria, el contador guarda su codigo)

        Pop si
        Pop di
        Pop cx
        Pop bx
        Pop ax      
        Ret

        IIns_Error:
            Call ImprimirError
            Jmp FinalizarPrograma
    InterpretarInstruccion EndP

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;InterpretarOperando
    ;Input:
    ;   SI <- Offset del operando em LineaLimpia
    ;Output:
    ;   AL <- Tipo de dato detectado ('K', 'C', 'S', 'N').
    ;   AH <- 0 si es Variable, 1 si es Literal.
    ;   BX <- el offset en memoria de la variable o literal
    ;   StringLiteral
    ;   NumLiteral
    ;   CaracterLiteral
    InterpretarOperando Proc Near

        Cmp Byte Ptr ds:[si], '"'    ;Pruebo si es literal string  
        Jne IOp_LiteralNumerico

            Call InterpretarString  ;Si es String
            Mov al, 's'
            Mov ah, 01h
            Lea bx, StringLiteral
            Jmp IOp_Fin

        IOp_LiteralNumerico:                ;Pruebo si es literal numerico
        Cmp Byte Ptr ds:[si], '0'           
        jb IOp_LiteralCaracter
        Cmp Byte Ptr ds:[si], '9'
        ja IOp_LiteralCaracter

            Call InterpretarLiteralNumerico ;Si es literal numerico, lo escribo en NumLiteral
            Mov al, 'n'                     ;Tipo del operando
            Mov ah, 01h                     ; 1 es literal
            Lea bx, NumLiteral
            Jmp IOp_Fin


        IOp_LiteralCaracter:                       ;Compruebo que sea un solo Caracter
        Cmp Byte Ptr ds:[si+1], 00h
        Je IOp_EsCaracter
        Cmp Byte Ptr ds:[si+1], 20h
        Je IOp_EsCaracter
        Jmp IOp_Variable

            IOp_EsCaracter:
            Mov al, Byte Ptr ds:[si]                ;Si es un literal caracter, lo escribo en caracterLiteral
            Mov Byte Ptr CaracterLiteral, al
            Mov al, 'c'
            Mov ah, 01h
            Lea bx, CaracterLiteral
            Inc si                                  
            Jmp IOp_Fin
        
        IOp_Variable:
        Cmp Byte Ptr ds:[si+2], 00h     ;Comprueba que tiene 2 caracteres
        Je IOp_EsVariable
        Cmp Byte Ptr ds:[si+2], 20h
        Je IOp_EsVariable

        Jmp IOp_OperandoDesconocido

            IOp_EsVariable:
            Cmp Byte Ptr ds:[si+1], '0'     ;comprueba que su segundo caracter es un numero
            jb IOp_OperandoDesconocido
            Cmp Byte Ptr ds:[si+1], '9'
            Ja IOp_OperandoDesconocido

            Call InterpretarVariable                ;Si es una variable, devuelvo su offset en bx, y su tipo en al
            Mov ah, 00h
            Jmp IOp_Fin

        IOp_Fin:
            Ret

        IOp_OperandoDesconocido:
            Mov ax, 17
            Jmp IOP_Error

        IOP_Error:
            Call ImprimirError
            Jmp FinalizarPrograma
    InterpretarOperando EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;InterpretarString
    ;Input:
    ;       Si <- offset string
    ;Output:
    ;   StringLiteral. <- String
    InterpretarString Proc Near
        Push ax
        Push di

        Lea di, StringLiteral
        Cld

        Inc si

        IStr_Loop:
            Cmp Byte Ptr ds:[si], 00h
            je Istr_Error
            Cmp Byte Ptr ds:[si], '"'
            je IStr_Fin
            MovSB
        Jmp IStr_Loop

        IStr_Fin:
            Mov Byte Ptr ds:[di], 00h
            Inc si                      ;Apunta al 00h o 20h

            Pop di
            Pop ax
            Ret
        Istr_Error:
            Mov ax, 14
            Call ImprimirError
            Jmp FinalizarPrograma
    InterpretarString EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;InterpretarLiteralNumerico
    ;Input:
    ;   SI <-Offset del numero en ascii
    ;Output:
    ;   NumLiteral <-Numero
    InterpretarLiteralNumerico Proc Near
        Push ax
        Push bx

        Xor ax, ax      ;al acumulador
        Mov bh, 10

        ILitNum_Loop:
            Cmp Byte Ptr ds:[si], 20h       ;Leo hasta que se acabe el numero
            je ILitNum_Fin
            Cmp Byte Ptr ds:[si], 00h
            je ILitNum_Fin

            Cmp Byte Ptr ds:[si], '0'       ;Compruebo que sea un numero
            jb ILitNum_CaracterInvalido
            Cmp Byte Ptr ds:[si], '9'
            ja ILitNum_CaracterInvalido

            Mov bl, Byte Ptr ds:[si]
            Sub bl, '0'                     ;Convierto el ascii en numero

            Mul bh                          ;Multiplico por 10 para anadir el nuevo numero
            jc ILitNum_NumeroDemasiadoGrande
            Add al, bl
            jc ILitNum_NumeroDemasiadoGrande

            Inc si
        Jmp ILitNum_Loop

        ILitNum_Fin:
            Mov Byte Ptr NumLiteral, al
            Pop bx
            Pop ax
            Ret

        ILitNum_CaracterInvalido:
            Mov ax, 16
            Jmp ILitNum_Error
        ILitNum_NumeroDemasiadoGrande:
            Mov ax, 15
        ILitNum_Error:
            Call ImprimirError
            Jmp FinalizarPrograma
    InterpretarLiteralNumerico EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;InterpretarVariable
    ;Input:
    ;   si <- offset de la variable
    ;Output:
    ;   bx <- offset de la variable
    ;   al <- Tipo de la variable
    InterpretarVariable Proc Near

        Mov al, Byte Ptr ds:[si]        ;Letra
        Mov bl, Byte Ptr ds:[si+1]      ;Numero ascii
        Xor bh, bh
        Or al, 20h                      ;Letra en minuscula
        Sub bl, '0'                     ;Numero entero
                                

            Cmp al, 'k'
            Jne IVar_s
                Shl bx, 1                       ;Lo multiplico por 2, recorre words
                Mov bx, ds:[TablaConjuntos+bx]
                Mov al, 'k'
                Jmp IVar_Fin

            IVar_s:
            Cmp al, 's'
            Jne IVar_c
                Shl bx, 1                       ;Lo multiplico por 2, recorre words
                Mov bx, ds:[TablaStrings+bx]
                Mov al, 's'
                Jmp IVar_Fin

            IVar_c:
            Cmp al, 'c'
            Jne IVar_n
                Lea bx, ds:[c0+bx]
                Mov al, 'c'
                Jmp IVar_Fin

            IVar_n:
            Cmp al, 'n'
            Jne Ivar_Error
                Lea bx, ds:[n0+bx]
                Mov al, 'n'
                Jmp IVar_Fin

        Ivar_Error:
            Mov ax, 18
            Call ImprimirError 
            Jmp FinalizarPrograma   
        
        IVar_Fin:
            Add si, 2               ;ahora apunta a 00h o 20h
            Ret
    InterpretarVariable EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;EjecutarInstruccion
    ;Input:
    ;   Instruccion <- Codigo de la instruccion
    ;Output:
    ;   Llama a la funcion que ejecuta la instruccion
    EjecutarInstruccion Proc Near
        
        Cmp Byte Ptr Instruccion, 1
        Jne EI02
            Call Ejecutar_MOV
            Ret
        EI02:
        Cmp Byte Ptr Instruccion, 2
        Jne EI03
            Call Ejecutar_PRN
            Ret
        EI03:
        Cmp Byte Ptr Instruccion, 3
        Jne EI04
            Call Ejecutar_PRC
            Ret
        EI04:
        Cmp Byte Ptr Instruccion, 4
        Jne EI05
            Call Ejecutar_INS
            Ret
        EI05:
        Cmp Byte Ptr Instruccion, 5
        Jne EI06
            Call Ejecutar_DEL
            Ret
        EI06:
        Cmp Byte Ptr Instruccion, 6
        Jne EI07
            Call Ejecutar_HAY
            Ret
        EI07:
        Cmp Byte Ptr Instruccion, 7
        Jne EI08
            Call Ejecutar_EQU
            Ret
        EI08:
        Cmp Byte Ptr Instruccion, 8
        Jne EI09
            Call Ejecutar_LEN
            Ret
        EI09:
        Cmp Byte Ptr Instruccion, 9
        Jne EI10
            Call Ejecutar_SUB
            Ret
        EI10:
        Cmp Byte Ptr Instruccion, 10
        Jne EI11
            Call Ejecutar_SBP
            Ret
        EI11:
        Cmp Byte Ptr Instruccion, 11
        Jne EI12
            Call Ejecutar_UNI
            Ret
        EI12:
        Cmp Byte Ptr Instruccion, 12
        Jne EI13
            Call Ejecutar_INT
            Ret
        EI13:
        Cmp Byte Ptr Instruccion, 13
        Jne EI14
            Call Ejecutar_DIF
            Ret
        EI14:
        Cmp Byte Ptr Instruccion, 14
        Jne EI15
            Call Ejecutar_SIM
            Ret
        EI15:
        Cmp Byte Ptr Instruccion, 15
        Jne EI16
            Call Ejecutar_CMP
            Ret
        EI16:
            Call Ejecutar_CAR
            Ret

    EjecutarInstruccion EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Ejecutar_MOV Proc Near
        Push ax
        Push si
        Push di

            
            Cmp HayOp2, 1           ;Comprueba que haya segundo operando
            je MOV_Next1
                Mov ax, 24
                Jmp MOV_Error
        MOV_next1:
            Lea si, TipoOp1          ;Comprueba que ambos operandos tengan el mismo tipo
            Lea di, TipoOp2
            CmpSB
            je MOV_Next2
                Mov ax, 20
                Jmp MOV_Error



        MOV_Next2:                  ;Ejecuta la instruccion dependiendo del tipo de variable
        Mov di, Word Ptr OffsetVariable1
        Mov si, Word Ptr OffsetVariable2

        Cmp TipoOp1, 'k'
        Jne MOV_s
            Call CopiarConjunto
            Jmp MOV_Fin

        MOV_s:
        Cmp TipoOp1, 's'
        Jne MOV_cn
            
            Cld
            MOV_c_Loop:
                Mov al, Byte Ptr ds:[si]
                Mov Byte Ptr ds:[di], al
                Inc si
                Inc di
                Cmp al, 00h
                Je MOV_Fin
                Jmp MOV_c_Loop
                
        MOV_cn:
            Cld
            MovSB
            Jmp MOV_Fin

        MOV_Fin:
            Pop di
            Pop si
            Pop ax
            Ret

        MOV_Error:
            Call ImprimirError
            Jmp FinalizarPrograma
    Ejecutar_MOV EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Ejecutar_PRN Proc Near

        Cmp HayOp2, 0           ;Comprueba que tenga un solo operando
        je PRN_Next1
            Mov ax, 19
            Jmp PRN_Error

        PRN_Next1:

        Cmp TipoOp1, 'k'
        Jne PRN_s
            Mov si, Word Ptr OffsetVariable1
            Call ImprimirConjuntoNumeros
            Push bx
            Lea bx, CambiarLinea
            Call Imprimir
            Pop bx
            Ret
            
        PRN_s:
        Cmp TipoOp1, 's'
        Jne PRN_c
            Mov si, Word Ptr OffsetVariable1
            Call ImprimirASCIIZ
            Push bx
            Lea bx, CambiarLinea
            Call Imprimir
            Pop bx
            Ret

        PRN_c:
        Cmp TipoOp1, 'c'
        Jne PRN_n
            Push ax
            Mov ah, 1
            Mov bx, Word Ptr OffsetVariable1
            Mov al, Byte Ptr ds:[bx] 
            Call ImprimirElemento
            Pop ax
            Push bx
            Lea bx, CambiarLinea
            Call Imprimir
            Pop bx
            Ret

        PRN_n:
            Push ax
            Mov ah, 0
            Mov bx, Word Ptr OffsetVariable1
            Mov al, Byte Ptr ds:[bx] 
            Call ImprimirElemento 
            Pop ax
            Push bx
            Lea bx, CambiarLinea
            Call Imprimir
            Pop bx
            Ret    
            
        PRN_Error:
            Call ImprimirError
            Jmp FinalizarPrograma
    Ejecutar_PRN EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Ejecutar_PRC Proc Near

        Cmp HayOp2, 0           ;Comprueba que tenga un solo operando
        je PRC_Next1
            Mov ax, 19
            Jmp PRC_Error

        PRC_Next1:
        Cmp TipoOp1, 'k'
        je PRC_Next2
            Mov ax, 21
            Jmp PRC_Error

        PRC_Next2:

        Mov si, Word Ptr OffsetVariable1
        Call ImprimirConjuntoCaracteres
            Push bx
            Lea bx, CambiarLinea
            Call Imprimir
            Pop bx

        Ret

        PRC_Error:
            Call ImprimirError
            Jmp FinalizarPrograma
    Ejecutar_PRC EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Ejecutar_INS Proc Near
        Cmp HayOp2, 1
        je INS_Next1
            Mov ax, 24
            Jmp INS_Error

        INS_Next1:
        Cmp TipoOp1, 'k'
        je INS_Next2
            Mov ax, 25
            Jmp INS_Error

        INS_Next2:
        Cmp TipoOp2, 'k'
        Jne INS_s
            Mov ax, 26
            Jmp INS_Error

        INS_s:
        Cmp TipoOp2, 's'
        Jne INS_cn
            Mov di, Word Ptr OffsetVariable1
            Mov si, Word Ptr OffsetVariable2
            Call AgregarString
            Ret

        INS_cn:
            Mov di, Word Ptr OffsetVariable1
            Mov bx, Word Ptr OffsetVariable2
            Mov al, Byte Ptr ds:[bx]
            Call AgregarElemento
            Ret

        INS_Error:
            Call ImprimirError
            Jmp FinalizarPrograma
    Ejecutar_INS EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Ejecutar_DEL Proc Near
        Cmp HayOp2, 1
        je DEL_Next1
            Mov ax, 24
            Jmp DEL_Error

        DEL_Next1:
        Cmp TipoOp1, 'k'
        je DEL_Next2
            Mov ax, 25
            Jmp DEL_Error

        DEL_Next2:
        Cmp TipoOp2, 'k'
        Jne DEL_s
            Mov ax, 26
            Jmp DEL_Error

        DEL_s:
        Cmp TipoOp2, 's'
        Jne DEL_cn
            Mov di, Word Ptr OffsetVariable1
            Mov si, Word Ptr OffsetVariable2
            Call EliminarString
            Ret

        DEL_cn:
            Mov di, Word Ptr OffsetVariable1
            Mov bx, Word Ptr OffsetVariable2
            Mov al, Byte Ptr ds:[bx]
            Call EliminarElemento
            Ret

        DEL_Error:
            Call ImprimirError
            Jmp FinalizarPrograma
    Ejecutar_DEL EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Ejecutar_HAY Proc Near
        Cmp HayOp2, 1
        je HAY_Next1
            Mov ax, 24
            Jmp HAY_Error

        HAY_Next1:
        Cmp TipoOp1, 'k'
        je HAY_Next2
            Mov ax, 25
            Jmp HAY_Error

        HAY_Next2:
        Cmp TipoOp2, 'k'
        Jne HAY_s
            Mov ax, 26
            Jmp HAY_Error

        HAY_s:
        Cmp TipoOp2, 's'
        Jne HAY_cn
            Mov si, Word Ptr OffsetVariable1
            Mov bx, Word Ptr OffsetVariable2
            HAY_s_Loop:
                Mov al, Byte Ptr ds:[bx]
                Inc bx
                Cmp al, 00h
                je HAY_s_True
                Call EstaElementoEnConjunto
                jc HAY_s_Loop
                    Clc
                    Call ImprimirBooleano
                    Ret

        
            HAY_s_True:
            Stc
            Call ImprimirBooleano
            Ret

        HAY_cn:
            Mov si, Word Ptr OffsetVariable1
            Mov bx, Word Ptr OffsetVariable2
            Mov al, Byte Ptr ds:[bx]
            Call EstaElementoEnConjunto
            Call ImprimirBooleano
            Ret

        HAY_Error:
            Call ImprimirError
            Jmp FinalizarPrograma
    Ejecutar_HAY EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Ejecutar_EQU Proc Near
        Cmp HayOp2, 1
        je EQU_Next1
            Mov ax, 24
            Jmp EQU_Error

        EQU_Next1:
            Cmp TipoOp1, 'k'
            je EQU_Next2
                Mov ax, 21
                Jmp EQU_Error
        EQU_Next2:    
            Cmp TipoOp2, 'k'
            je EQU_Ejecutar
                Mov ax, 21
                Jmp EQU_Error

        EQU_Ejecutar:
            Mov di, Word Ptr OffsetVariable1
            Mov si, Word Ptr OffsetVariable2
            Call CompararConjuntos
            Call ImprimirBooleano
            Ret
            
        EQU_Error:
            Call ImprimirError
            Jmp FinalizarPrograma
    Ejecutar_EQU EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Ejecutar_LEN Proc Near
        Cmp HayOp2, 1
        je LEN_Next1
            Mov ax, 24
            Jmp LEN_Error

        LEN_Next1:
        Cmp TipoOp1, 'n'
        je LEN_Next2
            Mov ax, 23
            Jmp LEN_Error

        LEN_Next2:
        Cmp TipoOp2, 'k'
        je LEN_Ejecutar
            Mov ax, 27
            Jmp LEN_Error

        LEN_Ejecutar:
        Mov si, Word Ptr OffsetVariable2
        Mov bx, Word Ptr OffsetVariable1
        Call CardinalidadConjunto
        Mov Byte Ptr ds:[bx], al
        Ret

        LEN_Error:
            Call ImprimirError
            Jmp FinalizarPrograma
    Ejecutar_LEN EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Ejecutar_SUB Proc Near
        Cmp HayOp2, 1
        je SUB_Next1
            Mov ax, 24
            Jmp SUB_Error

        SUB_Next1:
            Cmp TipoOp1, 'k'
            je SUB_Next2
                Mov ax, 21
                Jmp SUB_Error
        SUB_Next2:    
            Cmp TipoOp2, 'k'
            je SUB_Ejecutar
                Mov ax, 21
                Jmp SUB_Error

        SUB_Ejecutar:
            Mov di, Word Ptr OffsetVariable1
            Mov si, Word Ptr OffsetVariable2
            Call EsSubconjunto
            Call ImprimirBooleano
            Ret
            
        SUB_Error:
            Call ImprimirError
            Jmp FinalizarPrograma
    Ejecutar_SUB EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Ejecutar_SBP Proc Near
        Cmp HayOp2, 1
        je SBP_Next1
            Mov ax, 24
            Jmp SBP_Error

        SBP_Next1:
            Cmp TipoOp1, 'k'
            je SBP_Next2
                Mov ax, 21
                Jmp SBP_Error
        SBP_Next2:    
            Cmp TipoOp2, 'k'
            je SBP_Ejecutar
                Mov ax, 21
                Jmp SBP_Error

        SBP_Ejecutar:
            Mov di, Word Ptr OffsetVariable1
            Mov si, Word Ptr OffsetVariable2
            Call EsSubconjuntoPropio
            Call ImprimirBooleano
            Ret

        SBP_Error:
            Call ImprimirError
            Jmp FinalizarPrograma
    Ejecutar_SBP EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Ejecutar_UNI Proc Near

            Cmp HayOp2, 1           ;Comprueba que haya segundo operando
            je UNI_Next1
                Mov ax, 24
                Jmp UNI_Error

        UNI_Next1:
            Cmp TipoOp1, 'k'
            je UNI_Next2
                Mov ax, 21
                Jmp UNI_Error
        UNI_Next2:    
            Cmp TipoOp2, 'k'
            je UNI_Ejecutar
                Mov ax, 21
                Jmp UNI_Error
        
        UNI_Ejecutar:
        Mov si, Word Ptr OffsetVariable1
        Mov bx, Word Ptr  OffsetVariable2
        Mov di, Word Ptr OffsetVariable1

        Call UnionConjuntos
        Ret

        UNI_Error:
            Call ImprimirError
            Jmp FinalizarPrograma
    Ejecutar_UNI EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Ejecutar_INT Proc Near
    
            Cmp HayOp2, 1           ;Comprueba que haya segundo operando
            je INT_Next1
                Mov ax, 24
                Jmp INT_Error

        INT_Next1:
            Cmp TipoOp1, 'k'
            je INT_Next2
                Mov ax, 21
                Jmp INT_Error
        INT_Next2:    
            Cmp TipoOp2, 'k'
            je INT_Ejecutar
                Mov ax, 21
                Jmp INT_Error
        
        INT_Ejecutar:
        Mov si, Word Ptr OffsetVariable1
        Mov bx, Word Ptr OffsetVariable2
        Mov di, Word Ptr OffsetVariable1

        Call InterseccionConjuntos
        Ret

        INT_Error:
            Call ImprimirError
            Jmp FinalizarPrograma
    Ejecutar_INT EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Ejecutar_DIF Proc Near
    
            Cmp HayOp2, 1           ;Comprueba que haya segundo operando
            je DIF_Next1
                Mov ax, 24
                Jmp DIF_Error

        DIF_Next1:
            Cmp TipoOp1, 'k'
            je DIF_Next2
                Mov ax, 21
                Jmp DIF_Error
        DIF_Next2:    
            Cmp TipoOp2, 'k'
            je DIF_Ejecutar
                Mov ax, 21
                Jmp DIF_Error
        
        DIF_Ejecutar:
        Mov si, Word Ptr OffsetVariable1
        Mov bx, Word Ptr OffsetVariable2
        Mov di, Word Ptr OffsetVariable1

        Call DiferenciaConjuntos
        Ret

        DIF_Error:
            Call ImprimirError
            Jmp FinalizarPrograma
    Ejecutar_DIF EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Ejecutar_SIM Proc Near
    
            Cmp HayOp2, 1           ;Comprueba que haya segundo operando
            je SIM_Next1
                Mov ax, 24
                Jmp SIM_Error

        SIM_Next1:
            Cmp TipoOp1, 'k'
            je SIM_Next2
                Mov ax, 21
                Jmp SIM_Error
        SIM_Next2:    
            Cmp TipoOp2, 'k'
            je SIM_Ejecutar
                Mov ax, 21
                Jmp SIM_Error
        
        SIM_Ejecutar:
        Mov si, Word Ptr OffsetVariable1
        Mov bx, Word Ptr OffsetVariable2
        Mov di, Word Ptr OffsetVariable1

        Call DiferenciaSimetricaConjuntos
        Ret

        SIM_Error:
            Call ImprimirError
            Jmp FinalizarPrograma
    Ejecutar_SIM EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Ejecutar_CMP Proc Near

        Cmp HayOp2, 0           ;Comprueba que tenga un solo operando
        je CMP_Next1
            Mov ax, 19
            Jmp CMP_Error

        CMP_Next1:
        Cmp TipoOp1, 'k'
        je CMP_Ejecutar
            Mov ax, 21
            Jmp CMP_Error

        CMP_Ejecutar:    
        Mov si, Word Ptr OffsetVariable1
        Mov di, Word Ptr OffsetVariable1

        Call ComplementoConjunto
        Ret

        CMP_Error:
            Call ImprimirError
            Jmp FinalizarPrograma
    Ejecutar_CMP EndP
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Ejecutar_CAR Proc Near
        
            Cmp HayOp2, 1           ;Comprueba que haya segundo operando
            je CAR_Next1
                Mov ax, 24
                Jmp CAR_Error

        CAR_Next1:
            Cmp TipoOp1, 'k'
            je CAR_Next2
                Mov ax, 21
                Jmp CAR_Error
        CAR_Next2:    
            Cmp TipoOp2, 'k'
            je CAR_Ejecutar
                Mov ax, 21
                Jmp CAR_Error
        
        CAR_Ejecutar:
        Mov si, Word Ptr OffsetVariable1
        Mov di, Word Ptr OffsetVariable2
        Mov ax, 0101h                       ;Segun el ejemplo de la presentacion usa caracteres
        Call ImprimirProductoCartesiano
        Lea bx, CambiarLinea
        Call Imprimir
        Ret

        CAR_Error:
            Call ImprimirError
            Jmp FinalizarPrograma
    Ejecutar_CAR EndP

;***Rutinas 
;--------------------------------------------------------------------------------
Main:
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;Protocolo de inicializacion  
    Mov ax, ds      ;Guardo la direccion del psp para sacar el nombre del archivo
    Mov es, ax

    Mov ax, Datos 
    Mov ds, ax
    Mov ax, Pila
    Mov ss, ax

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;Verificar entrada y obtener nombre del archivo
    ;Verificar entrada
        Cmp Byte Ptr es:[80h], 0         ;Verificamos que haya entrada
        ja HayEntrada

        Lea bx, MsgAyuda        ;Si no hay entrada
        Call Imprimir
        Jmp FinalizarPrograma

        HayEntrada:             ;Si hay entrada

    ;Obtener nombre del archivo
        Mov si, 81h
        Lea di, NombreArchivo
        
        EliminarEspacios:
            Dec Byte Ptr es:[80h]
            Inc si
        Cmp Byte Ptr es:[si], ' '
        je EliminarEspacios

        Xor cx, cx
        Mov cl, Byte Ptr es:[80h]        ;Cargo en cl el largo del input

        ObtenerNombre:
            Mov al, Byte Ptr es:[si]    ;Obtengo el caracter del input
            Mov Byte Ptr ds:[di], al    ;Lo escribo en la variable NombreArchivo
            Inc si
            Inc di
        Loop ObtenerNombre

        Mov Byte Ptr ds:[di], 00h       ;Cierro el nombre



; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;Imprimir Mini acerca de
    Lea bx, MsgMiniAcercaDe
    Call Imprimir
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;Mover ds a es
    Mov ax, ds      ;Copio el es al ds, pues algunas instrucciones de string lo usan
    Mov es, ax
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;Abrir Archivo en modo lectura
    Lea dx, NombreArchivo   ;Archivo a abrir
    Mov ah, 3Dh           
    Mov al, 00h             ;Modo solo lectura
    Int 21h
    jc Error                ;El carry marca si hay error, devuelve el error en ax

    Mov Handle, ax          ;Si no hay error el handler se devuelve en ax

;Ejecutar archivo
    Call EjecutarArchivo

;Lineas contadas
    Lea bx, MsgLineasEjecutadas1
    Call Imprimir
    Mov di, LineasExitosas
    Call ImprimirNumero
    Lea bx, MsgLineasEjecutadas2
    Call Imprimir

Jmp FinalizarPrograma
;Error
    Error:
        Call ImprimirError
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
FinalizarPrograma:
;cerrar archivo
    mov bx, handle
    mov ah, 3Eh
    int 21h
; Protocolo de finalizacion del programa
    Mov ax, 4C00h   
    Int 21h
;--------------------------------------------------------------------------------
Codigo EndS
End Main
;==============================================================================================================================