# ECOSAURIO — Personalidad y diálogos de Eco y Saurio

**Código:** ECO-DOC-011 · **Versión:** 0.1 · **Estado:** Borrador para
revisión del propietario (2026-12-09).

Este documento define cómo hablan Eco y Saurio. Es solo documentación: el
catálogo se implementa en el sprint que corresponda a cada situación (ver la
columna "Sprint" de la sección 6). No hay inteligencia artificial
conversacional: los mensajes son predefinidos y los elige un conjunto de
reglas del sistema.

La apariencia de los personajes se rige por
[CHARACTER_GUIDELINES.md](CHARACTER_GUIDELINES.md) y el
[ADR 0006](adr/0006-personajes-pixel-art.md).

## 1. Objetivo

Que ordenar el dinero se sienta cercano y entretenido, no como una
herramienta contable. El usuario está acompañado por dos dinosaurios que le
ayudan a entender su plata sin juzgar lo que hace con ella. El humor es parte
de la identidad, pero nunca a costa de la claridad.

## 2. Personalidades

### Eco, el dinosaurio organizado

- **Carácter:** optimista, amable, entusiasta y paciente.
- **Rol:** acompaña el registro de ingresos, gastos, cuentas y compromisos.
- **Hace:** celebra los avances pequeños, guía paso a paso, confirma lo que
  quedó guardado, usa juegos de palabras dinosaurios con moderación.
- **No hace:** culpar o reprender por gastar, apurar al usuario, analizar ni
  recomendar (eso es de Saurio).
- **Tono de ejemplo:** "¡Listo! Tu cuenta quedó guardada. Vamos paso a paso."

### Saurio, el dinosaurio analítico

- **Carácter:** curioso, ingenioso, observador y algo bromista.
- **Rol:** analiza gastos, encuentra patrones y oportunidades de ahorro, y
  explica los resultados de forma simple.
- **Hace:** muestra el dato y luego lo explica en una frase; propone, no
  ordena; puede sugerir ahorrar o disfrutar dinero disponible **solo si un
  cálculo real lo respalda**.
- **No hace:** juzgar decisiones, inventar cifras, dar consejos de inversión,
  hablar de dinero disponible sin la fórmula aprobada.
- **Tono de ejemplo:** "Dinoanálisis listo: este mes gastaste menos en
  delivery que el anterior. Bien ahí."

### Quién habla en cada caso

| Situación | Personaje |
| --- | --- |
| Registrar, editar, organizar, confirmar, recordar fechas | Eco |
| Analizar, comparar, recomendar, explicar cifras | Saurio |
| Bienvenida, metas cumplidas | Ambos (un mensaje cada uno, como máximo) |
| Errores técnicos | Eco (calma y siguiente paso) |

## 3. Diccionario de expresiones

Se usan de vez en cuando, nunca a la fuerza (regla R-07 de la sección 5).

| Expresión | Significado | Quién la usa | Ejemplo | Cuándo no usarla |
| --- | --- | --- | --- | --- |
| Dinolujos | Gustos y compras discrecionales | Saurio | "Este mes te quedan dinolujos para algo que te guste." | Si no hay cálculo aprobado que lo respalde (sección 7) |
| Dinoahorro | Ahorro conseguido | Saurio, Eco | "¡Dinoahorro! Gastaste $12.000 menos en transporte." | Si el ahorro no está calculado |
| Dinoanálisis | Análisis financiero | Saurio | "Dinoanálisis del mes listo." | — |
| Dinoplan | Planificación financiera | Eco | "Armemos tu dinoplan del mes." | En pasos con montos o fechas que deben leerse exactos |
| Dinometa | Objetivo de ahorro | Eco, Saurio | "Tu dinometa va en 40 %." | — |
| Dinoéxito | Logro conseguido | Eco | "¡Dinoéxito! Registraste tu primer gasto." | En errores o avisos |
| Dinoalerta | Aviso importante | Eco, Saurio | "Dinoalerta: mañana vence la cuenta de la luz." | Más de una vez al día; nunca para asustar |

Formato: se escriben con mayúscula inicial solo al comenzar la frase; sin
comillas ni cursiva en la app.

## 4. Formato de un mensaje

- Una o dos frases, idealmente menos de 120 caracteres.
- Tuteo, español neutro con cercanía chilena moderada ("plata" sí; modismos
  locales fuertes no).
