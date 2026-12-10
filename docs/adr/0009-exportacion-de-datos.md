# 0009 — Exportación de datos: zip y hoja de compartir

**Estado:** Aprobada (2026-12-09, plan del Sprint 6, D3 y D4)

## Contexto
La Ley 21.719 exige que la persona pueda acceder a sus datos y llevárselos.
En el MVP 1 todo vive en el teléfono, cifrado, y la exportación es además la
forma oficial de respaldo (`SECURITY_PRIVACY.md`).

## Decisión
- Un archivo `.zip` con `ecosaurio.json` (todas las tablas de negocio, con
  versión de formato y de esquema), `movimientos.csv` (para Excel: `;`,
  UTF-8 con BOM) y `LEEME.txt`.
- El archivo no va cifrado: una contraseña olvidada haría perder los datos.
  Se avisa antes de exportar.
- La clave de la base y el `change_log` técnico no se exportan.
- El zip se escribe en la carpeta temporal, se entrega con la hoja de
  compartir del sistema y se borra al volver.
- `share_plus` guarda su propia copia en `<temporal>/share_plus/` para que
  la app elegida la lea; no se puede borrar al volver porque esa app puede
  seguir leyéndola. Ecosaurio borra esas copias al abrir la app, antes de
  cada exportación y al borrar todos los datos (`ExportLeftovers`).
  Encontrado en la validación en Android del Sprint 6.

## Dependencias nuevas
| Paquete | Para qué | Por qué este |
| --- | --- | --- |
| `share_plus` | Abrir la hoja de compartir de Android e iOS | Paquete oficial de Flutter Community (plus_plugins); escribir los canales nativos a mano sería más código y más riesgo. No pide permisos nuevos |
| `archive` | Armar el zip | Dart puro, sin código nativo; es la librería de compresión de referencia en Dart |

`share_plus` trae como dependencias transitivas los plugins de
`url_launcher` (usados solo en escritorio y web). En la validación del
Sprint 6, la app de depuración pidió los mismos permisos que antes más
`DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`, un permiso interno de nivel firma
que agrega AndroidX y que ninguna otra app puede usar.

## Consecuencias
- La importación desde este archivo queda para más adelante; el formato
  lleva su versión para poder leerlo.
- Si se pide un archivo protegido, se evalúa un zip con contraseña en un ADR
  nuevo.
