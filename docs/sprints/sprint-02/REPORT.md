# Sprint 2 — Informe: Movimientos y transferencias

**Fecha:** 2026-12-09 · **Rama:** `feature/sprint-02`

## 1. Qué se hizo

| Historia | Resultado |
| --- | --- |
| US-06 Transferir | Dos lados con el mismo monto y fecha, guardados en una sola transacción. No cuentan como ingreso ni gasto. Editar o eliminar afecta a ambos |
| US-07 Ingreso | Monto > 0, fecha (sin futuras), cuenta activa, categoría de ingreso, descripción opcional. Origen `manual`, estado `confirmed` |
| US-08 Gasto | Igual, con categoría de gasto |
| US-09 Historial | Más recientes primero; búsqueda sin mayúsculas ni tildes; filtros combinables por tipo, cuenta, categoría y fechas; totales del resultado sin transferencias |
| US-10 Editar y eliminar | El saldo se recalcula. Eliminación lógica con confirmación. Cada alta, edición y eliminación queda en `change_log` |
| US-11 Categorías | Lista base de RF-004 y RF-002 con ids fijos; categorías propias con nombre único por tipo; renombrar y archivar |
| RN-004 | Fórmula completa en `AccountBalances`: inicial + ingresos − gastos + transferencias recibidas − enviadas, solo confirmados |

Además: navegación inferior (Cuentas y Movimientos) y detalle de cuenta con su
saldo actual, saldo inicial e historial. La edición de la cuenta pasa a un
botón dentro del detalle.

Fuera de alcance, como se acordó: compromisos, dashboard, dinero disponible,
presupuestos, metas, mensajes de Eco y Saurio, método de pago.

## 2. Archivos principales

- Dominio: `packages/finance_core/lib/src/{movements,categories,time,text}/`,
  `accounts/account_balances.dart`.
- Persistencia: `app_database.dart` (schemaVersion 3),
  `features/movements/data/`, `features/categories/data/`.
- Aplicación y pantallas: `features/movements/`, `features/categories/`,
  `features/accounts/presentation/account_detail_page.dart`, `app/router.dart`.
- Pruebas: `finance_core/test/{movements,categories,time}/`,
  `app/test/features/movements/`, `migration_test.dart`,
  `integration_test/app_flow_test.dart`.
- Documentación: PLAN, VALIDATION, este informe, BUSINESS_RULES (RN-004,
  RN-007), DATABASE_SCHEMA, USER_STORIES, BACKLOG.

## 3. Pruebas

### 3.1 CI (GitHub Actions, Linux)

| Prueba | Estado |
| --- | --- |
| Dominio: 60 pruebas (saldo RN-004 completo, transferencias, reglas de monto, fecha, cuenta y categoría, filtros, búsqueda, totales, categorías, fechas) | Aprobada en local; CI en el PR |
| App: 62 pruebas (migración v2→v3 sobre base cifrada con cuentas, transferencia atómica con falla forzada, borrado lógico, `change_log`, servicios, 9 pruebas de pantallas de movimientos) | Aprobada en local; CI en el PR |
| Formato, análisis, límites, codegen, originales, cuadros | Aprobada en local; CI en el PR |

### 3.2 Android local ([VALIDATION.md](VALIDATION.md))

Ejecutadas el 2026-12-09 en el PC del propietario, emulador Pixel_7
(Android 14), Flutter 3.50.2, commit `5a964d7`.

| Prueba | Estado |
| --- | --- |
| Dominio y app (60 + 62) en Windows | Aprobada |
| `integration_test/encryption_test.dart` (4) | Aprobada |
| `integration_test/app_flow_test.dart` | Aprobada |
| Migración con datos reales del Sprint 1 (4 cuentas, total $940.000) | Aprobada: mismas cuentas y saldos; lista base presente |
| Revisión manual, 15 puntos | Aprobada |
| Búsqueda y categorías con tilde escrita ("Almacén", "Café") | Requiere tu validación: adb no escribe tildes; se probó "ALIMENTACION" → "Alimentación" y "Cafe"/" CAFE " |

### 3.3 iOS

Pendiente (sin entorno macOS).

## 4. Errores encontrados

- La lista base salía en orden alfabético porque todas tenían el mismo
  `created_at`. Ahora se insertan con `created_at` correlativo.
- Las pruebas de edición de cuentas del Sprint 1 se ajustaron: tocar una
  cuenta abre su detalle y la edición está en un botón.

- El campo de búsqueda no tenía etiqueta para el lector de pantalla (hallado
  en la revisión manual). Ahora tiene la etiqueta "Buscar".

## 5. Decisiones pendientes

- Mostrar el historial de cambios en la interfaz (hoy solo se guarda).
- Papelera para recuperar movimientos eliminados (hoy no hay).

## 6. Siguientes pasos

1. Revisar el PR y validar en Android.
2. Aprobar el plan del Sprint 3 (onboarding financiero y compromisos).
