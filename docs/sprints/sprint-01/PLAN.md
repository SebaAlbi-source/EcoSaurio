# Sprint 1 — Bienvenida y cuentas (PROPUESTA, pendiente de aprobación)

## Objetivo

Que una persona abra Ecosaurio por primera vez, conozca a Eco y Saurio, y
registre sus cuentas con saldo inicial, todo sin registro ni internet.

## Por qué este orden

El onboarding financiero (sprint 3) necesita cuentas a las que asignar
ingresos y compromisos. Empezar por la bienvenida y las cuentas deja lista la
base sobre la que se apoya todo lo demás, y obliga a cerrar la persistencia
cifrada y el uso de sprites desde el inicio.

## Historias

US-01 Bienvenida · US-02 Empezar sin cuenta · US-03 Crear cuenta ·
US-04 Editar y desactivar cuenta · US-05 Ver saldos (con saldo inicial; sin
movimientos todavía).

## Tareas técnicas

1. Ejecutar la validación de cifrado en Android y registrar el resultado en
   ADR 0004. Bloquea la tarea 4.
2. Recortar de las hojas oficiales los cuadros de Eco y Saurio para la
   bienvenida (sin redibujar, escalado sin suavizado). Revisión con el
   propietario.
3. Componente `SpriteAnimation` para reproducir cuadros de una hoja.
4. Tabla `accounts` con columnas de sincronización, migración a
   `schemaVersion 2` y su prueba.
5. Dominio en `finance_core`: entidad `Account`, tipos, validaciones y cálculo
   de saldo según RN-004 (solo saldo inicial en este sprint).
6. Repositorio de cuentas (capa `data`) y casos de uso (capa `application`).
7. Pantallas: bienvenida, lista de cuentas con total, formulario de cuenta.
8. Bandera "bienvenida vista" en `app_metadata`.

## Criterios de aceptación del sprint

- Los de US-01 a US-05.
- Funciona en modo avión.
- Cifrado validado en Android.
- Ninguna pantalla calcula dinero; todo cálculo en `finance_core`.

## Pruebas

- Unitarias de `Account` y saldo (incluidos negativos y cero).
- Migración 1 → 2 sobre base cifrada.
- Repositorio contra SQLite cifrada real.
- Widgets de las tres pantallas.
- Integración: crear, editar y desactivar una cuenta en emulador Android.

## Resultado esperado

App instalable en Android con bienvenida y cuentas funcionando; CI en verde;
informe de sprint.

## Decisiones que necesito antes de empezar

1. ¿Apruebas este alcance y orden?
2. ¿Puedo ejecutar las pruebas en tu PC (emulador Android) mediante una sesión
   remota?
3. ¿Hay acceso a un Mac para validar iOS, o lo dejamos para más adelante?
