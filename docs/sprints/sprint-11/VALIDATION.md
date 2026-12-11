# Validación única en Android — Sprints 8 a 11

Una sola pasada para lo construido desde la última validación (Sprint 7).
Flutter 3.50.2, emulador Pixel_7 o teléfono. Comparte la salida de cada
paso para registrarla en los informes.

## 1. Preparar

```powershell
cd C:\Users\ZeR0o0\Documents\ECOSAURIO_PROJECT\EcoSaurio
git fetch origin
git checkout develop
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

Esperado: `All tests passed!` (157 del dominio, 201 de la app y las dos de
integración). Las de integración borran los datos del dispositivo: usar un
emulador sin datos reales.

## 3. Recorrido manual

Sin cambios en la base desde el Sprint 7 (schemaVersion 6). Para ver la
bienvenida nueva, usar Ajustes › Borrar todos mis datos.

**Sprint 8 — formularios y pagos**
1. Nuevo gasto: fichas de categoría, cuenta y fecha; Guardar visible con el
   teclado abierto; guardar sin monto salta al campo y Eco duda.
2. Pagos pendientes: tarjetas con estado y «Ya lo pagué».

**Sprint 9 — onboarding e Inicio**
3. Bienvenida con Eco y Saurio; onboarding en 3 pasos con «Desglosar».
4. Inicio: disponible, Saurio, hasta 3 pagos y «Ver más».
5. Meta alcanzada: celebración una sola vez. Pantallas vacías con
   personaje.

**Sprint 10 — dinoanálisis**
6. «Ver dinoanálisis»: mayor gasto, cambios con «Dato», idea con
   «Estimado»; tocar un cambio filtra Movimientos.

**Sprint 11 — dinolujos**
7. Tarjeta «Dinolujos» con «¿Cómo se calculó?»; las líneas suman el
   resultado. Con una meta grande, «No alcanza este mes».
8. Mes anterior en Inicio › «Ver más» › dinoanálisis: sin dinolujos.
