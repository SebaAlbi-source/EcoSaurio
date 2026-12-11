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

Ejecutadas el 2026-12-09 en el PC del propietario, emulador Pixel_7
(Android 14), Flutter 3.50.2, solo por terminal y adb.

| Prueba | Estado |
| --- | --- |
| Dominio y app (126 + 121) en Windows | Aprobada (commit `fe29b0a`; después solo cambiaron el tema y `app_flow_test`, y la app volvió a pasar completa en local y en CI) |
| `integration_test/encryption_test.dart` (4) | Aprobada |
| `integration_test/app_flow_test.dart` | Aprobada 3 veces seguidas en `f9fb77f`, después de los ajustes de la sección 4 |
| Actualización sobre datos del Sprint 4 (v4 → v5) | Aprobada: abre en Inicio, datos iguales, tarjetas nuevas vacías |
| Revisión manual, 14 puntos | 13 aprobados, incluido el modo avión. El punto 4 (noviembre conserva su límite) no se puede probar a mano en el primer mes de uso, porque un presupuesto nuevo parte en el mes en curso; lo cubre la prueba de pantalla CA20.3 |

### 3.3 iOS

Pendiente (sin entorno macOS).

## 4. Errores encontrados

- El selector de categoría fallaba al volver a abrir un presupuesto, porque
  su propia categoría ya figuraba como ocupada. Ahora se conserva.
- Con montos largos, las filas de presupuestos y metas se desbordaban. Ahora
  usan dos líneas.
- Revisión en Android, corregido después:
  - Los botones de texto y con borde usaban turquesa como color de letra y se
    leían con poco contraste sobre el fondo claro (por ejemplo "Ver todo",
    "Retirar"). Ahora el tema les da texto oscuro; el turquesa queda como
    fondo de la acción principal y como borde.
  - "Eliminar meta" y "Eliminar presupuesto" ahora se ven en rojo.
  - `app_flow_test` dependía del dispositivo: el teclado en pantalla tapaba
    botones del onboarding, `pageBack()` no reconocía el botón Atrás de la
    app y la vuelta a Inicio no consideraba el historial de la pestaña. Ahora
    cierra el teclado y espera, usa el Atrás del sistema y vuelve solo
    mientras haya una pantalla encima de Inicio.
- Anotado, sin cambio: retirar de una meta no ofrece mover dinero de vuelta
  (D4 solo lo contempla al aportar), y tocar la pestaña activa no vuelve a
  su raíz (cada pestaña guarda su historial).

## 5. Decisiones pendientes

- Ninguna nueva. Siguen abiertas las del backlog para el Sprint 6 (formato de
  exportación, textos de privacidad, "dinero para gustos").

## 6. Siguientes pasos

1. Validación en Android cuando el propietario lo indique.
2. Revisión y merge de los PR pendientes.
3. Plan del Sprint 6 (Eco, Saurio y privacidad) para aprobación.
