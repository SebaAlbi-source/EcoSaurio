# Sprint 3 — Validación local en Android

Mismo entorno que los Sprints 1 y 2 (Flutter 3.50.2, emulador Pixel_7 o
teléfono). Comparte la salida de cada paso para registrarla en
[REPORT.md](REPORT.md).

## 1. Preparar

```powershell
cd C:\Users\ZeR0o0\Documents\ECOSAURIO_PROJECT\EcoSaurio
git fetch origin
git checkout feature/sprint-03
git pull
flutter pub get
```

## 2. Pruebas rápidas

```powershell
cd packages/finance_core; dart test; cd ../..
cd app; flutter test
```

Esperado: `All tests passed!` (81 del dominio, 86 de la app).

## 3. Pruebas en el dispositivo

```powershell
flutter test integration_test/encryption_test.dart -d <dispositivo>
flutter test integration_test/app_flow_test.dart -d <dispositivo>
```

Esperado: `All tests passed!` en ambas. `app_flow_test` recorre bienvenida,
onboarding con Eco (un ingreso y un compromiso), cuentas, movimientos,
transferencia y la confirmación de pago del compromiso, y revisa los saldos.
Ambas borran los datos de Ecosaurio en ese dispositivo.

## 4. Migración con datos reales del Sprint 2

1. `git checkout feature/sprint-02`, `flutter run -d <dispositivo>`, crea una
   cuenta, un ingreso y un gasto, y cierra la app.
2. `git checkout feature/sprint-03`, `flutter run -d <dispositivo>` (sin
   borrar datos).
3. Esperado: cuentas, movimientos y saldos iguales; aparece la pestaña
   Compromisos, vacía.

## 5. Revisión manual

Con la app recién instalada (sin datos):

| # | Qué revisar | Esperado |
| --- | --- | --- |
| 1 | Comenzar en la bienvenida | Eco invita a anotar ingresos y gastos; "Omitir por ahora" lleva a las cuentas |
| 2 | Onboarding: sueldo líquido de $900.000 mensual | Queda como ingreso esperado; el saldo de la cuenta no cambia (CA12.1) |
| 3 | Onboarding: omitir los nueve grupos de gasto | No se crea nada (CA13.1) |
| 4 | Resumen del onboarding | Ingresos esperados y compromisos del mes, próximos vencimientos, marcados como estimación (CA14.1) |
| 5 | Navegación inferior | Tres secciones: Cuentas, Movimientos y Compromisos |
| 6 | Compromisos → "Con Eco" | Se puede retomar el onboarding |
| 7 | Nuevo compromiso con monto 0 o sin categoría | Se rechaza |
| 8 | Compromiso mensual con primer vencimiento el 31 de enero | En la lista aparece el 28 o 29 de febrero, luego el 31 de marzo |
| 9 | Vencimiento pasado | Aparece en "Atrasados" (CA16.5) |
| 10 | Confirmar pago de $52.000 de un compromiso de $50.000 | Se crea un gasto de $52.000; el saldo baja $52.000; el vencimiento desaparece (CA16.1) |
| 11 | Asociar un gasto que ya anotaste | No se crea otro gasto; el saldo no cambia dos veces; en Movimientos muestra "Compromiso: <nombre>" (CA16.2) |
| 12 | Eliminar el gasto asociado en Movimientos | El vencimiento vuelve a aparecer como pendiente o atrasado (CA16.4) |
| 13 | Omitir un vencimiento | Desaparece sin crear movimientos |
| 14 | Pausar y reanudar un compromiso | Pausado no muestra vencimientos; al reanudar vuelven, sin atrasados del tiempo en pausa (CA15.2) |
| 15 | Finalizar un compromiso | Pide confirmación; deja de generar vencimientos; sigue en la lista como finalizado |
| 16 | Modo avión | Todo funciona igual |

## iOS

Pendiente hasta contar con macOS y Xcode.
