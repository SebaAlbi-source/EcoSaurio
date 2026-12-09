# Sprint 1 — Bienvenida y cuentas

**Versión:** 2.1 · **Fecha:** 2026-12-08
**Estado:** Aprobado por el propietario el 2026-12-08. En ejecución.

## 1. Objetivo

Que una persona abra Ecosaurio por primera vez, conozca a Eco y Saurio, y
registre sus cuentas con saldo inicial, todo sin registro ni internet.

## 2. Alcance

**Incluye:** US-01 Bienvenida · US-02 Empezar sin cuenta · US-03 Crear cuenta ·
US-04 Editar y desactivar cuenta · US-05 Ver saldos.

**No incluye:** movimientos, ingresos, gastos, transferencias, presupuestos,
metas, onboarding financiero, tarjetas de crédito, cuenta registrada ni
sincronización. Cualquier funcionalidad fuera de esta lista requiere
aprobación.

## 3. Reglas del sprint

### Cuentas

| Campo | Regla |
| --- | --- |
| Nombre | Obligatorio, 1 a 40 caracteres. Se guardan sin espacios exteriores. No se repite entre cuentas activas: la comparación ignora mayúsculas y minúsculas y los espacios exteriores (`" Ahorro "` = `"ahorro"`) |
| Tipo | Cuenta corriente, cuenta vista, cuenta de ahorro, efectivo u otra |
| Moneda | CLP por defecto. Es la única moneda disponible en este sprint; el campo se muestra y se guarda |
| Saldo inicial | Pesos enteros. Puede ser positivo, cero o negativo |
| Estado | Activa o desactivada. Una cuenta nueva **siempre** nace activa: el formulario de creación no muestra el estado. Activar y desactivar se hace solo al editar una cuenta existente |

### Saldos

- El **saldo inicial** es un dato que ingresa el usuario y se guarda tal cual.
- El **saldo actual** es un cálculo de `finance_core`, nunca un dato guardado.
  En este sprint: saldo actual = saldo inicial, porque aún no hay movimientos.
  Cuando lleguen los movimientos, la fórmula de RN-004 se completa sin tocar el
  saldo inicial ni el historial.
- El **total** suma solo los saldos actuales de las cuentas activas.
- Una cuenta desactivada conserva todos sus datos, no participa en el total y
  no se ofrece para operaciones nuevas. Se puede reactivar, salvo que exista
  otra cuenta activa con el mismo nombre (misma regla de comparación).
- Cambiar el saldo inicial de una cuenta cambia su saldo actual y el total.

### Bienvenida

- La bandera "bienvenida vista" se guarda en la base local cifrada
  (`app_metadata`), sin Supabase ni autenticación.

### Personajes

- Eco se presenta como el encargado de registrar y organizar ingresos y
  gastos. Saurio, como el encargado de analizar los gastos y encontrar
  oportunidades de ahorro.
- Solo se usan cuadros recortados de las hojas oficiales de Eco y Saurio, sin
  redibujar ni cambiar colores, proporciones ni contornos.
- **Antes de integrarlos**, los recortes se presentan al propietario para su
  revisión. La pantalla de bienvenida no se da por terminada sin esa
  aprobación.

## 4. Historias y criterios de aceptación

**US-01 Bienvenida**
- CA1.1: Al abrir la app por primera vez se muestra la bienvenida.
- CA1.2: Eco y Saurio aparecen en pixel art con cuadros aprobados de sus hojas
  oficiales.
- CA1.3: Eco se presenta como el encargado de registrar y organizar ingresos y
  gastos; Saurio, como el encargado de analizar los gastos y encontrar
  oportunidades de ahorro.
- CA1.4: El botón "Comenzar" lleva a la lista de cuentas y guarda la bandera.
- CA1.5: Al volver a abrir la app, la bienvenida no aparece.

**US-02 Empezar sin cuenta**
- CA2.1: No se pide correo, contraseña ni ningún dato de registro.
- CA2.2: Todo el sprint funciona en modo avión.

**US-03 Crear cuenta**
- CA3.1: El formulario de creación pide nombre, tipo, moneda (CLP
  preseleccionado) y saldo inicial. No muestra el estado: toda cuenta nueva
  queda activa.
- CA3.2: Los tipos disponibles son exactamente los cinco de la sección 3.
- CA3.3: El saldo inicial acepta enteros positivos, cero y negativos; rechaza
  decimales y texto con un mensaje claro.
- CA3.4: Un nombre vacío o repetido entre cuentas activas se rechaza con un
  mensaje claro, ignorando mayúsculas, minúsculas y espacios exteriores.

**US-04 Editar y desactivar cuenta**
- CA4.1: Se pueden editar nombre, tipo, saldo inicial y estado.
- CA4.2: Al desactivar, la cuenta sale del total y se muestra en una sección
  "Desactivadas" con todos sus datos.
- CA4.3: Una cuenta desactivada se puede reactivar y vuelve al total.
- CA4.5: No se puede reactivar una cuenta si existe otra cuenta activa con el
  mismo nombre (ignorando mayúsculas, minúsculas y espacios exteriores); se
  muestra un mensaje claro.