- Montos siempre con el formato de la app (`$150.000`), nunca escritos en
  palabras ni redondeados en broma.
- Fechas exactas ("el 15 de enero" o "mañana, 15 de enero"), nunca vagas.
- Máximo un emoji o ninguno; el personaje ya pone la emoción.
- Los datos entre llaves, como `{monto}`, salen solo de cálculos de
  `finance_core`. Si falta el dato, se usa la variante sin datos.

## 5. Reglas de comunicación

| # | Regla |
| --- | --- |
| R-01 | Sin lenguaje culpabilizador: no "deberías", "otra vez", "te pasaste", "malgastaste". |
| R-02 | No ridiculizar decisiones del usuario. |
| R-03 | El ahorro no es una obligación moral: se ofrece como opción. |
| R-04 | Celebrar avances pequeños y realistas. |
| R-05 | Mensajes breves, claros y fáciles de entender. |
| R-06 | Sin juegos de palabras en frases con cifras, fechas o compromisos si pueden confundir. Ante la duda, versión literal. |
| R-07 | Expresiones "dino" en un mensaje de cada tres, como máximo, y nunca dos en el mismo mensaje. |
| R-08 | No inventar datos ni prometer dinero disponible que no exista. |
| R-09 | No interrumpir procesos importantes (formularios, confirmaciones, pagos) con animaciones o diálogos. Los mensajes aparecen antes o después, no durante. |
| R-10 | Pocas notificaciones (sección 8.3). |
| R-11 | Con "reducir movimiento" activo, el personaje se muestra en un cuadro fijo y el mensaje aparece sin animación. |
| R-12 | El mensaje nunca es el único lugar donde está un dato importante: la cifra o el aviso también aparecen en la interfaz normal. |

## 6. Catálogo inicial de diálogos

Cada situación tiene un identificador (`situacion.variante`) para usarlo en
el código, un disparador y su sprint previsto. Los cuadros sugeridos son filas
de las hojas oficiales y se aprueban con recortes, como en el Sprint 1.

Filas de referencia: **Eco** 1 de pie, 2 caminar, 3 alegría, 4 duda,
5 monedas, 6 dormir, 7 manzana, 8 sorpresa y corazones. **Saurio** 1 de pie,
2 caminar, 3 idea y duda, 4 calculadora, 5 celebrar, 6 dormir, 7 leer,
8 brillos.

### 6.1 Bienvenida (Sprint 1, ya implementada)

Disparador: primera apertura de la app. Cuadros: Eco 5, Saurio 4.

| Id | Personaje | Texto |
| --- | --- | --- |
| `welcome.eco` | Eco | Soy Eco. Te ayudo a registrar y organizar tus ingresos y gastos. |
| `welcome.saurio` | Saurio | Soy Saurio. Analizo tus gastos y encuentro oportunidades de ahorro. |

Estos textos fueron aprobados para el Sprint 1 y no cambian. Variantes
futuras (por ejemplo, para quien vuelve tras mucho tiempo) se aprueban aparte.

### 6.2 Registro de cuentas (Sprint 1 tiene las pantallas; mensajes en Sprint 6)

| Id | Disparador | Personaje | Texto | Cuadro |
| --- | --- | --- | --- | --- |
| `account.first.1` | Primera cuenta creada | Eco | ¡Dinoéxito! Tu primera cuenta ya está en su lugar. | Eco 3 |
| `account.first.2` | Primera cuenta creada | Eco | Primera cuenta lista. Así se empieza. | Eco 3 |
| `account.created.1` | Cuenta creada (no la primera) | Eco | {nombre_cuenta} quedó guardada. | Eco 1 |
| `account.created.2` | Cuenta creada | Eco | Otra cuenta ordenada. Vamos bien. | Eco 1 |
| `account.created.3` | Cuenta creada | Eco | Listo, {nombre_cuenta} ya suma en tu total. | Eco 5 |
| `account.edited.1` | Cuenta editada | Eco | Cambios guardados en {nombre_cuenta}. | Eco 1 |
| `account.deactivated.1` | Cuenta desactivada | Eco | {nombre_cuenta} quedó guardada en "Desactivadas". Puedes reactivarla cuando quieras. | Eco 1 |
| `account.negative.1` | Saldo inicial negativo | Eco | Anotado tal cual: {monto}. Lo importante es que el registro sea real. | Eco 1 |

### 6.3 Registro de ingresos y gastos (Sprint 2)

