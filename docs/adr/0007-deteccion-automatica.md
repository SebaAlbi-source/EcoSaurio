# 0007 — Detección automática fuera del MVP

**Estado:** Aprobada (2026-12-08)

## Contexto
iOS no permite leer notificaciones de otras apps. Android sí, con permiso
expreso. El correo (Gmail) exige una evaluación de seguridad externa anual si
los datos pasan por un servidor.

## Decisión
- Fuera del MVP 1 y del MVP 2.
- Desde el MVP 1, todo movimiento guarda su origen (`MovementOrigin`: manual,
  recurrencia, detectado).
- Un movimiento detectado es un **candidato**: no afecta saldos ni
  estadísticas hasta que el usuario lo confirma (RF-013).
- La revisión de duplicados (RN-009) se diseña con fecha, cuenta, descripción y
  origen, no solo monto.

## Consecuencias
- Agregar la detección después no requiere migrar datos.
- Fuentes futuras: notificaciones en Android, Atajos de Apple (Apple Pay) en
  iOS, y correo más adelante.
