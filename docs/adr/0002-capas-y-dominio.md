# 0002 — Capas y dominio en `finance_core`

**Estado:** Aprobada (2026-12-08)

## Contexto
Regla 1 del proyecto: no mezclar lógica financiera con componentes visuales.
Con disciplina sola, esa regla se rompe con el tiempo.

## Decisión
- Las reglas y cálculos financieros viven en `packages/finance_core`, un
  paquete Dart puro sin dependencia de Flutter, Drift ni Riverpod.
- La app se organiza por módulo (`features/<módulo>`) con capas
  `presentation`, `application` y `data`.
- `tool/check_boundaries.sh`, ejecutado en CI, falla si el dominio importa
  dependencias de interfaz o persistencia, o si usa `double`.

## Consecuencias
- Las reglas se prueban en milisegundos, sin emulador.
- El mismo dominio podrá usarse en el backend del MVP 2 si hiciera falta.
- Más archivos que una app plana; se acepta por mantenibilidad.
