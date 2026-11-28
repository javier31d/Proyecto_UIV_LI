INCLUDE Irvine32.inc

GetLogicalDrives PROTO

; Funcion externa escrita en C (convencion STDCALL)
NumeroATexto PROTO STDCALL, numero:DWORD, texto:PTR BYTE

GetPrivateProfileStringA PROTO,
    seccion:PTR BYTE,
    clave:PTR BYTE,
    defecto:PTR BYTE,
    buffer:PTR BYTE,
    capacidad:DWORD,
    archivo:PTR BYTE

GetPrivateProfileIntA PROTO,
    seccion:PTR BYTE,
    clave:PTR BYTE,
    defecto:DWORD,
    archivo:PTR BYTE

.data
    mascaraUSB DWORD ?
    mensaje BYTE "Esperando memoria USB...",0
    detectada BYTE "USB detectada: ",0

    unidadesIniciales DWORD ?
    unidadesNuevas DWORD ?
    letra BYTE ?

    rutaINI BYTE "A:\sensor.ini",0
    seccionSensor BYTE "sensor",0
    claveSitio BYTE "SITIO",0
    claveIntervalo BYTE "INTERVALO_MS",0
    vacio BYTE 0

    sitio BYTE 64 DUP(0)
    intervalo DWORD ?
    rutaCSV BYTE "A:\lecturas.csv",0
    msgLeyendo BYTE "Leyendo archivo...",0
    msgError BYTE "Error al abrir lecturas.csv",0
    msgErrorLectura BYTE "Error al leer lecturas.csv",0

    archivoCSV DWORD ?
    bytesLeidos DWORD ?
    bufferCSV BYTE 4097 DUP(0)

    msgLectura BYTE "Lectura ",0
    separador BYTE ": ",0
    grados BYTE " C",0
    espacios BYTE 60 DUP(' '),0

    numeroLectura DWORD 0
    temperatura BYTE 32 DUP(0)

    rutaResultados BYTE "A:\resultados.csv",0

    encabezado BYTE "sitio,numero,temperatura_c",13,10,0
    coma BYTE ",",0
    saltoLinea BYTE 13,10,0

    archivoResultados DWORD ?
    numeroTexto BYTE 11 DUP(0)

    msgFinal BYTE "Proceso terminado. Puede retirar la USB.",0
    msgErrorGuardar BYTE "Error al guardar resultados.csv",0

.code
main PROC

    ; Guardar unidades iniciales
    call GetLogicalDrives
    mov unidadesIniciales, eax

inicioEspera:

    mov eax, lightGray
    call SetTextColor
    call Clrscr

    ; Mostrar mensaje de espera
    mov dh, 2
    mov dl, 2
    call Gotoxy

    mov edx, OFFSET mensaje
    call WriteString

esperarUSB:

    mov eax, 1000
    call Delay

    call GetLogicalDrives

    cmp eax, 0
    je esperarUSB

    ; Quitar unidades iniciales que fueron retiradas
    and unidadesIniciales, eax

    mov ebx, unidadesIniciales
    not ebx
    and eax, ebx

    cmp eax, 0
    je esperarUSB

    mov unidadesNuevas, eax
    mov letra, 'A'

buscarLetra:

    cmp unidadesNuevas, 0
    je esperarUSB

    test unidadesNuevas, 1
    jnz revisarPerfil

siguienteLetra:

    shr unidadesNuevas, 1
    inc letra
    jmp buscarLetra

revisarPerfil:

    ; Actualizar la ruta del archivo
    mov al, letra
    mov rutaINI[0], al

    call LeerConfiguracion

    ; Si no hay perfil valido, seguir buscando
    cmp eax, 0
    je siguienteLetra

mostrarUSB:

    call Clrscr

    mov eax, cyan
    call SetTextColor

    mov dh, 2
    mov dl, 2
    call Gotoxy

    ; Mostrar nombre del sitio
    mov edx, OFFSET detectada
    call WriteString

    mov edx, OFFSET sitio
    call WriteString

    ; Esperar dos segundos
    mov eax, 2000
    call Delay

    ; Preparar ruta del CSV
    mov al, letra
    mov rutaCSV[0], al

    ; Leer y guardar temperaturas
    call LeerCSV

    ; Esperar hasta que retiren la USB
    call EsperarRetiro

    ; Regresar al estado inicial
    jmp inicioEspera

main ENDP


