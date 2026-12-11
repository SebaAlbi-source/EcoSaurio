# ECOSAURIO — Reglas de Negocio

**Código:** ECO-DOC-003  
**Versión:** 0.4  
**Estado:** Borrador; requiere casos de prueba y aprobación antes de implementar.

## RN-001 — Moneda

La moneda inicial será CLP (peso chileno). La presentación utilizará formato local, por ejemplo `$1.250.000`.

Los importes deben almacenarse y calcularse con representación decimal exacta o unidades monetarias enteras apropiadas. No utilizar `float` o `double` para cálculos financieros sin una estrategia explícita de precisión.

## RN-002 — Ingresos recibidos y esperados

Un ingreso esperado no es un ingreso recibido. Solo los ingresos confirmados deben incrementar el saldo real de una cuenta.

Decisiones del 2026-12-09 (Sprint 3, implementadas en `finance_core/commitments`):

- El sueldo se registra **líquido**, lo que llega a la cuenta (D1).
- Un ingreso esperado usa el mismo modelo que un compromiso, con tipo
  `income`. No suma a saldos ni a totales de ingresos hasta que se confirma
  que llegó, lo que crea un ingreso con origen `recurrence`.

## RN-002b — Ingreso mensual estimado (aprobada; implementada en el Sprint 9)

Decisión D3 del 2026-12-10: el ingreso mensual estimado es obligatorio en el
onboarding y acepta 0. Puede desglosarse opcionalmente en partes (sueldo,
extras, etc.); si hay desglose, el total es la suma exacta de las partes, en
`Money` entero. Es una estimación: no suma a saldos ni a ingresos recibidos.

**Implementación del Sprint 9 (`MonthlyIncomePlan` en `finance_core`):**

- Sin desglose, el total queda como un ingreso esperado mensual llamado
  «Ingreso mensual». Con desglose, cada parte es su propio ingreso esperado
  mensual y el total mostrado es la suma de las partes: no se guarda el total
  aparte, así que no hay doble conteo.
- Validación: total ≥ 0; cada parte > 0, con nombre de 1 a 40 caracteres y
  sin repetir (sin distinguir mayúsculas); día de pago de 1 a 31.
- Día de pago por defecto: 30 (D2). El primer vencimiento es ese día del mes
  en curso o, si ya pasó, del mes siguiente; en meses cortos se usa el último
  día (`Schedule.nextMonthlyDue`).
- Total 0: no crea ingresos, pero queda registrado que se respondió
  (metadato `monthly_income_answered`).
- Los gastos habituales elegidos en el paso 2 son pagos pendientes mensuales
  con su monto y día (por defecto 5) y la categoría como nombre. Nada de esto
  crea movimientos ni cambia saldos.

## RN-002c — Qué comenta Saurio en Inicio (Sprint 9, D5)

`HomeAlert.choose` en `finance_core` elige un solo mensaje, en este orden:

1. Vencimientos atrasados (cuántos y el más antiguo).
2. Un vencimiento pendiente en los próximos 3 días (hoy, mañana o en N días),
   con su monto estimado.
3. Datos que faltan: cuentas, luego ingreso mensual (respondido en el
   onboarding o con algún ingreso esperado registrado), luego movimientos del
   mes.
4. Si nada de lo anterior pasa y ningún presupuesto está excedido, «vas
   bien». Con un presupuesto excedido y nada más, Saurio no dice nada: esa
   tarjeta ya lo muestra.

Solo se muestra en el mes en curso. Los nombres, fechas y montos salen de
los datos; el texto no inventa cifras (CA9.10).

## RN-003 — Gastos pagados y compromisos

Nota de terminología (2026-12-10): en la app los compromisos se llaman
**pagos pendientes** y viven dentro de Movimientos. El modelo y las claves de
datos siguen usando `commitment`.

Un compromiso pendiente no es un gasto pagado. Solo una transacción confirmada reduce el saldo real de la cuenta.

Los compromisos pendientes pueden descontarse en el indicador de dinero disponible estimado, pero deben mostrarse separadamente.

Decisiones del 2026-12-09 (Sprint 3):

- Un compromiso tiene nombre (1 a 40), categoría del tipo correcto, monto
  estimado entero > 0, frecuencia, primer vencimiento y cuenta prevista
  opcional (activa). Estados: activo, pausado y finalizado.
