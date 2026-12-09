# 0003 — Dinero como entero

**Estado:** Aprobada (2026-12-08)

## Contexto
`double` produce errores de redondeo (0,1 + 0,2 ≠ 0,3). RN-001 lo prohíbe.

## Decisión
- `Money` guarda un `int` en la unidad mínima de la moneda más su `Currency`.
- CLP no tiene decimales: `$1.250.000` se guarda como `1250000`.
- En SQLite, columnas `INTEGER` (64 bits). Nunca `REAL`.
- Operar montos de monedas distintas lanza un error.
- Formatear para mostrar es presentación (`MoneyFormat` en la app).

## Consecuencias
- Sumas y restas siempre exactas. El límite de 64 bits (≈ 9,2 × 10^18) está
  lejos de cualquier uso real.
- Si en el futuro hay divisiones (por ejemplo, repartir un gasto), la regla de
  redondeo se define en `BUSINESS_RULES.md` antes de implementarla.
