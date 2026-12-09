# Sprint 2 — Movimientos y transferencias

**Versión:** 1.0 · **Fecha:** 2026-12-09
**Estado:** Propuesta. El propietario pidió avanzar ("pasa adelante con el
sprint 2"); las decisiones marcadas **[D]** usan la opción recomendada hasta
que el propietario confirme o cambie.

## 1. Objetivo

Que la persona registre sus ingresos, gastos y transferencias entre cuentas
propias, los consulte y corrija, y vea el saldo actual de cada cuenta
calculado con la fórmula completa de RN-004. Todo local, cifrado y sin
internet.

## 2. Alcance

**Incluye:** US-06 Transferir entre cuentas propias · US-07 Registrar ingreso ·
US-08 Registrar gasto · US-09 Historial, búsqueda y filtros · US-10 Editar y
eliminar movimiento · US-11 Categorías.

**No incluye:** compromisos, recurrencias e ingresos esperados (Sprint 3),
dashboard y dinero disponible (Sprint 4, regla 14), presupuestos y metas,
mensajes de Eco y Saurio (Sprint 6), método de pago y tarjetas de crédito
(fuera del MVP), detección automática, exportación.

## 3. Reglas del sprint

### Movimientos (ingreso o gasto)

| Campo | Regla |
| --- | --- |
| Tipo | Ingreso o gasto |
| Monto | Pesos enteros, **mayor que cero**. El tipo da el signo |
| Fecha | Fecha local `YYYY-MM-DD`, sin hora. Por defecto hoy. **[D1] No se permiten fechas futuras**: un ingreso o gasto futuro es un compromiso (Sprint 3) |
| Cuenta | Obligatoria y **activa** |
| Categoría | Obligatoria, del mismo tipo que el movimiento (de ingreso o de gasto) |
| Descripción | Opcional, hasta 80 caracteres |
| Origen | `manual` en este sprint. Se guarda siempre (`MovementOrigin`) |
| Estado | `confirmed`. Solo los confirmados afectan saldos (RN-002, RN-003) |

### Transferencias (RN-007)

- Una transferencia une dos lados: salida de la cuenta origen y entrada a la
  cuenta destino, por el mismo monto (> 0), con la misma fecha.
- Origen y destino distintos, ambas activas y en CLP.
- Se guarda en **una sola transacción**: o quedan ambos lados o ninguno.
- No cuenta como ingreso ni gasto: no lleva categoría y no aparece en totales
  de ingresos o gastos. Sí aparece en el historial de cada cuenta.
- Editar o eliminar una transferencia afecta a ambos lados a la vez.

### Saldos (RN-004 completa)

`Saldo actual = saldo inicial + ingresos − gastos + transferencias recibidas − transferencias enviadas`

- Solo movimientos confirmados y no eliminados.
- Calculado en `finance_core`; nunca se guarda.
- Una cuenta desactivada conserva su historial y no recibe movimientos
  nuevos. Sus movimientos existentes se pueden ver, pero **[D2] no editar**
  mientras esté desactivada (se reactiva primero).
- El total sigue sumando solo cuentas activas.

### Edición y eliminación (US-10)

- Editar recalcula el saldo (es un cálculo, no hay nada que actualizar).
- **[D3] Eliminación lógica**: el movimiento se marca con `deleted_at` y
  deja de contar. No hay papelera visible en este sprint; los datos quedan
  para el historial de cambios y la sincronización del MVP 2.
- Eliminar pide confirmación del sistema.
- **Historial de cambios** (`change_log`): cada alta, edición y eliminación de
  un movimiento o transferencia guarda qué cambió, cuándo y los valores antes
  y después. No se muestra en la interfaz en este sprint; se prueba.

### Categorías (US-11)

**[D4] Lista base:**

- Ingreso: Sueldo, Trabajo independiente, Bonos, Arriendos recibidos,
  Devoluciones, Otros ingresos (RF-004).
- Gasto: Vivienda, Servicios básicos, Alimentación, Transporte,
  Suscripciones, Mascotas, Salud, Finanzas, Otros gastos (RF-002).

Reglas:

- Las categorías base no se borran ni se renombran.
- El usuario crea categorías propias de ingreso o gasto: nombre obligatorio,
  1 a 30 caracteres, sin repetir dentro del mismo tipo (ignora mayúsculas y
  espacios exteriores, como las cuentas).
- Puede renombrar sus categorías. **[D5] Puede archivarlas** (no se ofrecen
  para movimientos nuevos; los existentes la conservan). No se borran.

### Historial, búsqueda y filtros (US-09)

- Más recientes primero (fecha, y a igual fecha el último registrado).
- Filtros combinables: rango de fechas, cuenta, categoría y tipo (ingreso,
  gasto, transferencia).
- Búsqueda por texto en la descripción y el nombre de la categoría (ignora
  mayúsculas y tildes).
- Muestra totales de ingresos y gastos del resultado filtrado, sin
  transferencias.

## 4. Datos (schemaVersion 3)

| Tabla | Columnas principales |
| --- | --- |
| `categories` | `id`, `name`, `kind` (`income`, `expense`), `is_base`, `archived`, columnas de sincronización |
| `movements` | `id`, `kind` (`income`, `expense`, `transfer_out`, `transfer_in`), `amount` INTEGER > 0, `currency`, `date` TEXT, `account_id`, `category_id` (nulo en transferencias), `description`, `transfer_id` (nulo salvo transferencias), `origin`, `status`, columnas de sincronización |
| `transfers` | `id`, columnas de sincronización. Une sus dos `movements` |
| `change_log` | `id`, `entity`, `entity_id`, `action` (`create`, `update`, `delete`), `before` y `after` (JSON), `at` |

Migración v2 → v3 probada sobre base cifrada con cuentas existentes. La lista
base de categorías se inserta en la migración con ids fijos.

## 5. Criterios de aceptación

- **CA6.1** Transferir $50.000 de A a B: A baja $50.000, B sube $50.000, el
  total de activas no cambia.
- **CA6.2** La transferencia no aparece en totales de ingresos ni gastos.
- **CA6.3** Si falla el guardado de un lado, no queda ninguno (prueba con
  falla forzada).
- **CA6.4** No se puede transferir a la misma cuenta ni desde o hacia una
  desactivada.
- **CA7.1** Un ingreso de $100.000 sube el saldo actual en $100.000; el saldo
  inicial no cambia.
- **CA8.1** Un gasto de $0 o negativo se rechaza; un gasto de $20.000 baja el
  saldo en $20.000.
- **CA8.2** No se aceptan fechas futuras ni cuentas desactivadas.
- **CA9.1** El historial se ordena del más reciente al más antiguo y filtra
  por fecha, cuenta, categoría y tipo, combinables.
- **CA9.2** La búsqueda encuentra "Almacén" escribiendo "almacen".
- **CA10.1** Editar el monto de un gasto recalcula el saldo.
- **CA10.2** Eliminar un movimiento lo quita del saldo y del historial visible
  y deja registro en `change_log`.
- **CA10.3** Editar o eliminar una transferencia afecta a ambos lados.
- **CA11.1** La lista base aparece en una base nueva y en una migrada.
- **CA11.2** No se repite el nombre de una categoría dentro del mismo tipo.
- **CA11.3** Una categoría archivada no se ofrece para movimientos nuevos y los
  existentes la conservan.
- **CA-RN4** Saldo de una cuenta con inicial, ingresos, gastos, transferencias
  y un movimiento eliminado coincide con la fórmula.

## 6. Pruebas

| Nivel | Qué cubre |
| --- | --- |
| Unitarias `finance_core` | Saldo RN-004 completo, total de activas, reglas de monto, fecha, cuenta activa, categoría del tipo correcto, transferencia válida, totales de ingresos y gastos sin transferencias, filtros y búsqueda |
| Repositorio (Drift, base cifrada) | Transferencia atómica con falla forzada, eliminación lógica, `change_log`, orden del historial |
| Migración | v2 → v3 con cuentas existentes; lista base presente; sigue cifrada |
| Widgets | Formularios de ingreso, gasto y transferencia; historial con filtros; categorías |
| Integración Android | Flujo: cuenta → ingreso → gasto → transferencia → editar → eliminar → saldos |

El informe separa CI, Android local e iOS, como en el Sprint 1.

## 7. Pantallas

- **Mis cuentas**: el saldo de cada cuenta pasa a ser el calculado. Tocar una
  cuenta abre su historial; editarla queda en un botón.
- **Movimientos**: historial general con filtros y búsqueda; botón para
  agregar ingreso, gasto o transferencia.
- **Formulario de movimiento** y **formulario de transferencia**.
- **Categorías**: lista por tipo, crear, renombrar y archivar.
- Navegación inferior con dos secciones: Cuentas y Movimientos.

Sin diálogos de Eco ni Saurio (Sprint 6).

## 8. Decisiones pendientes

| # | Decisión | Opción recomendada (en uso) |
| --- | --- | --- |
| D1 | ¿Fechas futuras en ingresos y gastos? | No; lo futuro es un compromiso (Sprint 3) |
| D2 | ¿Editar movimientos de una cuenta desactivada? | No; primero se reactiva |
| D3 | ¿Borrado definitivo o papelera? | Eliminación lógica sin papelera visible |
| D4 | Lista base de categorías | La de RF-004 y RF-002 (sección 3) |
| D5 | ¿Borrar categorías propias? | No; se archivan |

## 9. Definición de terminado

- Criterios de aceptación cubiertos por pruebas que pasan en CI.
- Validación en Android con el flujo de integración.
- Documentación al día: BUSINESS_RULES (RN-004, RN-007), DATABASE_SCHEMA,
  USER_STORIES, REPORT y VALIDATION del sprint.
- PR hacia `develop` con CI en verde.