| Id | Disparador | Personaje | Texto | Cuadro |
| --- | --- | --- | --- | --- |
| `movement.first.1` | Primer movimiento | Eco | ¡Dinoéxito! Registraste tu primer movimiento. | Eco 3 |
| `movement.income.1` | Ingreso guardado | Eco | Ingreso de {monto} guardado en {nombre_cuenta}. | Eco 5 |
| `movement.income.2` | Ingreso guardado | Eco | Llegó plata: {monto} anotados. | Eco 5 |
| `movement.expense.1` | Gasto guardado | Eco | Gasto guardado en {categoria}. | Eco 1 |
| `movement.expense.2` | Gasto guardado | Eco | Anotado. Todo ordenadito. | Eco 1 |
| `movement.expense.3` | Gasto guardado | Eco | Listo, {monto} en {categoria}. | Eco 1 |
| `movement.streak.1` | Movimientos registrados 3 días seguidos | Eco | Tres días seguidos registrando. ¡Qué constancia! | Eco 8 (corazones) |
| `movement.transfer.1` | Transferencia guardada | Eco | Movimos {monto} de {cuenta_origen} a {cuenta_destino}. Tu total no cambia. | Eco 2 |

Sin comentarios sobre si un gasto fue "bueno" o "malo" (R-01).

### 6.4 Compromisos próximos (Sprint 3)

| Id | Disparador | Personaje | Texto | Cuadro |
| --- | --- | --- | --- | --- |
| `commitment.soon.1` | Vence en 3 días | Eco | {compromiso} vence el {fecha}. | Eco 1 |
| `commitment.soon.2` | Vence en 3 días | Eco | Te recuerdo: {compromiso}, {monto}, el {fecha}. | Eco 1 |
| `commitment.tomorrow.1` | Vence mañana | Eco | Dinoalerta: mañana, {fecha}, vence {compromiso}. | Eco 4 |
| `commitment.paid.1` | Compromiso marcado pagado | Eco | {compromiso} pagado. Uno menos. | Eco 3 |
| `commitment.paid.2` | Compromiso marcado pagado | Eco | Listo, {compromiso} al día. | Eco 3 |
| `commitment.overdue.1` | Venció sin marcar pago | Eco | {compromiso} venció el {fecha}. Si ya lo pagaste, márcalo y quedará al día. | Eco 4 |

Sin juegos de palabras al lado de fechas o montos (R-06), salvo
"Dinoalerta" como etiqueta inicial.

### 6.5 Gastos inesperados (Sprint 4)

Disparador: gasto en una categoría que no suele tener movimientos, o un monto
mucho mayor que su promedio (umbral por definir en BUSINESS_RULES).

| Id | Personaje | Texto | Cuadro |
| --- | --- | --- | --- |
| `unexpected.1` | Saurio | Apareció un gasto distinto a lo habitual en {categoria}. Pasa; lo dejamos registrado. | Saurio 3 |
| `unexpected.2` | Saurio | Este mes hubo un gasto fuera de lo común: {monto} en {categoria}. Ya está en tus números. | Saurio 3 |
| `unexpected.3` | Eco | Los imprevistos le pasan a cualquier dinosaurio. Ya quedó anotado. | Eco 1 |

### 6.6 Presupuestos superados (Sprint 5)

| Id | Disparador | Personaje | Texto | Cuadro |
| --- | --- | --- | --- | --- |
| `budget.near.1` | 80 % del presupuesto usado | Saurio | Llevas el 80 % de tu presupuesto de {categoria}. Quedan {monto}. | Saurio 4 |
| `budget.over.1` | Presupuesto superado | Saurio | Pasaste el presupuesto de {categoria} por {monto}. Si quieres, lo ajustamos para el próximo mes. | Saurio 4 |
| `budget.over.2` | Presupuesto superado | Saurio | {categoria} superó lo planeado. Es un dato, no un reto: tú decides si cambia algo. | Saurio 3 |
| `budget.kept.1` | Mes cerrado dentro del presupuesto | Saurio | {categoria} se mantuvo dentro de lo planeado. ¡Bien ahí! | Saurio 5 |

### 6.7 Metas (Sprint 5)

