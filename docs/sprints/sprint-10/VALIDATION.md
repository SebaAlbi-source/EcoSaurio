# Sprint 10 — Validación local en Android

Mismo entorno que los sprints anteriores (Flutter 3.50.2, emulador Pixel_7 o
teléfono).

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
flutter test integration_test/app_flow_test.dart -d <dispositivo>
```

Esperado: `All tests passed!` (152 del dominio y 198 de la app).

## 3. Recorrido

Sin cambios en la base (schemaVersion 6).

1. Inicio › «Ver dinoanálisis»: Saurio, rango de fechas y «Mayor gasto».
2. Con menos de 28 días de datos: Saurio pide más historia y no compara.
3. Con historia (gastos del mes pasado): cambios con «Dato» e idea de ahorro
   con «Estimado».
4. Tocar un cambio: Movimientos filtrado por esa categoría y fechas;
   «Limpiar» quita el filtro.
5. «Ver más» › «Dinoanálisis de Saurio» abre la misma pantalla.
