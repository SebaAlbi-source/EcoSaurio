# Sprint 4 — Dashboard y dinero disponible estimado

**Versión:** 1.0 · **Fecha:** 2026-12-09
**Estado:** Aprobado por el propietario el 2026-12-09, tal cual, con la
fórmula de dinero disponible (RN-005) y las decisiones D1 a D7.

## 1. Objetivo

Que la persona abra la app y vea en una pantalla cómo va su mes: lo que
recibió, lo que gastó, lo que le falta pagar, en qué categorías se le va el
dinero y **cuánto le queda disponible** después de cubrir sus compromisos del
mes.

## 2. Alcance

**Incluye:** US-17 Resumen del mes · US-18 Dinero disponible estimado ·
US-19 Gastos por categoría.

**No incluye:** "dinero para gustos" y consejos de Saurio (Sprint 6, D6),
presupuestos y metas (Sprint 5), reportes anuales y comparación entre
períodos (RF-008 completo, después del MVP 1 salvo que se apruebe),
notificaciones, tarjetas y cuotas.

## 3. Fórmula de dinero disponible (RN-005, aprobada)

Para el **mes en curso**, con fecha de hoy:

```
Disponible estimado =
    saldo actual de las cuentas activas                      (A)
  + ingresos esperados pendientes hasta fin de mes           (B)
  − compromisos pendientes hasta fin de mes, con atrasados   (C)
```

- **A** ya incluye todo lo real: saldo inicial + ingresos recibidos − gastos
  pagados ± transferencias (RN-004). Por eso no se suman ni restan de nuevo
  los movimientos del mes: así nada se descuenta dos veces.
- **B** son los vencimientos de ingresos esperados entre hoy y el último día
  del mes que aún no se confirman. **[D2]**
- **C** son los vencimientos de compromisos de gasto **atrasados** más los
  **pendientes** hasta fin de mes. **[D3]** Un vencimiento pagado u omitido ya
  no cuenta: si se pagó, su gasto real ya está en A.
- Se usa el **monto estimado** de cada vencimiento pendiente; al pagarlo, A
  toma el monto real.
- Todo en pesos enteros (`Money`) y calculado en `finance_core`.

**Casos límite**

| Caso | Tratamiento |
| --- | --- |
| Compromiso pagado con un monto distinto | Cuenta solo el gasto real (en A). El vencimiento ya no está en C |
| Gasto anotado a mano sin asociarlo a su compromiso | Se descontaría dos veces (en A y en C). Mitigación: si hay un movimiento candidato (D6 del Sprint 3), el dashboard muestra "¿Ya pagaste Arriendo? Asócialo" |
| Compromiso o ingreso sin cuenta prevista | Cuenta igual en B o C |
| Cuenta desactivada | No suma en A (igual que el total de cuentas) |
| Transferencia entre cuentas propias | No cambia A |
| Resultado negativo | Se muestra el número negativo con un texto neutro: "Te faltarían $X para cubrir los compromisos del mes". Sin culpas (CHARACTER_VOICE) |
| Compromiso pausado o finalizado | No cuenta |
| Ingreso esperado atrasado (no llegó) | No cuenta en B: no se cuenta con dinero que ya debió llegar y no llegó. Se ve en Compromisos como atrasado |

En pantalla se muestra el número y su desglose A, B y C, siempre con la
palabra **estimado**.

## 4. Resumen del mes (US-17)

- Período: mes calendario. Se puede navegar a meses anteriores con flechas.
  **[D4]** El dinero disponible se muestra solo en el mes en curso.
- Ingresos recibidos y gastos pagados del mes: solo movimientos confirmados,
  sin transferencias (igual que los totales del Sprint 2).
- Balance del mes = ingresos recibidos − gastos pagados.
- Compromisos pendientes del mes, aparte y como estimación.
- **[D5] Gastos fijos y variables (RF-007):** fijo = gasto enlazado a un
  compromiso; variable = el resto. Sin campo nuevo para el usuario.
- Próximos vencimientos (los 3 más cercanos) con enlace a Compromisos.

