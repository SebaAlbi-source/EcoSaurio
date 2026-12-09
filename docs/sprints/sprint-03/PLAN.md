# Sprint 3 — Onboarding financiero y compromisos

**Versión:** 1.0 · **Fecha:** 2026-12-09
**Estado:** Propuesta. Las decisiones **[D]** usan la opción recomendada hasta
que el propietario confirme o cambie.

## 1. Objetivo

Que la persona cuente, guiada por Eco, sus ingresos y gastos habituales, los
tenga como **ingresos esperados** y **compromisos** con fechas, vea sus
próximos vencimientos y confirme cada pago sin duplicar gastos. Nada de esto
cambia saldos hasta que se confirma un pago (RN-002, RN-003, RN-008).

## 2. Alcance

**Incluye:** US-12 Ingresos habituales con Eco · US-13 Gastos habituales con
Eco · US-14 Resumen inicial · US-15 Compromisos recurrentes · US-16 Confirmar
pago.

**No incluye:** dashboard y dinero disponible (Sprint 4, regla 14),
notificaciones del sistema (decisión pendiente en CHARACTER_VOICE), mensajes
de Eco por reglas fuera del onboarding (Sprint 6), presupuestos y metas,
tarjetas y cuotas.

## 3. Reglas del sprint

### Compromisos e ingresos esperados

Un **compromiso** es un gasto que se espera pagar; un **ingreso esperado**, un
ingreso que se espera recibir. Ambos usan el mismo modelo:

| Campo | Regla |
| --- | --- |
| Tipo | Ingreso esperado o compromiso (gasto) |
| Nombre | Obligatorio, 1 a 40 caracteres |
| Categoría | Obligatoria, del tipo correcto (lista del Sprint 2) |
| Monto estimado | Pesos enteros > 0. Es una estimación: el pago real puede ser distinto |
| Frecuencia | Única vez, semanal, quincenal, mensual, bimestral, trimestral, semestral, anual o personalizada (RF-006). Quincenal = cada 2 semanas. **[D4] Personalizada = cada N días, semanas o meses** (N de 1 a 99) |
| Primer vencimiento | Fecha. Puede ser pasada, hoy o futura |
| Cuenta prevista | Opcional, activa |
| Estado | Activo, pausado o finalizado. Pausado: no genera vencimientos mientras dure. Finalizado: no genera más; conserva su historial |

**[D1] Sueldo:** se registra el **líquido**, lo que llega a la cuenta.

### Vencimientos

- Se calculan en `finance_core` a partir del primer vencimiento y la
  frecuencia. No se guardan por adelantado; solo se guarda lo que el usuario
  resuelve (pagado u omitido).
- **[D5] Fin de mes:** un compromiso mensual del 31 vence el último día de
  los meses más cortos (30, o 28/29 en febrero).
- Estados de un vencimiento: **pendiente**, **atrasado** (fecha pasada sin
  resolver), **pagado** u **omitido**.
- **[D3] Atrasados:** quedan visibles como atrasados hasta que se pagan o se
  omiten. Pagar tarde usa la fecha real del pago.

### Confirmar un pago (US-16, RN-008)

- **Confirmar** crea el gasto (o ingreso) confirmado, con origen
  `recurrence`, la categoría y la cuenta del compromiso (editables), el monto
  real y la fecha real (sin fechas futuras), y lo enlaza al vencimiento. Todo
  en una sola transacción.
- **Asociar** enlaza un movimiento que ya existe, sin crear otro. **[D6]** Se
  ofrecen como candidatos los movimientos confirmados del mismo tipo, sin
  enlace, con fecha a 7 días o menos del vencimiento. El usuario elige; no hay
  enlace automático.
- **[D2] Un pago por vencimiento.** El monto real puede ser menor, igual o
  mayor que el estimado; no hay pagos parciales en el MVP.
- Si se elimina el movimiento enlazado, el vencimiento vuelve a pendiente o
  atrasado. Un movimiento solo se enlaza a un vencimiento.
- **Omitir** marca el vencimiento como resuelto sin pago (por ejemplo, un mes
  sin cobro).
- Ningún compromiso ni ingreso esperado afecta saldos ni totales de ingresos
  y gastos.

### Onboarding con Eco (US-12, US-13)

- Después de la bienvenida, Eco ofrece "Contarme tus ingresos y gastos
  habituales" u "Omitir por ahora". También se puede abrir después desde
  Compromisos.
- Pasos: ingresos habituales (sueldo y otros) y luego los nueve grupos de
  gasto de RF-002 (vivienda, servicios básicos, alimentación, transporte,
  suscripciones, mascotas, salud, finanzas, otros). Cada paso se puede
  omitir; cada ítem pide nombre, monto estimado, frecuencia, primer
  vencimiento y cuenta prevista (opcional).