- CA4.6: Activar y desactivar solo está disponible al editar una cuenta.
- CA4.4: Editar el saldo inicial actualiza el saldo actual y el total.

**US-05 Ver saldos**
- CA5.1: Cada cuenta muestra su saldo actual en formato `$1.250.000`
  (negativos como `-$15.000`).
- CA5.2: El total muestra la suma de las cuentas activas.
- CA5.3: Sin cuentas activas, el total es `$0` y Eco invita a crear la primera.

## 5. Tareas técnicas

1. **Recortes de sprites para revisión.** Recortar de las hojas oficiales los
   cuadros de Eco y Saurio para la bienvenida, sin redibujar; escalado por
   vecino más cercano. Entregar una hoja de revisión (cuadro, posición en la
   hoja y tamaño) al propietario. **Bloquea la integración en la bienvenida.**
2. **Componente `SpriteFrame` / `SpriteAnimation`** que muestra cuadros de una
   hoja sin suavizado.
3. **Dominio (`finance_core`):** `Account`, `AccountType`, `AccountStatus`,
   validación de nombre, `AccountBalances.currentBalance` y
   `AccountBalances.totalOfActive`.
4. **Persistencia:** tabla `accounts` con columnas de sincronización
   (DATABASE_SCHEMA §1), `schemaVersion` 1 → 2 con migración.
5. **Repositorio de cuentas** (capa `data`) y **casos de uso** (capa
   `application`) con Riverpod.
6. **Pantallas:** bienvenida, lista de cuentas con total y sección
   desactivadas, formulario de cuenta (crear y editar).
7. **Bandera de bienvenida** en `app_metadata` y redirección inicial en
   go_router.
8. **Documentación:** DATABASE_SCHEMA (tabla `accounts`), SECURITY_PRIVACY
   (manejo y almacenamiento de claves de cifrado, detallado), ADR 0004
   (resultado en Android), informe del sprint.
9. **Guía de validación local** (`docs/sprints/sprint-01/VALIDATION.md`) con los
   comandos que el propietario ejecuta en su PC y qué resultado esperar.

## 6. Pruebas

| Prueba | Tipo | Dónde se ejecuta |
| --- | --- | --- |
| `Account`: validación de nombre, tipos, estados | Unitaria | CI |
| Saldo actual = saldo inicial (positivo, cero, negativo) | Unitaria | CI |
| Total solo de cuentas activas | Unitaria | CI |
| Cuentas desactivadas excluidas del total; reactivación las incluye | Unitaria | CI |
| Modificar el saldo inicial cambia el saldo actual y el total | Unitaria | CI |
| Nombre repetido entre activas rechazado (mayúsculas y espacios exteriores incluidos); permitido si la otra está desactivada | Unitaria | CI |
| Una cuenta desactivada no se reactiva si existe otra activa con el mismo nombre (`"Ahorro"` vs `" ahorro "`) | Unitaria | CI |
| Toda cuenta creada queda activa; el formulario de creación no ofrece estado | Unitaria y widget | CI |
| **Migración 1 → 2 sobre base cifrada con registros existentes** en `app_metadata`: los datos sobreviven, la tabla nueva existe, la base sigue cifrada | Persistencia | CI |
| Repositorio de cuentas contra SQLite cifrada real: crear, editar, desactivar, reactivar, listar | Persistencia | CI |
| Bandera de bienvenida: se guarda y se lee tras reabrir la base | Persistencia | CI |
| Bienvenida, lista de cuentas y formulario (incluidos mensajes de error) | Widget | CI |
| Flujo: bienvenida → crear → editar → desactivar → reactivar | Integración | Android, PC del propietario |
| Cifrado (`encryption_test.dart`) | Integración | Android, PC del propietario |

### Cómo se reportan las pruebas

El informe del sprint separa los resultados en tres grupos:

| Grupo | Quién ejecuta | Estados posibles |
| --- | --- | --- |
| CI (GitHub Actions, Linux) | Automático en cada PR | Aprobada · Fallida |
| Android local | El propietario, con `VALIDATION.md` | Pendiente de tu validación · Aprobada por ti · Fallida |
| iOS | Pendiente de entorno macOS | Pendiente (sin entorno) |

Una prueba local no se marca aprobada hasta recibir el resultado del
propietario.

iOS: la implementación es multiplataforma, pero la validación en simulador o
dispositivo iOS queda pendiente hasta contar con macOS y Xcode.

## 7. Entorno

No hay acceso remoto al PC del propietario. Las pruebas en Android las ejecuta
el propietario con los comandos de `VALIDATION.md` y comparte los resultados.
Las tareas que dependen de esos resultados se marcan como pendientes hasta
recibirlos.

## 8. Resultado esperado

- Rama `feature/sprint-01` integrada en `develop` por PR, con CI en verde.
- App instalable en Android con bienvenida y cuentas funcionando sin conexión.
- Recortes de sprites aprobados por el propietario.
- Informe del sprint (`REPORT.md`) con pruebas, errores y pendientes.

## 9. Definición de terminado

Una historia está terminada cuando cumple todos sus CA, tiene sus pruebas en
CI en verde, la documentación está al día y, si corresponde, el propietario
confirmó el resultado en Android.
