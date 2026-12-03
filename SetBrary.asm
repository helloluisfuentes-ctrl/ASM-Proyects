;
; Documentacion setbrary
; ITCR
; IC3101 Arquitectura de Computadores
; Segundo Semestre 2026
; Estudiante: Luis Carlos Fuentes Calvo 2026106554

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

; Manual de usuario:
;1. Haber ensamblado y enlazado el archivo en DOSBox
;2. Ejecutar en archivo FueLui

; - - - - - - - -- - - - - - - - - - - - - - - - - - - - - - - - - - -  -

;Analisis de resultados
;
;   A - concluido con exito


;==============================================================================================================================
Datos Segment 

;Conjuntos
    ConjuntoChismoso db 32 Dup (?)
    ConjuntoTravieso db 32 Dup (?)
    ConjuntoDormilon db 32 Dup (?)

;Mini acerca de
    MsgMiniAcercaDe db "SETBRARY! Tour por una biblioteca de rutinas que trabajan con conjuntos", 0Ah, 0Dh
                    db "Tarea para ARKY 2026 por Luis Fuentes", 0Ah, 0Dh, 0Ah, 0Dh, '$'

;Datos relacionados a la impresion de conjuntos
    StartBrackets db '{','$'
    EndBrackets db '}','$'
    StartParenthesis db '(','$'
    EndParenthesis db ')','$'
    Coma db ', ','$'
    ComaPO db ', ', '$'
    ComaFlag db 0
    HexDigits db "0123456789ABCDEF"

    TipoA   db 0
    TipoB   db 0
    ElemA   db 0
    ElemB   db 0



;--- Datos y Textos para el Tour ---
    SaltoLinea      db 0Ah, 0Dh, '$'
    MsgTrue         db "SI (TRUE)", 0Ah, 0Dh, '$'
    MsgFalse        db "NO (FALSE)", 0Ah, 0Dh, '$'
    MsgIguales      db "Son IGUALES", 0Ah, 0Dh, '$'
    MsgDiferentes   db "Son DIFERENTES", 0Ah, 0Dh, '$'

    ; Datos de prueba
    StringCastillo  db "CASTILLO", 0
    StringCas       db "CAS", 0
    StringPerro     db "PERRO", 0
    VectorNums      db 10, 20, 5, 0, 42       ; Vector de prueba con 5 números

    ; Textos del Tour
    MsgP1   db "Primero creamos un conjunto vacio:", 0Ah, 0Dh, '$'
    MsgP2   db 0Ah, 0Dh, "Averiguamos si este conjunto es vacio:", 0Ah, 0Dh, '$'
    MsgP3   db 0Ah, 0Dh, "Luego se agregan las letras A, B, Z y un caracter no imprimible (#0A):", 0Ah, 0Dh, '$'
    MsgP4   db 0Ah, 0Dh, "Averiguamos si el conjunto sigue vacio:", 0Ah, 0Dh, '$'
    MsgP5   db 0Ah, 0Dh, "Luego se crea otro conjunto vacio y se le agregan las letras del string CASTILLO:", 0Ah, 0Dh, '$'
    MsgP6   db 0Ah, 0Dh, "Hacemos una union de conjuntos entre los dos:", 0Ah, 0Dh, '$'
    MsgP7   db 0Ah, 0Dh, "Hacemos una interseccion de conjuntos entre los dos:", 0Ah, 0Dh, '$'
    MsgP8   db 0Ah, 0Dh, "Hacemos la diferencia de conjuntos (primero menos segundo):", 0Ah, 0Dh, '$'
    MsgP9   db 0Ah, 0Dh, "Hacemos la diferencia simetrica entre los dos:", 0Ah, 0Dh, '$'
    MsgP10  db 0Ah, 0Dh, "Averiguamos si la letra 'A' esta en el primer conjunto:", 0Ah, 0Dh, '$'
    MsgP11  db 0Ah, 0Dh, "Averiguamos si la letra 'X' esta en el primer conjunto:", 0Ah, 0Dh, '$'
    MsgP12  db 0Ah, 0Dh, "Borramos la letra 'B' del primer conjunto:", 0Ah, 0Dh, '$'
    MsgP13  db 0Ah, 0Dh, "Calculamos la cardinalidad del segundo conjunto (CASTILLO):", 0Ah, 0Dh, '$'
    MsgP14  db 0Ah, 0Dh, "Copiamos el primer conjunto en un tercer conjunto:", 0Ah, 0Dh, '$'
    MsgP15  db 0Ah, 0Dh, "Comparamos el primer conjunto con la copia en el tercer conjunto:", 0Ah, 0Dh, '$'
    MsgP16  db 0Ah, 0Dh, "Averiguamos si el primer conjunto es subconjunto del tercero:", 0Ah, 0Dh, '$'
    MsgP17  db 0Ah, 0Dh, "Averiguamos si el primer conjunto es subconjunto propio del tercero:", 0Ah, 0Dh, '$'
    MsgP18  db 0Ah, 0Dh, "Verificamos si todos los caracteres del string 'CAS' estan en el segundo conjunto:", 0Ah, 0Dh, '$'
    MsgP19  db 0Ah, 0Dh, "Verificamos si todos los caracteres del string 'PERRO' estan en el segundo conjunto:", 0Ah, 0Dh, '$'
    MsgP20  db 0Ah, 0Dh, "Creamos otro conjunto y le agregamos un vector de numeros [10, 20, 5, 0, 42]:", 0Ah, 0Dh, '$'
    MsgP21  db 0Ah, 0Dh, "Calculamos el complemento del primer conjunto (sin alterarlo):", 0Ah, 0Dh, "Complemento creado exitosamente en memoria.", 0Ah, 0Dh, '$'
    MsgP22  db 0Ah, 0Dh, "Imprimimos el producto cartesiano entre el primer conjunto (Chars) y el conjunto de numeros:", 0Ah, 0Dh, '$'
    MsgPFin db 0Ah, 0Dh, "--- Fin del tour de la biblioteca Setbrary ---", 0Ah, 0Dh, '$'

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
;***RUTINAS***

