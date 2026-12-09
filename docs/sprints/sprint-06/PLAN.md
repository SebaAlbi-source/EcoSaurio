# Sprint 6 — Privacidad y ajustes

**Versión:** 1.0 · **Fecha:** 2026-12-09
**Estado:** Aprobado por el propietario el 2026-12-09, tal cual, con las
decisiones D1 a D7 y el cambio de texto de la sección 12.

## 0. Propuesta de orden

El backlog junta en el Sprint 6 siete historias de dos temas distintos:
Eco y Saurio (US-22 a US-24, P2) y privacidad (US-25 a US-28, P1). Es casi el
doble de lo que entró en los sprints anteriores, y los dos temas necesitan
revisiones distintas del propietario (textos y recortes de sprites por un
lado; textos legales y borrado por otro).

**[D1] Propuesta:** dividirlo.

- **Sprint 6, Privacidad y ajustes:** US-25, US-26, US-27 y US-28. Son P1 y
  la Ley 21.719 ya rige. Con esto el MVP 1 queda completo en lo obligatorio.
- **Sprint 7, Eco y Saurio:** US-22, US-23 y US-24, con el catálogo de
  diálogos (`CHARACTER_VOICE.md`) y la decisión sobre dinolujos. Se planifica
  y aprueba aparte, al cerrar el Sprint 6.

El resto de este plan describe el Sprint 6 dividido.

## 1. Objetivo

Que la persona pueda llevarse todos sus datos, borrarlos por completo, leer en
lenguaje simple qué hace la app con ellos, y que nunca pierda datos en
silencio si el teléfono pierde la clave de la base.

## 2. Alcance

**Incluye:** pantalla Ajustes · US-25 Exportar · US-26 Borrar todo ·
US-27 Aviso si falta la clave · US-28 Política de privacidad.

**No incluye:** importar datos, respaldos automáticos, bloqueo con huella,
ocultar contenido en el selector de apps, cuentas o nube (MVP 2), Eco y
Saurio (Sprint 7).

## 3. Ajustes

- **[D2]** Se entra desde un ícono de engranaje en la barra de Inicio. Se
  mantienen las 4 pestañas.
- Secciones: **Tus datos** (Exportar, Borrar todo), **Privacidad** (Política
  de privacidad) y **Acerca de** (versión de la app).

## 4. Exportar mis datos (US-25)

**[D3] Formato:** un archivo `.zip` con:

| Archivo | Contenido |
| --- | --- |
| `ecosaurio.json` | Todo: cuentas, categorías, movimientos, transferencias, compromisos y sus vencimientos resueltos, presupuestos y límites, metas y aportes, con ids, fechas y estado (incluidos los eliminados lógicamente, marcados). Versión del formato y del esquema |
| `movimientos.csv` | Movimientos confirmados, legibles en Excel: fecha, tipo, monto, cuenta, categoría, descripción |
| `LEEME.txt` | Qué contiene cada archivo, en español simple |

- Montos como enteros en pesos (nunca decimales). Separador `;` y UTF-8 con
  BOM en el CSV para que Excel en español lo abra bien.
- **No incluye** la clave de la base ni `change_log` técnico. Sí incluye lo
  necesario para una futura importación.
- **Entrega:** la hoja de compartir del sistema (guardar en Archivos, Drive,
  correo, etc.). Requiere una dependencia nueva, `share_plus` (paquete
  oficial de la comunidad Flutter); se justifica en un ADR.
- **[D4] Protección:** el archivo **no va cifrado** (si la persona olvida una
  contraseña, pierde sus datos). Antes de exportar se avisa: "Este archivo no
  está protegido. Guárdalo en un lugar seguro". El archivo temporal se borra
  después de compartir.
- Toda la lectura y el armado del JSON y el CSV se prueban sin interfaz.

## 5. Borrar todos mis datos (US-26)

- **[D5] Confirmación doble:** primer diálogo que explica qué se borra y
  ofrece exportar antes; segundo paso donde se escribe **BORRAR** para
  habilitar el botón.
- Se cierra la base, se borra el archivo (y sus archivos `-wal` y `-shm`),
  se borra la clave del Keystore/Keychain y la app vuelve a la bienvenida,
  como recién instalada.
- Si algo falla a medio camino, se informa sin decir que se borró. Se prueba
  que, tras borrar, una nueva base arranca vacía y con clave nueva.

## 6. Aviso si falta la clave (US-27, ADR 0004)

Hoy, si existe la base pero no su clave (por ejemplo, tras restaurar un
respaldo de iPhone en otro equipo), la app lanza `DatabaseKeyMissingError`
y no muestra una pantalla propia.

**[D6]** Pantalla clara, sin personajes ni humor:

