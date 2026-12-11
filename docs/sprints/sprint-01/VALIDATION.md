# Sprint 1 — Validación local en Android

Estos pasos los ejecuta el propietario en su PC con Windows. No hay acceso
remoto. Al terminar, comparte la salida de cada paso (o una captura) para
marcar los resultados en [REPORT.md](REPORT.md).

## 0. Requisitos

- Flutter 3.50.2 (fijado en `.fvmrc`). Verificar con `flutter --version`.
- Un emulador Android (API 26 o superior) o un teléfono con depuración USB.
- El repositorio en la rama `feature/sprint-01` (o `develop` después del merge).

```powershell
git fetch origin
git checkout feature/sprint-01
git pull
flutter pub get
```

## 1. Comprobaciones rápidas (las mismas de la CI)

Desde la raíz del repositorio:

```powershell
cd packages/finance_core; dart test; cd ../..
cd app; flutter test; cd ..
```

Esperado: `All tests passed!` en ambos (25 del dominio, 37 de la app).

## 2. Elegir el dispositivo

```powershell
flutter devices
```

Copia el identificador del emulador o teléfono (por ejemplo `emulator-5554`).
En los pasos siguientes reemplaza `<dispositivo>` por ese valor.

## 3. Cifrado de la base en Android (Sprint 0, pendiente)

```powershell
cd app
flutter test integration_test/encryption_test.dart -d <dispositivo>
```

Esperado: `All tests passed!`. Comprueba que la base se crea cifrada con la
clave del Keystore, que no se abre sin la clave y que la clave se reutiliza
al reabrir. **Borra la base y la clave de Ecosaurio en ese dispositivo.**

## 4. Flujo completo del Sprint 1

```powershell
flutter test integration_test/accounts_flow_test.dart -d <dispositivo>
```

Esperado: `All tests passed!`. Recorre: bienvenida, crear dos cuentas, editar
un saldo inicial, desactivar y reactivar una cuenta, y revisar el total. Usa
la base real cifrada. **También borra los datos de Ecosaurio en ese
dispositivo antes de empezar.**

## 5. Revisión manual en la app

```powershell
flutter run -d <dispositivo>
```

Revisa y anota "sí" o "no" en cada punto:

| # | Qué revisar | Esperado |
| --- | --- | --- |
| 1 | Primera apertura | Bienvenida con Eco (monedas) y Saurio (calculadora) animados, en pixel art nítido, sin bordes borrosos |
| 2 | Textos | "Soy Eco. Te ayudo a registrar y organizar tus ingresos y gastos." y "Soy Saurio. Analizo tus gastos y encuentro oportunidades de ahorro." |
| 3 | Comenzar | Lleva a "Mis cuentas" con el mensaje de lista vacía |
| 4 | Cerrar y volver a abrir la app | Ya no aparece la bienvenida |
| 5 | Nueva cuenta | El formulario no tiene campo de estado; la cuenta queda activa |
| 6 | Saldos | Acepta `150.000`, `0` y `-20000`; rechaza `1500,5` |
| 7 | Nombre repetido | Rechaza "  cuenta rut " si ya existe "Cuenta RUT" activa |
| 8 | Total | Suma solo las cuentas activas |
| 9 | Desactivar | La cuenta pasa a "Desactivadas" y sale del total |
| 10 | Reactivar con nombre ocupado | Se rechaza con "Ya tienes una cuenta activa con ese nombre." |
| 11 | Sin internet (modo avión) | Todo funciona igual |
| 12 | Respaldo | En Ajustes del sistema, Ecosaurio no aparece en la copia de seguridad de Google |

## 6. Qué enviar de vuelta

- La salida final de los pasos 1, 3 y 4 (las últimas líneas bastan).
- La tabla del paso 5 con "sí" o "no", y una captura si algo se ve mal.
- El modelo del teléfono o emulador y su versión de Android.

## iOS

Pendiente hasta contar con macOS y Xcode. El código es multiplataforma; los
mismos pasos 3 a 5 aplican en un simulador iOS.
