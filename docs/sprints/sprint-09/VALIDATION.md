# Sprint 9 — Validación local en Android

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

Esperado: `All tests passed!` (138 del dominio, 195 de la app y las dos de
integración). Las de integración borran los datos del dispositivo: usar un
emulador sin datos reales.

## 3. Recorrido

Sin cambios en la base (schemaVersion 6). Para ver la bienvenida y el
onboarding nuevos, usar Ajustes › Borrar todos mis datos en el emulador.

1. Bienvenida: Eco y Saurio juntos, con sus frases nuevas.
2. «Comenzar» › «Empezar». Paso 1 de 3: «Siguiente» sin monto muestra el
   error; con «Desglosar», la suma de las partes es el total.
3. Paso 2 de 3: marcar Vivienda, poner monto y día. Sin nada marcado, el
   botón dice «Omitir».
4. Paso 3 de 3: Eco y Saurio juntos, estimación del mes y próximos
   vencimientos. «Listo» lleva a Inicio.
5. Inicio: disponible arriba, luego Saurio con un solo mensaje, hasta 3
   pagos con «Ya lo pagué» y el resumen. «Ver más» muestra categorías,
   presupuestos y metas.
6. Crear una cuenta y un movimiento: el mensaje de Saurio cambia.
7. Una meta: aportar hasta llegar al objetivo muestra la celebración; al
   salir y volver, ya no aparece.
8. Metas, Presupuestos y Movimientos sin datos muestran un personaje con su
   frase.
9. Movimientos › Pagos pendientes › «Con Eco» retoma el onboarding.
