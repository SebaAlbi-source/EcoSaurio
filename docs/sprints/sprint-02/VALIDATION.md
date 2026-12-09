# Sprint 2 — Validación local en Android

Mismo entorno que el Sprint 1 (Flutter 3.50.2, emulador Pixel_7 o teléfono).
Comparte la salida de cada paso para registrarla en [REPORT.md](REPORT.md).

## 1. Preparar

```powershell
cd C:\Users\ZeR0o0\Documents\ECOSAURIO_PROJECT\EcoSaurio
git fetch origin
git checkout feature/sprint-02
git pull
flutter pub get
```

## 2. Pruebas rápidas

```powershell
cd packages/finance_core; dart test; cd ../..
cd app; flutter test
```

Esperado: `All tests passed!` (60 del dominio, 62 de la app).

## 3. Pruebas en el dispositivo

```powershell
flutter test integration_test/encryption_test.dart -d <dispositivo>
flutter test integration_test/app_flow_test.dart -d <dispositivo>
```

Esperado: `All tests passed!` en ambas. `app_flow_test` recorre bienvenida,
cuentas, ingreso, gasto, transferencia, edición y eliminación, y revisa los
saldos. Ambas borran los datos de Ecosaurio en ese dispositivo.

## 4. Migración con datos reales del Sprint 1

Comprueba que una instalación del Sprint 1 con cuentas pasa al Sprint 2 sin
perder nada:

1. `git checkout feature/sprint-01`, `flutter run -d <dispositivo>`, crea dos
   cuentas y cierra la app.
2. `git checkout feature/sprint-02`, `flutter run -d <dispositivo>` (sin
   borrar datos).
3. Esperado: las cuentas siguen con sus saldos y la lista de categorías base
   aparece en Movimientos → Categorías.

## 5. Revisión manual

| # | Qué revisar | Esperado |
| --- | --- | --- |
| 1 | Navegación inferior | Dos secciones: Cuentas y Movimientos |
| 2 | Nuevo gasto con monto 0 | Se rechaza |
| 3 | Fecha de un gasto | El calendario no deja elegir días futuros |
| 4 | Gasto de $20.000 | El saldo de la cuenta baja $20.000; el saldo inicial no cambia (detalle de la cuenta) |
| 5 | Transferencia de $50.000 | Baja el origen, sube el destino, el total no cambia; ingresos y gastos no cambian |
| 6 | Transferir a la misma cuenta | Se rechaza |
| 7 | Cuenta desactivada | No aparece para movimientos nuevos; abrir uno suyo y guardar se rechaza |
| 8 | Buscar "almacen" | Encuentra "Almacén" |
| 9 | Filtros | Tipo, cuenta, categoría y fechas se combinan; "Limpiar" los quita |
| 10 | Editar un gasto | El saldo se recalcula |
| 11 | Eliminar un gasto | Pide confirmación; desaparece y el saldo vuelve |
| 12 | Editar o eliminar una transferencia | Cambian ambos lados |
| 13 | Categoría propia "Café" | Se crea; "café" repetido se rechaza; al archivarla no aparece en gastos nuevos pero sí en los que ya la usan |
| 14 | Categorías base | No se pueden editar |
| 15 | Modo avión | Todo funciona igual |

## iOS

Pendiente hasta contar con macOS y Xcode.
