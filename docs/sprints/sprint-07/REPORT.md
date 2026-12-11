# Sprint 7 — Informe: Eco y Saurio cobran vida

**Fecha:** 2026-12-10 · **Rama:** `claude/project-thread-e72q73`

## 1. Qué se hizo

| Tema | Resultado |
| --- | --- |
| Poses nuevas (D5) | 7 poses dibujadas con ChatGPT a partir de las hojas oficiales y aprobadas por el propietario: Eco con libreta, señalando y saludando; Saurio con lupa, gráfico, calendario y alcancía. Quedan como originales en `assets/sprites/*/ext/` con su hash en `ORIGINALS.sha256` |
| Animaciones | `extract_frames.py` recorta las 8 filas de cada hoja y las 7 tiras nuevas: 23 animaciones, 92 cuadros en `app/assets/sprites/`, con `--check` en la integración continua |
| Componentes reutilizables | `CharacterPose`, `SpriteAnimation.pose` (bucle o una vez), `SpeechBubble` en pixel art, `CompanionHeader` y `CompanionScene` |
| Diálogos (D1) | Catálogo con 13 situaciones y al menos 6 frases por situación, todas con palabra "dino". Una bolsa por situación guardada en la base evita repetir frases hasta agotarlas y nunca repite la última |
| Eco en todos los formularios (D1) | Movimiento, transferencia, cuenta, pago pendiente, ingreso esperado, pagar, presupuesto, meta, aporte, retiro, categoría y edición. Se compacta con el teclado abierto y respeta "reducir movimiento" |
| Navegación (D6) | 4 pestañas: Inicio, Cuentas, Movimientos (Registrados y Pagos pendientes) y Metas y ahorro (Metas y Presupuestos) |
| Terminología | "Compromisos" pasa a "Pagos pendientes" en todos los textos. La política de privacidad sube de versión (10 de diciembre de 2026) |
| Campos de dinero | Puntos de miles al escribir; el saldo inicial de una cuenta empieza vacío y vacío vale 0 |

## 2. Archivos principales

- Personajes: `app/lib/core/companions/`, `app/lib/core/widgets/sprite_animation.dart`.
- Diálogos: `app/lib/features/companions/`.
- Navegación: `app/lib/app/router.dart`, `movements_hub_page.dart`, `savings_page.dart`.
- Base: tabla `companion_history`, esquema v6 con migración 5 → 6.
- Formato de dinero: `app/lib/core/formatting/money_input.dart`.
- Documentación: `CHARACTER_VOICE.md` v0.2, ADR 0010, `DATABASE_SCHEMA.md`,
  `BUSINESS_RULES.md` (RN-002b para el Sprint 9), `UX_UI_GUIDELINES.md`.

## 3. Pruebas ejecutadas

- `flutter test`: 179 pruebas en verde (nuevas: catálogo y bolsa de diálogos,
  cabecera de Eco, poses, navegación, formato de dinero y migración 5 → 6).
- `dart test` en `finance_core`: 126 en verde (sin cambios en el dominio).
- `flutter analyze --fatal-infos`, `dart format`, `check_boundaries.sh`,
  `sha256sum -c` y `extract_frames.py --check`: sin problemas.
- `integration_test/app_flow_test.dart` actualizado; requiere dispositivo y no
  se ejecutó aquí.

## 4. Errores encontrados y resueltos

- `AnimatedSize` fallaba con duración cero: con "reducir movimiento" no se usa.
- Las pestañas internas con `TabBarView` se desplazaban al hacer scroll en
  pruebas: se usan `IndexedStack`.
- En la validación en el emulador, Atrás del sistema en la pestaña Metas y
  ahorro cerraba la app (antes "Ver todo" abría una pantalla encima). Ahora
  Atrás en cualquier pestaña que no sea Inicio vuelve a Inicio; solo en
  Inicio cierra la app. Prueba nueva en `navigation_test.dart`.
- El `Scaffold` oculta el teclado a su contenido: la cabecera lee
  `View.of(context).viewInsets`.

## 5. Pendientes

- Validación en Android por el propietario.
- `eco-saludo.png` quedó como estaba, por decisión del propietario.
- Sprints 8 a 10: Saurio en Inicio, onboarding nuevo con ingreso mensual
  (RN-002b), animaciones de eventos y textos de reemplazo (D4).
