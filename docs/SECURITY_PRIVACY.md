# ECOSAURIO — Seguridad y privacidad

**Código:** ECO-DOC-007 · **Versión:** 0.1 · **Estado:** Borrador aprobado en principio

## 1. Datos que maneja la app

Montos, cuentas, movimientos, compromisos, presupuestos y metas del usuario.
En el MVP 1 todo queda en el teléfono; nada se envía a internet. La única
excepción es voluntaria: «Enviar comentarios» abre la app de correo de la
persona con su texto, la versión de la app y la del sistema, sin datos
financieros ([ADR 0012](adr/0012-comentarios-por-correo.md)).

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

## 2.1 Claves de cifrado: manejo y almacenamiento

| Aspecto | Cómo funciona | Dónde está en el código |
| --- | --- | --- |
| Generación | 32 bytes de `Random.secure()` al abrir la app por primera vez, en hexadecimal (64 caracteres) | `DatabaseKeyStore.generateKey` |
| Almacenamiento en Android | Android Keystore vía `flutter_secure_storage`. La clave no se guarda en archivos ni en preferencias en texto plano | `DatabaseKeyStore.storageOptions` |
| Almacenamiento en iOS | Keychain con `first_unlock_this_device`: disponible tras el primer desbloqueo, nunca sale del dispositivo ni va en respaldos de iCloud | `DatabaseKeyStore.storageOptions` |
| Nombre de la entrada | `ecosaurio.database_key.v1` (la versión permite rotar a futuro) | `DatabaseKeyStore.keyName` |
| Uso | Se pasa a SQLite con `PRAGMA key` al abrir cada conexión; solo se aceptan 64 caracteres hexadecimales, lo que impide inyección SQL | `applyEncryption` |
| Verificación | Tras aplicar la clave se lee `sqlite_master`; una clave incorrecta falla de inmediato | `applyEncryption` |
| Clave faltante con base existente | No se genera una clave nueva; se lanza `DatabaseKeyMissingError` y la app muestra una pantalla con Reintentar y Empezar de cero (confirmación doble). Nunca borra en silencio | `DatabaseKeyStore.readOrCreate`, `KeyMissingPage` |
| Borrado de datos (US-26) | Se cierra la conexión y se borran el archivo de la base (con `-wal`, `-shm` y `-journal`) y la clave; la app abre una base nueva con clave nueva y vuelve a la bienvenida | `DataEraser`, `DatabaseFiles.deleteAll`, `DatabaseKeyStore.delete` |
| Lo que nunca ocurre | La clave no se registra en logs, no se envía por red, no va en exportaciones ni en el repositorio | Revisión en cada PR |

Rotación de clave: fuera del MVP 1. Si se necesita, se usará `PRAGMA rekey`
con una nueva entrada versionada (`.v2`).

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
- **Respaldo del usuario:** la exportación de datos (Ajustes, Exportar mis
  datos) es la forma oficial de respaldar y de llevarse los datos. Es un zip
  sin contraseña con JSON, CSV y LEEME; se avisa antes de crearlo y el
  archivo temporal se borra después de compartir; la copia que guarda la hoja
  de compartir se borra al abrir la app, antes de exportar otra vez y al
  borrar todos los datos
  ([ADR 0009](adr/0009-exportacion-de-datos.md)). La importación queda para
  más adelante.

## 4. Ley 21.719 (Chile)

La ley de protección de datos personales rige desde el 1 de diciembre de 2026.
Desde el MVP 1 la app incluirá:

- Exportar todos los datos del usuario (acceso y portabilidad). Hecho en el
  Sprint 6.
- Eliminar todos los datos del teléfono (supresión). Hecho en el Sprint 6,
  con confirmación doble.
- Política de privacidad en lenguaje simple, accesible desde Ajustes. Hecha
  en el Sprint 6 ([PRIVACY_POLICY.md](PRIVACY_POLICY.md)); necesita revisión
  legal antes de publicar en tiendas.

En el MVP 2, con datos en la nube, se agrega: eliminación de la cuenta y de
sus datos en el servidor, registro de consentimiento y revisión legal antes de
publicar.

## 5. Repositorio

- Sin secretos, tokens ni `.env` en Git (`.gitignore`).
- `.env.example` solo con nombres y valores ficticios.
- Claves de firma de Android e iOS fuera del repositorio.
