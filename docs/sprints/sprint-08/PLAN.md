# Sprint 8 — Formularios guiados y Pagos pendientes con estado

**Versión:** 0.1 · **Fecha:** 2026-12-10
**Estado:** Aprobado por el propietario el 2026-12-10 (D1 a D5 tal como se proponen).

Base: plan técnico y visual del 2026-12-10 (tareas T11 a T16) y lo
entregado en el Sprint 7. T12 (Eco en los formularios) ya quedó hecho en el
Sprint 7, así que este sprint se centra en cómo se llenan los formularios y
en qué pasa después de guardar.

## 1. Objetivo

Que registrar un gasto, un ingreso, una cuenta o un pago pendiente tome
menos toques, que los errores se expliquen con calma y que Pagos pendientes
muestre de un vistazo qué vence y qué está atrasado.

## 2. Alcance

**Incluye:**

- Fichas para elegir categoría, cuenta y tipo de cuenta, en lugar de listas
  desplegables (T11).
- Fecha con fichas rápidas «Hoy» y «Ayer», y calendario para otra fecha (T11).
- Nota o descripción plegable: «Agregar nota» la abre (T11).
- Botón Guardar fijo abajo, visible con el teclado abierto (T11).
- Confirmación breve después de guardar, en la pantalla de destino, con Eco
  feliz y una frase dino (T13).
- Pagos pendientes como tarjetas con estado y botón «Ya lo pagué» (T14).
- Cuentas: ayuda de Eco en el formulario, pantalla de primera cuenta y
  fichas de tipo (T15).
- Errores con Eco en pose de duda, frase tranquila y salto al primer campo
  con error; ayuda por campo con un ícono «?» (T16).
- Revisar el aviso de Drift «AppDatabase creada varias veces» que apareció
  en la prueba de integración del Sprint 7.

**No incluye** (sprints 9 y 10): onboarding nuevo e ingreso mensual
(RN-002b), Inicio simplificado con Saurio, celebración de meta cumplida,
consejos de Saurio.

## 3. Historias

- **US-29 Registrar más rápido.** Como usuario, quiero elegir categoría,
  cuenta y fecha con un toque, para anotar un gasto en segundos.
- **US-30 Saber que se guardó.** Como usuario, quiero una confirmación breve
  al guardar, para no dudar si quedó registrado.
- **US-31 Ver qué pagos vienen.** Como usuario, quiero ver cada pago
  pendiente con su estado y marcarlo pagado con un toque.
- **US-32 Entender un error.** Como usuario, quiero que la app me diga qué
  falta y me lleve al campo, sin retarme.

## 4. Decisiones propuestas

| # | Propuesta | Alternativa |
| --- | --- | --- |
| D1 | Categorías: se muestran como fichas las 6 más usadas del tipo (gasto o ingreso) y una ficha «Más» abre la lista completa. Sin historial, las 6 primeras del catálogo | Todas las categorías como fichas en varias filas |
| D2 | Confirmación al guardar: aviso abajo de 3 segundos con Eco feliz y una frase dino, sin bloquear. Con «reducir movimiento», sin animación | Pantalla de celebración a pantalla completa |
| D3 | Estados de un pago pendiente: «Atrasado» (venció y no está pagado), «Vence hoy», «Vence en N días» (hasta 7 días), «Pagado» (este mes) y sin etiqueta si falta más. Se calculan en `finance_core` | Solo fecha, sin etiquetas |
| D4 | «Ya lo pagué» abre la confirmación actual con el monto estimado ya puesto; un toque en Confirmar lo registra. Así el monto se revisa siempre | Registrar con un toque y ofrecer «Deshacer» |
| D5 | Ayuda por campo solo en monto, cuenta, categoría y saldo inicial; el texto sale del catálogo de diálogos | Ayuda en todos los campos |

## 5. Criterios de aceptación

- **CA8.1** En gasto e ingreso, categoría, cuenta y fecha se eligen con
  fichas; «Más» muestra todas las categorías del tipo.
- **CA8.2** Las fichas de categoría muestran las 6 más usadas del tipo.
- **CA8.3** «Hoy» queda elegido por defecto; «Ayer» y el calendario cambian
  la fecha.
- **CA8.4** La nota está plegada si está vacía y abierta si al editar ya
  tiene texto.
- **CA8.5** Guardar sigue visible con el teclado abierto en todos los
  formularios.
- **CA8.6** Al guardar un movimiento, transferencia, cuenta, pago pendiente,
  pago, presupuesto, meta o aporte, aparece la confirmación con Eco en la
  pantalla de destino y desaparece sola.
- **CA8.7** Cada pago pendiente se ve como tarjeta con nombre, monto, fecha
  y estado según D3; los atrasados van primero.
- **CA8.8** «Ya lo pagué» lleva a la confirmación con el monto puesto y, al
  confirmar, la tarjeta pasa a «Pagado» y el gasto aparece en Movimientos.
- **CA8.9** Sin cuentas, Cuentas muestra a Eco señalando y el botón «Crear
  mi primera cuenta».
- **CA8.10** El tipo de cuenta se elige con fichas.
- **CA8.11** Al guardar con errores, Eco cambia a duda con una frase
  tranquila, la pantalla salta al primer campo con error y el error dice qué
  hacer.
- **CA8.12** El ícono «?» de un campo muestra una ayuda corta de Eco.
- **CA8.13** La prueba de integración no muestra el aviso de Drift.
- **CA8.14** Ningún texto nuevo lleva montos inventados; todos los textos
  nuevos de Eco están en `CHARACTER_VOICE.md`.

## 6. Tareas técnicas

| Tarea | Dónde |
| --- | --- |
| Estado de una ocurrencia de pago pendiente (D3) con pruebas | `finance_core/commitments` |
| Conteo de uso por categoría para elegir las 6 fichas (D1) | consulta en `movements/data`, sin tabla nueva |
| Componentes `ChoiceChipsField`, `DateChipsField`, `CollapsibleNoteField`, `StickySaveBar`, `FieldHelpButton` | `app/lib/core/widgets/forms/` |
| `SaveConfirmation` con Eco y frase del catálogo | `features/companions/presentation/` |
| Situaciones nuevas del catálogo: `saved`, `formError` y ayudas de campo | `dialogue_catalog.dart` y `CHARACTER_VOICE.md` |
| Tarjeta de pago pendiente y orden por estado | `commitments/presentation/` |
| Primera cuenta y fichas de tipo | `accounts/presentation/` |
| Aplicar los componentes en los 11 formularios | cada formulario |
| Aviso de Drift: cerrar la base anterior antes de abrir otra | `core/persistence` y pruebas |

Sin cambios en la base de datos (schemaVersion sigue en 6).

## 7. Pruebas

| Nivel | Qué cubre |
| --- | --- |
| Unitarias | Estados de pago (bordes: hoy, 7 días, atrasado, pagado), elección de las 6 categorías, frases nuevas con palabra dino y sin cifras |
| Widgets | Cada componente nuevo, formularios con fichas, confirmación al guardar, errores con salto al campo, tarjetas de pago, primera cuenta |
| Integración Android | Recorrido actualizado: gasto con fichas, «Ya lo pagué», error y confirmación |

## 8. Definición de terminado

Criterios cubiertos por pruebas en CI, validación en Android, documentación
al día (`UX_UI_GUIDELINES`, `CHARACTER_VOICE`, `BUSINESS_RULES` por D3) y PR
a `develop` con CI en verde. Antes de empezar conviene integrar el PR 16
(Sprint 7).
