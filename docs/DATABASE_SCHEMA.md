# ECOSAURIO — Esquema de datos

**Código:** ECO-DOC-009 · **Versión:** 0.4

## 1. Convenciones

- Motor: SQLite cifrada vía Drift ([ADR 0004](adr/0004-cifrado-base-local.md)).
- Montos: `INTEGER` en unidad mínima + columna `currency` (`CLP`). Nunca `REAL`.
- Fechas de negocio: `TEXT` `YYYY-MM-DD` (fecha local, sin hora).
- Marcas técnicas: `INTEGER` en milisegundos UTC.
- Toda tabla de negocio lleva, por la sincronización del MVP 2
  ([ADR 0005](adr/0005-sincronizacion.md)):
  `id TEXT` (UUID v7), `created_at`, `updated_at`, `version INTEGER`,
  `deleted_at` (borrado lógico).
- Movimientos: columna `origin` (`manual`, `recurrence`, `detected`) y
  `status` (`confirmed`, `candidate`).
- Cada cambio de esquema sube `schemaVersion` y trae una migración con prueba.

## 2. Tablas actuales (schemaVersion 6)

| Tabla | Columnas | Uso |
| --- | --- | --- |
| `app_metadata` | `key TEXT PK`, `value TEXT` | Datos técnicos de la app, como `welcome_seen`. Sin datos financieros |
| `companion_history` | `situation TEXT PK`, `remaining TEXT` (ids de frases separados por comas), `last_line TEXT` (nulo), `updated_at` | Bolsa de frases de Eco por situación, para no repetir (Sprint 7). Solo ids de frases, sin datos financieros. No se exporta |
| `categories` | `id TEXT PK`, `name`, `kind` (`income`, `expense`), `is_base`, `archived` + columnas de sincronización | Lista base con ids fijos (`base-in-*`, `base-ex-*`) y categorías propias (Sprint 2) |
| `transfers` | `id TEXT PK` + columnas de sincronización | Une los dos lados de una transferencia (Sprint 2) |
| `movements` | `id TEXT PK`, `kind` (`income`, `expense`, `transferOut`, `transferIn`), `amount INTEGER CHECK > 0`, `currency`, `date TEXT YYYY-MM-DD`, `account_id → accounts`, `category_id → categories` (nulo en transferencias), `description`, `transfer_id → transfers`, `origin`, `status` + columnas de sincronización | Ingresos, gastos y lados de transferencias (Sprint 2). Borrado lógico con `deleted_at` |
| `commitments` | `id TEXT PK`, `kind` (`income`, `expense`), `name`, `category_id → categories`, `estimated_amount INTEGER CHECK > 0`, `currency`, `frequency`, `interval_count`, `interval_unit` (`day`, `week`, `month`), `first_due TEXT`, `account_id → accounts` (nulo), `status` (`active`, `paused`, `ended`), `active_from TEXT` + columnas de sincronización | Compromisos e ingresos esperados (Sprint 3); en la app se llaman «pagos pendientes» desde el Sprint 7. No afectan saldos. Los vencimientos se calculan en `finance_core` |
| `commitment_resolutions` | `id TEXT PK`, `commitment_id → commitments`, `due_date TEXT`, `status` (`paid`, `skipped`), `movement_id → movements` (nulo si se omitió; único) + columnas de sincronización. Único por (`commitment_id`, `due_date`) | Vencimientos resueltos (Sprint 3). Un pago cuyo movimiento se eliminó deja de contar y el vencimiento vuelve a pendiente o atrasado |
| `budgets` | `id TEXT PK`, `category_id → categories` + columnas de sincronización | Presupuestos por categoría de gasto (Sprint 5). Uno por categoría entre los no eliminados; lo valida `BudgetRules` en `finance_core`. Borrado lógico |
| `budget_limits` | `id TEXT PK`, `budget_id → budgets`, `from_month TEXT YYYY-MM`, `amount INTEGER CHECK > 0`, `currency` + columnas de sincronización. Único por (`budget_id`, `from_month`) | Límite vigente desde un mes (Sprint 5). Cambiar el límite agrega o actualiza la fila del mes en curso; los meses anteriores conservan el suyo |
| `goals` | `id TEXT PK`, `name`, `target_amount INTEGER CHECK > 0`, `currency`, `target_date TEXT` (nulo), `account_id → accounts` (nulo), `status` (`active`, `completed`) + columnas de sincronización | Metas de ahorro (Sprint 5). Borrado lógico; sus transferencias no se borran |
| `goal_contributions` | `id TEXT PK`, `goal_id → goals`, `amount INTEGER CHECK <> 0` (negativo = retiro), `currency`, `date TEXT`, `note` (nulo), `transfer_id → transfers` (nulo) + columnas de sincronización | Aportes y retiros (Sprint 5). No son movimientos. Si se movió dinero, la transferencia se guarda en la misma transacción; un aporte cuya transferencia se eliminó deja de contar |
| `change_log` | `id INTEGER PK`, `entity`, `entity_id`, `action` (`create`, `update`, `delete`), `before` y `after` (JSON), `at` | Historial de cambios de movimientos, compromisos, vencimientos resueltos, presupuestos, metas y aportes (Sprints 2, 3 y 5). Sin interfaz por ahora |
| `accounts` | `id TEXT PK` (UUID v7), `name TEXT`, `type TEXT` (`checking`, `demand`, `savings`, `cash`, `other`), `currency TEXT` (`CLP`), `initial_balance INTEGER` (puede ser negativo), `status TEXT` (`active`, `inactive`), `created_at`, `updated_at`, `version INTEGER` (parte en 1, sube en cada edición), `deleted_at` (nulo; sin uso en el Sprint 1) | Cuentas del usuario (Sprint 1). Sin columna de saldo actual: se calcula en `finance_core` |

