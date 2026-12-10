# Sprint 7 — Eco y Saurio cobran vida

**Versión:** 0.4 · **Fecha:** 2026-12-10
**Estado:** Aprobado por el propietario el 2026-12-10.

Base: documento «EcoSaurio — Mejoras de experiencia, personalidad y
animaciones» y el plan técnico y visual del 2026-12-10 (tareas T01 a T10 y
T27). Decisiones D1 a D6 cerradas el 2026-12-10 (sección 11).

## 1. Objetivo

Que Eco acompañe al usuario en **todos los formularios**, con una frase
distinta cada vez, y dejar listos los componentes reutilizables de
personajes y diálogos que usarán los sprints 8 a 10. Además, aplicar el
nombre «Pagos pendientes» y los arreglos rápidos de montos.

## 2. Alcance

**Incluye:**

- Las 7 poses nuevas como originales oficiales y todas las animaciones de
  las hojas existentes exportadas para la app.
- Componentes: poses con nombre, animación ampliada, globo de diálogo,
  encabezado de Eco para formularios y escena de Eco y Saurio juntos.
- Catálogo de diálogos y selector (frase distinta cada vez).
- Eco en el encabezado de los 11 formularios de la app.
- 4 pestañas: la de «Compromisos» pasa a «Metas y ahorro» (metas y
  presupuestos) y «Pagos pendientes» queda como pestaña interna de
  Movimientos; «Compromiso» desaparece de los textos.
- Campo de monto sin «0» inicial y con puntos de miles al escribir.

**No incluye** (sprints 8 a 10): rediseño de campos con fichas, celebración
después de guardar, nuevo onboarding, Inicio simplificado, consejos de
Saurio, tarjetas de estado en Pagos pendientes.

## 3. Poses y animaciones

### 3.1 Poses nuevas aprobadas

| Archivo | Animación en la app | Cuadros |
| --- | --- | --- |
| `eco-libreta.png` | `eco.notebook` | 4 |
| `eco-senalando.png` | `eco.point` | 4 |
| `eco-saludo.png` | `eco.wave` | 4 (tal como está, por decisión del propietario) |
| `saurio-lupa.png` | `saurio.magnifier` | 4 |
| `saurio-grafico.png` | `saurio.chart` | 4 |
| `saurio-calendario.png` | `saurio.calendar` | 4 |
| `saurio-alcancia.png` | `saurio.piggyBank` | 4 |

- Se agregan a `assets/sprites/<personaje>/ext/` como originales, con su
  huella en `ORIGINALS.sha256`. No se editan.
- `tool/sprites/extract_frames.py` aprende a leer estas tiras: recorta cada
  cuadro, quita el fondo blanco o cuadriculado y reduce al tamaño de los
  cuadros de la hoja (unos 160 px) con vecino más cercano. Sin redibujar.
- Se generan gifs de revisión para que los apruebes antes de usarlos.

### 3.2 Animaciones de las hojas existentes

Se exportan las filas que hoy no se usan: Eco 1 a 8 y Saurio 1 a 8 (hoy solo
están Eco 5 y Saurio 4). Total en la app: 16 + 7 = 23 animaciones.

## 4. Componentes

| Componente | Qué hace |
| --- | --- |
| `CharacterPose` | Nombre de cada animación (`eco.notebook`, `saurio.calendar`…) y sus cuadros |
| `SpriteAnimation` | Además de lo actual: reproducir una vez o en bucle, entrada corta (200 ms) y cuadro fijo con «reducir movimiento» |
| `SpeechBubble` | Globo con borde pixel, dibujado en código, leído por el lector de pantalla |
| `EcoFormHeader` | Eco con su pose y el globo arriba del formulario. Al abrir el teclado se achica a una fila (Eco pequeño + frase) para no tapar campos |
| `CompanionScene` | Eco y Saurio juntos (se usa desde el Sprint 9) |

Ninguno bloquea botones ni retrasa acciones. Sin dependencias nuevas.

## 5. Eco en todos los formularios (decisión D1)