; Leer el archivo sensor.ini
; Salida: EAX = 1 si es valido
;         EAX = 0 si no es valido

LeerConfiguracion PROC

    INVOKE GetPrivateProfileStringA,
        ADDR seccionSensor,
        ADDR claveSitio,
        ADDR vacio,
        ADDR sitio,
        SIZEOF sitio,
        ADDR rutaINI

    cmp eax, 0
    je perfilInvalido

    ; Obtener intervalo
    INVOKE GetPrivateProfileIntA,
        ADDR seccionSensor,
        ADDR claveIntervalo,
        0,
        ADDR rutaINI

    cmp eax, 0
    jle perfilInvalido

    mov intervalo, eax

    mov eax, 1
    ret

perfilInvalido:

    mov eax, 0
    ret

LeerConfiguracion ENDP
 ; Leer el archivo de temperaturas

LeerCSV PROC

    ; Mostrar estado de lectura
    mov eax, white + (blue * 16)
    call SetTextColor
    call Clrscr

    mov dh, 2
    mov dl, 2
    call Gotoxy

    mov edx, OFFSET msgLeyendo
    call WriteString

    mov eax, 2000
    call Delay

    ; Abrir archivo
    mov edx, OFFSET rutaCSV
    call OpenInputFile

    cmp eax, INVALID_HANDLE_VALUE
    je errorAbrir

    mov archivoCSV, eax

    ; Leer contenido
    mov eax, archivoCSV
    mov edx, OFFSET bufferCSV
    mov ecx, 4096
    call ReadFromFile

    jc errorLectura

    ; Rechazar archivos que alcancen el limite del buffer
    cmp eax, 4096
    jae errorLectura

    mov bytesLeidos, eax

    ; Agregar terminador de cadena
    mov bufferCSV[eax], 0

    ; Cerrar archivo
    mov eax, archivoCSV
    call CloseFile

    cmp eax, 0
    jne prepararResultados

    mov edx, OFFSET msgErrorLectura
    jmp mostrarError

prepararResultados:

    ; Preparar ruta de resultados
    mov al, letra
    mov rutaResultados[0], al

    ; Crear archivo de resultados
    mov edx, OFFSET rutaResultados
    call CreateOutputFile

    cmp eax, INVALID_HANDLE_VALUE
    je errorGuardar

    mov archivoResultados, eax

    ; Escribir encabezado
    mov edx, OFFSET encabezado
    call EscribirTexto

    cmp eax, 0
    je cerrarConError

    ; Mostrar y guardar temperaturas
    call MostrarLecturas

    cmp eax, 0
    je cerrarConError

    ; Cerrar archivo de resultados
    mov eax, archivoResultados
    call CloseFile

    cmp eax, 0
    je errorGuardar

    ; Mostrar la ultima lectura durante el intervalo
    mov eax, intervalo
    call Delay

    ; Limpiar renglon
    mov eax, lightGreen
    call SetTextColor

    mov dh, 2
    mov dl, 2
    call Gotoxy

    mov edx, OFFSET espacios
    call WriteString

    mov dh, 2
    mov dl, 2
    call Gotoxy

    ; Mostrar mensaje final
    mov edx, OFFSET msgFinal
    call WriteString

    ret

cerrarConError:

    mov eax, archivoResultados
    call CloseFile

errorGuardar:

    mov edx, OFFSET msgErrorGuardar
    jmp mostrarError

errorLectura:

    mov eax, archivoCSV
    call CloseFile

    mov edx, OFFSET msgErrorLectura
    jmp mostrarError

errorAbrir:

    mov edx, OFFSET msgError

mostrarError:

    push edx

    mov eax, lightRed
    call SetTextColor
    call Clrscr

    mov dh, 2
    mov dl, 2
    call Gotoxy

    pop edx
    call WriteString

    ret

LeerCSV ENDP

; Mostrar temperaturas una por una

MostrarLecturas PROC USES ebx edx esi edi

    mov esi, 0
    mov numeroLectura, 0

    mov eax, lightGreen
    call SetTextColor
    call Clrscr

    ; Saltar encabezado
saltarEncabezado:

    cmp esi, bytesLeidos
    jae finLecturas

    mov al, bufferCSV[esi]
    inc esi

    cmp al, 10
    jne saltarEncabezado

    ; Comenzar a leer temperaturas
nuevaLectura:

    cmp esi, bytesLeidos
    jae finLecturas

    mov edi, 0

