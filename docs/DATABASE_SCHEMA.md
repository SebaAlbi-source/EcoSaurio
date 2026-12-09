# ECOSAURIO — Esquema de datos

**Código:** ECO-DOC-009 · **Versión:** 0.1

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

## 2. Tablas actuales (schemaVersion 1)

| Tabla | Columnas | Uso |
| --- | --- | --- |
| `app_metadata` | `key TEXT PK`, `value TEXT` | Datos técnicos de la app. Sin datos financieros |

## 3. Entidades previstas para el MVP 1

Borrador. Cada tabla se define y aprueba en el sprint que la usa.

| Entidad | Sprint previsto | Notas |
| --- | --- | --- |
| `accounts` | 1 | `name`, `type` (`checking`, `demand`, `savings`, `cash`, `other`), `currency` (`CLP`), `initial_balance` INTEGER, `status` (`active`, `inactive`) + columnas de sincronización. Sin columna de saldo actual: se calcula |
| `categories` | 2 | lista base + propias del usuario; grupo y tipo (ingreso/gasto) |
| `movements` | 2 | ingreso o gasto confirmado; cuenta, categoría, monto, fecha, origen |
| `transfers` | 2 | une dos movimientos (salida y entrada) creados en una sola transacción |
| `commitments` | 3 | compromiso o ingreso esperado; frecuencia, vencimiento, cuenta prevista |
| `commitment_occurrences` | 3 | cada vencimiento; se enlaza al movimiento que lo paga |
| `budgets` | 5 | categoría, período, límite |
| `goals` | 5 | nombre, monto objetivo, fecha, cuenta opcional |
| `change_log` | 2 | historial de cambios relevantes (trazabilidad) |
