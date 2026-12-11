# Sprint 9 — Informe: Onboarding nuevo e Inicio más limpio

**Fecha:** 2026-12-10 · **Rama:** `claude/project-thread-e72q73`

## 1. Qué se hizo

| Historia | Resultado |
| --- | --- |
| US-33 Empezar en tres pasos | Bienvenida con Eco y Saurio juntos (CA9.1). Onboarding en 3 pasos: ingreso mensual obligatorio que acepta 0, con «Desglosar» en partes y la suma a la vista (D1, D2); gastos habituales con fichas de categoría, monto y día (D3); resumen con Eco y Saurio (CA9.5). Se retoma desde Pagos pendientes (CA9.6) |
| US-34 Ver primero lo importante | Inicio: disponible, comentario de Saurio, hasta 3 pagos atrasados o próximos con «Ya lo pagué», resumen del mes y «Ver más» con categorías, presupuestos y metas (D4) |
| US-35 Que Saurio diga una cosa útil | Un solo mensaje elegido por `HomeAlert` (RN-002c): atrasados, vence pronto, datos que faltan, «vas bien» (D5). Nombres, fechas y montos salen de los datos (CA9.10) |
| US-36 Celebrar una meta | Al llegar al objetivo, Eco y Saurio celebran con `goal.done` una sola vez por meta (D6) |

Además: estados vacíos con personaje en Metas, Presupuestos y Movimientos
(CA9.12), con las frases de `CHARACTER_VOICE.md`.

## 2. Archivos principales

- Dominio: `MonthlyIncomePlan` (`commitments/monthly_income.dart`),
  `Schedule.nextMonthlyDue` y `HomeAlert` (`dashboard/home_alert.dart`) en
  `finance_core`.
- Onboarding: `app/lib/features/onboarding/` (repositorio de metadatos,
  servicio, pantallas y textos de error).
- Bienvenida: `features/welcome/presentation/welcome_page.dart`.
- Inicio: `features/dashboard/` (`homeAlertProvider`, `HomeAlertLabels`,
  «Ver más»). Reutiliza `PaymentCard` del Sprint 8.
- Metas: `GoalCelebrationRepository` y la escena en `goal_detail_page.dart`.
- Estados vacíos: `core/companions/companion_empty_state.dart`.
- Sin tablas nuevas: el ingreso respondido y las metas celebradas van en
  `metadata`; schemaVersion sigue en 6. No hizo falta un ADR nuevo.
- Documentación: `BUSINESS_RULES.md` (RN-002b implementada, RN-002c nueva),
  `CHARACTER_VOICE.md` v0.4, `UX_UI_GUIDELINES.md` (5.4),
  `USER_STORIES.md` (US-33 a US-36), BACKLOG y CLAUDE.md.

## 3. Pruebas ejecutadas

- `flutter test`: 195 en verde. Nuevas o reescritas: onboarding en 3 pasos
  con desglose y gastos habituales, ingreso 0, retomar desde Pagos
  pendientes, orden de Inicio y «Ver más», «Ya lo pagué» desde Inicio,
  mensajes de Saurio y cómo cambian, celebración una sola vez y estados
  vacíos.
- `dart test` en `finance_core`: 138 en verde (nuevas: suma de partes sin
  doble conteo, validación, ingreso 0, primer vencimiento y prioridad de
  `HomeAlert`).
- `flutter analyze --fatal-infos`, `dart format`, `check_boundaries.sh`,
  `build_runner` sin cambios y originales intactos: sin problemas.
- `integration_test/app_flow_test.dart` adaptado al onboarding nuevo;
  requiere dispositivo y no se ejecutó aquí.

## 4. Errores encontrados y resueltos

- El botón «Listo» del resumen quedaba fuera de una lista perezosa y no
  existía hasta desplazarse: ahora va fijo abajo, como «Siguiente».
- Inicio pasó de lista perezosa a columna desplazable: es corto y así todo
  lo visible existe para lectores de pantalla y pruebas.
- Los textos vacíos de Metas y Movimientos no coincidían con el catálogo
  aprobado (`empty.goals.1`, `empty.movements.1`): se usan los del catálogo.

## 5. Decisiones a revisar

- Pendiente del Sprint 8: si Eco debe usar palabras dino en `form.error`.
- Saurio en Inicio usa poses calendario, idea y destello; si prefieres
  otras, se cambian sin tocar la lógica.

## 6. Pendientes

- Validación en Android ([VALIDATION.md](VALIDATION.md)).
- Sprint 10: dinoanálisis de Saurio (requiere aprobar RN-013 y RN-014).