- Ni crear, ni editar, ni pausar un compromiso cambia saldos o totales.
- El resumen del mes suma lo que **vence en el mes calendario actual**, sin
  prorratear frecuencias (D7), y se muestra como estimación. No es dinero
  disponible (RN-005 sigue pendiente).

Decisiones del 2026-12-10 (Sprint 8, D3, implementadas en
`finance_core/commitments` como `DueStatus`):

- Estado visible de un vencimiento a la fecha de hoy: **Atrasado** (venció y
  no se resolvió), **Vence hoy**, **Vence en N días** (de 1 a 7 días),
  **Pagado** (o Recibido) y **Omitido**. Si falta más de 7 días, sin
  etiqueta.
- Orden de las tarjetas: atrasados, hoy, pronto, más adelante y al final los
  resueltos; a igual estado, por fecha y nombre.
- «Ya lo pagué» no registra nada por sí solo: abre la confirmación con el
  monto estimado ya puesto, y solo al confirmar se crea el gasto (D4).

## RN-004 — Saldo de cuenta

Regla conceptual:

`Saldo actual = saldo inicial + ingresos recibidos - gastos pagados + transferencias recibidas - transferencias enviadas`

Los ajustes manuales de saldo, si se incorporan, deberán tener trazabilidad y una regla explícita.

Decisiones del 2026-12-08:

- El saldo inicial puede ser positivo, cero o negativo.
- El saldo inicial se guarda; el saldo actual siempre se calcula y no se guarda. Así, agregar movimientos no altera el saldo inicial ni el historial.
- Mientras no existan movimientos (Sprint 1), saldo actual = saldo inicial.

Decisiones del 2026-12-09 (Sprint 2, implementada en `AccountBalances`):

- La fórmula completa se aplica solo a movimientos **confirmados** y no
  eliminados. Los candidatos no afectan saldos.
- Los montos de los movimientos son siempre positivos; el tipo (ingreso,
  gasto, salida o entrada de transferencia) da el signo.
- No se aceptan ingresos ni gastos con fecha futura (D1): lo futuro es un
  compromiso (Sprint 3).
- Una cuenta desactivada no recibe movimientos nuevos y sus movimientos no se
  editan ni eliminan hasta reactivarla (D2).
- Eliminar un movimiento es lógico (D3): deja de contar, se conserva la fila y
  queda en el historial de cambios.
- El total de cuentas suma solo cuentas activas. Las desactivadas conservan sus datos y no participan.

## RN-005 — Dinero disponible estimado

La decisión de producto es mostrar el dinero que queda después de considerar ingresos, gastos realizados y compromisos pendientes.

Regla conceptual para un período:

`Disponible estimado = saldo disponible de partida + ingresos recibidos del período - gastos pagados del período - compromisos pendientes del período`

Esta fórmula requiere cuidado para no restar nuevamente compromisos que ya fueron pagados y para definir cómo se tratan gastos vencidos, ingresos variables, saldos de varias cuentas y compromisos sin cuenta asignada.

No implementar el cálculo definitivo hasta documentar y probar esos casos.

**Fórmula aprobada el 2026-12-09 (Sprint 4, `AvailableMoney` en
`finance_core`).** Para el mes en curso, con la fecha de hoy:

```
Disponible estimado =
    saldo actual de las cuentas activas (RN-004)                        A
  + ingresos esperados pendientes desde hoy hasta fin de mes            B
  − compromisos de gasto atrasados y pendientes hasta fin de mes        C
```

- A ya contiene todo lo real (saldo inicial, ingresos recibidos, gastos
  pagados y transferencias). Los movimientos del mes no se vuelven a sumar
  ni restar, así nada se descuenta dos veces.
- B y C usan el monto estimado de cada vencimiento sin resolver. Un
  vencimiento pagado u omitido no cuenta; si se pagó, su monto real ya está
  en A.
- Los ingresos esperados atrasados (debían llegar y no llegaron) no cuentan
  en B.
- Compromisos o ingresos sin cuenta prevista cuentan igual. Cuentas
  desactivadas, compromisos pausados o finalizados y vencimientos omitidos
  no cuentan.
- Un resultado negativo se muestra tal cual, con un texto neutro.
- Se calcula solo para el mes en curso (D4) y siempre se muestra como
  estimación, con su desglose A, B y C.
- Riesgo conocido: un gasto anotado a mano y no asociado a su compromiso se
  descuenta en A y en C. La pantalla sugiere asociarlo cuando hay un
  candidato (D6 del Sprint 3).