;**RUTINAS AUXILIARES**
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;Imprimir:
    ;Input:
    ;   BX <- Offset del mensaje a imprimir
    ;Output:
    ;   Imprime mensaje el el CLI
    Imprimir Proc Near 
        Push ax
        Push dx

        Mov ah, 09h         
        Lea dx, [bx]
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

;**RUTINAS DEL ENUNCIADO**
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

;--------------------------------------------------------------------------------
Main:
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;Protocolo de inicializacion  
    Mov ax, Datos 
    Mov ds, ax
    Mov es, ax
    Mov ax, Pila
    Mov ss, ax
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;Imprimir Mini acerca de
    Lea bx, MsgMiniAcercaDe
    Call Imprimir
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;**TOURS**

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;**TOURS**
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;**TOURS**

    ; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
;**TOURS**

    ; 1. CrearConjuntoVacio
    Lea bx, MsgP1
    Call Imprimir
    Lea di, ConjuntoChismoso
    Call CrearConjuntoVacio
    Lea si, ConjuntoChismoso
    Call ImprimirConjuntoCaracteres
    Lea bx, SaltoLinea
    Call Imprimir

    ; 2. EsConjuntoVacio (Caso True)
    Lea bx, MsgP2
    Call Imprimir
    Lea di, ConjuntoChismoso
    Call EsConjuntoVacio
    Jc Tour_Vacio1
    Lea bx, MsgFalse
    Jmp Tour_ImprVacio1
Tour_Vacio1:
    Lea bx, MsgTrue
Tour_ImprVacio1:
    Call Imprimir

    ; 3. AgregarElemento e ImprimirConjuntoCaracteres
    Lea bx, MsgP3
    Call Imprimir
    Lea di, ConjuntoChismoso
    Mov al, 'A'
    Call AgregarElemento
    Mov al, 'B'
    Call AgregarElemento
    Mov al, 'Z'
    Call AgregarElemento
    Mov al, 0Ah                     ; Elemento no imprimible #0A
    Call AgregarElemento
    Lea si, ConjuntoChismoso
    Call ImprimirConjuntoCaracteres
    Lea bx, SaltoLinea
    Call Imprimir

    ; 4. EsConjuntoVacio (Caso False)
    Lea bx, MsgP4
    Call Imprimir
    Lea di, ConjuntoChismoso
    Call EsConjuntoVacio
    Jc Tour_Vacio2
    Lea bx, MsgFalse
    Jmp Tour_ImprVacio2
