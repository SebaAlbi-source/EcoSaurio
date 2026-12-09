# Sprint 5 — Presupuestos y metas de ahorro

**Versión:** 1.0 · **Fecha:** 2026-12-09
**Estado:** Aprobado por el propietario el 2026-12-09, tal cual, con las
decisiones D1 a D6.

## 1. Objetivo

Que la persona ponga un límite mensual a lo que gasta en una categoría y vea
cuánto le queda, y que pueda crear metas de ahorro, aportar a ellas y ver
cuánto le falta, sin que ahorrar se confunda con gastar.

## 2. Alcance

**Incluye:** US-20 Presupuesto por categoría · US-21 Meta de ahorro.

**No incluye:** consejos de Saurio y "dinero para gustos" (Sprint 6),
notificaciones o alertas del sistema, presupuestos de ingresos, metas
compartidas, intereses o rentabilidad, tarjetas y cuotas.

## 3. Presupuestos (US-20, RF-009)

| Campo | Regla |
| --- | --- |
| Categoría | De gasto, una sola vez: un presupuesto por categoría |
| Límite mensual | Pesos enteros > 0 |
| Vigencia | **[D1]** Se repite cada mes. Cambiar el límite rige desde el mes en curso; los meses anteriores conservan el límite que tenían |

- **Consumo** = gastos **confirmados** de esa categoría en el mes calendario
  (como el resumen del Sprint 4). Las transferencias no cuentan.
- **Restante** = límite − consumo. Puede ser negativo: "Te pasaste por $X",
  sin culpas.
- **Porcentaje usado** = consumo × 100 ÷ límite, entero hacia abajo. Puede
  pasar de 100.
- **[D2]** Los compromisos pendientes de la categoría no se suman al consumo
  (RF-009 habla de consumo confirmado); se muestran aparte: "y $X por pagar
  en compromisos".
- **[D3]** Estados visuales: normal; **cerca del límite** desde el 80 %;
  **excedido** sobre el 100 %. Solo en la app, sin notificaciones.
- Se puede navegar a meses anteriores, como en Inicio.
- Eliminar un presupuesto es lógico y queda en `change_log`.

## 4. Metas de ahorro (US-21, RF-010)

| Campo | Regla |
| --- | --- |
| Nombre | Obligatorio, 1 a 40 caracteres |
| Monto objetivo | Pesos enteros > 0 |
| Fecha deseada | Opcional, hoy o futura |
| Cuenta asociada | Opcional, activa |
| Estado | Activa o cumplida |

**[D4] Cómo se representa lo ahorrado** (resuelve la pregunta abierta de
BUSINESS_RULES, "¿cómo se representa dinero reservado para una meta?"):

- Cada meta tiene **aportes**: monto, fecha (sin futuras) y nota opcional.
  Lo ahorrado = suma de aportes. También se puede **retirar** (aporte
  negativo); lo ahorrado no puede quedar bajo cero.
- Un aporte **no es un gasto** ni un movimiento por sí mismo: es dinero que
  la persona aparta en su cabeza.
- Si la meta tiene cuenta asociada, al aportar se puede elegir **"Mover el
  dinero desde otra cuenta"**: se crea una transferencia propia (RN-007)
  hacia la cuenta de la meta, enlazada al aporte, en una sola transacción.
  No cuenta como ingreso ni gasto. Eliminar el aporte elimina su
  transferencia.

**Avance**

- Porcentaje = ahorrado × 100 ÷ objetivo, entero hacia abajo, hasta 100.
- Falta = objetivo − ahorrado (mínimo $0).
- Con fecha deseada: **aporte mensual sugerido** = lo que falta ÷ meses que
  quedan (del mes en curso al mes de la fecha, ambos incluidos), redondeado
  hacia arriba al peso. Es un cálculo, no un consejo.
- **Cumplir:** cuando lo ahorrado llega al objetivo, la app lo indica y la
  persona marca la meta como cumplida (también puede hacerlo antes). Una meta
  cumplida se puede reabrir. Eliminar una meta es lógico; sus
  transferencias reales no se borran.

**[D5] Dinero disponible (RN-005):** la fórmula aprobada no cambia. Inicio
agrega una línea informativa bajo el disponible: "De tus cuentas, $X está
apartado para metas", sin restarlo.

## 5. Pantallas **[D6]**

- La navegación inferior se mantiene con 4 pestañas.
- Inicio suma dos tarjetas: **Presupuestos** (las 3 categorías más usadas,
  con su barra) y **Metas** (las metas activas con su avance). Cada una
  abre su pantalla completa.
