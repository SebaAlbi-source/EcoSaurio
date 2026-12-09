# 0008 — Firma de publicación de Android

**Estado:** Aprobada (2026-12-09)

## Contexto
Se publicará un APK preliminar en GitHub Releases. Android solo instala una
actualización encima de la anterior si ambas tienen la misma firma; cambiar de
firma obliga a desinstalar la app y se pierden los datos locales.

## Decisión
- La app se firma desde la primera publicación con una clave oficial propia,
  no con la de debug.
- La clave (`.jks`) y sus contraseñas viven solo en el PC del propietario,
  fuera del repositorio, con respaldo en un lugar seguro.
- `app/android/app/build.gradle.kts` lee la firma de `app/android/key.properties`
  (ignorado por Git). Sin ese archivo, el build release usa la firma de debug,
  para que CI y el desarrollo sigan funcionando.

## Consecuencias
- Perder la clave impide publicar actualizaciones compatibles.
- Al pasar a Google Play se evaluará Play App Signing con esta misma clave.