- Textos de Eco breves y sin culpas (CHARACTER_VOICE R-01 a R-12), sin
  juegos de palabras junto a montos o fechas. Cuadros de Eco ya aprobados.

### Resumen (US-14)

- **[D7]** Suma lo que **vence en el mes calendario actual**, sin prorratear
  frecuencias (así no hay redondeos): ingresos esperados del mes, compromisos
  del mes y la lista de próximos vencimientos (30 días).
- Todo marcado como **estimación**. No calcula dinero disponible (Sprint 4).

## 4. Datos (schemaVersion 4)

| Tabla | Columnas principales |
| --- | --- |
| `commitments` | `id`, `kind` (`income`, `expense`), `name`, `category_id`, `estimated_amount` > 0, `currency`, `frequency`, `interval_count`, `interval_unit`, `first_due` (fecha), `account_id` (nulo), `status` (`active`, `paused`, `ended`), columnas de sincronización |
| `commitment_resolutions` | `id`, `commitment_id`, `due_date`, `status` (`paid`, `skipped`), `movement_id` (nulo si omitido; único), columnas de sincronización. Único por (`commitment_id`, `due_date`) |

Migración v3 → v4 probada sobre base cifrada con cuentas y movimientos.
Cambios en `change_log`.

## 5. Criterios de aceptación

- **CA12.1** Registrar el sueldo líquido de $900.000 mensual el día 30 lo
  guarda como ingreso esperado; el saldo de la cuenta no cambia.
- **CA13.1** Los nueve grupos de gasto se pueden omitir; lo omitido no crea
  nada.
- **CA13.2** Un compromiso nunca aparece como gasto pagado ni cambia saldos.
- **CA14.1** El resumen muestra ingresos esperados y compromisos del mes y
  los próximos vencimientos, marcados como estimación.
- **CA15.1** Vencimientos correctos para cada frecuencia, incluido el día 31
  en febrero y años bisiestos.
- **CA15.2** Pausar deja de generar vencimientos; reanudar los retoma;
  finalizar los detiene y conserva el historial.
- **CA16.1** Confirmar el pago de $52.000 de un compromiso estimado en
  $50.000 crea un gasto de $52.000 con origen `recurrence` y el vencimiento
  queda pagado; el saldo baja $52.000.
- **CA16.2** Asociar un gasto ya registrado no crea otro; el saldo no cambia
  dos veces.
- **CA16.3** Un movimiento no se enlaza a dos vencimientos.
- **CA16.4** Eliminar el gasto enlazado deja el vencimiento otra vez pendiente
  o atrasado.
- **CA16.5** Un vencimiento pasado sin resolver aparece como atrasado; omitido
  deja de aparecer.

## 6. Pruebas

| Nivel | Qué cubre |
| --- | --- |
| Unitarias `finance_core` | Calendario de vencimientos por frecuencia, fin de mes, bisiestos, pausa, finalizado, estados, candidatos para asociar, resumen del mes |
| Repositorio (Drift, base cifrada) | Confirmar pago atómico, asociar, unicidad, eliminar movimiento enlazado |
| Migración | v3 → v4 con cuentas y movimientos; sigue cifrada |
| Widgets | Onboarding con pasos omitidos, lista de compromisos, confirmar y asociar |
| Integración Android | Onboarding → confirmar un pago → saldo |

## 7. Pantallas

- Tercera sección en la navegación inferior: **Compromisos** (resumen,
  atrasados, próximos 30 días, lista de compromisos e ingresos esperados).
- Formulario de compromiso o ingreso esperado.
- Hoja de confirmación de pago: confirmar con monto, fecha y cuenta, asociar
  un movimiento existente u omitir.
- Onboarding con Eco en pasos.

## 8. Decisiones pendientes

| # | Decisión | Opción recomendada (en uso) |
| --- | --- | --- |
| D1 | ¿Sueldo líquido o bruto? | Líquido |
| D2 | ¿Pagos parciales? | No en el MVP: un pago por vencimiento, monto real libre |
| D3 | ¿Qué pasa con los atrasados? | Quedan como atrasados hasta pagarse u omitirse |
| D4 | ¿Qué es "personalizada"? | Cada N días, semanas o meses |
| D5 | ¿Día 31 en meses cortos? | Último día del mes |
| D6 | ¿Cómo se asocia un gasto existente? | El usuario elige entre candidatos a ±7 días; sin enlace automático |
| D7 | ¿Cómo se calcula el resumen mensual? | Lo que vence en el mes calendario, sin prorratear |

## 9. Definición de terminado

Igual que el Sprint 2: criterios cubiertos por pruebas en CI, validación en
Android, documentación al día (BUSINESS_RULES RN-002, RN-003, RN-008,
DATABASE_SCHEMA, USER_STORIES, REPORT, VALIDATION) y PR con CI en verde.
