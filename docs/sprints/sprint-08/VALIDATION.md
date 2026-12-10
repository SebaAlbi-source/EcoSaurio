# Sprint 8 — Validación local en Android

Mismo entorno que los sprints anteriores (Flutter 3.50.2, emulador Pixel_7 o
teléfono). Comparte la salida de cada paso para registrarla en
[REPORT.md](REPORT.md).

## 1. Preparar

```powershell
cd C:\Users\ZeR0o0\Documents\ECOSAURIO_PROJECT\EcoSaurio
git fetch origin
git checkout claude/project-thread-e72q73
git pull
flutter pub get
```

## 2. Pruebas

```powershell
cd packages/finance_core; dart test; cd ../..
cd app; flutter test
flutter test integration_test/encryption_test.dart -d <dispositivo>
flutter test integration_test/app_flow_test.dart -d <dispositivo>
```

Esperado: `All tests passed!` (130 del dominio, 191 de la app y las dos de
integración). Las de integración borran los datos del dispositivo: usar un
emulador sin datos reales.

## 3. Recorrido

Sin cambios en la base (schemaVersion 6): instalar encima del Sprint 7 sin
borrar datos y revisar:

1. Nuevo gasto: fichas de categoría (6 y «Más»), de cuenta y de fecha;
   «Agregar descripción»; Guardar visible con el teclado abierto.
2. Guardar sin monto: salta al campo, Eco duda y cambia la frase.
3. «?» del monto: ayuda de Eco.
4. Guardar bien: aviso de Eco abajo en Movimientos, que se va solo.
5. Movimientos › Pagos pendientes: tarjetas con estado; «Ya lo pagué» trae
   el monto puesto; al confirmar, la tarjeta queda «Pagado».
6. Cuenta nueva: tipo con fichas.
