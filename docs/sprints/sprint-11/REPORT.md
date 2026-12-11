# Sprint 11 — Informe: Dinolujos y cierre del MVP 1

**Fecha:** 2026-12-11 · **Rama:** `claude/project-thread-e72q73`

## 1. Qué se hizo

| Historia | Resultado |
| --- | --- |
| US-38 Saber cuánto puedo darme un gusto | Tarjeta «Dinolujos» en el dinoanálisis del mes en curso con la frase de Saurio (`treat.available.*`) rotulada «Estimado» y «¿Cómo se calculó?»: disponible, metas, presupuestos y resultado (CA11.1, CA11.4). Los pagos pendientes de una categoría con presupuesto no se restan dos veces (CA11.2). Sin dinolujos, `treat.none.1` y ninguna cifra negativa (CA11.3). Solo en el mes en curso y con cuentas (CA11.5). Sin tiendas, productos ni marcas (CA11.6) |
| Cierre del MVP 1 | Recorrido de integración actualizado: «Ver más» en Inicio, dinoanálisis y dinolujos (CA11.7). ROADMAP con el estado del MVP 1 y una sola lista de validación para los Sprints 8 a 11 |

D6: las frases de error de Eco (`form.error`) se mantienen como están.

## 2. Archivos principales

- Dominio: `packages/finance_core/lib/src/analysis/treat_money.dart`.
- App: `features/analysis/` (proveedor, tarjeta y frases).
- Integración: `app/integration_test/app_flow_test.dart`.
- Documentación: `BUSINESS_RULES.md` (RN-015), `CHARACTER_VOICE.md` v0.6,
  `UX_UI_GUIDELINES.md` (5.6), `USER_STORIES.md` (US-38), ROADMAP, BACKLOG
  y CLAUDE.md. Sin tablas nuevas ni ADR.

## 3. Pruebas ejecutadas

- `dart test` en `finance_core`: 157 en verde (nuevas: CA11.1 a CA11.3,
  presupuesto excedido, sin metas ni presupuestos).
- `flutter test`: 201 en verde (nuevas: dinolujos con desglose, sin
  dinolujos, mes cerrado).
- `flutter analyze --fatal-infos`, `dart format`, `check_boundaries.sh` y
  originales intactos: sin problemas.
- El recorrido de integración necesita un dispositivo: no se ejecutó aquí.

## 4. Errores encontrados y resueltos

- El recorrido de integración seguía buscando presupuestos y metas en
  Inicio sin abrir «Ver más» (cambio del Sprint 9): ahora lo abre.

## 4b. Validación en Android (2026-12-11)

- Pixel_7, Android 14, develop en 9602105: `dart test` 157, `flutter test`
  201, `encryption_test.dart` 4/4.
- `app_flow_test.dart` falló: después de guardar una cuenta, el aviso de Eco
  se mostraba en el Scaffold exterior de las pestañas y tapaba «Nueva
  cuenta». Corregido con un `ScaffoldMessenger` propio de las pestañas (PR
  21) y una prueba de widget; con eso el recorrido pasa en el emulador.
- Drift avisa en debug «created the database class AppDatabase multiple
  times» al borrar todos los datos. La conexión anterior ya está cerrada
  antes de borrar el archivo (`DataEraser`); lo que tarda más de 2 segundos
  en el dispositivo es `close()` de la instancia vieja, que espera consultas
  observadas en pausa, y por eso el contador de Drift no baja a tiempo. No
  hay dos conexiones abiertas a la vez. Queda como deuda revisar si se puede
  cerrar sin esperar esas consultas.

## 5. Decisiones a revisar

- Ninguna nueva.

## 6. Siguientes pasos

- Validación única en Android ([VALIDATION.md](VALIDATION.md)).
- Pruebas en iOS cuando haya macOS y Xcode.
- Deuda abierta del BACKLOG antes de publicar (revisión legal de la
  política, derechos de los personajes, contraste de la paleta).
- MVP 2 (cuenta y sincronización) requiere su propio plan.
