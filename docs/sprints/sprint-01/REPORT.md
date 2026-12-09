# Sprint 1 — Informe: Bienvenida y cuentas

**Fecha:** 2026-12-09 · **Rama:** `feature/sprint-01` → `develop`

## 1. Qué se hizo

| Historia | Resultado |
| --- | --- |
| US-01 Bienvenida | Pantalla con Eco (monedas) y Saurio (calculadora) en pixel art y sus roles. Se muestra solo la primera vez; la marca se guarda en la base local |
| US-02 Crear cuenta | Nombre, tipo (corriente, vista, ahorro, efectivo, otra), moneda CLP y saldo inicial positivo, cero o negativo. Siempre se crea activa; el formulario no tiene estado |
| US-03 Ver cuentas | Lista de activas con su saldo, total de activas, sección "Desactivadas" y mensaje de lista vacía |
| US-04 Editar cuenta | Nombre, tipo y saldo inicial. El saldo inicial se guarda aparte del saldo calculado |
| US-05 Desactivar y reactivar | Solo al editar. No se puede reactivar si ya hay otra activa con el mismo nombre (sin distinguir mayúsculas ni espacios exteriores) |

Fuera de alcance, como se acordó: movimientos, transferencias, borrado de
cuentas y cualquier fórmula de dinero disponible. En el Sprint 1 el saldo
actual es igual al saldo inicial (RN-004).

## 2. Archivos principales

- Dominio: `packages/finance_core/lib/src/accounts/` (`account.dart`,
  `account_rules.dart`, `account_balances.dart`, `account_repository.dart`).
- Persistencia: `app/lib/core/persistence/app_database.dart` (schemaVersion 2,
  tabla `accounts`), `app/lib/features/accounts/data/`.
- Aplicación y pantallas: `app/lib/features/accounts/`,
  `app/lib/features/welcome/`, `app/lib/app/{startup,router,ecosaurio_app}.dart`.
- Sprites: `tool/sprites/extract_frames.py`, `tool/sprites/frames.json`,
  `app/assets/sprites/`.
- Pruebas: `packages/finance_core/test/accounts/`, `app/test/`,
  `app/integration_test/accounts_flow_test.dart`.
- Documentación: PLAN, VALIDATION, este informe, DATABASE_SCHEMA,
  CHARACTER_GUIDELINES, ADR 0006, assets/README, BACKLOG.

## 3. Pruebas

### 3.1 CI (GitHub Actions, Linux)

| Prueba | Estado |
| --- | --- |
| Originales de personajes intactos (sha256) | Aprobada en local; CI al abrir el PR |
| Cuadros de la app iguales a los recortes de las hojas (`--check`) | Aprobada en local; CI al abrir el PR |
| Límites de arquitectura | Aprobada en local; CI al abrir el PR |
| Código generado al día, formato y análisis estático | Aprobada en local; CI al abrir el PR |
| Dominio `finance_core`: 25 pruebas (saldo, total solo de activas, exclusión de inactivas, edición de saldo inicial, reglas de nombre, reactivación con nombre duplicado) | Aprobada en local; CI al abrir el PR |
| App: 37 pruebas (migración v1→v2 sobre base cifrada con registros, repositorio cifrado, servicio, bienvenida, pantallas de cuentas, montos) | Aprobada en local; CI al abrir el PR |

El estado final de la CI se registra en el PR.

### 3.2 Android local (las ejecuta el propietario con [VALIDATION.md](VALIDATION.md))

| Prueba | Estado |
| --- | --- |
| `integration_test/encryption_test.dart` | Pendiente de tu validación |
| `integration_test/accounts_flow_test.dart` | Pendiente de tu validación |
| Revisión manual (12 puntos) | Pendiente de tu validación |

### 3.3 iOS

| Prueba | Estado |
| --- | --- |
| Mismas pruebas de integración y revisión manual | Pendiente (sin entorno macOS y Xcode) |

## 4. Errores encontrados y cómo se resolvieron

- Pruebas de widgets bloqueadas al mezclar `runAsync` con Drift. Se usa un
  reloj simulado con ayudas `settle` y `onDb` en `app/test/helpers/`.
- `int64()` de Drift usa `BigInt`; los montos usan `integer()` (64 bits en
  SQLite, `int` en Dart).
- El script de límites marcaba `double` dentro de comentarios; ahora los ignora.

## 5. Decisiones pendientes

- Limpieza de halos en los bordes de los cuadros (solo transparencia).
- Excluir o no la base del respaldo de iCloud.
- Lista base de categorías y política de borrado para el Sprint 2.

## 6. Siguientes pasos

1. Revisar y aprobar el PR hacia `develop`.
2. Ejecutar la validación en Android y compartir resultados.
3. Aprobar el plan del Sprint 2.
