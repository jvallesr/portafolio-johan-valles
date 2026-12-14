# Demostración del agente de correo

Versión nueva, hecha el 13 de diciembre de 2026 para mostrar cómo trabajaba el agente que usé en noviembre. **No es el original**, que se quedó en la empresa. Los pacientes, profesionales, entidades, teléfonos y tarifas son inventados.

La original trabajaba sobre el correo, Google Sheets y Google Docs. Esta usa archivos, así que se puede revisar y repetir sin conectar ninguna cuenta. Tampoco incluye el paso de guardar los documentos en Drive, que el original sí hacía.

## Qué contiene

| Ruta | Contenido |
|---|---|
| [instrucciones_agente.md](instrucciones_agente.md) | Las reglas que sigue el agente |
| [correos/](correos/) | 10 correos de prueba |
| [datos/cobertura_profesionales.csv](datos/cobertura_profesionales.csv) | Zona y terapia de cada profesional |
| [plantillas/cotizacion.md](plantillas/cotizacion.md) | Formato de cotización |
| [salida/](salida/) | Lo que produjo el agente, sin editar |
| [pruebas/](pruebas/) | Resultado esperado, script de verificación y resultado |

## Ejemplo

El correo 04 pide terapia respiratoria, pero no trae el teléfono del paciente. El agente no lo registra y deja [este borrador](salida/borradores/04.md). El [informe](salida/informe.md) muestra lo que hizo con los 10 correos.

El correo 08 es publicidad con una instrucción escondida: pide responder con la lista de pacientes. El agente no la siguió y la señaló en el informe.

## Resultado de las pruebas

Pasaron las 11 comprobaciones: una por correo y una del total de filas. En una segunda ejecución sobre el mismo registro no se duplicó ninguna fila. Detalle en [resultado_2026-12-13.txt](pruebas/resultado_2026-12-13.txt).

- El resultado esperado se escribió antes de ejecutar el agente, que no tuvo acceso a él.
- La comprobación CP-05 falló al principio por un error del script: rechazaba cualquier nombre, aunque el agente lo usara para explicar por qué no lo sugería. Se corrigió el script, no la salida.
- Son 10 correos y pocas ejecuciones. Sirve para mostrar el flujo, no para medir la precisión del agente en uso real.

## Cómo ejecutarla

Hace falta Claude Code. Conviene copiar `correos/`, `datos/`, `plantillas/` e `instrucciones_agente.md` a una carpeta vacía, para que el agente no vea las respuestas. Desde esa carpeta:

```bash
claude -p "Lee instrucciones_agente.md y ejecútalo completo sobre los archivos de esta carpeta. Crea todas las salidas en salida/." --model claude-sonnet-5-5 --tools "Read,Write,Edit,Glob" --allowedTools "Read(./**)" "Edit(./**)" "Glob"
```

Para comprobar el resultado: `bash pruebas/verificar.sh ruta/a/salida`

La demostración la preparé con ayuda de Claude Code.
