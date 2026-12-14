# Descuento de matrícula mal calculado en un ERP universitario

El sistema académico y financiero de una universidad pública de Bogotá aplicaba un descuento por deporte mayor al que permitía la normativa. Encontré el error al cruzar bases de datos, lo reporté y probé la corrección antes y después de que saliera a producción.

> Documentación elaborada el 13 de diciembre de 2026 a partir de mi conocimiento del caso. Los correos y formatos se quedaron en la universidad y no los conservo. No nombro la universidad ni el sistema. Las cifras de los ejemplos son inventadas.

## Ficha

| | |
|---|---|
| **Mi rol** | Soporte funcional y pruebas del ERP en el área financiera (2017 a 2022) |
| **Sistema** | ERP web de un proveedor externo, con matrículas, tesorería, presupuesto y contabilidad |
| **Quiénes participaron** | Área financiera, área de tecnología de la universidad y proveedor del sistema |
| **Resultado** | El proveedor corrigió el cálculo. Aprobé el cambio en el servidor de pruebas y lo volví a verificar en producción |

## La regla y el error

El descuento por deporte se debía calcular sobre el valor que quedaba después del descuento institucional. El sistema descontaba más de lo establecido.

Así debía funcionar, con un recibo de $1.000.000, un descuento institucional del 30 % y uno por deporte del 10 %:

| Paso | Cálculo | Valor |
|---|---|---|
| Valor del recibo | | $1.000.000 |
| Descuento institucional | 30 % de $1.000.000 | -$300.000 |
| Saldo | | $700.000 |
| Descuento por deporte | 10 % de $700.000 | -$70.000 |
| **Total por pagar** | | **$630.000** |

Un descuento mayor al permitido significaba menos ingresos para la universidad y afectaba los rubros del presupuesto.

## Cómo lo encontré

Hice un cruce de bases de datos y el valor total de ese descuento estaba muy por encima de lo previsto. El sistema no mostraba ningún error: los recibos se generaban normalmente.

## Del reporte a producción

```mermaid
flowchart TD
    A[Cruce de bases de datos:<br/>el descuento supera lo previsto] --> B[Aviso al jefe de área,<br/>primero de palabra y luego por correo]
    B --> C[Escalamiento al proveedor<br/>con el área de tecnología]
    C --> D[El proveedor corrige y habilita<br/>un servidor de pruebas]
    D --> E[Pruebo los cambios]
    E --> F{¿Cumple la regla?}
    F -- No --> G[Lo devuelvo con observaciones] --> D
    F -- Sí --> H[Apruebo el cambio]
    H --> I[El proveedor lo sube a producción]
    I --> J[Pruebo otra vez en producción]
```

La devolución con observaciones era parte del proceso normal con el proveedor. No recuerdo cuántas vueltas tuvo este caso.

## Casos de prueba

Los escribí en 2026 para mostrar cómo probaría esta regla. No son los formatos originales. Usan los porcentajes del ejemplo.

| ID | Caso | Resultado esperado |
|---|---|---|
| CP-01 | Estudiante con descuento institucional y por deporte | Paga $630.000; el de deporte se calcula sobre $700.000 |
| CP-02 | Solo descuento por deporte | Paga $900.000 |
| CP-03 | Solo descuento institucional | Paga $700.000 |
| CP-04 | Sin descuentos | Paga $1.000.000 |
| CP-05 | Los descuentos se cargan en orden contrario | El mismo resultado de CP-01 |
| CP-06 | La suma de descuentos supera el 50 % del recibo | El sistema respeta el tope de la normativa |
| CP-07 | Se recalcula un recibo que ya tenía los descuentos | No se aplican dos veces |
| CP-08 | Comparar el recibo con la cuenta por cobrar | El mismo valor en los dos |

Los casos CP-03, CP-04 y CP-08 son de regresión: revisan que la corrección no dañe lo que ya funcionaba.