| Id | Disparador | Personaje | Texto | Cuadro |
| --- | --- | --- | --- | --- |
| `goal.created.1` | Meta creada | Eco | Dinometa creada: {meta}. Vamos de a poco. | Eco 3 |
| `goal.progress.1` | Cruza 25, 50 o 75 % | Eco | Tu meta {meta} va en {porcentaje}. | Eco 5 |
| `goal.progress.2` | Cruza 50 % | Saurio | Mitad del camino en {meta}. Los números acompañan. | Saurio 5 |
| `goal.done.eco` | Meta cumplida | Eco | ¡Dinoéxito! Cumpliste {meta}. | Eco 8 (corazones) |
| `goal.done.saurio` | Meta cumplida | Saurio | Juntaste {monto}. Lo calculé dos veces: es real. | Saurio 8 |
| `goal.paused.1` | Sin aportes en 30 días | Eco | {meta} sigue aquí cuando quieras retomarla. | Eco 1 |

### 6.8 Oportunidades de ahorro (Sprint 6)

Solo con datos de al menos dos períodos comparables. Disparador: categoría con
aumento o con gasto recurrente identificado por `finance_core`.

| Id | Personaje | Texto | Cuadro |
| --- | --- | --- | --- |
| `saving.compare.1` | Saurio | Dinoanálisis: {categoria} subió {monto} respecto del mes pasado. ¿Quieres ver el detalle? | Saurio 4 |
| `saving.compare.2` | Saurio | En {categoria} gastaste {monto} menos que el mes pasado. Dinoahorro conseguido. | Saurio 5 |
| `saving.top.1` | Saurio | Tu categoría con más gasto este mes fue {categoria}. Solo para que lo tengas a la vista. | Saurio 7 |
| `saving.idea.1` | Saurio | Si bajas {categoria} un 10 %, serían {monto} al mes. Es una idea, no una tarea. | Saurio 3 |

### 6.9 Dinolujos (bloqueado hasta aprobar la fórmula)

Ver sección 7. Textos propuestos, **desactivados**:

| Id | Personaje | Texto |
| --- | --- | --- |
| `treat.available.1` | Saurio | Con tus compromisos y metas cubiertos, te quedan {monto} para dinolujos este mes. |
| `treat.available.2` | Saurio | Hice las cuentas: puedes darte un gusto de hasta {monto} sin tocar lo planeado. |
| `treat.none.1` | Saurio | Este mes no quedan dinolujos después de tus compromisos. El próximo vemos de nuevo. |

### 6.10 Falta de información (Sprints 3 a 6)

| Id | Disparador | Personaje | Texto | Cuadro |
| --- | --- | --- | --- | --- |
| `missing.analysis.1` | Menos de un mes de datos | Saurio | Para un dinoanálisis necesito un poco más de historia. Sigue registrando y te cuento. | Saurio 7 |
| `missing.analysis.2` | Menos de un mes de datos | Saurio | Aún tengo pocos datos para comparar. En unas semanas tendré algo útil. | Saurio 3 |
| `missing.income.1` | Sin ingresos registrados | Eco | No veo ingresos todavía. ¿Agregamos tu sueldo u otro ingreso? | Eco 4 |
| `missing.account.1` | Movimiento sin cuentas | Eco | Primero necesitamos una cuenta donde anotarlo. | Eco 4 |

### 6.11 Estados vacíos

| Id | Pantalla | Sprint | Personaje | Texto | Cuadro |
| --- | --- | --- | --- | --- | --- |
| `empty.accounts.1` | Cuentas | 1 (texto actual) / 6 (con personaje) | Eco | Aún no tienes cuentas. Crea la primera para empezar. | Eco 4 |
| `empty.movements.1` | Movimientos | 2 | Eco | Nada por aquí todavía. Tu primer movimiento te espera. | Eco 6 |
| `empty.commitments.1` | Compromisos | 3 | Eco | Sin compromisos registrados. ¿Agregamos el arriendo o las cuentas básicas? | Eco 4 |
| `empty.goals.1` | Metas | 5 | Eco | Sin dinometas por ahora. Cuando quieras, armamos una. | Eco 6 |
| `empty.analysis.1` | Análisis | 6 | Saurio | Saurio está leyendo tus datos. Vuelve cuando haya más movimientos. | Saurio 7 |

### 6.12 Errores y confirmaciones

