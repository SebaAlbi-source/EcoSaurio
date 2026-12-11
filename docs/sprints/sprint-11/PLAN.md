# Sprint 11 — Dinolujos y cierre del MVP 1

**Versión:** 0.1 · **Fecha:** 2026-12-11
**Estado:** Aprobado por el propietario el 2026-12-11 (RN-015 y D1 a D6 tal como se proponen).

Base: PRD (Saurio identifica «dinero que podría destinarse a gustos»),
CHARACTER_VOICE secciones 6.9 y 7 (mensajes `treat.*` desactivados), RN-005
(disponible estimado, aprobada) y D5 del Sprint 10. Con este sprint, todo el
alcance funcional del MVP 1 del ROADMAP queda construido; falta validarlo en
Android e iOS.

## 1. Objetivo

Que Saurio diga cuánto queda para gustos personales este mes, con una regla
aprobada y su cálculo a la vista, y dejar el MVP 1 listo para la validación
final.

## 2. Alcance

- Regla RN-015 (dinolujos) en `finance_core`.
- Tarjeta «Dinolujos» en el dinoanálisis del mes en curso, con «¿Cómo se
  calculó?».
- Activar `treat.available.*` y `treat.none.1`.
- Cierre del MVP 1: recorrido de integración actualizado (onboarding nuevo,
  Inicio, dinoanálisis), ROADMAP y BACKLOG al día y una lista única de
  validación en Android para los Sprints 8 a 11.

**No incluye:** recomendar compras concretas (tiendas, productos o marcas),
notificaciones, sincronización (MVP 2).

## 3. Historias

- **US-38 Saber cuánto puedo darme un gusto.** Como usuario, quiero saber
  cuánto me queda este mes para gustos sin tocar lo planeado, y cómo se
  calculó.

## 4. Decisiones propuestas

| Id | Propuesta |
| --- | --- |
| D1 | **Fórmula (RN-015):** dinolujos = disponible estimado (RN-005) − apartado en metas activas − lo que queda por gastar de los presupuestos del mes. Si da 0 o menos, no hay dinolujos. |
| D2 | **Presupuestos sin doble conteo:** por presupuesto se resta `límite − gastado − pagos pendientes de esa categoría` (solo si es positivo), porque esos pagos ya están restados en el disponible. |
| D3 | **Dónde:** solo en el dinoanálisis del mes en curso. No en Inicio, para no competir con el disponible. |
| D4 | **Cómo se muestra:** la cifra de Saurio (`treat.available.1` o `.2`, se alternan) y debajo «¿Cómo se calculó?» con las tres líneas: disponible, metas, presupuestos. Rotulado «Estimado». |
| D5 | **Sin datos suficientes:** sin cuentas, no se calcula (Saurio pide agregarlas). |
| D6 | **Frases de error de Eco (pendiente del Sprint 8):** si no decides otra cosa, se mantienen como están. |

## 5. Regla propuesta

**RN-015 — Dinolujos.** Para el mes en curso, en `Money` entero:

```
Dinolujos = Disponible estimado (RN-005)                         A
          − Apartado en metas activas (RN-012)                   B
          − Σ max(0, límite − gastado − pendientes) por presupuesto C
```

Si el resultado es ≤ 0, se informa que este mes no quedan dinolujos
(`treat.none.1`). Es una estimación; cambia al registrar gastos o confirmar
pagos.

## 6. Criterios de aceptación

- **CA11.1** Con disponible $500.000, metas $100.000 y presupuestos con
  $150.000 por gastar, los dinolujos son $250.000.
- **CA11.2** Un pago pendiente de una categoría con presupuesto no se resta
  dos veces.
- **CA11.3** Con resultado 0 o negativo, Saurio usa `treat.none.1` y no
  muestra una cifra negativa.
- **CA11.4** «¿Cómo se calculó?» muestra las tres líneas y suman el
  resultado.
- **CA11.5** Solo aparece en el mes en curso y con al menos una cuenta.
- **CA11.6** Ningún texto nombra tiendas, productos ni marcas.
- **CA11.7** El recorrido de integración cubre onboarding nuevo, Inicio y
  dinoanálisis.

## 7. Tareas técnicas

| Tarea | Dónde |
| --- | --- |
| `TreatMoney` (RN-015) | `finance_core/analysis` |
| Tarjeta y desglose en el dinoanálisis | `features/analysis/` |
| `treat.*` activados en CHARACTER_VOICE (6.9 y 7) | `docs/` |
| Recorrido de integración actualizado | `app/integration_test/` |
| ROADMAP, BACKLOG y validación única de los Sprints 8 a 11 | `docs/` |

Sin tablas nuevas; schemaVersion sigue en 6.

## 8. Pruebas

| Nivel | Qué cubre |
| --- | --- |
| Unitarias | CA11.1 a CA11.3, presupuestos excedidos (no suman negativo), sin metas ni presupuestos |
| Widgets | Tarjeta con cifra, sin dinolujos, desglose, mes cerrado sin tarjeta |
| Integración Android | Recorrido completo del MVP 1 |

## 9. Definición de terminado

Criterios cubiertos por pruebas en CI, documentación al día, informe del
sprint y la lista de validación lista para ejecutar en Android.
