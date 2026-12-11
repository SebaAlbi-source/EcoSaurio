# Sprint 10 — Dinoanálisis de Saurio

**Versión:** 0.1 · **Fecha:** 2026-12-10
**Estado:** Aprobado por el propietario el 2026-12-10 (RN-013, RN-014 y D1 a D6 tal como se proponen).

Base: US-23 (RF-012), catálogo 6.8 y 6.10 de `CHARACTER_VOICE.md` y la
fórmula de disponible ya aprobada (RN-005). Este plan propone las reglas
RN-013 y RN-014, que hoy solo están nombradas en el BACKLOG.

## 1. Objetivo

Que Saurio explique el mes con datos reales: en qué se gastó más, qué subió o
bajó respecto del mes anterior y una idea de ahorro posible, distinguiendo
siempre datos de estimaciones.

## 2. Alcance

- Pantalla «Dinoanálisis» del mes, abierta desde Inicio (botón bajo el
  comentario de Saurio y en «Ver más»).
- Comparación por categoría con el mes anterior (RN-013).
- Idea de ahorro posible en una categoría variable (RN-014).
- Mensajes de falta de datos cuando no hay historia suficiente.

**No incluye:** dinolujos (`treat.*` sigue desactivado, ver D5), gráficos
nuevos, notificaciones, IA conversacional.

## 3. Historias

- **US-23 Saurio explica el mes.** Categoría de mayor gasto, comparación con
  el mes anterior y diferencia clara entre dato y estimación.
- **US-37 Ver una idea de ahorro.** Como usuario, quiero una sugerencia
  concreta y opcional basada en mis gastos, sin que me rete.

## 4. Decisiones propuestas

| Id | Propuesta |
| --- | --- |
| D1 | **Dónde:** pantalla propia «Dinoanálisis», sin pestaña nueva. Se abre desde Inicio (botón «Ver dinoanálisis» bajo Saurio) y desde «Ver más». |
| D2 | **Comparación justa:** el mes en curso se compara con el mes anterior **hasta el mismo día** (1 al 10 contra 1 al 10). Los meses cerrados se comparan completos. |
| D3 | **Historia mínima:** hace falta al menos un gasto en el período anterior comparable y que el primer movimiento tenga 28 días o más. Si no, Saurio usa `missing.analysis.*`. |
| D4 | **Qué cuenta como cambio:** una categoría «subió» o «bajó» si la diferencia es de al menos 10 % **y** al menos $5.000. Se muestran las 3 con mayor diferencia en pesos. |
| D5 | **Dinolujos:** siguen desactivados en este sprint; requieren una regla propia (disponible menos lo apartado en metas) que se propondría aparte. |
| D6 | **Ahorro posible (RN-014):** sobre la categoría **variable** (sin pagos pendientes asociados) con más gasto en el mes anterior completo: 10 % de ese gasto, redondeado hacia abajo a $100. Se presenta como idea (`saving.idea.1`), nunca como tarea. |

## 5. Reglas propuestas

**RN-013 — Comparación de meses.** Por categoría de gasto, monto pagado del
período actual menos el del período anterior comparable (D2), en `Money`
entero. Las transferencias propias no cuentan (RN-007) y los gastos asociados
a un pago pendiente sí (son gastos pagados). Porcentaje entero, redondeado
hacia abajo, solo si el anterior es mayor que 0; categoría nueva = «nueva este
mes», sin porcentaje.

**RN-014 — Ahorro posible.** D6. Si ninguna categoría variable supera
$10.000 en el mes anterior, no hay idea. Es una estimación y se rotula así.

## 6. Criterios de aceptación

- **CA10.1** La pantalla muestra la categoría con más gasto y su parte del
  total (`saving.top.1`).
- **CA10.2** En el mes en curso, la comparación usa el mismo rango de días
  del mes anterior (D2).
- **CA10.3** Solo aparecen cambios que cumplen D4, como máximo 3, con
  `saving.compare.1` o `saving.compare.2`.
- **CA10.4** Sin historia suficiente, Saurio dice `missing.analysis.*` y no
  muestra comparaciones.
- **CA10.5** La idea de ahorro sigue RN-014 y se rotula «estimado».
- **CA10.6** Todos los montos vienen de `finance_core`; la interfaz no
  calcula dinero.
- **CA10.7** Se abre desde Inicio y desde «Ver más».
- **CA10.8** Lectores de pantalla leen cada hallazgo como texto completo.

## 7. Tareas técnicas

| Tarea | Dónde |
| --- | --- |
| `MonthComparison` (RN-013) y `SavingIdea` (RN-014) | `finance_core/analysis` |
| `MonthAnalysis`: reúne mayor gasto, cambios, idea y falta de datos | `finance_core/analysis` |
| Pantalla y proveedores del dinoanálisis | `features/analysis/` |
| Botones de entrada en Inicio | `features/dashboard/` |
| RN-013, RN-014, CHARACTER_VOICE (6.8 implementado), US-37 | `docs/` |

Sin tablas nuevas; schemaVersion sigue en 6.

## 8. Pruebas

| Nivel | Qué cubre |
| --- | --- |
| Unitarias | Rango de días del mes en curso, umbrales de D4, categoría nueva, transferencias excluidas, redondeo de la idea, historia mínima |
| Widgets | Pantalla con datos, sin historia, entrada desde Inicio |
| Integración Android | Recorrido de Inicio al dinoanálisis |

## 9. Definición de terminado

Criterios cubiertos por pruebas en CI, validación en Android, documentación
al día e informe del sprint.
