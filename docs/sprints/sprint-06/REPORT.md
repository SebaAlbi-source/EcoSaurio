# Sprint 6 — Informe: Privacidad y ajustes

**Fecha:** 2026-12-09 · **Rama:** `feature/sprint-06`

## 1. Qué se hizo

| Historia | Resultado |
| --- | --- |
| US-25 Exportar mis datos | Zip con `ecosaurio.json` (todas las tablas de negocio, eliminados marcados, montos enteros, versión de formato y esquema), `movimientos.csv` para Excel y `LEEME.txt`. Aviso de archivo sin contraseña antes de exportar; hoja de compartir del sistema; el zip temporal se borra siempre (D3, D4) |
| US-26 Borrar todos mis datos | Confirmación doble: aviso y luego escribir BORRAR. Cierra la conexión, borra la base con sus archivos auxiliares y la clave, abre una base nueva y vuelve a la bienvenida (D5) |
| US-27 Aviso si falta la clave | Pantalla propia, sin borrar nada: Reintentar, o Empezar de cero con la misma confirmación doble (D6) |
| US-28 Política de privacidad | Pantalla en Ajustes con texto simple y fecha de versión; el mismo texto en `docs/PRIVACY_POLICY.md`, verificado por una prueba (D7) |

Además: pantalla **Ajustes** desde un engranaje en Inicio (D2) y el texto de
presupuesto excedido cambia a "Superaste el límite por $X" (sección 12 del
plan). Eco y Saurio pasan al Sprint 7 (D1). Sin cambios en la base.

## 2. Archivos principales

- Ajustes: `app/lib/features/settings/` (`DataExport`, `ExportService`,
  `ZipSharer`, `DataEraser`, `PrivacyPolicy` y sus pantallas).
- Base: `DatabaseFiles` en `core/persistence/database_provider.dart`,
  `DatabaseKeyStore.delete`.
- App: `ecosaurio_app.dart` (clave faltante y carga durante el borrado),
  `router.dart`, `core/app_info.dart`.
- Dependencias: `share_plus` y `archive` ([ADR 0009](../../adr/0009-exportacion-de-datos.md)).
- Pruebas: `app/test/features/settings/`, `app/test/core/app_info_test.dart`,
  `integration_test/app_flow_test.dart`.
- Documentación: PLAN, VALIDATION, este informe, PRIVACY_POLICY,
  SECURITY_PRIVACY, ADR 0009, BUSINESS_RULES (texto de RN-011),
  USER_STORIES, BACKLOG.

## 3. Pruebas

### 3.1 Local (Linux) y CI

| Prueba | Estado |
| --- | --- |
| Dominio: 126 pruebas (sin cambios) | Aprobada en local; CI en el PR |
| App: 142 pruebas (21 nuevas: exportación con datos de todos los módulos, CSV, zip, ausencia de la clave, archivo temporal; borrado y clave faltante sobre base cifrada real; pantallas de Ajustes, exportar, borrar y clave faltante; versión y política sincronizadas) | Aprobada en local; CI en el PR |
| Formato, análisis, límites, codegen, originales | Aprobada en local; CI en el PR |

### 3.2 Android local ([VALIDATION.md](VALIDATION.md))

Pendiente: se ejecuta cuando el propietario lo indique.

### 3.3 iOS

Pendiente (sin entorno macOS).

## 4. Errores encontrados

- Cerrar la base con `close()` mientras había pantallas observando datos no
  terminaba nunca: Riverpod pausa las consultas sin pantalla y Drift espera
  a que todas terminen. Ahora, durante el borrado, la app muestra solo la
  carga y se cierra la conexión directamente antes de borrar el archivo.

## 5. Decisiones pendientes

- Revisión legal de la política de privacidad antes de publicar en tiendas.
- Sprint 7: aprobar el catálogo de diálogos (PR 3) y la regla de "dinero
  para gustos".

## 6. Siguientes pasos

1. Validación en Android cuando el propietario lo indique.
2. Revisión y merge del PR del Sprint 6.
3. Plan del Sprint 7 (Eco y Saurio) para aprobación.
