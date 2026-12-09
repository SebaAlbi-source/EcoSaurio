# Sprint 0 — Informe

**Fecha:** 2026-12-08 · **Objetivo:** análisis, arquitectura, repositorio y
esqueleto técnico con pruebas, sin funcionalidades del producto.

## Qué se realizó

1. Análisis de la documentación y referencias (documento "Ecosaurio — Análisis
   y propuesta de arquitectura").
2. Arquitectura aprobada con 4 decisiones (ver `CLAUDE.md`).
3. Repositorio con `main` y `develop`, estructura, documentación y CLAUDE.md.
4. Entorno: Flutter 3.50.2 fijado, workspace de Dart, análisis estricto,
   integración continua en GitHub Actions.
5. Esqueleto: app Flutter (tema, rutas, pantalla temporal), paquete
   `finance_core` (`Money`, `Currency`, `MovementOrigin`), base local cifrada
   con su almacén de claves.
6. Backlog del MVP 1 y propuesta del Sprint 1.

## Funcionalidades del producto implementadas

Ninguna, como se acordó.

## Pruebas ejecutadas (2026-12-08, Linux)

| Conjunto | Resultado |
| --- | --- |
| `packages/finance_core`: `dart test` | 9 de 9 OK |
| `app`: `flutter test` | 12 de 12 OK (formato CLP, cifrado, claves, arranque) |
| `flutter analyze --fatal-infos` y `dart analyze --fatal-infos` | Sin problemas |
| `tool/check_boundaries.sh` | OK |
| `sha256sum -c assets/ORIGINALS.sha256` | OK |

## Errores encontrados

- `sqlcipher_flutter_libs` ya no es la vía recomendada por Drift; se usó
  sqlite3mc en modo SQLCipher 4 (ADR 0004).
- Flutter 3.50 separa Material en `material_ui`; `flutter_localizations` choca
  con sus delegados y se quitó.

## Decisiones pendientes

- Validar el cifrado en Android (se puede hacer en el PC del propietario) y en
  iOS (requiere Mac).
- Excluir o no la base del respaldo de iCloud.
- Las del backlog para cada sprint.

## Siguientes pasos

Revisión y aprobación del [Sprint 1](../sprint-01/PLAN.md).
