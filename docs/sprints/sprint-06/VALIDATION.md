# Sprint 6 — Validación local en Android

Mismo entorno que los sprints anteriores (Flutter 3.50.2, emulador Pixel_7 o
teléfono). Se ejecuta solo cuando el propietario lo indique. Comparte la
salida de cada paso para registrarla en [REPORT.md](REPORT.md).

## 1. Preparar

```powershell
cd C:\Users\ZeR0o0\Documents\ECOSAURIO_PROJECT\EcoSaurio
git fetch origin
git checkout feature/sprint-06
git pull
flutter pub get
```

## 2. Pruebas rápidas

```powershell
cd packages/finance_core; dart test; cd ../..
cd app; flutter test
```

Esperado: `All tests passed!` (126 del dominio, 143 de la app).

## 3. Pruebas en el dispositivo

```powershell
flutter test integration_test/encryption_test.dart -d <dispositivo>
flutter test integration_test/app_flow_test.dart -d <dispositivo>
```

Esperado: `All tests passed!` en ambas. `app_flow_test` suma al recorrido del
Sprint 5 la exportación (revisa el zip sin abrir la hoja de compartir) y el
borrado de todos los datos, que vuelve a la bienvenida con una clave nueva.

## 4. Actualización con datos del Sprint 5

Sin cambios en la base (schemaVersion 5). Instalar el Sprint 6 sobre una
instalación del Sprint 5 sin borrar datos: la app abre en Inicio con los
mismos datos y un engranaje de Ajustes arriba a la derecha.

## 5. Revisión manual

| # | Qué revisar | Esperado |
| --- | --- | --- |
| 1 | Engranaje en Inicio | Abre Ajustes con Tus datos, Privacidad y Acerca de (versión 0.1.0); siguen 4 pestañas |
| 2 | Exportar mis datos | Aviso de que el archivo no tiene contraseña; luego la hoja de compartir de Android con `ecosaurio-datos-AAAA-MM-DD.zip` |
| 3 | Guardar el zip (por ejemplo en Descargas) y abrirlo | Trae `ecosaurio.json`, `movimientos.csv` y `LEEME.txt`; el CSV abre en Excel con columnas separadas y tildes bien (CA25.3) |
| 4 | Cancelar la hoja de compartir | No aparece error. Al cerrar y volver a abrir la app no queda ningún `ecosaurio-datos-*.zip` en `cache/` ni en `cache/share_plus/` (`adb shell run-as <paquete> ls -R cache`) |
| 5 | Borrar todos mis datos, Cancelar en el primer aviso | No se borra nada |
| 6 | Continuar | Pantalla con "Exportar antes" y el campo para escribir BORRAR; el botón rojo sigue deshabilitado hasta escribirlo (CA26.1) |
| 7 | Escribir BORRAR y confirmar | Carga breve y vuelve la bienvenida; al pasarla, no hay cuentas ni movimientos (CA26.2, CA26.3) |
| 8 | Política de privacidad | Se lee completa, con su fecha de versión (CA28.1) |
| 9 | Presupuesto excedido | Dice "Superaste el límite por $X" |
| 10 | Permisos de la app instalada (`adb shell dumpsys package <paquete>`) | Sin permisos nuevos frente al Sprint 5 en la versión release |
| 11 | Modo avión | Todo funciona igual, incluida la exportación |

La pantalla de clave faltante no se puede provocar a mano sin perder los
datos del emulador; la cubren pruebas automáticas sobre una base cifrada real.

## iOS

Pendiente hasta contar con macOS y Xcode.
