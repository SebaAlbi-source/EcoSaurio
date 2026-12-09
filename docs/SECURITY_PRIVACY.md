# ECOSAURIO — Seguridad y privacidad

**Código:** ECO-DOC-007 · **Versión:** 0.1 · **Estado:** Borrador aprobado en principio

## 1. Datos que maneja la app

Montos, cuentas, movimientos, compromisos, presupuestos y metas del usuario.
En el MVP 1 todo queda en el teléfono; nada se envía a internet.

## 2. Protección en el teléfono

| Medida | Estado |
| --- | --- |
| Base SQLite cifrada (sqlite3mc, esquema SQLCipher 4) | Implementada y probada en Linux ([ADR 0004](adr/0004-cifrado-base-local.md)) |
| Clave de 32 bytes aleatorios solo en Keychain/Keystore | Implementada y probada con almacén simulado |
| La app no abre la base si no hay cifrado disponible | Implementada y probada |
| No se crea una clave nueva sobre una base existente | Implementada y probada |
| Validación en Android e iOS reales | Pendiente |
| Bloqueo opcional con huella o rostro | Backlog (sprint de Ajustes) |
| Ocultar contenido en el selector de apps | Backlog |

## 3. Respaldos

- **Android:** respaldo automático en la nube y transferencia entre
  dispositivos desactivados (`allowBackup=false` y
  `data_extraction_rules.xml`). Un respaldo del archivo sería inútil sin la
  clave, que no sale del Keystore.
- **iOS:** la clave usa `first_unlock_this_device`, así que no viaja en
  respaldos de iCloud ni a un teléfono nuevo. El archivo de la base sí podría
  ir en un respaldo de iCloud; al restaurarlo en otro equipo, la app detecta
  que falta la clave y no borra nada (`DatabaseKeyMissingError`). Pendiente
  decidir si además se excluye el archivo del respaldo (requiere código nativo).
- **Respaldo del usuario:** la exportación de datos (MVP 1) es la forma
  oficial de respaldar y de llevarse los datos a otro teléfono. Formato y
  protección del archivo exportado se definen en su historia.

## 4. Ley 21.719 (Chile)

La ley de protección de datos personales rige desde el 1 de diciembre de 2026.
Desde el MVP 1 la app incluirá:

- Exportar todos los datos del usuario (acceso y portabilidad).
- Eliminar todos los datos del teléfono (supresión).
- Política de privacidad en lenguaje simple, accesible desde la app.

En el MVP 2, con datos en la nube, se agrega: eliminación de la cuenta y de
sus datos en el servidor, registro de consentimiento y revisión legal antes de
publicar.

## 5. Repositorio

- Sin secretos, tokens ni `.env` en Git (`.gitignore`).
- `.env.example` solo con nombres y valores ficticios.
- Claves de firma de Android e iOS fuera del repositorio.