- Explica qué pasó en simple: "Tus datos están en este teléfono, pero
  protegidos con una clave que ya no está disponible. No borramos nada".
- **Reintentar:** vuelve a intentar abrir (por si el Keystore estaba
  bloqueado).
- **Empezar de cero:** borra la base que no se puede leer y crea una nueva,
  con la misma confirmación doble de US-26.
- Se explica que, si tiene un archivo exportado, lo guarde, porque la
  importación llegará más adelante.
- Nunca se borra nada sin esa confirmación. Se prueba con un almacén de
  claves simulado.

## 7. Política de privacidad (US-28)

- Pantalla en la app con texto simple: qué datos guarda, dónde (solo en el
  teléfono, cifrados), qué no hace (no envía nada a internet, no vende ni
  comparte datos, no usa publicidad), cómo exportar y borrar, derechos según
  la Ley 21.719 y fecha de la versión.
- **[D7]** Redacto un borrador para que lo revises. Es un texto informativo
  para el MVP 1 local; **antes de publicar en tiendas necesita revisión
  legal**, que queda anotada como tarea abierta.
- El texto vive en el código como constante versionada y se copia en
  `docs/PRIVACY_POLICY.md`.

## 8. Datos

Sin cambios de esquema (sigue schemaVersion 5).

## 9. Criterios de aceptación

- **CA25.1** Exportar con datos de todos los módulos genera un zip con
  `ecosaurio.json`, `movimientos.csv` y `LEEME.txt`.
- **CA25.2** El JSON contiene cada registro de cada tabla de negocio, con
  montos enteros; los eliminados aparecen marcados.
- **CA25.3** El CSV abre con columnas separadas y tildes correctas; las
  transferencias aparecen como tales.
- **CA25.4** La clave de la base no aparece en ningún archivo exportado.
- **CA25.5** Exportar con la app vacía funciona y lo dice en el LEEME.
- **CA26.1** Sin escribir BORRAR, el botón de borrar está deshabilitado.
- **CA26.2** Tras borrar no quedan el archivo de la base ni la clave, y la app
  muestra la bienvenida.
- **CA26.3** Tras borrar, la app crea una base nueva, cifrada y vacía.
- **CA27.1** Con base existente y sin clave, aparece la pantalla de aviso y la
  base sigue intacta.
- **CA27.2** Reintentar con la clave disponible abre los datos.
- **CA27.3** Empezar de cero exige la confirmación doble.
- **CA28.1** La política se abre desde Ajustes y muestra su fecha de versión.

## 10. Pruebas

| Nivel | Qué cubre |
| --- | --- |
| Unitarias (app, sin interfaz) | Armado del JSON y del CSV, LEEME, ausencia de la clave |
| Persistencia | Borrar base y clave; base nueva tras borrar; clave faltante |
| Widgets | Ajustes, flujo de exportar (con la hoja de compartir simulada), confirmación doble, pantalla de clave faltante, política |
| Integración Android | Exportar y borrar todo en el dispositivo; la app vuelve a la bienvenida |

## 11. Decisiones

| # | Pregunta | Propuesta |
| --- | --- | --- |
| D1 | ¿Todo el Sprint 6 junto? | Dividir: Sprint 6 privacidad y ajustes; Sprint 7 Eco y Saurio |
| D2 | ¿Dónde va Ajustes? | Engranaje en la barra de Inicio; 4 pestañas |
| D3 | ¿Formato de exportación? | Zip con JSON completo, CSV de movimientos y LEEME; hoja de compartir con `share_plus` |
| D4 | ¿Se cifra el archivo exportado? | No; aviso claro antes de exportar |
| D5 | ¿Cómo se confirma el borrado? | Dos pasos; el segundo pide escribir BORRAR |
| D6 | ¿Qué hacer si falta la clave? | Pantalla con Reintentar y Empezar de cero (confirmación doble); nunca borrar en silencio |
| D7 | ¿Texto de la política? | Borrador mío para tu revisión; revisión legal antes de publicar en tiendas |

## 12. Discrepancia encontrada

El borrador de diálogos (`CHARACTER_VOICE.md`, regla R-01) prohíbe "te
pasaste", pero el plan aprobado del Sprint 5 usa "Te pasaste por $X" en
presupuestos excedidos, y así quedó en la app. Propuesta: cambiarlo a
"Superaste el límite por $X" en el Sprint 6, como ajuste menor de texto.

## 13. Definición de terminado

Igual que los sprints anteriores: criterios cubiertos por pruebas en CI,
validación en Android cuando el propietario lo indique, documentación al día
(SECURITY_PRIVACY, ADR de `share_plus`, PRIVACY_POLICY, USER_STORIES,
BACKLOG, REPORT, VALIDATION) y PR con CI en verde.