### Historial de versiones

| Versión | Sprint | Cambio | Prueba |
| --- | --- | --- | --- |
| 1 | 0 | `app_metadata` | `encrypted_database_test.dart` |
| 3 | 2 | crea `categories` (con lista base), `transfers`, `movements` y `change_log` | `migration_test.dart`: base v2 cifrada con cuentas → v3; conserva datos, lista base presente, sigue cifrada |
| 2 | 1 | crea `accounts` | `migration_test.dart`: abre una base v1 cifrada con registros, migra a v2, conserva los datos y sigue cifrada |
| 4 | 3 | crea `commitments` y `commitment_resolutions` | `migration_test.dart`: base v3 cifrada con cuentas y movimientos → v4; conserva datos, tablas nuevas vacías, sigue cifrada |
| 5 | 5 | crea `budgets`, `budget_limits`, `goals` y `goal_contributions` | `migration_test.dart`: base v4 cifrada con cuentas, movimientos y compromisos → v5; conserva datos, tablas nuevas vacías, sigue cifrada |
| 6 | 7 | crea `companion_history` | `migration_test.dart`: base v5 cifrada con compromisos y una meta → v6; conserva datos, el historial de Eco funciona, sigue cifrada |

## 3. Entidades previstas para el MVP 1

Borrador. Cada tabla se define y aprueba en el sprint que la usa.

| Entidad | Sprint previsto | Notas |
| --- | --- | --- |
| `accounts` | 1 | Implementada; ver sección 2 |
| `categories` | 2 | Implementada; ver sección 2 |
| `movements` | 2 | Implementada; ver sección 2 |
| `transfers` | 2 | Implementada; ver sección 2 |
| `commitments` | 3 | Implementada; ver sección 2 |
| `commitment_resolutions` | 3 | Implementada; ver sección 2. Reemplaza a `commitment_occurrences`: solo se guardan los vencimientos resueltos |
| `budgets` | 5 | Implementada con `budget_limits`; ver sección 2 |
| `goals` | 5 | Implementada con `goal_contributions`; ver sección 2 |
| `change_log` | 2 | Implementada; ver sección 2 |
