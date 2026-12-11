# Sprint 10 — Informe: Dinoanálisis de Saurio

**Fecha:** 2026-12-10 · **Rama:** `claude/project-thread-e72q73`

## 1. Qué se hizo

| Historia | Resultado |
| --- | --- |
| US-23 Saurio explica el mes | Pantalla «Dinoanálisis» con la categoría de mayor gasto y su parte del total (CA10.1) y hasta 3 cambios respecto del mes anterior que cumplen 10 % y $5.000 (CA10.3). El mes en curso se compara hasta el mismo día (CA10.2). Sin historia suficiente, Saurio lo dice y no compara (CA10.4). Cada hallazgo lleva «Dato» o «Estimado» |
| US-37 Ver una idea de ahorro | 10 % de la categoría variable con más gasto el mes pasado, redondeado a $100, como idea y rotulada «Estimado» (CA10.5) |

Entradas: «Ver dinoanálisis» bajo Saurio en Inicio y una tarjeta en «Ver
más» (CA10.7). Tocar un cambio abre Movimientos filtrado por esa categoría y
período. Todos los montos vienen de `finance_core` (CA10.6) y cada hallazgo
se lee como un solo texto (CA10.8).

## 2. Archivos principales

- Dominio: `packages/finance_core/lib/src/analysis/month_analysis.dart`
  (`Period`, `CategoryChange`, `SavingIdea`, `MonthComparison`,
  `MonthAnalysis`).
- App: `app/lib/features/analysis/` (proveedor, pantalla y frases) y ruta
  `/home/analysis`; botones en `dashboard_page.dart`.
- Documentación: `BUSINESS_RULES.md` (RN-013, RN-014),
  `CHARACTER_VOICE.md` v0.5, `UX_UI_GUIDELINES.md` (5.5),
  `USER_STORIES.md` (US-37), BACKLOG y CLAUDE.md. Sin tablas nuevas ni ADR.

## 3. Pruebas ejecutadas

- `dart test` en `finance_core`: 152 en verde (nuevas: períodos del mes en
  curso y cerrado, mes anterior más corto, umbrales, categoría nueva, solo
  3, transferencias y candidatos excluidos, historia mínima, idea de ahorro
  con categoría fija y pausada, análisis completo).
- `flutter test`: 198 en verde (nuevas: sin historia, hallazgos con sus
  montos, detalle filtrado en Movimientos, entrada desde «Ver más»).
- `flutter analyze --fatal-infos`, `dart format`, `check_boundaries.sh` y
  originales intactos: sin problemas.

## 4. Errores encontrados y resueltos

- En Movimientos, con las dos fechas del filtro puestas, la fila de botones
  se salía de la pantalla. Ahora se reparte en varias filas.

## 5. Decisiones a revisar

- Pendiente del Sprint 8: si Eco debe usar palabras dino en `form.error`.
- Dinolujos siguen desactivados (D5); necesitan su propia regla.

## 6. Pendientes

- Validación en Android ([VALIDATION.md](VALIDATION.md)).