Tour_Vacio2:
    Lea bx, MsgTrue
Tour_ImprVacio2:
    Call Imprimir

    ; 5. AgregarString
    Lea bx, MsgP5
    Call Imprimir
    Lea di, ConjuntoTravieso
    Call CrearConjuntoVacio
    Lea di, ConjuntoTravieso
    Lea si, StringCastillo
    Call AgregarString
    Lea si, ConjuntoTravieso
    Call ImprimirConjuntoCaracteres
    Lea bx, SaltoLinea
    Call Imprimir

    ; 6. UnionConjuntos
    Lea bx, MsgP6
    Call Imprimir
    Lea si, ConjuntoChismoso
    Lea bx, ConjuntoTravieso
    Lea di, ConjuntoDormilon
    Call UnionConjuntos
    Lea si, ConjuntoDormilon
    Call ImprimirConjuntoCaracteres
    Lea bx, SaltoLinea
    Call Imprimir

    ; 7. InterseccionConjuntos
    Lea bx, MsgP7
    Call Imprimir
    Lea si, ConjuntoChismoso
    Lea bx, ConjuntoTravieso
    Lea di, ConjuntoDormilon
    Call InterseccionConjuntos
    Lea si, ConjuntoDormilon
    Call ImprimirConjuntoCaracteres
    Lea bx, SaltoLinea
    Call Imprimir

    ; 8. DiferenciaConjuntos
    Lea bx, MsgP8
    Call Imprimir
    Lea si, ConjuntoChismoso
    Lea bx, ConjuntoTravieso
    Lea di, ConjuntoDormilon
    Call DiferenciaConjuntos
    Lea si, ConjuntoDormilon
    Call ImprimirConjuntoCaracteres
    Lea bx, SaltoLinea
    Call Imprimir

    ; 9. DiferenciaSimetricaConjuntos
    Lea bx, MsgP9
    Call Imprimir
    Lea si, ConjuntoChismoso
    Lea bx, ConjuntoTravieso
    Lea di, ConjuntoDormilon
    Call DiferenciaSimetricaConjuntos
    Lea si, ConjuntoDormilon
    Call ImprimirConjuntoCaracteres
    Lea bx, SaltoLinea
    Call Imprimir

    ; 10. EstaElementoEnConjunto (Caso True)
    Lea bx, MsgP10
    Call Imprimir
    Lea si, ConjuntoChismoso
    Mov al, 'A'
    Call EstaElementoEnConjunto
    Jc Tour_EstaA
    Lea bx, MsgFalse
    Jmp Tour_ImprEstaA
Tour_EstaA:
    Lea bx, MsgTrue
Tour_ImprEstaA:
    Call Imprimir

    ; 11. EstaElementoEnConjunto (Caso False)
    Lea bx, MsgP11
    Call Imprimir
    Lea si, ConjuntoChismoso
    Mov al, 'X'
    Call EstaElementoEnConjunto
    Jc Tour_EstaX
    Lea bx, MsgFalse
    Jmp Tour_ImprEstaX
Tour_EstaX:
    Lea bx, MsgTrue
Tour_ImprEstaX:
    Call Imprimir

    ; 12. EliminarElemento
    Lea bx, MsgP12
    Call Imprimir
    Lea di, ConjuntoChismoso
    Mov al, 'B'
    Call EliminarElemento
    Lea si, ConjuntoChismoso
    Call ImprimirConjuntoCaracteres
    Lea bx, SaltoLinea
    Call Imprimir

    ; 13. CardinalidadConjunto
    Lea bx, MsgP13
    Call Imprimir
    Lea si, ConjuntoTravieso
    Call CardinalidadConjunto
    Mov di, ax
    Call ImprimirNumero
    Lea bx, SaltoLinea
    Call Imprimir

    ; 14. CopiarConjunto
    Lea bx, MsgP14
    Call Imprimir
    Lea si, ConjuntoChismoso
    Lea di, ConjuntoDormilon
    Call CopiarConjunto
    Lea si, ConjuntoDormilon
    Call ImprimirConjuntoCaracteres
    Lea bx, SaltoLinea
    Call Imprimir

    ; 15. CompararConjuntos
    Lea bx, MsgP15
    Call Imprimir
    Lea si, ConjuntoChismoso
    Lea di, ConjuntoDormilon
    Call CompararConjuntos
    Jc Tour_Comp1
    Lea bx, MsgDiferentes
    Jmp Tour_ImprComp1
