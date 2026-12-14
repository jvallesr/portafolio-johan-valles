# Identificador de evoluciones repetidas

Aplicación web en Google Apps Script que compara los textos de las evoluciones de terapia y muestra las que son iguales o casi iguales. La hice en octubre de 2026 por iniciativa propia, cuando coordinaba la atención domiciliaria de una IPS de Bucaramanga. No fue un encargo de la empresa.

> Documentación elaborada el 13 de diciembre de 2026 a partir del código y de sus versiones guardadas. Los diagramas y las pruebas son de esa fecha. No incluye datos de pacientes ni de profesionales.
>
> **[Abrir la demostración](https://script.google.com/macros/s/AKfycbz7aJVd8SmmschhOgjp4ZnjWP9gYEzur7P6l5abJazXolHphWaIc0MTV0L6nKgO4ioyFw/exec)**. Pulsa "Analizar evoluciones". Los pacientes, los profesionales y los textos son inventados.

## Ficha

| | |
|---|---|
| **Mi rol** | Proyecto personal. Yo era Líder de Asignación Domiciliaria; hice la herramienta y solo la usaba yo |
| **Cómo la construí** | Con ayuda de ChatGPT para escribir el código |
| **Estado** | Quedó en desarrollo. Alcancé a hablar con dos profesionales para confirmar que podían hacer las correcciones en el sistema |
| **Desarrollo** | 25 y 26 de octubre de 2026, 7 versiones guardadas |
| **Tecnología** | Google Apps Script (JavaScript, motor V8), HTML, CSS y Google Sheets |
| **Tamaño** | 243 líneas de servidor y 443 de interfaz |
| **Datos analizados** | 1.105 evoluciones, del 1 al 25 de octubre de 2026 |

## El problema

Cada visita de terapia en casa debe tener su propia evolución en el sistema de la empresa. A veces un profesional copiaba y pegaba el mismo texto en varias evoluciones de un mismo paciente. Cuando pasaba eso, las visitas repetidas se glosaban, es decir, no se aceptaban para pago.

Por ejemplo, un profesional pasaba su cuenta de cobro por 10 visitas y facturación le pagaba 8, porque dos evoluciones eran copias.

Encontrarlas a mano obliga a leer y recordar cada texto. La herramienta las busca antes, para saber qué profesional debe corregir y pedírselo a tiempo.

## Cómo funciona

```mermaid
flowchart TD
    A[(Hoja con las evoluciones)] --> B[Leer los registros]
    B --> C[Descartar los que no tienen texto<br/>o no identifican paciente y profesional]
    C --> D[Limpiar el texto: minúsculas,<br/>sin tildes, signos ni espacios de más]
    D --> E[Agrupar por paciente y profesional]
    E --> F{¿El largo de los dos textos<br/>difiere más del 10 %?}
    F -- Sí --> G[No compararlos]
    F -- No --> H[Calcular la similitud]
    H --> I{¿90 % o más?}
    I -- No --> G
    I -- Sí --> J[Mostrar la pareja:<br/>idéntica o similar]
    J --> K[Yo la reviso y le pido<br/>la corrección al profesional]
```

La similitud sale de la distancia de Levenshtein, que cuenta cuántos caracteres hay que cambiar para convertir un texto en el otro:

`similitud = 1 - distancia / largo del texto más largo`

La pantalla muestra cuántos registros analizó y cuántas parejas encontró. Cada pareja trae los dos textos, el porcentaje, el número de evolución, la fila en la hoja y el contacto del profesional. También tiene un buscador por paciente, documento, profesional o texto.

La herramienta solo lee. No corrige ni marca nada en la hoja, y una coincidencia no prueba por sí sola que haya copia: la decisión la toma quien revisa.

## Requerimientos

| ID | Requerimiento |
|---|---|
| RF-01 | Encontrar evoluciones con el mismo texto aunque cambien mayúsculas, tildes, signos o espacios |
| RF-02 | Encontrar evoluciones con 90 % o más de similitud |
| RF-03 | Separar las idénticas de las similares y mostrar primero las idénticas |
| RF-04 | Mostrar el profesional y su contacto para pedirle la corrección |
| RF-05 | Indicar el número de evolución y la fila para ubicar el registro |
| RF-06 | Filtrar los resultados por paciente, documento, profesional o texto |
| RNF-01 | No modificar la hoja de origen |
| RNF-02 | Explicar el error si falta la hoja o falla la conexión |

## Datos que usa

| Dato | Para qué |
|---|---|
| Número de evolución | Ubicar el registro |
| Nombre, documento y contacto del profesional que hizo la visita | Agrupar y contactarlo |
| Documento y nombre del paciente | Agrupar. Si falta el documento, usa el nombre |
| Texto de la evolución | Comparar |

## Decisiones

- **Limpiar el texto antes de comparar.** Así, cambiar una tilde o una coma no esconde una copia.
- **Comparar solo el mismo paciente con el mismo profesional.** Era la idea desde el comienzo. Las versiones 2 y 3 comparaban todo con todo porque quería ver qué tan eficiente podía ser.
- **Umbral del 90 %.** Encuentra los textos a los que solo les cambiaron unas palabras.
- **Comparar primero el largo.** Si la diferencia ya impide llegar al 90 %, se evita el cálculo, que es la parte lenta.
- **Guardar solo dos filas de la matriz.** El cálculo usa menos memoria con textos largos.

## Versiones

| Versión | Fecha y hora | Cambio |
|---|---|---|
| 1 | 25 oct, 6:11 p. m. | Proyecto vacío |
| 2 | 25 oct, 7:32 p. m. | Prueba de alcance: compara todas las evoluciones entre sí, con un límite de 150.000 comparaciones |
| 3 | 25 oct, 7:45 p. m. | Corrige el nombre de los archivos |
| 4 | 25 oct, 7:57 p. m. | La idea original: compara solo evoluciones del mismo paciente y el mismo profesional, y muestra parejas |
| 5 | 25 oct, 8:07 p. m. | Ajustes de servidor e interfaz |
| 6 | 25 oct, 8:13 p. m. | Agrega el botón para probar la conexión |
| 7 | 26 oct, 8:13 a. m. | Versión publicada; igual a la 6 en su lógica |

## Pruebas

El 13 de diciembre de 2026 ejecuté 15 casos contra el código del servidor, en Node.js 24, con Google Sheets simulado y datos ficticios. Los diseñé y ejecuté con ayuda de Claude Code. Los 15 dieron el resultado esperado. No cubren la interfaz ni el tiempo de respuesta con la hoja completa.

| ID | Caso | Resultado |
|---|---|---|
| CP-01 | Mismo texto, mismo paciente y profesional | Idéntica, 100 % |
| CP-02 | Cambian mayúsculas, tildes, signos y espacios | Idéntica, 100 % |
| CP-03 | Cambia una palabra | Similar, 98 % |
| CP-04 | Dos textos distintos | Sin parejas |
| CP-05 | Tres copias del mismo texto | 3 parejas |
| CP-06 | Mismo texto en otro paciente | No lo marca, como se definió |
| CP-07 | El caso CP-06 con la versión 3 | Sí lo marca |
| CP-08 | Mismo paciente, otro profesional | No los compara |
| CP-09 | Evolución vacía | No se cuenta |
| CP-10 | Paciente sin documento | Agrupa por nombre |
| CP-11 | Hoja sin registros | Responde sin error |
| CP-12 | Falta la pestaña | Mensaje claro |
| CP-13 | Parejas idénticas y similares | Las idénticas salen primero |
| CP-14 | Similitud de 90 % | Entra |
| CP-15 | Similitud de 89 % | Queda fuera |

## Límites y mejoras

- **No hay un resultado medido.** No alcancé a registrar cuántas evoluciones se corrigieron ni si cambió lo que se glosaba.
- **No busca textos copiados entre pacientes distintos.** Está fuera del alcance que le di. Se podría agregar como una segunda revisión.
- **Tres copias salen como tres parejas.** Agruparlas en un solo caso facilitaría la revisión.
- **El porcentaje se redondea.** Un texto con 99,6 % aparece como 100 %, aunque la etiqueta dice "similar".
- **No guarda qué se avisó ni qué se corrigió.** Un registro de seguimiento permitiría medir el resultado.

## Código y datos

La herramienta trabajaba con datos de salud, así que aquí no están la hoja ni capturas con registros reales. La [demostración](https://script.google.com/macros/s/AKfycbz7aJVd8SmmschhOgjp4ZnjWP9gYEzur7P6l5abJazXolHphWaIc0MTV0L6nKgO4ioyFw/exec) es una copia de la aplicación con 1.105 evoluciones de 180 pacientes inventados, donde el código encuentra 64 parejas: 51 idénticas y 13 similares.
