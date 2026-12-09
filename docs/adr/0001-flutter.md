# 0001 — Flutter para Android e iOS

**Estado:** Aprobada (2026-12-08)

## Contexto
Una sola persona o equipo chico debe entregar la app en Android e iOS, con
personajes animados fieles a sus originales y funcionamiento sin conexión.

## Decisión
Flutter 3.50.2 (Dart 3.14), con Riverpod 3 para estado e inyección de
dependencias y go_router para navegación. Versión fijada en `.fvmrc`.

## Alternativas descartadas
- React Native + Expo: viable, pero más dependencia de librerías externas para
  animación y base local.
- Kotlin Multiplatform + Compose: interfaz compartida menos madura en iOS.
- Nativo: dos apps, doble costo.
- Ionic/Capacitor: rendimiento y uso sin conexión inferiores.

## Consecuencias
- Un solo código; interfaz idéntica en ambos sistemas.
- La lectura de notificaciones en Android (post MVP) necesitará un módulo
  nativo pequeño en Kotlin.
- Compilar para iOS requiere macOS con Xcode.
