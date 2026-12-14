# Agente de IA para gestionar el correo de atención domiciliaria

Agente que revisaba las solicitudes que llegaban al correo de atención domiciliaria de una IPS de Bucaramanga. Comprobaba que cada una estuviera completa, la registraba en Google Sheets, guardaba los documentos en Google Drive, sugería profesionales según la zona del paciente y preparaba respuestas y cotizaciones.

> Documentación elaborada el 13 de diciembre de 2026 a partir de mi conocimiento del proyecto. El agente se quedó en la empresa y ya no tengo acceso a él, así que **no hay capturas, instrucciones ni registros de uso**. No incluye datos de pacientes ni tarifas.
>
> En [demo/](demo/README.md) hay una versión nueva, con datos ficticios, que se puede ejecutar.

## Ficha

| | |
|---|---|
| **Mi rol** | Líder de Asignación Domiciliaria. Revisar ese correo era una de mis funciones; construí el agente para mi propio trabajo |
| **Periodo** | Del 1 al 14 de noviembre de 2026 |
| **Ejecución** | Yo lo iniciaba tres veces al día: en la mañana, al mediodía y casi al final de la jornada |
| **Aprobación** | Le propuse el agente a mi jefe de área y lo aprobó |
| **Herramientas** | Claude, Composio, correo electrónico, Google Sheets, Google Docs y Google Drive |
| **Volumen** | Entre 20 y 30 correos al día, de los cuales unos 10 a 12 eran casos nuevos. Son cifras aproximadas |
| **Resultado** | Estimo que mi carga de trabajo en estas tareas bajó un 60 %: pasé de hacer muchas verificaciones a solo unas pocas. Es una estimación mía, no una medición con tiempos |

## El problema

Las EPS y ARL enviaban por correo las órdenes de terapia en casa. Antes de asignar un profesional había que abrir cada correo y comprobar que trajera todo. También llegaban solicitudes de cotización, casi todas de hidroterapia, que se respondían siempre con el mismo formato.

## Flujo del agente

```mermaid
flowchart TD
    A([Yo inicio el agente:<br/>mañana, mediodía y tarde]) --> A1[Leer los correos] --> B{¿Qué piden?}
    B -- Asignar profesional --> C[Revisar documentos y datos]
    C --> D{¿Está completo?}
    D -- No --> E[Crear borrador de respuesta<br/>con lo que falta]
    E --> F[Yo reviso, corrijo y envío]
    D -- Sí --> G[(Registrar en Google Sheets:<br/>pendiente de asignar)]
    G --> P[Guardar los documentos<br/>en la carpeta de Drive]
    P --> H[Buscar profesionales que<br/>atiendan la zona del paciente]
    H --> I[Informarme los posibles profesionales]
    I --> J[Yo los contacto y asigno el caso] --> K1[Yo escribo al paciente<br/>para informarle]
    B -- Cotización --> K[Llenar la plantilla en Google Docs]
    K --> L[Crear borrador con la cotización<br/>y la solicitud de agenda]
    L --> N[Yo reviso y envío a la persona<br/>encargada de las piscinas terapéuticas]
    L --> M[(Registrar en Google Sheets:<br/>pendiente por respuesta<br/>de agenda disponible)]
```

El contacto con los profesionales lo hacía yo. A veces me ayudaba la persona de apoyo, si no estaba ocupada con otras tareas. El correo que informaba al paciente también lo redactaba yo.

## Qué debía traer una solicitud de asignación

- Orden médica del paciente.
- Autorización, y que correspondiera a atención domiciliaria.
- Número de contacto del paciente.
- Dirección de residencia.

## Requerimientos

| ID | Requerimiento |
|---|---|
| RF-01 | Distinguir si el correo pide asignar un profesional o una cotización |
| RF-02 | Comprobar que la solicitud de asignación traiga los documentos y datos de la lista anterior |
| RF-03 | Si falta algo, dejar en borrador una respuesta que lo pida |
| RF-04 | Registrar en Google Sheets las solicitudes completas como pendientes de asignar |
| RF-05 | Comparar la dirección del paciente con los barrios y sectores que cubre cada profesional |
| RF-06 | Informar qué profesionales podrían tomar el caso |
| RF-07 | Generar la cotización en Google Docs a partir de la plantilla, cambiando solo los datos del caso |
| RF-08 | Dejar en borrador el correo con la cotización adjunta y la solicitud de agenda, dirigido a la persona encargada de las piscinas terapéuticas |
| RF-09 | Registrar las cotizaciones en la misma hoja, con el estado "Pendiente por respuesta de Agenda disponible" |
| RF-10 | Guardar los documentos de la solicitud en la carpeta de Google Drive |
| RNF-01 | Ningún correo se envía sin que una persona lo revise: ni las respuestas por información faltante ni las cotizaciones |
| RNF-02 | El agente sugiere profesionales; la asignación la decide una persona |

## Datos

**Registro de casos (hoja de terapias domiciliarias de la empresa, en Google Sheets)**

| Campo | Descripción |
|---|---|
| Estado | Pendiente de asignar, o pendiente por respuesta de agenda disponible |
| Convenio | Entidad que envía el caso |
| Fecha de recepción | Cuándo llegó la petición |
| Fecha de programación | Cuándo se programó al profesional |
| Información del paciente | Datos de identificación y contacto |
| Cantidad de terapias | Las autorizadas |
| Observación de la autorización | Orden por mes |
| Número de autorización | |

**Cobertura de los profesionales (respuestas de Google Forms)**

Cuando llegué al cargo pedí a los profesionales que llenaran un formulario de actualización de datos. Uno de los campos era la ruta que manejaban, por barrios y sectores. Con esas respuestas el agente buscaba quién podía atender cada dirección.

## Casos de prueba propuestos

No se ejecutaron sobre el agente original. La [demostración](demo/README.md) cubre casos parecidos, con su propia numeración, y esos sí se ejecutaron.

| ID | Caso | Resultado esperado |
|---|---|---|
| CP-01 | Solicitud completa | Registro en la hoja y lista de posibles profesionales |
| CP-02 | Falta la orden médica | Borrador que la pide; no queda pendiente de asignar |
| CP-03 | La autorización no es de atención domiciliaria | Borrador que lo informa |
| CP-04 | Falta el teléfono o la dirección | Borrador que pide el dato |
| CP-05 | Ningún profesional cubre la zona | Lo informa; no sugiere a alguien de otra zona como si la cubriera |
| CP-06 | Solicitud de cotización | Documento con los datos del caso y registro con su estado |
| CP-07 | El mismo correo se procesa dos veces | No se duplica el registro |
| CP-08 | Correo que no es solicitud ni cotización | No registra nada y lo deja para revisión |
