# Sprint 9 — Onboarding nuevo e Inicio más limpio

**Versión:** 0.1 · **Fecha:** 2026-12-10
**Estado:** Aprobado por el propietario el 2026-12-10 (D1 a D6 tal como se proponen).

Base: plan técnico y visual del 2026-12-10 (tareas T17 a T21), decisiones
D3 y D4 del Sprint 7 y la regla RN-002b ya aprobada.

## 1. Objetivo

Un primer uso más corto, con Eco y Saurio presentándose juntos, el ingreso
mensual como dato obligatorio, y un Inicio que se entienda de un vistazo,
con Saurio hablando según tus datos reales.

## 2. Alcance

**Incluye:**

- Bienvenida con los textos nuevos de Eco y Saurio (D4 del Sprint 7) y la
  escena de los dos juntos.
- Onboarding en 3 pasos en lugar de 10: ingreso mensual, gastos habituales y
  resumen con escena final (T18).
- Ingreso mensual estimado obligatorio, con 0 permitido y desglose opcional
  (RN-002b, T17).
- Inicio reordenado: dinero disponible primero, pagos pendientes próximos en
  forma simple y el resto en «Ver más» (T19).
- Saurio en Inicio con un mensaje según tus datos: pagos atrasados o
  próximos, datos que faltan o «vas bien» (T20).
- Celebración al cumplir una meta y estados vacíos con personajes en Metas,
  Presupuestos y Movimientos (T21).
- Si decides cambiar las frases de error de Eco (pregunta del Sprint 8), se
  hace aquí.

**No incluye** (Sprint 10): consejos de Saurio que comparan meses o calculan
ahorro posible (esperan RN-013 y RN-014).

## 3. Historias

- **US-33 Empezar rápido.** Como usuario nuevo, quiero un primer uso corto
  que me pida solo lo importante.
- **US-34 Mi ingreso del mes.** Como usuario, quiero anotar cuánto me llega
  al mes, en un total o por partes, para que la app estime mejor.
- **US-35 Entender Inicio de un vistazo.** Como usuario, quiero ver primero
  cuánto tengo disponible y qué debo pagar pronto.
- **US-36 Saurio me avisa.** Como usuario, quiero que Saurio me diga qué
  necesita atención según mis datos.

## 4. Decisiones propuestas

| # | Propuesta | Alternativa |
| --- | --- | --- |
| D1 | Ingreso mensual: un campo total; «Desglosar» agrega filas (nombre y monto) y el total pasa a ser la suma, no editable. Cada parte se guarda como un ingreso esperado mensual; sin desglose, uno solo llamado «Ingreso mensual». Con 0 no se crea nada y queda anotado que respondiste | Guardar el total aparte de las partes |
| D2 | Día en que llega el ingreso: uno para todo, por defecto el 30 (el último día en meses cortos, como ya hace la app) | Un día por cada parte |
| D3 | Gastos habituales en una sola pantalla: marcas con fichas las categorías que aplican y escribes el monto y el día de cada una (por defecto el 5) | Seguir con un paso por categoría |
| D4 | Inicio: disponible, luego hasta 3 pagos próximos o atrasados con «Ya lo pagué», luego el resumen del mes. Categorías, presupuestos y metas van en «Ver más», plegado | Dejar todo a la vista con otro orden |
| D5 | Mensaje de Saurio en Inicio, en este orden de prioridad: hay pagos atrasados; vence algo en 3 días o menos; faltan datos (sin cuentas, sin ingreso mensual o sin movimientos este mes); «vas bien» (nada atrasado y ningún presupuesto excedido). Un solo mensaje a la vez | Mostrar varios mensajes |
| D6 | Meta cumplida: escena de Eco feliz y Saurio celebrando, una vez por meta, que se cierra con un toque | Solo un aviso breve |

## 5. Criterios de aceptación

- **CA9.1** La bienvenida muestra a Eco y Saurio juntos con los textos
  nuevos (D4 del Sprint 7).
- **CA9.2** El onboarding tiene 3 pasos y no termina sin responder el
  ingreso mensual; 0 se acepta.
- **CA9.3** Con desglose, el total mostrado es la suma de las partes y cada
  parte queda como ingreso esperado mensual; no hay doble conteo.
- **CA9.4** Los gastos habituales elegidos quedan como pagos pendientes con
  su monto y día.
- **CA9.5** El resumen final muestra a Eco y Saurio juntos.
- **CA9.6** Se puede omitir el onboarding desde la bienvenida y retomarlo
  desde Pagos pendientes, como hoy.
- **CA9.7** Inicio muestra primero el disponible y luego hasta 3 pagos
  próximos o atrasados con «Ya lo pagué».
- **CA9.8** Categorías, presupuestos y metas quedan en «Ver más».
- **CA9.9** Saurio muestra un solo mensaje según D5, y cambia cuando cambian
  los datos.
- **CA9.10** Ningún mensaje de Saurio inventa montos: los que muestra vienen
  de `finance_core`.
- **CA9.11** Al llegar al objetivo de una meta aparece la celebración una
  sola vez.
- **CA9.12** Metas, Presupuestos y Movimientos vacíos muestran un personaje
  con una frase.

## 6. Tareas técnicas

| Tarea | Dónde |
| --- | --- |
| `MonthlyIncomePlan`: total como suma de partes, validación (partes > 0, nombres de 1 a 40, sin repetir) y conversión a ingresos esperados | `finance_core/commitments` |
| `HomeAlert`: elige el mensaje de Saurio según D5 | `finance_core/dashboard` |
| Pantallas nuevas del onboarding y del ingreso mensual | `features/onboarding/` |
| Escena de bienvenida y final con `CompanionScene` | `features/welcome/`, `features/onboarding/` |
| Inicio reordenado con «Ver más» y tarjeta de Saurio | `features/dashboard/` |
| Celebración de meta (una vez, guardada en metadatos) | `features/goals/` |
| Estados vacíos con personajes | Metas, Presupuestos, Movimientos |
| Frases nuevas en el catálogo y en `CHARACTER_VOICE.md` | `companions/` |

Sin tablas nuevas: el ingreso respondido y las metas celebradas se guardan
en `metadata`. schemaVersion sigue en 6.

## 7. Pruebas

| Nivel | Qué cubre |
| --- | --- |
| Unitarias | Suma de partes sin doble conteo, validación, ingreso 0, prioridad de mensajes de Saurio |
| Widgets | Onboarding de 3 pasos, desglose, gastos habituales, Inicio con «Ver más», mensaje de Saurio, celebración una vez, estados vacíos |
| Integración Android | Recorrido de primer uso actualizado |

## 8. Definición de terminado

Criterios cubiertos por pruebas en CI, validación en Android, documentación
al día (`BUSINESS_RULES` RN-002b, `CHARACTER_VOICE`, `UX_UI_GUIDELINES`) y PR
a `develop` con CI en verde. Antes de empezar conviene integrar el PR 17
(Sprint 8).
