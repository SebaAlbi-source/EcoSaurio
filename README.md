# Ecosaurio

App móvil de finanzas personales para Android e iOS, con dos guías: **Eco**,
que ayuda a registrar y organizar, y **Saurio**, que analiza y encuentra
oportunidades de ahorro.

> Estado: Sprint 0. Esqueleto técnico listo; funcionalidades del producto
> pendientes de aprobación del Sprint 1.

## Estructura

```
app/                  App Flutter (Android e iOS)
  lib/app/            Raíz, tema y rutas
  lib/core/           Formato, tema, persistencia cifrada
  lib/features/       Módulos del MVP (uno por carpeta, desde el Sprint 1)
  test/               Pruebas unitarias y de widgets
  integration_test/   Pruebas en dispositivo (cifrado)
packages/finance_core Dominio financiero en Dart puro
backend/supabase/     Nube del MVP 2 (vacío por ahora)
assets/               Originales de referencia de Eco, Saurio y la marca
docs/                 Producto, arquitectura, ADR, sprints
tool/                 Scripts de verificación
```

## Requisitos

- Flutter 3.50.2 (fijado en `.fvmrc`; se recomienda [FVM](https://fvm.app)).
- Android Studio con un emulador, para Android.
- macOS con Xcode, para compilar y probar en iOS.

## Primeros pasos

```bash
flutter pub get
(cd packages/finance_core && dart test)
(cd app && flutter test)
(cd app && flutter run)
```

Validación del cifrado en un dispositivo:

```bash
cd app
flutter test integration_test/encryption_test.dart -d <dispositivo>
```

## Ramas

- `main`: versiones estables.
- `develop`: integración de lo aprobado.
- `feature/<historia>`: trabajo diario, con PR hacia `develop`.

## Documentación

Empieza por [docs/README.md](docs/README.md). Las reglas permanentes del
proyecto están en [CLAUDE.md](CLAUDE.md).