## 5. Gastos por categoría (US-19)

- Barras horizontales por categoría de gasto del mes elegido, de mayor a
  menor, con monto y porcentaje. Solo movimientos confirmados.
- Debajo, una explicación en texto: "Tu mayor gasto de diciembre fue Vivienda:
  $300.000, el 45 % de lo que gastaste". Sin consejos (Sprint 6).
- **[D7]** Las barras se dibujan con widgets de Flutter, **sin agregar
  `fl_chart`** (regla 7: evitar dependencias). ARCHITECTURE se actualiza.
- Porcentajes en enteros, calculados en `finance_core` con el método del
  resto mayor para que sumen 100.
- Saurio (cuadros ya aprobados) acompaña esta sección, sin mensajes propios.

## 6. Navegación **[D1]**

- Nueva pestaña **Inicio** como primera de la navegación inferior: Inicio,
  Cuentas, Movimientos, Compromisos.
- La app abre en Inicio (antes en Cuentas). Después del onboarding también
  se llega a Inicio.

## 7. Datos

Sin cambios en la base (schemaVersion 4). Todo se calcula desde cuentas,
movimientos, compromisos y vencimientos resueltos.

## 8. Criterios de aceptación

- **CA17.1** Con ingresos de $800.000 y gastos de $300.000 en el mes, el
  resumen muestra ingresos $800.000, gastos $300.000 y balance $500.000; las
  transferencias no cuentan.
- **CA17.2** Cambiar a un mes anterior muestra solo lo de ese mes.
- **CA17.3** Un gasto enlazado a un compromiso cuenta como fijo; los demás
  como variables.
- **CA18.1** Saldo $500.000, sueldo esperado de $900.000 el 30 sin recibir y
  arriendo de $300.000 el 5 atrasado: disponible = $1.100.000.
- **CA18.2** Al confirmar el pago del arriendo por $310.000, el disponible
  pasa a $1.090.000 (baja A, sale de C).
- **CA18.3** Asociar un gasto ya anotado no cambia A y saca el vencimiento
  de C.
- **CA18.4** Un resultado negativo se muestra con el texto neutro.
- **CA18.5** Cuentas desactivadas, compromisos pausados y vencimientos
  omitidos no cuentan.
- **CA19.1** Las barras están ordenadas de mayor a menor y los porcentajes
  suman 100.
- **CA19.2** Sin gastos en el mes se muestra un texto, no un gráfico vacío.

## 9. Pruebas

| Nivel | Qué cubre |
| --- | --- |
| Unitarias `finance_core` | Fórmula con todos los casos límite, resumen del mes, fijos y variables, porcentajes que suman 100 |
| Widgets | Inicio con y sin datos, cambio de mes, disponible negativo, barras y texto |
| Integración Android | Flujo completo hasta ver el disponible correcto en Inicio |

## 10. Decisiones

| # | Pregunta | Opción aprobada |
| --- | --- | --- |
| D1 | ¿Dónde va el dashboard? | Nueva pestaña Inicio, primera; la app abre ahí |
| D2 | ¿Se suman los ingresos esperados que aún no llegan? | Sí, los que vencen desde hoy a fin de mes, mostrados aparte en el desglose |
| D3 | ¿Se restan los compromisos atrasados? | Sí, junto con los pendientes hasta fin de mes |
| D4 | ¿Disponible en meses pasados? | No: solo en el mes en curso. Los meses pasados muestran el resumen real |
| D5 | ¿Cómo se distinguen gastos fijos y variables? | Fijo = enlazado a un compromiso; variable = el resto |
| D6 | ¿"Dinero para gustos"? | Se deja para el Sprint 6, con Saurio, porque es una recomendación |
| D7 | ¿Librería de gráficos? | No: barras simples con widgets, sin dependencia nueva |

## 11. Definición de terminado

Igual que el Sprint 3: criterios cubiertos por pruebas en CI, validación en
Android, RN-005 aprobada y escrita en BUSINESS_RULES, documentación al día
(USER_STORIES, ARCHITECTURE, REPORT, VALIDATION) y PR con CI en verde.