**Regla:** Eco aparece siempre arriba de cada formulario, con una frase
distinta cada vez que se abre y con una palabra dino en cada frase.

- Cada formulario tiene una **bolsa de al menos 6 frases**. Salen en orden
  aleatorio y no se repite ninguna hasta usar todas; nunca la misma dos veces
  seguidas, ni al reiniciar la bolsa.
- El historial de frases mostradas se guarda en el teléfono (solo ids y
  fechas, sin datos financieros).
- Montos y fechas nunca van en juego de palabras (R-06).
- Con «reducir movimiento», Eco aparece quieto y la frase sin animación.

| Formulario | Pose | Ejemplos de frases |
| --- | --- | --- |
| Nuevo gasto | `eco.notebook` | «¿Dinocompras del día? Anotémoslas al tiro». «¿Fue dinocomida, transporte o algo más? Cuéntame». «Un dinogasto anotado es un misterio menos». |
| Nuevo ingreso | `eco.notebook` | «¡Buena! Llegó dinodinero. Registrémoslo». «¿Sueldo, transferencia o unas lucas extra? Dinoanotemos». «Cada ingreso cuenta, dinoamigo». |
| Transferencia | `eco.point` | «Plata de una cuenta tuya a otra: sigue siendo tuya, dinoamigo». «Dinomudanza de lucas: elige desde dónde y hacia dónde». |
| Nueva cuenta | `eco.wave` | «¡Hola, dinoamigo! Agreguemos una cuenta: banco o efectivo». «¿Tienes más de una? Sin drama, agreguemos todas tus dinocuentas». |
| Editar cuenta | `eco.point` | «Corrijamos lo que haga falta, sin dinoapuro». |
| Nuevo pago pendiente | `eco.notebook` | «¿Arriendo, luz, agua o internet? Dinoanotémoslo para que no se pase». |
| Marcar como pagado | `eco.point` | «¡Una dinocuenta menos! Confirma el monto que pagaste». |
| Nuevo presupuesto | `eco.point` | «Ponle un dinolímite a una categoría y te aviso cómo vas». |
| Nueva meta | `eco.wave` | «¿Qué dinosueño quieres juntar? Ponle nombre y monto». |
| Aporte a meta | `eco.notebook` | «Un dinopaso más hacia tu meta. ¿Cuánto apartas hoy?». |
| Categoría | `eco.notebook` | «Ordenemos tus dinocosas con una categoría nueva». |

El catálogo completo (6 o más frases por formulario, unas 70) se entrega en
el PR del sprint para que lo revises antes de cerrar.

**Palabras dino permitidas:** dinoamigo, dinodinero, dinolujos, dinocosas,
dinocomida, dinocompras, dinogasto, dinoahorro, dinoanálisis, dinoplan,
dinometa, dinoéxito, dinoalerta, dinopaso y variantes del mismo tipo.
«Dinolujos» se usa solo como broma, nunca junto a un monto ni para decir que
hay plata para gastar.

## 6. Navegación: 4 pestañas (decisión D6, ajustada)

Decisión del propietario del 2026-12-10. Las pestañas quedan así:

1. Inicio
2. Cuentas
3. **Movimientos**, con dos pestañas internas arriba:
   - **Registrados**: ingresos, gastos y transferencias (la lista actual).
   - **Pagos pendientes**: la lista actual de compromisos, renombrada, con
     agregar, editar y «Ya lo pagué».
4. **Metas y ahorro** (reemplaza a «Compromisos»): metas de ahorro y
   presupuestos, que hoy solo se abren desde Inicio.

- El botón «+» de Movimientos ofrece lo que corresponde a la pestaña interna
  abierta (ingreso, gasto, transferencia o pago pendiente).
- Inicio mantiene un resumen corto de los próximos pagos con enlace a
  Movimientos › Pagos pendientes.
- Todo texto visible que hoy dice «Compromiso» pasa a «pago pendiente».
- El código sigue en inglés (`commitment`). En la exportación cambia el texto
  visible; las claves del JSON no cambian, para no romper archivos ya
  exportados.