- "Dinero para gustos" no forma parte de esta regla (Sprint 6, con Saurio).

- Lo apartado para metas no se resta (D5 del Sprint 5): Inicio lo muestra
  como línea informativa bajo el disponible.

## RN-006 — Gastos fijos y variables

Los gastos fijos son compromisos relativamente estables, por ejemplo arriendo o suscripciones. Los variables fluctúan, por ejemplo alimentación y transporte. El usuario podrá ajustar la clasificación.

## RN-007 — Transferencias propias

Una transferencia entre cuentas propias no es ingreso ni gasto consolidado. Debe registrarse como una operación vinculada con dos lados: salida de la cuenta origen y entrada a la cuenta destino.

Decisiones del 2026-12-09 (Sprint 2):

- Ambos lados tienen el mismo monto (> 0) y fecha, y se guardan en una sola
  transacción: o quedan los dos o ninguno.
- Origen y destino distintos, activos y en la misma moneda.
- No llevan categoría y no suman a los totales de ingresos ni gastos.
- Editar o eliminar una transferencia afecta a ambos lados a la vez.

## RN-008 — Recurrencias

La recurrencia define un compromiso esperado. La ocurrencia pagada debe tener una transacción efectiva asociada. No duplicar el gasto si el usuario registró el pago antes de confirmar el recordatorio.

Decisiones del 2026-12-09 (Sprint 3, implementadas en `Schedule` y
`CommitmentAgenda`):

- Frecuencias: única vez, semanal, quincenal (cada 2 semanas), mensual,
  bimestral, trimestral, semestral, anual y personalizada = cada N días,
  semanas o meses, con N de 1 a 99 (D4).
- Los vencimientos se calculan desde el primer vencimiento; no se guardan por
  adelantado. Solo se guarda lo que el usuario resuelve: pagado u omitido.
- Fin de mes: un vencimiento del 31 cae el último día de los meses cortos y
  vuelve al 31 cuando el mes lo tiene (D5). Lo mismo para el 29 de febrero
  en años no bisiestos.
- Estados de un vencimiento: pendiente (hoy o futuro), atrasado (pasado sin
  resolver), pagado u omitido. Los atrasados quedan visibles hasta pagarse u
  omitirse (D3). Al reanudar un compromiso pausado, lo anterior a la
  reanudación no aparece como atrasado.
- Un pago por vencimiento; el monto real puede ser distinto del estimado (D2).
  Confirmar crea el movimiento y lo enlaza en una sola transacción.
- Asociar enlaza un movimiento existente sin crear otro. Candidatos: del
  mismo tipo, confirmados, sin enlace y a 7 días o menos del vencimiento,
  primero los de la misma categoría. Sin enlace automático (D6).
- Un movimiento se enlaza a un solo vencimiento. Si se elimina, el
  vencimiento vuelve a pendiente o atrasado.

## RN-009 — Duplicados

El sistema deberá revisar coincidencias entre movimientos manuales y detectados automáticamente. La coincidencia no debe depender exclusivamente del monto: considerar fecha, cuenta, descripción/comercio y origen, con posibilidad de revisión del usuario.

## RN-010 — Períodos

Los reportes mensuales y anuales deben utilizar límites de período consistentes y documentados. La zona horaria y el tratamiento de fechas deberán definirse en arquitectura.

## RN-011 — Presupuestos por categoría

Decisiones del 2026-12-09 (Sprint 5, implementadas en `BudgetReport`):

- Un presupuesto por categoría de gasto, con límite mensual en pesos enteros
  mayor que cero. Se repite cada mes. Cambiar el límite rige desde el mes en
  curso; los meses anteriores conservan el límite que tenían (D1).
- Consumo = gastos confirmados de la categoría en el mes calendario. Las
  transferencias y los compromisos pendientes no cuentan; lo pendiente se
  muestra aparte como "por pagar" (D2).
- Restante = límite − consumo; puede ser negativo ("Superaste el límite por $X"; sin lenguaje culpabilizador).
- Porcentaje usado = consumo × 100 ÷ límite, entero hacia abajo; puede pasar
  de 100. Estados: cerca del límite desde el 80 %, excedido sobre el 100 %,
  solo dentro de la app (D3).

## RN-012 — Metas de ahorro

Decisiones del 2026-12-09 (Sprint 5, implementadas en `GoalProgress` y
`GoalRules`):