Tour_Comp1:
    Lea bx, MsgIguales
Tour_ImprComp1:
    Call Imprimir

    ; 16. EsSubconjunto
    Lea bx, MsgP16
    Call Imprimir
    Lea si, ConjuntoChismoso
    Lea di, ConjuntoDormilon
    Call EsSubconjunto
    Jc Tour_Sub1
    Lea bx, MsgFalse
    Jmp Tour_ImprSub1
Tour_Sub1:
    Lea bx, MsgTrue
Tour_ImprSub1:
    Call Imprimir

    ; 17. EsSubconjuntoPropio
    Lea bx, MsgP17
    Call Imprimir
    Lea si, ConjuntoChismoso
    Lea di, ConjuntoDormilon
    Call EsSubconjuntoPropio
    Jc Tour_SubP1
    Lea bx, MsgFalse
    Jmp Tour_ImprSubP1
Tour_SubP1:
    Lea bx, MsgTrue
Tour_ImprSubP1:
    Call Imprimir

    ; 18. EstaStringEnConjunto (Caso True)
    Lea bx, MsgP18
    Call Imprimir
    Lea di, ConjuntoTravieso
    Lea si, StringCas
    Call EstaStringEnConjunto
    Jc Tour_Str1
    Lea bx, MsgFalse
    Jmp Tour_ImprStr1
Tour_Str1:
    Lea bx, MsgTrue
Tour_ImprStr1:
    Call Imprimir

    ; 19. EstaStringEnConjunto (Caso False)
    Lea bx, MsgP19
    Call Imprimir
    Lea di, ConjuntoTravieso
    Lea si, StringPerro
    Call EstaStringEnConjunto
    Jc Tour_Str2
    Lea bx, MsgFalse
    Jmp Tour_ImprStr2
Tour_Str2:
    Lea bx, MsgTrue
Tour_ImprStr2:
    Call Imprimir

    ; 20. AgregarVectorNumeros e ImprimirConjuntoNumeros
    Lea bx, MsgP20
    Call Imprimir
    Lea di, ConjuntoDormilon
    Call CrearConjuntoVacio
    Lea di, ConjuntoDormilon
    Lea si, VectorNums
    Mov cx, 5                       ; 5 numeros
    Call AgregarVectorNumeros
    Lea si, ConjuntoDormilon
    Call ImprimirConjuntoNumeros
    Lea bx, SaltoLinea
    Call Imprimir

    ; 21. ComplementoConjunto
    Lea bx, MsgP21
    Call Imprimir
    Lea si, ConjuntoChismoso
    Lea di, ConjuntoTravieso
    Call ComplementoConjunto

    ; 22. ImprimirProductoCartesiano
    Lea bx, MsgP22
    Call Imprimir
    Lea si, ConjuntoChismoso        ; A: Caracteres {'A', 'Z', #0A}
    Lea di, ConjuntoDormilon        ; B: Numeros {0, 5, 10, 20, 42}
    Mov ah, 1                       ; Tipo A = Chars (1)
    Mov al, 0                       ; Tipo B = Nums (0)
    Call ImprimirProductoCartesiano
    Lea bx, SaltoLinea
    Call Imprimir

    ; Fin del Tour
    Lea bx, MsgPFin
    Call Imprimir
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
FinalizarPrograma:
; Protocolo de finalizacion del programa
    Mov ax, 4C00h   
    Int 21h
;--------------------------------------------------------------------------------
Codigo EndS
End Main
;==============================================================================================================================