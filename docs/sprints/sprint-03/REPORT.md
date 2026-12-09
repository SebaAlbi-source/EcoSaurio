# Sprint 3 — Informe: Onboarding financiero y compromisos

**Fecha:** 2026-12-09 · **Rama:** `feature/sprint-03`

## 1. Qué se hizo

| Historia | Resultado |
| --- | --- |
| US-12 Ingresos habituales con Eco | Paso de ingresos del onboarding: nombre, monto estimado, frecuencia, próximo vencimiento y cuenta prevista opcional. Se guardan como ingresos **esperados** (sueldo líquido, D1) |
| US-13 Gastos habituales con Eco | Nueve pasos, uno por grupo de RF-002, cada uno con su categoría base. Todos se pueden omitir; "Terminar" salta al resumen. Quedan como **compromisos**, nunca como gastos |
| US-14 Resumen inicial | Ingresos esperados y compromisos que vencen en el mes calendario (D7) y próximos vencimientos, marcados como estimación |
| US-15 Compromisos recurrentes | Crear, editar, pausar, reanudar y finalizar. Todas las frecuencias de RF-006, incluida la personalizada cada N días, semanas o meses (D4). Fin de mes al último día (D5) |
| US-16 Confirmar pago | Confirmar crea el movimiento con origen `recurrence` y monto y fecha reales, en una sola transacción. Asociar enlaza un movimiento existente elegido entre candidatos a ±7 días (D6). Omitir resuelve sin pago. Un pago por vencimiento (D2); los atrasados quedan visibles (D3) |

Además: tercera pestaña **Compromisos** y el onboarding después de la
bienvenida, que también se puede abrir desde Compromisos.

Fuera de alcance, como se acordó: dashboard, dinero disponible,
notificaciones, mensajes de Eco fuera del onboarding, presupuestos y metas.

## 2. Archivos principales

- Dominio: `packages/finance_core/lib/src/commitments/` (compromiso,
  frecuencias, calendario, agenda, resumen del mes, candidatos, reglas) y
  `time/local_date.dart` (`addDays`, `addMonths`, `daysUntil`).
- Persistencia: `app_database.dart` (schemaVersion 4),
  `features/commitments/data/drift_commitment_repository.dart`.
- Aplicación y pantallas: `features/commitments/`, `features/onboarding/`,
  `app/router.dart`, `welcome_page.dart`.
- Pruebas: `finance_core/test/commitments/`,
  `app/test/features/{commitments,onboarding}/`, `migration_test.dart`,
  `integration_test/app_flow_test.dart`.
- Documentación: PLAN, VALIDATION, este informe, BUSINESS_RULES (RN-002,
  RN-003, RN-008), DATABASE_SCHEMA, USER_STORIES, BACKLOG.

## 3. Pruebas

### 3.1 Local (Linux) y CI

| Prueba | Estado |
| --- | --- |
| Dominio: 81 pruebas (21 nuevas: calendario por frecuencia, día 31 y 29 de febrero, personalizada, estados, atrasados, pausa y reanudación, resumen del mes, candidatos, reglas) | Aprobada en local; CI en el PR |
| App: 86 pruebas (24 nuevas: migración v3→v4 cifrada, servicio y repositorio sobre base cifrada, confirmar atómico, asociar sin duplicar, un movimiento por vencimiento, eliminar el movimiento reabre el vencimiento, 8 de pantallas de compromisos y 4 del onboarding) | Aprobada en local; CI en el PR |
| Formato, análisis, límites, codegen, originales, cuadros | Aprobada en local; CI en el PR |

### 3.2 Android local ([VALIDATION.md](VALIDATION.md))

Ejecutadas el 2026-12-09 en el PC del propietario, emulador Pixel_7
(Android 14), Flutter 3.50.2, commit `3002264`.

| Prueba | Estado |
| --- | --- |
| Dominio y app (81 + 85) en Windows | Aprobada |
| `integration_test/encryption_test.dart` (4) | Aprobada |
| `integration_test/app_flow_test.dart` | Aprobada |
| Migración con datos reales del Sprint 2 (2 cuentas, 3 movimientos, total $592.500) | Aprobada: mismos datos y saldos; Compromisos vacío |
| Revisión manual, 16 puntos (fecha del emulador cambiada para probar fin de mes, atrasos y pausa) | Aprobada |

### 3.3 iOS

Pendiente (sin entorno macOS).

## 4. Errores encontrados

- Al abrir el onboarding desde Compromisos, Flutter avisaba que los botones
  flotantes de las tres pestañas compartían la misma etiqueta de transición.
  Cada botón tiene ahora su propia etiqueta.
- La prueba de la bienvenida del Sprint 1 se ajustó: "Comenzar" lleva ahora
  al onboarding, que se puede omitir.

## 5. Decisiones pendientes

Observaciones de la revisión manual y qué se hizo:

- "Finalizar" se aplicaba sin confirmación. **Corregido:** ahora pide
  confirmación. "Pausar" no la pide porque se deshace con "Reanudar".
- En Movimientos, un gasto asociado no mostraba el vínculo. **Corregido:**
  todo movimiento enlazado muestra "Compromiso: <nombre>".
- Los ingresos esperados sin confirmar se acumulan en "Atrasados", uno por
  vencimiento, si la app no se usa por meses. Se mantiene: es la decisión D3.
  Si molesta, se puede proponer agruparlos en un sprint futuro.
- Al confirmar un vencimiento futuro se propone la fecha de hoy. Se mantiene:
  un movimiento no puede tener fecha futura (D1 del Sprint 2).

Otras:

- Si el onboarding debe volver a ofrecerse cuando se cierra la app a mitad
  (hoy la bienvenida queda vista al tocar "Comenzar" y el onboarding se
  retoma desde Compromisos).
- Recordatorios de vencimientos con notificaciones (pendiente en
  CHARACTER_VOICE).

## 6. Siguientes pasos

1. Revisar y fusionar los PR en orden.
2. Aprobar el plan del Sprint 4 (dashboard), que requiere la fórmula de
   dinero disponible aprobada (RN-005).
