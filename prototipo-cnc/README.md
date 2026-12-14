# Prototipo CNC para elaborar circuitos impresos

Proyecto de grado de Ingeniería Electrónica en la Universidad El Bosque, hecho por tres estudiantes. Es una máquina de tres ejes controlada con una Raspberry Pi que dibuja las pistas de un circuito a partir de un archivo Gerber.

La máquina se movió y trazó circuitos con un esfero. **No se logró imprimir con tinta de plata**: era muy densa y no salía por la punta de la pluma.

> Ficha elaborada el 13 de diciembre de 2026. Los datos, fotos y resultados vienen del artículo y la sustentación de noviembre de 2020.

![Prototipo terminado](evidencias/01_prototipo_final.jpg)

## Ficha

| | |
|---|---|
| **Equipo** | Tres estudiantes, con director de proyecto |
| **Mi parte** | Los drivers de los motores y el sistema de calentamiento, con su control de temperatura |
| **Fecha** | Artículo final de noviembre de 2020 |
| **Mecánica** | Piezas diseñadas en SolidWorks e impresas en 3D, estructura de aluminio |
| **Electrónica** | Raspberry Pi, 3 motores NEMA 17, drivers Pololu A4988, tarjeta Protoneer, finales de carrera, cama caliente MK2B y sensor LM35 |
| **Software** | GRBL (firmware libre, adaptado), FlatCAM, Universal G-Code Sender, Proteus y MATLAB |

## El problema

Los estudiantes hacían sus circuitos a mano, con cloruro férrico, en espacios que no eran adecuados para eso. Un circuito podía tomar unas 12 horas. La idea era dibujar las pistas con tinta conductiva y evitar los químicos.

## Cómo funciona

```mermaid
flowchart LR
    A[Diseño en Proteus] -->|Gerber| B[FlatCAM]
    B -->|G-code| C[G-Code Sender<br/>en la Raspberry Pi]
    C --> D[GRBL] --> E[Drivers A4988] --> F[Motores X, Y, Z]
    S[Parada de emergencia] --> C
    T[Sensor LM35] --> H[Control de temperatura] --> J[Cama caliente]
```

## Decisiones y cálculos

**Corriente de los motores.** Para 1,3 A y una resistencia de 0,1 Ω, el voltaje de referencia del driver es `8 × 0,1 × 1,3 = 1,04 V`.

**Resolución.** El motor da 200 pasos por vuelta y la varilla avanza 8 mm por vuelta: `200 / 8 = 25 pasos por milímetro`. Es el valor que quedó configurado en GRBL.

**Temperatura.** La cama llegaba a 73 °C en 300 segundos sin control, y el secado de la tinta necesitaba 42 °C. Con los datos medidos se obtuvo un modelo en MATLAB y se ajustó un controlador proporcional en lazo cerrado.

| Respuesta sin control | Ajuste en MATLAB |
|---|---|
| ![Temperatura en lazo abierto](evidencias/08_temperatura_lazo_abierto.jpg) | ![Ajuste del controlador](evidencias/09_ajuste_control_matlab.jpg) |

## Cuatro diseños mecánicos

| Diseño | Qué pasó |
|---|---|
| [Primero](evidencias/05_primer_diseno.jpg) | La unión de las piezas de aluminio fallaba y el trazo no era preciso |
| [Segundo](evidencias/06_segundo_diseno.jpg) | Casi todo el peso caía sobre el eje Y y generaba rozamiento |
| [Tercero](evidencias/07_tercer_diseno.jpg) | Uno de los dos motores que movían el eje X perdía pasos y la base se trababa |
| [Cuarto](evidencias/02_diseno_solidworks.jpg) | El definitivo. [Vista de las piezas](evidencias/03_despiece.jpg) |

## Resultado de las pruebas

De 14 requerimientos, 9 se cumplieron, 3 se cumplieron en parte y 2 no.

| Requerimiento | Resultado |
|---|---|
| Imprimir sobre material de 1,5 a 3 mm de espesor | Parcial: se probó con esfero sobre papel y madera |
| Área de trabajo de hasta 15 × 15 cm | Parcial: quedó en 21,8 × 21,8 cm por el tamaño de la cama |
| Recorrido de 15 cm en X, 15 cm en Y y 5 mm en Z | Parcial: quedó más amplio de lo pedido |
| Distancia mínima entre pistas y borde | Cumple |
| Trazado por una sola cara | Cumple |
| Fijar la placa a la máquina | Cumple |
| Cortar la placa a mano | Cumple |
| Ingresar la placa a mano | Cumple |
| Cargar archivos Gerber RS-274X | Cumple, con FlatCAM |
| Interfaz para los parámetros | Cumple, con G-Code Sender |
| Diseñar en un programa que exporte Gerber | Cumple, con Proteus |
| Calentar la placa | Cumple |
| Apagarse tras 10 minutos sin uso | No cumple: los componentes no eran compatibles |
| Trazar con tinta de plata | No cumple: la tinta no fluía |

![Trazado de un circuito con esfero](evidencias/04_trazado_con_esfero.jpg)

También se probó la [parada de emergencia](evidencias/10_parada_emergencia.jpg).
