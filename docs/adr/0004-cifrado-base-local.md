# 0004 — Cifrado de la base local

**Estado:** Aprobada. Validada en Linux; validación en Android e iOS pendiente.

## Contexto
Los datos financieros deben estar protegidos en el teléfono. El propietario
pidió validar SQLCipher en Android e iOS, incluyendo claves y respaldos, antes
de cerrar la persistencia.

La documentación oficial de Drift (revisada el 2026-12-08) indica que SQLCipher
"ya no tiene una configuración directa" y recomienda **SQLite3 Multiple
Ciphers** (sqlite3mc) para apps nuevas. sqlite3mc implementa varios esquemas
de cifrado, incluido el de SQLCipher 4, y se compila junto a la app con los
hooks nativos del paquete `sqlite3`.

## Decisión
- Drift 2.35 sobre `sqlite3` 3.x con `hooks.user_defines.sqlite3.source:
  sqlite3mc` (en `pubspec.yaml` raíz).
- Esquema de cifrado: SQLCipher 4 (`PRAGMA cipher = 'sqlcipher'`,
  `PRAGMA legacy = 4`). Así el archivo es compatible con herramientas de
  SQLCipher si alguna vez hace falta inspeccionarlo o migrar.
- Clave: 32 bytes de `Random.secure()`, en hexadecimal, guardada solo con
  `flutter_secure_storage` (Keychain en iOS con
  `first_unlock_this_device`; Keystore en Android).
- Si la librería cargada no trae cifrado, la app **no abre** la base
  (`EncryptionUnavailableError`). Nunca cae a una base sin cifrar.
- Si existe un archivo de base pero falta la clave, la app **no crea una clave
  nueva** (`DatabaseKeyMissingError`): eso dejaría los datos ilegibles en
  silencio. La interfaz de ese caso se diseña en el sprint de Ajustes.
- Respaldos: ver `SECURITY_PRIVACY.md`. El respaldo del usuario es la
  exportación de la app.

## Validación

| Plataforma | Prueba | Resultado |
| --- | --- | --- |
| Linux (host de CI) | `app/test/core/persistence/` | 9 pruebas OK el 2026-12-08: cifrado disponible, archivo sin cabecera SQLite, texto no legible, clave incorrecta falla, SQLite sin clave no lee, clave inválida rechazada, clave persistente, sin clave nueva sobre base existente |
| Android (emulador o teléfono) | `app/integration_test/encryption_test.dart` | Pendiente de ejecutar |
| iOS (simulador o teléfono) | `app/integration_test/encryption_test.dart` | Pendiente: requiere macOS con Xcode |

## Consecuencias
- No se usa `sqlcipher_flutter_libs` ni `sqflite_sqlcipher`.
- Diferencia con lo pedido: la librería no es SQLCipher, sino sqlite3mc en modo
  SQLCipher 4. Si se exige la librería SQLCipher oficial, la alternativa es
  `encrypted_drift` sobre `sqflite_sqlcipher`, con más dependencias.
