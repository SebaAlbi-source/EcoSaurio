# ECOSAURIO — Arquitectura

**Código:** ECO-DOC-006 · **Versión:** 1.0 · **Estado:** Aprobada el 2026-12-08

## 1. Principio

La app funciona primero sin conexión: la base de datos del teléfono es la
fuente de verdad. La nube (MVP 2) solo copia y reparte los datos de quien tenga
cuenta. Las reglas financieras viven en un paquete Dart puro que no puede
depender de la interfaz ni de la base.

## 2. Capas

```
Presentación   app/lib/features/<módulo>/presentation   Pantallas, Eco y Saurio, gráficos
     │                                                   Solo muestra y envía acciones
     ▼
Aplicación     app/lib/features/<módulo>/application    Casos de uso y estado (Riverpod)
     │
     ▼
Dominio        packages/finance_core                    Money, reglas, cálculos. Dart puro
     ▲
     │ implementa contratos del dominio
Datos          app/lib/features/<módulo>/data           Repositorios + Drift (SQLite cifrada)
               app/lib/core/persistence                 Apertura cifrada, claves
```

- El dominio no depende de nadie. `tool/check_boundaries.sh` falla si
  `finance_core` importa Flutter, Drift o Riverpod, o si usa `double`.
- La presentación nunca hace cálculos de dinero; formatear (`MoneyFormat`) sí
  es presentación.
- Un módulo no importa la capa `data` de otro módulo; se comunican por el
  dominio o por la capa de aplicación.

## 3. Stack

| Pieza | Elección | ADR |
| --- | --- | --- |
| App | Flutter 3.50.2 (Dart 3.14) | [0001](adr/0001-flutter.md) |
| Capas y dominio | `finance_core` en Dart puro | [0002](adr/0002-capas-y-dominio.md) |
| Dinero | Enteros en unidad mínima (`Money`) | [0003](adr/0003-dinero-entero.md) |
| Base local | Drift + SQLite3 Multiple Ciphers en modo SQLCipher 4 | [0004](adr/0004-cifrado-base-local.md) |
| Sincronización (MVP 2) | Supabase, cola de salida, sin pérdida silenciosa | [0005](adr/0005-sincronizacion.md) |
| Personajes | Pixel art desde las hojas de sprites | [0006](adr/0006-personajes-pixel-art.md) |
| Detección automática | Fuera del MVP; origen y confirmación preparados | [0007](adr/0007-deteccion-automatica.md) |
| Estado e inyección | Riverpod 3 | 0001 |
| Navegación | go_router | 0001 |
| Gráficos | Sin librería: barras simples con widgets de Flutter (D7 del Sprint 4, regla 7) | — |

## 4. Módulos del MVP 1

`onboarding`, `accounts`, `movements`, `commitments`, `dashboard`, `budgets`,
`goals`, `mascots`, `settings` (incluye exportar y borrar datos). Cada uno se
crea en su sprint.

## 5. Fechas y períodos

- Fecha de un movimiento: fecha local sin hora (`YYYY-MM-DD`).
- Marcas técnicas (creación, modificación): UTC.
- Mes = mes calendario en `America/Santiago`, hasta que el producto decida otra
  cosa (RN-010).

## 6. Pruebas

| Nivel | Dónde | Qué |
| --- | --- | --- |
| Unitarias de dominio | `packages/finance_core/test` | Toda regla financiera. Meta 90 % de cobertura |
| Persistencia | `app/test/core/persistence` y `features/*/data` | Contra SQLite cifrada real en archivos temporales |
| Widgets | `app/test` | Cada pantalla |
| Integración en dispositivo | `app/integration_test` | Cifrado, flujos principales |

La integración continua (`.github/workflows/ci.yml`) corre en cada PR:
originales intactos, límites de arquitectura, código generado al día, formato,
análisis estático y todas las pruebas.

## 7. Plataformas

- Android: minSdk el de Flutter 3.50. Respaldos automáticos desactivados
  (ver `SECURITY_PRIVACY.md`).
- iOS: requiere macOS con Xcode para compilar. Las pruebas en dispositivo de
  iOS no pueden correr en Linux.