- Se actualizan PRD, USER_STORIES, BUSINESS_RULES, DATABASE_SCHEMA, UX y
  CHARACTER_VOICE.

## 7. Montos

- Componente `MoneyTextField` para todos los montos: vacío al crear (sin
  «0»), teclado numérico y puntos de miles mientras se escribe
  (`150000` → `150.000`).
- Sigue leyendo con `MoneyInput.parseClp`; no hay cálculos en la interfaz.

## 8. Documentación

- CHARACTER_VOICE (PR 3): se actualiza con el documento nuevo, las decisiones
  D1 a D6 y el catálogo; se aprueba en este sprint.
- BUSINESS_RULES: RN-002b (ingreso mensual estimado con desglose, D3) queda
  escrita para el Sprint 9.
- ADR nuevo: sistema de personajes y diálogos.
- assets/README: poses nuevas y cómo se procesan.

## 9. Datos

Tabla nueva `companion_history` (id de frase, formulario, fecha). Sin datos
financieros. schemaVersion 5 → 6, con migración probada.

## 10. Criterios de aceptación

- **CA7.1** Los 11 formularios muestran a Eco arriba con una frase.
- **CA7.2** Al abrir el mismo formulario dos veces seguidas, la frase cambia.
- **CA7.3** Ninguna frase se repite hasta usar todas las de su bolsa, incluso
  tras cerrar y abrir la app.
- **CA7.4** Toda frase de formulario tiene una palabra dino y ningún monto.
- **CA7.5** Con el teclado abierto, Eco se achica y no tapa el campo activo.
- **CA7.6** Con «reducir movimiento», Eco no se anima.
- **CA7.7** Las 23 animaciones cargan y los originales siguen intactos
  (`sha256sum -c`).
- **CA7.8** No aparece «Compromiso» en ningún texto visible de la app.
- **CA7.11** La 4.ª pestaña es «Metas y ahorro» y muestra metas y
  presupuestos.
- **CA7.12** Movimientos tiene las pestañas internas «Registrados» y «Pagos
  pendientes»; en la segunda se puede agregar, editar y marcar como pagado.
- **CA7.9** El saldo inicial de una cuenta nueva aparece vacío y los montos
  se ven con puntos de miles al escribir.
- **CA7.10** La migración a la versión 6 conserva todos los datos.

## 11. Decisiones (cerradas el 2026-12-10)

| # | Decisión |
| --- | --- |
| D1 | Eco aparece siempre en todos los formularios, con frase distinta cada vez y palabras dino (cambia R-07 y R-09 de CHARACTER_VOICE) |
| D2 | Se permiten chilenismos suaves; montos y fechas siempre literales |
| D3 | Ingreso mensual: un total con desglose opcional; el total es la suma de las partes; obligatorio, se acepta 0 (Sprint 9) |
| D4 | Se reemplazan los textos de bienvenida por los del documento nuevo |
| D5 | Los consejos que comparan meses o calculan ahorro posible esperan reglas aprobadas (Sprint 10) |
| D6 | 4 pestañas: «Metas y ahorro» en lugar de Compromisos; «Pagos pendientes» como pestaña interna de Movimientos; el código no cambia |

## 12. Pruebas

| Nivel | Qué cubre |
| --- | --- |
| Unitarias | Selector de frases (bolsa, sin repetir, persistencia), catálogo (dino en cada frase, sin montos), formato del campo de monto |
| Persistencia | Migración a la versión 6 e historial de frases |
| Widgets | Encabezado de Eco en los 11 formularios, achique con teclado, reducir movimiento, textos de Pagos pendientes |
| Herramientas | Extracción de cuadros con `--check` y huellas de originales en CI |
| Integración Android | Recorrido por los formularios en el dispositivo |

## 13. Definición de terminado

Criterios cubiertos por pruebas en CI, gifs de las 23 animaciones aprobados,
validación en Android, documentación al día y PR a `develop` con CI en verde.
Antes de empezar conviene cerrar el PR 14 (Sprint 6).
