# Proyecto_UIV_LI
# Estación de monitoreo mediante USB

## Datos del proyecto

**Institución:** Tecnológico Nacional de México, Campus Culiacán.

**Asignatura:** Lenguajes de Interfaz.

**Unidad 4:** Programación de dispositivos.

**Docente:** Dr. José Luis Medina Jiménez.

**Integrantes:**
- Oscar Javier Chaidez Salazar
- Angel Daniel Vega Hernández

**Horario:** 9:00 AM - 10:00 AM.

## Descripción

El proyecto consiste en una estación de monitoreo de temperaturas simuladas mediante una memoria USB.

El programa detecta automáticamente la conexión de la memoria, lee las temperaturas, las muestra en consola y guarda los resultados en la misma USB.

Se utiliza programación híbrida mediante ensamblador MASM x86 y lenguaje C.

## Funciones del programa

- Detección automática de la memoria USB.
- Lectura del archivo sensor.ini.
- Lectura de temperaturas desde lecturas.csv.
- Posicionamiento de mensajes mediante Gotoxy.
- Cambio de colores mediante SetTextColor.
- Intervalos configurables entre lecturas.
- Generación automática de resultados.csv.
- Validación de apertura, lectura y escritura de archivos.
- Manejo de errores.
- Reconexión automática de la USB.

## Programación híbrida

El programa principal está desarrollado en ensamblador MASM.

El archivo funciones.c contiene la función NumeroATexto, encargada de convertir el número de lectura a una cadena de texto para guardarlo en resultados.csv.

La comunicación entre ambos lenguajes se realiza mediante INVOKE y la convención de llamada STDCALL.

## Archivos del proyecto

| Archivo | Descripción |
|---|---|
| [main.asm](ProjectPract/main.asm) | Código principal en ensamblador. |
| [funciones.c](ProjectPract/funciones.c) | Función de conversión escrita en C. |
| [Proyecto_UIV_LI.slnx](Proyecto_UIV_LI.slnx) | Solución de Visual Studio. |
| [sensor.ini](sensor.ini) | Configuración del sitio e intervalo. |
| [lecturas.csv](lecturas.csv) | Temperaturas simuladas. |
| [resultados.csv](resultados.csv) | Resultados generados. |
| [Reporte PDF](Reporte_ProyectoUIV_Hibridoo.pdf) | Explicación, pruebas, evidencias y conclusiones. |

## Herramientas utilizadas

- Visual Studio.
- MASM x86 de 32 bits.
- Lenguaje C.
- Biblioteca Irvine32.
- Sistema operativo Windows.
- Memoria USB.

## Compilación y ejecución

1. Descargar el repositorio.
2. Abrir Proyecto_UIV_LI.slnx en Visual Studio.
3. Configurar las rutas de la biblioteca Irvine32.
4. Seleccionar Debug y x86.
5. Compilar el proyecto.
6. Copiar sensor.ini y lecturas.csv a la raíz de una memoria USB.
7. Retirar la memoria USB de forma segura.
8. Ejecutar el programa con Ctrl + F5.
9. Conectar nuevamente la memoria USB.
10. Esperar a que termine el proceso.
11. Revisar el archivo resultados.csv generado.

## Configuración de programación híbrida

En las propiedades del archivo funciones.c se utilizaron las siguientes opciones:

- Comprobaciones básicas en tiempo de ejecución: Predeterminadas.
- Omitir nombre de biblioteca predeterminada: Sí (/Zl).

## Ejemplo de funcionamiento

### sensor.ini

```ini
[sensor]
SITIO=Tanque_A
INTERVALO_MS=2000
```

### lecturas.csv

```csv
temperatura_c
24.6
24.8
25.1
```

### resultados.csv

```csv
sitio,numero,temperatura_c
Tanque_A,1,24.6
Tanque_A,2,24.8
Tanque_A,3,25.1
```

## Limitaciones

El programa admite archivos de lecturas de hasta 4095 bytes y temperaturas de hasta 31 caracteres.

## Conclusión

Este proyecto permitió aplicar los conocimientos adquiridos durante las cuatro unidades del semestre, utilizando registros, ciclos, procedimientos, manejo de archivos, programación de dispositivos y programación híbrida mediante MASM y C.
