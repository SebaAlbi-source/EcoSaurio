# Sprint 4 — Informe: Dashboard y dinero disponible estimado

**Fecha:** 2026-12-09 · **Rama:** `feature/sprint-04`

## 1. Qué se hizo

| Historia | Resultado |
| --- | --- |
| US-17 Resumen del mes | Ingresos recibidos, gastos pagados (fijos y variables, D5), balance y compromisos sin pagar como estimación. Solo movimientos confirmados, sin transferencias. Navegación entre meses hasta el actual (D4) |
| US-18 Dinero disponible | Fórmula RN-005 aprobada: saldo de cuentas activas + ingresos esperados pendientes hasta fin de mes − compromisos atrasados y pendientes hasta fin de mes. Desglose A, B y C, texto neutro si es negativo, solo en el mes en curso. Sugerencia de asociar cuando un gasto parecido podría descontarse dos veces |
| US-19 Gastos por categoría | Barras de mayor a menor con monto y porcentaje entero (suman 100, método del resto mayor) y una frase que explica el mayor gasto. Saurio acompaña la sección, sin mensajes propios |

Además: pestaña **Inicio**, primera de la navegación; la app y el onboarding
llegan ahí (D1). Sin librería de gráficos (D7). Sin cambios en la base.

Fuera de alcance, como se acordó: "dinero para gustos" (Sprint 6, D6),
presupuestos, metas, reportes anuales y comparaciones entre períodos.

## 2. Archivos principales

- Dominio: `packages/finance_core/lib/src/dashboard/` (`AvailableMoney`,
  `MonthSummary`, `CategoryBreakdown`), `CommitmentAgenda.unresolvedInMonth`,
  `LocalDate.firstOfMonth` y `lastOfMonth`.
- Aplicación y pantalla: `features/dashboard/`, `app/router.dart`.
- Pruebas: `finance_core/test/dashboard/`, `app/test/features/dashboard/`,
  `integration_test/app_flow_test.dart`.
- Documentación: PLAN, VALIDATION, este informe, BUSINESS_RULES (RN-005),
  USER_STORIES, ARCHITECTURE (gráficos), BACKLOG.

## 3. Pruebas

### 3.1 Local (Linux) y CI

| Prueba | Estado |
| --- | --- |
| Dominio: 100 pruebas (19 nuevas: fórmula con todos los casos límite del plan, resumen del mes, fijos y variables, compromisos sin resolver por mes, categorías y porcentajes) | Aprobada en local; CI en el PR |
| App: 93 pruebas (7 nuevas de Inicio: sin datos, CA18.1, CA18.2, negativo, sugerencia de asociar, resumen y categorías, cambio de mes) | Aprobada en local; CI en el PR |
| Formato, análisis, límites, codegen, originales, cuadros | Aprobada en local; CI en el PR |

### 3.2 Android local ([VALIDATION.md](VALIDATION.md))

Pendiente: se ejecuta cuando el propietario lo indique.

### 3.3 iOS

Pendiente (sin entorno macOS).

## 4. Errores encontrados

- Las pruebas de pantallas de los sprints anteriores se ajustaron: la app
  abre en Inicio, así que primero abren la pestaña Cuentas.

## 5. Decisiones pendientes

- Regla de "dinero para gustos" (Sprint 6, con Saurio).
- Reportes anuales y comparación entre períodos (RF-008 completo).

## 6. Siguientes pasos

1. Validar en Android cuando lo indiques.
2. Revisar y fusionar los PR en orden.
3. Aprobar el plan del Sprint 5 (presupuestos y metas).
