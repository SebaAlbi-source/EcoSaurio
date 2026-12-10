# Sprint 8 — Informe: Formularios guiados y Pagos pendientes con estado

**Fecha:** 2026-12-10 · **Rama:** `claude/project-thread-e72q73`

## 1. Qué se hizo

| Historia | Resultado |
| --- | --- |
| US-29 Registrar más rápido | Categoría, cuenta y tipo de cuenta con fichas. Categorías: las 6 más usadas y «Más» con todas (D1). Fecha con «Hoy», «Ayer» y «Otra fecha». Nota o descripción plegada. Guardar fijo abajo en todos los formularios con pantalla propia |
| US-30 Saber que se guardó | Aviso de 3 segundos con Eco feliz y una frase dino al guardar movimientos, transferencias, cuentas, pagos pendientes, pagos, presupuestos, metas y aportes (D2) |
| US-31 Ver qué pagos vienen | Tarjetas con estado: Atrasado, Vence hoy, Vence mañana, Vence en N días, Pagado (D3). Botón «Ya lo pagué» / «Ya llegó» que abre la confirmación con el monto puesto (D4). Los resueltos del mes quedan en «Ya resueltos» |
| US-32 Entender un error | Al guardar con errores, la pantalla salta al primer campo con error y Eco pasa a la pose de duda con una frase tranquila. Ayuda «?» en monto, cuenta, categoría y saldo inicial (D5) |

Además: pantalla de primera cuenta con Eco señalando «Crear mi primera
cuenta», y corrección del aviso de Drift de dos bases abiertas a la vez al
borrar todos los datos (visto en la validación del Sprint 7).

## 2. Archivos principales

- Componentes: `app/lib/core/widgets/forms/`.
- Confirmación: `app/lib/features/companions/presentation/save_confirmation.dart`.
- Diálogos: situaciones `form.saved` y `form.error` y ayudas por campo en
  `dialogue_catalog.dart`.
- Estados de pago: `DueStatus` en `packages/finance_core/lib/src/commitments/commitment_agenda.dart`.
- Tarjetas: `PaymentCard` en `commitments_page.dart`.
- Base: `core/persistence/database_provider.dart` espera el cierre de la base
  anterior.
- Documentación: `CHARACTER_VOICE.md` v0.3, `BUSINESS_RULES.md` (RN-003),
  `UX_UI_GUIDELINES.md` (5.3), `USER_STORIES.md`, ADR 0011.

## 3. Pruebas ejecutadas

- `flutter test`: 191 en verde (nuevas: formulario guiado, tarjetas de pago,
  «Ya lo pagué», primera cuenta, una sola base abierta).
- `dart test` en `finance_core`: 130 en verde (nuevas: estados de pago).
- `flutter analyze --fatal-infos`, `dart format`, `check_boundaries.sh`: sin
  problemas.
- `integration_test/app_flow_test.dart` adaptado a las fichas; requiere
  dispositivo y no se ejecutó aquí.

## 4. Errores encontrados y resueltos

- Con `ListView`, los campos fuera de la pantalla no existían: no se validaban
  ni se podía saltar a ellos. Los formularios pasan a una columna desplazable.
- El aviso de «guardado» tapaba el botón Guardar del siguiente formulario:
  ahora se quita al abrir otro formulario.
- El aviso de Drift venía de abrir la base nueva antes de que terminara de
  cerrarse la anterior.

## 5. Decisiones a revisar

- **Discrepancia con `CHARACTER_VOICE.md`:** la versión 0.2 decía que la
  frase de Eco era fija mientras el formulario está abierto (R-09) y que los
  errores de validación no llevan personaje. El plan aprobado del Sprint 8
  (T16) pide que Eco reaccione a los errores. Se aplicó el plan y se subió el
  documento a la versión 0.3; el mensaje bajo cada campo sigue siendo normal,
  sin humor. Si prefieres que Eco no use palabras dino en los errores, se
  cambian las 6 frases de `form.error`.

## 6. Pendientes

- Validación en Android ([VALIDATION.md](VALIDATION.md)).
- Sprint 9: onboarding nuevo con ingreso mensual (RN-002b) e Inicio más
  limpio con Saurio.