- Lo ahorrado en una meta es la suma de sus aportes; un retiro es un aporte
  negativo y lo ahorrado no puede quedar bajo cero (D4).
- Un aporte no es ingreso ni gasto. Si la meta tiene cuenta asociada, se puede
  mover el dinero desde otra cuenta: se crea una transferencia propia
  (RN-007) enlazada al aporte, en una sola transacción. Eliminar el aporte
  elimina su transferencia; si la transferencia se elimina desde
  Movimientos, el aporte deja de contar.
- Avance = ahorrado × 100 ÷ objetivo, entero hacia abajo, hasta 100. Falta =
  objetivo − ahorrado, mínimo $0.
- Con fecha deseada, aporte mensual sugerido = lo que falta ÷ meses que
  quedan (del mes en curso al de la fecha, ambos incluidos), redondeado hacia
  arriba al peso.
- Una meta se marca cumplida por decisión de la persona y se puede reabrir.

## RN-013 — Comparación de meses (aprobada el 2026-12-10, Sprint 10)

`MonthComparison` en `finance_core`.

- **Períodos (D2):** el mes en curso va del día 1 a hoy y se compara con el
  mes anterior del día 1 al mismo día (o a su último día, si es más corto).
  Un mes cerrado se compara completo con el anterior completo.
- **Qué suma:** gastos confirmados por categoría, en `Money` entero. Las
  transferencias propias no cuentan (RN-007); los gastos asociados a un pago
  pendiente sí. Los candidatos sin confirmar no cuentan.
- **Cambio (D4):** diferencia de al menos 10 % **y** al menos $5.000. El
  porcentaje es entero, redondeado hacia abajo, sobre el período anterior.
  Si antes no hubo gasto, la categoría es «nueva» y no lleva porcentaje. Se
  muestran como máximo 3, de mayor a menor diferencia en pesos.
- **Historia mínima (D3):** el primer movimiento confirmado tiene 28 días o
  más y hay al menos un gasto en el período anterior comparable. Sin
  historia no hay comparaciones ni idea de ahorro.

## RN-014 — Ahorro posible (aprobada el 2026-12-10, Sprint 10)

`MonthComparison.savingIdea` en `finance_core` (D6).

- Se toma el mes anterior **completo** al mes analizado.
- Solo categorías variables: las que no tienen un pago pendiente de gasto
  activo con esa categoría.
- Sobre la de más gasto: 10 % de ese gasto, redondeado hacia abajo a $100.
- Si ninguna categoría variable supera $10.000, no hay idea.
- Es una estimación y se rotula así; se presenta como idea, no como tarea.

## RN-015 — Dinolujos (aprobada el 2026-12-11, Sprint 11)

`TreatMoney` en `finance_core`. Para el mes en curso, en `Money` entero:

```
Dinolujos = Disponible estimado (RN-005)                          A
          − Apartado en metas activas (RN-012)                    B
          − Σ max(0, límite − gastado − pendientes) por presupuesto C
```

- C no vuelve a restar los pagos pendientes de una categoría con
  presupuesto: el disponible ya los restó (D2). Un presupuesto excedido no
  suma negativo.
- Si el resultado es 0 o menos, no hay dinolujos y no se muestra una cifra
  negativa (`treat.none.1`).
- Solo en el mes en curso y con al menos una cuenta. Es una estimación y se
  muestra con su cálculo.
- Nunca se recomienda una compra concreta (tienda, producto o marca).

## Casos que requieren definición

- ¿Cómo se distribuye un gasto pagado parcialmente? (Sprint 3: no hay pagos
  parciales en el MVP; un pago por vencimiento con monto libre.)
- ¿Cómo se registra un compromiso cuyo monto cambia cada mes? (Sprint 3: el
  monto es una estimación; cada pago guarda su monto real.)
- ¿Qué ocurre cuando un compromiso se paga tarde? (Sprint 3: queda atrasado
  hasta pagarse u omitirse; el pago usa la fecha real.)
- ¿Cómo se tratan ingresos variables?
- ¿Cómo se representa dinero reservado para una meta? (Sprint 5: con aportes
  registrados en la meta; ver RN-012.)
- ¿Cómo se resuelven operaciones offline simultáneas en dos dispositivos?
- ¿Cómo se tratan reembolsos y devoluciones?
- ¿Cómo se registran ajustes de saldo?
