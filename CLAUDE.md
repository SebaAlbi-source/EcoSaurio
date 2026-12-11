# CLAUDE.md — Instrucciones permanentes del proyecto Ecosaurio

## Contexto

Ecosaurio es una app móvil de finanzas personales para Android e iOS, para
público general, en CLP y gratuita. Eco acompaña el registro y la organización;
Saurio analiza y recomienda oportunidades de ahorro.

## Fuente de verdad

| Tema | Documento |
| --- | --- |
| Visión y alcance | `docs/PRD.md` |
| Requerimientos funcionales | `docs/FUNCTIONAL_REQUIREMENTS.md` |
| Reglas financieras | `docs/BUSINESS_RULES.md` |
| Historias de usuario | `docs/USER_STORIES.md` |
| Arquitectura | `docs/ARCHITECTURE.md` y `docs/adr/` |
| Esquema de datos | `docs/DATABASE_SCHEMA.md` |
| Seguridad y privacidad | `docs/SECURITY_PRIVACY.md` |
| Diseño | `docs/UX_UI_GUIDELINES.md` |
| Personajes | `docs/CHARACTER_GUIDELINES.md` |
| Voz y diálogos de los personajes | `docs/CHARACTER_VOICE.md` |
| Etapas | `docs/ROADMAP.md` |
| Backlog y sprints | `docs/sprints/` |

Si dos documentos se contradicen, no resolver en silencio: informar la
discrepancia y pedir decisión al propietario.

## Decisiones aprobadas (Sprint 0, 2026-12-08)

- Stack: Flutter, Drift, Riverpod, go_router y el paquete `finance_core`.
- MVP 1: app local completa, sin registro ni internet. Incluye exportación y
  eliminación de datos.
- MVP 2: cuenta y sincronización con Supabase.
- Detección automática de movimientos: fuera del MVP. Todo movimiento guarda
  su origen (`MovementOrigin`); los detectados requieren confirmación.
- Personajes: el estilo oficial en la app es **pixel art**. Las hojas de
  sprites son la referencia oficial. No usar el estilo vectorial de la captura.
- Tarjetas de crédito, cuotas, integración bancaria e IA conversacional: fuera
  del MVP.

## Reglas de desarrollo

1. La lógica financiera vive solo en `packages/finance_core` (Dart puro). La
   interfaz no calcula dinero. `tool/check_boundaries.sh` lo verifica.
2. Arquitectura modular: `app/lib/features/<módulo>/{application,data,presentation}`.
3. Nombres claros y consistentes; código en inglés, textos al usuario en español.
4. Cada decisión técnica relevante se documenta en `docs/adr/`.
5. Pruebas unitarias obligatorias; de integración cuando corresponda.
6. No duplicar lógica de negocio.
7. Evitar dependencias innecesarias: cada dependencia nueva se justifica.
8. Proteger los datos financieros (ver `docs/SECURITY_PRIVACY.md`).
9. No introducir funcionalidades no aprobadas.
10. No modificar a Eco ni a Saurio. Los originales en `assets/` no se tocan;
    `assets/ORIGINALS.sha256` lo verifica.
11. Mantener la documentación al día con cada cambio de decisión.
12. Nada está terminado sin pruebas ejecutadas y revisadas.
13. Dinero siempre con `Money` (enteros). Nunca `double` ni `float`.
14. No implementar la fórmula de dinero disponible hasta que esté documentada
    en `BUSINESS_RULES.md` y aprobada.
15. Ningún conflicto de sincronización puede perder información financiera en
    silencio.

## Forma de trabajo

- Sprints con objetivo, historias, tareas técnicas, criterios de aceptación,
  pruebas, resultado esperado y documentación actualizada.
- Pedir aprobación antes de empezar cada sprint o etapa funcional.
- Una tarea por vez cuando sea posible. Antes de cambios grandes, explicar
  alcance y archivos afectados.
- Ramas: `main` (estable), `develop` (integración), `feature/<historia>` desde
  `develop`. Todo entra por PR con la integración continua en verde.
- Al cerrar cada etapa, informe con: qué se hizo, archivos, funcionalidades,
  pruebas ejecutadas, errores, decisiones pendientes y siguientes pasos.

## Comandos

```bash
flutter pub get                                  # desde la raíz (workspace)
(cd packages/finance_core && dart test)          # dominio
(cd app && flutter test)                         # app
(cd app && dart run build_runner build)          # código generado de Drift
./tool/check_boundaries.sh                       # límites de arquitectura
(cd assets && sha256sum -c ORIGINALS.sha256)     # originales intactos
```

Flutter fijado en `.fvmrc` (3.50.2).

## Seguridad

- Sin secretos en el repositorio. `.env` nunca se versiona; `.env.example`
  solo con nombres y valores ficticios.
- Base local cifrada; clave solo en Keychain/Keystore.
- Respetar permisos y privacidad de Android e iOS, y la Ley 21.719.

## Estado actual

Sprints 0 a 11 integrados en `develop` y `main`: el alcance funcional del
MVP 1 está construido y los Sprints 8 a 11 se validaron en Android el
2026-12-11. Para la fase de prueba se agregó «Enviar comentarios» en Ajustes
(US-39, ADR 0012) y se publicó la versión 0.1.1 en GitHub Releases. Faltan
las pruebas en iOS. No empezar otra etapa sin aprobación.
