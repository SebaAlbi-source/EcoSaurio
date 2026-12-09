# Sprint 4 — Validación local en Android

Mismo entorno que los sprints anteriores (Flutter 3.50.2, emulador Pixel_7 o
teléfono). Se ejecuta solo cuando el propietario lo indique. Comparte la
salida de cada paso para registrarla en [REPORT.md](REPORT.md).

## 1. Preparar

```powershell
cd C:\Users\ZeR0o0\Documents\ECOSAURIO_PROJECT\EcoSaurio
git fetch origin
git checkout feature/sprint-04
git pull
flutter pub get
```

## 2. Pruebas rápidas

```powershell
cd packages/finance_core; dart test; cd ../..
cd app; flutter test
```

Esperado: `All tests passed!` (100 del dominio, 93 de la app).

## 3. Pruebas en el dispositivo

```powershell
flutter test integration_test/encryption_test.dart -d <dispositivo>
flutter test integration_test/app_flow_test.dart -d <dispositivo>
```

Esperado: `All tests passed!` en ambas. `app_flow_test` recorre bienvenida,
onboarding, Inicio, cuentas, movimientos, transferencia y pago de un
compromiso, y revisa el dinero disponible y el resumen del mes. Ambas borran
los datos de Ecosaurio en ese dispositivo.

## 4. Actualización con datos del Sprint 3

Sin cambios en la base (schemaVersion 4). Instalar el Sprint 4 sobre una
instalación del Sprint 3 sin borrar datos: la app abre en Inicio y los datos
siguen iguales.

## 5. Revisión manual

| # | Qué revisar | Esperado |
| --- | --- | --- |
| 1 | Abrir la app | Abre en Inicio; navegación con Inicio, Cuentas, Movimientos y Compromisos |
| 2 | Terminar u omitir el onboarding | Lleva a Inicio |
| 3 | Cuenta de $500.000, sueldo esperado de $900.000 el día 30 y arriendo de $300.000 atrasado | Disponible $1.100.000, con desglose $500.000 / $900.000 / $300.000 (CA18.1) |
| 4 | Confirmar el arriendo por $310.000 | Disponible $1.090.000 (CA18.2) |
| 5 | Anotar a mano un gasto parecido a un compromiso pendiente | Inicio sugiere "¿Ya pagaste …?"; al asociarlo, la sugerencia desaparece y el disponible sube (CA18.3) |
| 6 | Compromisos mayores que el saldo | Disponible negativo con "Te faltarían $X…" (CA18.4) |
| 7 | Desactivar una cuenta, pausar un compromiso, omitir un vencimiento | No cuentan en el disponible (CA18.5) |
| 8 | Resumen del mes | Ingresos, gastos (fijos y variables), balance y compromisos sin pagar; las transferencias no cuentan (CA17.1, CA17.3) |
| 9 | Flecha al mes anterior | Solo lo de ese mes y sin dinero disponible; la flecha siguiente no pasa del mes actual (CA17.2) |
| 10 | Gastos por categoría | Barras de mayor a menor, porcentajes que suman 100 y una frase que explica el mayor gasto (CA19.1) |
| 11 | Mes sin gastos | "No hay gastos en este mes." (CA19.2) |
| 12 | Saurio en Inicio | Pixel art nítido, sin mensajes propios |
| 13 | Modo avión | Todo funciona igual |

## iOS

Pendiente hasta contar con macOS y Xcode.