- Pantalla de presupuestos: lista del mes con barra, consumo, límite,
  restante y lo por pagar; crear, editar y eliminar.
- Pantalla de metas: activas y cumplidas; detalle con avance, aportes,
  aportar o retirar, editar, cumplir o reabrir.

## 6. Datos (schemaVersion 5)

| Tabla | Columnas principales |
| --- | --- |
| `budgets` | `id`, `category_id`, columnas de sincronización. Único por categoría (no eliminados) |
| `budget_limits` | `id`, `budget_id`, `from_month` (`YYYY-MM`), `amount` > 0, `currency`, columnas de sincronización. Único por (`budget_id`, `from_month`) |
| `goals` | `id`, `name`, `target_amount` > 0, `currency`, `target_date` (nulo), `account_id` (nulo), `status` (`active`, `completed`), columnas de sincronización |
| `goal_contributions` | `id`, `goal_id`, `amount` ≠ 0, `currency`, `date`, `note`, `transfer_id` (nulo), columnas de sincronización |

Migración v4 → v5 probada sobre base cifrada con datos. Cambios en
`change_log`.

## 7. Criterios de aceptación

- **CA20.1** Presupuesto de Alimentación de $200.000 con $150.000 de gastos
  confirmados en el mes: usado 75 %, restante $50.000 (ejemplo de RF-009).
- **CA20.2** Con $230.000 de gastos: usado 115 %, "Te pasaste por $30.000",
  estado excedido.
- **CA20.3** Cambiar el límite a $250.000 en diciembre no cambia el límite
  que se ve en noviembre.
- **CA20.4** Un compromiso pendiente de la categoría se muestra aparte y no
  cambia el consumo.
- **CA20.5** Las transferencias y los gastos de otras categorías no cuentan.
- **CA21.1** Meta de $1.000.000 con aportes de $300.000: avance 30 %, faltan
  $700.000. Con fecha 30 jun 2027, desde diciembre 2026 (7 meses): $100.000
  al mes.
- **CA21.2** Aportar $100.000 moviendo el dinero desde Cuenta corriente a
  Ahorro crea una transferencia: los saldos cambian, el total de cuentas no,
  y no aparece como ingreso ni gasto.
- **CA21.3** Un retiro mayor que lo ahorrado se rechaza.
- **CA21.4** Al llegar al objetivo la app lo indica; marcar como cumplida la
  mueve a cumplidas; reabrirla la devuelve a activas.
- **CA21.5** Eliminar un aporte con transferencia elimina también la
  transferencia; los saldos vuelven a como estaban.
- **CA21.6** El dinero disponible de Inicio no cambia al aportar a una meta
  sin mover dinero; se muestra la línea "apartado para metas".

## 8. Pruebas

| Nivel | Qué cubre |
| --- | --- |
| Unitarias `finance_core` | Consumo y restante, porcentaje, estados 80 % y 100 %, límite vigente por mes, compromisos aparte, avance de metas, aporte mensual sugerido, reglas de aportes y retiros |
| Repositorio (Drift, base cifrada) | Límites por mes, aporte con transferencia atómico, eliminar aporte con su transferencia |
| Migración | v4 → v5 con cuentas, movimientos y compromisos; sigue cifrada |
| Widgets | Presupuestos (crear, consumo, excedido, cambio de mes), metas (crear, aportar, mover dinero, retirar, cumplir), tarjetas de Inicio |
| Integración Android | Presupuesto con consumo real y meta con aporte movido entre cuentas |

## 9. Decisiones

| # | Pregunta | Opción aprobada |
| --- | --- | --- |
| D1 | ¿Cómo dura un presupuesto? | Mensual y se repite; un cambio de límite rige desde el mes en curso |
| D2 | ¿Los compromisos pendientes cuentan como consumo? | No; se muestran aparte |
| D3 | ¿Cuándo avisar? | Estado "cerca" desde 80 % y "excedido" sobre 100 %, solo en la app |
| D4 | ¿Cómo se representa lo ahorrado? | Aportes registrados en la meta; opcionalmente se mueve el dinero con una transferencia propia a la cuenta de la meta |
| D5 | ¿Lo apartado para metas se resta del disponible? | No: RN-005 no cambia; se muestra como línea informativa |
| D6 | ¿Dónde van en la app? | Tarjetas en Inicio que abren sus pantallas; se mantienen 4 pestañas |

## 10. Definición de terminado

Igual que el Sprint 4: criterios cubiertos por pruebas en CI, validación en
Android cuando el propietario lo indique, documentación al día
(BUSINESS_RULES, DATABASE_SCHEMA, USER_STORIES, REPORT, VALIDATION) y PR con
CI en verde.