leerCaracter:

    cmp esi, bytesLeidos
    jae mostrarTemperatura

    mov al, bufferCSV[esi]
    inc esi

    ; Ignorar retorno de carro
    cmp al, 13
    je leerCaracter

    ; Detectar fin del renglon
    cmp al, 10
    je mostrarTemperatura

    ; Evitar exceder el buffer
    cmp edi, 31
    jae falloLecturas

    mov temperatura[edi], al
    inc edi

    jmp leerCaracter

mostrarTemperatura:

    ; Ignorar renglones vacios
    cmp edi, 0
    je nuevaLectura

    mov temperatura[edi], 0
    inc numeroLectura

    ; Esperar intervalo configurado
    mov eax, intervalo
    call Delay

    ; Limpiar renglon anterior
    mov dh, 2
    mov dl, 2
    call Gotoxy

    mov edx, OFFSET espacios
    call WriteString

    ; Regresar a la misma posicion
    mov dh, 2
    mov dl, 2
    call Gotoxy

    ; Mostrar numero de lectura
    mov edx, OFFSET msgLectura
    call WriteString

    mov eax, numeroLectura
    call WriteDec

    mov edx, OFFSET separador
    call WriteString

    ; Mostrar temperatura
    mov edx, OFFSET temperatura
    call WriteString

    mov edx, OFFSET grados
    call WriteString

    ; Guardar lectura en resultados.csv
    call GuardarLectura

    cmp eax, 0
    je falloLecturas

    jmp nuevaLectura

finLecturas:

    mov eax, 1
    ret

falloLecturas:

    mov eax, 0
    ret

MostrarLecturas ENDP

; Escribir una cadena en resultados.csv
; Entrada: EDX = direccion de la cadena
; Salida: EAX = 1 correcto, 0 error

EscribirTexto PROC USES ecx edx

    ; Obtener longitud del texto
    call StrLength
    mov ecx, eax

    ; Guardar cantidad esperada
    push ecx

    ; Escribir en el archivo
    mov eax, archivoResultados
    call WriteToFile

    ; Recuperar cantidad esperada
    pop ecx

    jc errorEscritura

    ; Comprobar bytes escritos
    cmp eax, ecx
    jne errorEscritura

    mov eax, 1
    ret

errorEscritura:

    mov eax, 0
    ret

EscribirTexto ENDP

; Llamar a la funcion de C para convertir el numero
; Entrada: numeroLectura y direccion de numeroTexto
; Salida: EDX = direccion del texto

ConvertirNumero PROC USES eax ecx

    INVOKE NumeroATexto, numeroLectura, ADDR numeroTexto

    ; C devuelve la direccion en EAX
    mov edx, eax
    ret

ConvertirNumero ENDP

; Guardar una fila en resultados.csv

GuardarLectura PROC USES edx

    ; Escribir sitio
    mov edx, OFFSET sitio
    call EscribirTexto
    cmp eax, 0
    je falloGuardar

    ; Escribir coma
    mov edx, OFFSET coma
    call EscribirTexto
    cmp eax, 0
    je falloGuardar

    ; Escribir numero de lectura
    call ConvertirNumero
    call EscribirTexto
    cmp eax, 0
    je falloGuardar

    ; Escribir coma
    mov edx, OFFSET coma
    call EscribirTexto
    cmp eax, 0
    je falloGuardar

    ; Escribir temperatura
    mov edx, OFFSET temperatura
    call EscribirTexto
    cmp eax, 0
    je falloGuardar

    ; Terminar renglon
    mov edx, OFFSET saltoLinea
    call EscribirTexto

    ret

falloGuardar:

    mov eax, 0
    ret

GuardarLectura ENDP

; Esperar hasta que se retire la memoria USB

EsperarRetiro PROC USES eax ecx

    ; Obtener posicion del bit de la unidad
    movzx ecx, letra
    sub ecx, 'A'

    ; Crear mascara de la unidad
    mov eax, 1
    shl eax, cl
    mov mascaraUSB, eax

comprobarRetiro:

    ; Esperar un segundo
    mov eax, 1000
    call Delay

    ; Consultar unidades conectadas
    call GetLogicalDrives

    cmp eax, 0
    je comprobarRetiro

    ; Comprobar si la USB sigue conectada
    test eax, mascaraUSB
    jnz comprobarRetiro

    ret

EsperarRetiro ENDP

END main