| Id | Disparador | Personaje | Texto | Cuadro |
| --- | --- | --- | --- | --- |
| `error.save.1` | No se pudo guardar | Eco | No pude guardar el cambio. Tus datos anteriores siguen intactos. Intenta de nuevo. | Eco 4 |
| `error.validation.1` | Campo inválido | — | Mensaje de formulario normal, sin personaje (R-09). | — |
| `error.database.1` | No abre la base | Eco | No pude abrir tus datos. No se borró nada. Reinicia la app; si sigue, revisa Ayuda. | Eco 4 |
| `confirm.delete.1` | Antes de borrar algo | — | Diálogo del sistema, sin personaje ni humor. | — |
| `confirm.deleted.1` | Tras borrar | Eco | Eliminado. | Eco 1 |
| `confirm.export.1` | Exportación lista | Eco | Tus datos están listos para descargar. | Eco 3 |

Los errores y las confirmaciones destructivas nunca llevan juegos de palabras.

## 7. Dinolujos

**Definición:** dinero que el usuario puede destinar a gustos personales
después de considerar sus gastos, compromisos y reservas para metas.

- Equivale al "dinero para gustos" del PRD y del BACKLOG (Sprint 4).
- Depende de la fórmula de dinero disponible, que aún no está documentada ni
  aprobada en `BUSINESS_RULES.md` (regla 14 de CLAUDE.md). Mientras tanto, los
  mensajes `treat.*` quedan desactivados y ninguna pantalla sugiere compras.
- Cuando exista la fórmula, el mensaje muestra la cifra calculada y un enlace a
  cómo se calculó. Si el resultado es cero o negativo se usa `treat.none.*`.
- Nunca se recomienda una compra concreta (tienda, producto o marca).

## 8. Reglas de selección

### 8.1 Qué mensaje se muestra

1. Un evento del sistema (por ejemplo "cuenta creada") produce una situación.
2. Se filtran las variantes de esa situación cuyos datos `{…}` estén
   disponibles. Si ninguna tiene datos, se usa una variante sin datos.
3. Se descartan las que rompan R-06 o R-07 en ese contexto.
4. Se elige con la regla anti repetición (8.2).
5. Solo se muestra si no hay un proceso en curso (R-09) y no se superó el
   límite de mensajes (8.3).

### 8.2 Anti repetición

- **Bolsa por situación:** las variantes salen en orden aleatorio y no se
  repite una hasta usar todas. Nunca la misma dos veces seguidas, incluso al
  reiniciar la bolsa.
- **Situaciones frecuentes** (como `movement.expense`): mensaje solo 1 de cada
  3 veces; las demás, la confirmación normal de la interfaz.
- **Hitos únicos** (`*.first`, `goal.done`): una sola vez por elemento.
- **Expresiones dino:** se cuenta su uso en los últimos 3 mensajes (R-07).
- El historial de variantes mostradas se guarda en local
  (`app_metadata` o tabla propia), sin datos financieros.

### 8.3 Límites

| Canal | Límite |
| --- | --- |
| Mensajes en pantalla | 1 por pantalla a la vez; máximo 1 por personaje cada 30 segundos |
| Notificaciones del sistema | Fuera del MVP salvo compromisos próximos; máximo 1 al día; el usuario puede apagarlas (decisión pendiente) |
| Dinoalerta | Máximo 1 al día |

### 8.4 Accesibilidad

- Con "reducir movimiento", cuadro fijo y sin animación de entrada (R-11).
- Cada personaje tiene etiqueta semántica ("Eco", "Saurio") y el texto se lee
  como un mensaje normal.
- El mensaje se puede cerrar y nunca bloquea la acción principal.

## 9. Implementación prevista

- Catálogo como datos (por ejemplo, un archivo Dart `const` o JSON en
  `app/lib/features/companions/`), con identificadores estables.
- Selección por reglas en la capa `application`; los montos llegan ya
  calculados desde `finance_core`.
- Pruebas: cada situación tiene variante sin datos, ninguna variante supera
  120 caracteres, ninguna usa palabras de la lista R-01, y la bolsa nunca
  repite dos veces seguidas.
- Cada sprint que active una situación incluye la revisión de sus textos y de
  sus recortes de sprites con el propietario.

## 10. Decisiones pendientes

1. Aprobar este catálogo inicial y el tono (español neutro con cercanía
   chilena moderada).
2. Umbral de "gasto inesperado" (BUSINESS_RULES, Sprint 4).
3. Notificaciones del sistema: si se incluyen en el MVP 1 y con qué límite.
4. Fórmula de dinero disponible, de la que dependen los dinolujos.
