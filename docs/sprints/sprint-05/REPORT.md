# Sprint 5 — Informe: Presupuestos y metas de ahorro

**Fecha:** 2026-12-09 · **Rama:** `feature/sprint-05`

## 1. Qué se hizo

| Historia | Resultado |
| --- | --- |
| US-20 Presupuesto por categoría | Límite mensual por categoría de gasto que se repite cada mes; un cambio rige desde el mes en curso (D1). Consumo con gastos confirmados del mes; lo pendiente en compromisos aparte (D2). Restante, porcentaje y estados "cerca del límite" desde 80 % y "excedido" sobre 100 %, solo en la app (D3). Navegación entre meses |
| US-21 Meta de ahorro | Crear, editar, aportar, retirar, cumplir, reabrir y eliminar. Lo ahorrado son aportes registrados en la meta; si tiene cuenta, el aporte puede mover el dinero con una transferencia propia (D4). Avance, falta y aporte mensual sugerido con fecha deseada |

Además: Inicio suma las tarjetas Presupuestos (las 3 más usadas) y Metas, y
una línea informativa con lo apartado para metas, sin restarlo del dinero
disponible (D5, D6). La base pasa a schemaVersion 5 con migración probada.
Se resuelve la pregunta abierta de BUSINESS_RULES sobre el dinero reservado
para metas (RN-011 y RN-012).

Fuera de alcance, como se acordó: consejos de Saurio, "dinero para gustos",
notificaciones, presupuestos de ingresos, metas compartidas e intereses.

## 2. Archivos principales

- Dominio: `packages/finance_core/lib/src/budgets/budget.dart`,
  `packages/finance_core/lib/src/goals/goal.dart`.
- Base: `core/persistence/app_database.dart` (v5),
  `core/persistence/change_log_writer.dart`.
- Aplicación y pantallas: `features/budgets/`, `features/goals/`, tarjetas
  en `features/dashboard/`, rutas en `app/router.dart`.
- Pruebas: `finance_core/test/budgets/`, `finance_core/test/goals/`,
  `app/test/features/budgets/`, `app/test/features/goals/`,
  `migration_test.dart`, `integration_test/app_flow_test.dart`.
- Documentación: PLAN, VALIDATION, este informe, BUSINESS_RULES (RN-005,
  RN-011, RN-012), DATABASE_SCHEMA (v5), USER_STORIES, BACKLOG.

## 3. Pruebas

### 3.1 Local (Linux) y CI

| Prueba | Estado |
| --- | --- |
| Dominio: 126 pruebas (26 nuevas: consumo, restante, porcentaje, estados 80 % y 100 %, límite vigente por mes, compromisos aparte, avance, aporte sugerido, reglas de aportes y retiros) | Aprobada en local; CI en el PR |
| App: 121 pruebas (28 nuevas: repositorios y servicios sobre base cifrada, migración v4 → v5, 7 de pantallas de presupuestos y 7 de metas con todos los criterios) | Aprobada en local; CI en el PR |
| Formato, análisis, límites, codegen, originales, cuadros | Aprobada en local; CI en el PR |

### 3.2 Android local ([VALIDATION.md](VALIDATION.md))

Pendiente: se ejecuta cuando el propietario lo indique. La parte nueva de
`app_flow_test.dart` aún no se ha ejecutado en un dispositivo.

### 3.3 iOS

Pendiente (sin entorno macOS).

## 4. Errores encontrados

- El selector de categoría fallaba al volver a abrir un presupuesto, porque
  su propia categoría ya figuraba como ocupada. Ahora se conserva.
- Con montos largos, las filas de presupuestos y metas se desbordaban. Ahora
  usan dos líneas.

## 5. Decisiones pendientes

- Ninguna nueva. Siguen abiertas las del backlog para el Sprint 6 (formato de
  exportación, textos de privacidad, "dinero para gustos").

## 6. Siguientes pasos

1. Validación en Android cuando el propietario lo indique.
2. Revisión y merge de los PR pendientes.
3. Plan del Sprint 6 (Eco, Saurio y privacidad) para aprobación.
