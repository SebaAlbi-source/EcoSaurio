# Sprint 5 — Validación local en Android

Mismo entorno que los sprints anteriores (Flutter 3.50.2, emulador Pixel_7 o
teléfono). Se ejecuta solo cuando el propietario lo indique. Comparte la
salida de cada paso para registrarla en [REPORT.md](REPORT.md).

## 1. Preparar

```powershell
cd C:\Users\ZeR0o0\Documents\ECOSAURIO_PROJECT\EcoSaurio
git fetch origin
git checkout feature/sprint-05
git pull
flutter pub get
```

## 2. Pruebas rápidas

```powershell
cd packages/finance_core; dart test; cd ../..
cd app; flutter test
```

Esperado: `All tests passed!` (126 del dominio, 121 de la app).

## 3. Pruebas en el dispositivo

```powershell
flutter test integration_test/encryption_test.dart -d <dispositivo>
flutter test integration_test/app_flow_test.dart -d <dispositivo>
```

Esperado: `All tests passed!` en ambas. `app_flow_test` suma al recorrido del
Sprint 4 un presupuesto de Alimentación y una meta con un aporte de $100.000
movido entre cuentas: el total de cuentas no cambia, el gasto del mes
tampoco, e Inicio muestra lo apartado para metas. Ambas borran los datos de
Ecosaurio en ese dispositivo.

## 4. Actualización con datos del Sprint 4

La base pasa de schemaVersion 4 a 5. Instalar el Sprint 5 sobre una
instalación del Sprint 4 sin borrar datos: la app abre en Inicio, los datos
siguen iguales y aparecen las tarjetas Presupuestos y Metas vacías.

## 5. Revisión manual

| # | Qué revisar | Esperado |
| --- | --- | --- |
| 1 | Inicio | Tarjetas Presupuestos y Metas al final, cada una abre su pantalla; siguen 4 pestañas |
| 2 | Presupuesto de Alimentación de $200.000 con $150.000 de gastos del mes | "$150.000 de $200.000 · 75 %" y "Te quedan $50.000" (CA20.1) |
| 3 | Gastos de $230.000 | 115 %, "Te pasaste por $30.000", estado excedido (CA20.2); desde 80 %, "cerca del límite" |
| 4 | Cambiar el límite a $250.000 y volver a noviembre | Noviembre conserva $200.000 (CA20.3) |
| 5 | Compromiso pendiente de Alimentación | Se ve aparte "y $X por pagar"; el consumo no cambia (CA20.4) |
| 6 | Transferencias y gastos de otras categorías | No cuentan en el presupuesto (CA20.5) |
| 7 | Meta de $1.000.000 al 30 jun 2027 con $300.000 aportados | 30 %, "Falta $700.000", "$100.000 al mes" (CA21.1) |
| 8 | Aporte de $100.000 moviendo dinero a la cuenta de la meta | Aparece una transferencia; saldos cambian, total igual; no es ingreso ni gasto (CA21.2) |
| 9 | Retirar más de lo ahorrado | Se rechaza con un mensaje claro (CA21.3) |
| 10 | Llegar al objetivo, cumplir y reabrir | La app lo indica; pasa a cumplidas y vuelve a activas (CA21.4) |
| 11 | Eliminar un aporte con transferencia | Desaparece también la transferencia; los saldos vuelven (CA21.5) |
| 12 | Aportar sin mover dinero | El disponible no cambia; aparece "De tus cuentas, $X está apartado para metas" (CA21.6) |
| 13 | Montos de 7 dígitos en tarjetas y listas | Nada se corta ni se monta |
| 14 | Modo avión | Todo funciona igual |

## iOS

Pendiente hasta contar con macOS y Xcode.
