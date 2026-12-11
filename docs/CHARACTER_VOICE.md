# ECOSAURIO — Personalidad y diálogos de Eco y Saurio

**Código:** ECO-DOC-011 · **Versión:** 0.6 · **Estado:** Aprobado por el
propietario el 2026-12-10, con los cambios del Sprint 7 (decisiones D1 a D6
del [plan](sprints/sprint-07/PLAN.md)), del Sprint 8
([plan](sprints/sprint-08/PLAN.md)), del Sprint 9
([plan](sprints/sprint-09/PLAN.md)), del Sprint 10
([plan](sprints/sprint-10/PLAN.md)) y del Sprint 11
([plan](sprints/sprint-11/PLAN.md)).

> **Cambios de la versión 0.6 (Sprint 11):** se activan los dinolujos
> (6.9 y 7) con la regla RN-015. `treat.available.1` y `.2` se alternan por
> día del mes.

> **Cambios de la versión 0.5 (Sprint 10):** el dinoanálisis usa 6.8
> (`saving.top.1`, `saving.compare.*`, `saving.idea.1`) y
> `missing.analysis.1`. `saving.top.1` dice «ese mes» cuando se mira un mes
> cerrado. Frases nuevas sin humor para cuando no hay nada que mostrar
> (`analysis.*`).

> **Cambios de la versión 0.4 (Sprint 9):** bienvenida nueva con Eco y
> Saurio juntos (6.1), frases del onboarding en 3 pasos (6.1b), comentario
> de Saurio en Inicio (6.4b), celebración de meta (6.7) y estados vacíos con
> personaje (6.11).

> **Cambios de la versión 0.3 (Sprint 8):** después de guardar, Eco confirma
> con un aviso breve (`form.saved`, D2); si se intenta guardar con errores,
> Eco cambia a la pose de duda y dice una frase tranquila (`form.error`,
> T16), y hay ayudas cortas por campo (D5). Esto cambia R-09 (la frase ya no
> es fija si hay un error) y la fila `error.validation.1` de la sección 6.12:
> el mensaje bajo el campo sigue siendo normal, sin personaje ni juegos de
> palabras, pero Eco acompaña arriba. Textos en la sección 6.0.

> **Cambios de la versión 0.2 (Sprint 7):** Eco aparece en todos los
> formularios con una frase distinta cada vez y una palabra dino en cada una
> (D1, cambia R-07 y R-09); se permiten chilenismos suaves (D2); los
> «compromisos» se llaman «pagos pendientes» en la app (D6). El catálogo de
> formularios está en la sección 6.0 y en el código
> (`app/lib/features/companions/application/dialogue_catalog.dart`).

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
- **Rol:** acompaña el registro de ingresos, gastos, cuentas y pagos
  pendientes. Desde el Sprint 7 aparece arriba de cada formulario.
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

En los formularios, Eco usa una en cada frase (D1). En el resto de los
mensajes, de vez en cuando y nunca a la fuerza (regla R-07 de la sección 5).

| Expresión | Significado | Quién la usa | Ejemplo | Cuándo no usarla |
| --- | --- | --- | --- | --- |
| Dinolujos | Gustos y compras discrecionales | Saurio | "Este mes te quedan dinolujos para algo que te guste." | Si no hay cálculo aprobado que lo respalde (sección 7) |
| Dinoahorro | Ahorro conseguido | Saurio, Eco | "¡Dinoahorro! Gastaste $12.000 menos en transporte." | Si el ahorro no está calculado |
| Dinoanálisis | Análisis financiero | Saurio | "Dinoanálisis del mes listo." | — |
| Dinoplan | Planificación financiera | Eco | "Armemos tu dinoplan del mes." | En pasos con montos o fechas que deben leerse exactos |
| Dinometa | Objetivo de ahorro | Eco, Saurio | "Tu dinometa va en 40 %." | — |
| Dinoéxito | Logro conseguido | Eco | "¡Dinoéxito! Registraste tu primer gasto." | En errores o avisos |
| Dinoalerta | Aviso importante | Eco, Saurio | "Dinoalerta: mañana vence la cuenta de la luz." | Más de una vez al día; nunca para asustar |
| Dinoamigo | El usuario | Eco | "Tranqui, dinoamigo: todo se puede ajustar." | En errores serios o avisos de datos |
| Dinodinero, dinolucas | Plata en general | Eco | "¡Buena! Llegó dinodinero." | Junto a un monto (R-06) |
| Dinocomida, dinocompras, dinocosas, dinogasto | Gastos del día a día | Eco | "¿Fue dinocomida o transporte?" | Junto a un monto (R-06) |
| Dinopaso | Un avance chico | Eco | "Un dinopaso más hacia tu meta." | — |
| Dino + palabra (dinocuenta, dinolista, dinolímite…) | Juego de palabras libre en los formularios | Eco | "Ponle un dinolímite a una categoría." | Junto a un monto o fecha (R-06) |

«Dinolujos» en un formulario es solo una broma: nunca va junto a un monto ni
dice que hay plata para gastar (sección 7).

Formato: se escriben con mayúscula inicial solo al comenzar la frase; sin
comillas ni cursiva en la app.

## 4. Formato de un mensaje

- Una o dos frases, idealmente menos de 120 caracteres.
- Tuteo y chilenismos suaves que cualquiera entiende: «lucas», «plata»,
  «bacán», «al tiro», «tranqui», «sin drama», «listoco» (D2). Nada vulgar ni
  difícil de entender.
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
| R-06 | Sin juegos de palabras en frases con cifras, fechas o pagos pendientes si pueden confundir. Montos y fechas siempre literales. Ante la duda, versión literal. |
| R-07 | En los formularios, Eco usa una palabra dino en cada frase (D1, Sprint 7). En los demás mensajes, en uno de cada tres como máximo. Nunca dos en el mismo mensaje. |
| R-08 | No inventar datos ni prometer dinero disponible que no exista. |
| R-09 | Eco acompaña cada formulario desde arriba, con su frase fija mientras está abierto (D1, Sprint 7), salvo que se intente guardar con errores: entonces cambia a una frase tranquila de `form.error` (Sprint 8). Nunca tapa campos (se achica con el teclado), nunca bloquea ni retrasa botones, y no aparecen diálogos ni animaciones nuevas en medio de una confirmación o un pago. |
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
8 brillos. Poses nuevas (Sprint 7): **Eco** libreta, señalando y saludo;
**Saurio** lupa, gráfico, calendario y alcancía. En el código son
`CharacterPose`.

### 6.0 Formularios (Sprint 7, implementado)

Eco aparece arriba de cada formulario con una frase de la bolsa de su
situación (sección 8.2). Fuente: `dialogue_catalog.dart`; las pruebas
verifican al menos 6 frases, una palabra dino en cada una, sin números y
hasta 120 caracteres.

**Nuevo gasto** (`expense.new`, pose `ecoNotebook`)

1. ¿Dinocompras del día? Anotémoslas al tiro.
2. ¿Fue dinocomida, transporte o algo más? Cuéntame y lo anoto.
3. Un dinogasto anotado es un misterio menos. ¡Vamos!
4. ¿Pagaste alguna cuenta? Registremos ese dinogasto.
5. Tranqui, dinoamigo: anotar tus gastos es el primer paso para ordenarte.
6. ¿En qué se fueron esas dinolucas? Anotémoslo juntos.
7. Cuéntame qué compraste y lo dejo dinoanotado.

**Nuevo ingreso** (`income.new`, pose `ecoNotebook`)

1. ¡Buena! Llegó dinodinero. Registrémoslo.
2. ¿Sueldo, transferencia o unas lucas extra? Dinoanotemos ese ingreso.
3. Cada ingreso cuenta, dinoamigo. ¡A anotarlo!
4. ¡Bacán! Más dinodinero para ordenar. ¿Cuánto llegó?
5. Un ingreso anotado es un dinopaso hacia tus metas.
6. ¿Te pagaron algo? Dejémoslo dinoregistrado.

**Transferencia** (`transfer.new`, pose `ecoPoint`)

1. Plata de una cuenta tuya a otra: sigue siendo tuya, dinoamigo.
2. Dinomudanza de lucas: elige desde dónde y hacia dónde.
3. Ojo: pasar plata entre tus cuentas no es un gasto. ¡Dinodato!
4. ¿Moviste plata entre tus cuentas? Anotémoslo como dinotransferencia.
5. Tus lucas cambian de casa, pero no de dueño. ¡Dinooperación en marcha!
6. Elige las dos cuentas y el monto. ¡Dinofácil!

**Nueva cuenta** (`account.new`, pose `ecoWave`)

1. ¡Hola, dinoamigo! Agreguemos una cuenta: del banco o efectivo.
2. ¿Tienes más de una? Sin drama, agreguemos todas tus dinocuentas.
3. Ponle a tu dinocuenta un nombre que reconozcas al tiro.
4. La plata en efectivo también cuenta. ¡Dinoanótala!
5. Vamos paso a paso: primero tus cuentas, después tus dinolucas.
6. ¿Cuenta RUT, corriente o de ahorro? Todas caben en tu dinocartera.

**Nuevo pago pendiente** (`payment.new`, pose `ecoNotebook`)

1. ¿Arriendo, luz, agua o internet? Dinoanotémoslo para que no se pase.
2. Anota lo que tienes que pagar más adelante. ¡Dinorecordatorio activado!
3. Así no se te pasa ninguna cuenta, dinoamigo.
4. Un pago pendiente todavía no es gasto. Lo guardo como dinoaviso.
5. ¿Suscripciones o gastos comunes? Todo ordenadito en tu dinolista.
6. Ponle fecha y te lo recuerdo. ¡Dinomemoria al rescate!

**Nuevo ingreso esperado** (`expected_income.new`, pose `ecoNotebook`)

1. ¿Esperas tu sueldo u otro ingreso? Dinoanotémoslo como esperado.
2. Un ingreso esperado no suma hasta que llega. ¡Dinoregla!
3. Anota cuándo te llega la plata y la tengo en mi dinoradar.
4. Cuando llegue, lo confirmas y queda como dinodinero recibido.
5. ¿Sueldo, pensión o un arriendo que te pagan? Todo cabe aquí, dinoamigo.
6. Así sabemos con qué lucas cuentas este mes. ¡Dinoplan!

**Marcar como pagado** (`payment.resolve`, pose `ecoPoint`)

1. ¡Una dinocuenta menos! Confirma el monto que pagaste.
2. ¿Ya lo pagaste? Lo paso a tus gastos una sola vez. ¡Dinopromesa!
3. Revisa el monto real y listo. ¡Vamos avanzando, dinoamigo!
4. Si ya lo anotaste en movimientos, asócialo y no se duplica. ¡Dinotruco!
5. Pagar a tiempo es puro dinoéxito. Confirmemos.
6. ¿Lo pagaste o lo saltamos esta vez? Tú decides, dinoamigo.

**Nuevo presupuesto** (`budget.new`, pose `ecoPoint`)

1. Ponle un dinolímite a una categoría y te cuento cómo vas.
2. ¿Cuánto quieres gastar en dinocomida este mes? Pongámosle tope.
3. Un presupuesto no es castigo, es un dinomapa para tus lucas.
4. Elige la categoría y el monto. Yo llevo la dinocuenta.
5. Con un dinolímite sabes cuánto te queda, sin sorpresas.
6. ¿Dinolujos, salidas o transporte? Elige qué quieres ordenar.

**Nueva meta** (`goal.new`, pose `ecoWave`)

1. ¿Qué dinosueño quieres juntar? Ponle nombre y monto.
2. Una dinometa clara se cumple más fácil. ¡Vamos!
3. ¿Vacaciones, un notebook o un fondo para imprevistos? Anotemos tu dinometa.
4. Paso a paso se llega lejos, dinoamigo. ¿Cuál es tu meta?
5. Ponle fecha si quieres; sin apuro, a tu dinoritmo.
6. ¡Bacán! Una nueva dinometa en camino.

**Aporte a una meta** (`goal.contribution`, pose `ecoNotebook`)

1. Un dinopaso más hacia tu meta. ¿Cuánto apartas hoy?
2. ¡Cada aporte cuenta, dinoamigo!
3. Guardemos unas lucas en tu dinoalcancía.
4. ¡Dinoahorro en marcha! Anota tu aporte.
5. Poquito a poco se llena la dinoalcancía.
6. Apartar plata para tu meta es puro dinoéxito.

**Retiro de una meta** (`goal.withdrawal`, pose `ecoPoint`)

1. Tranqui, sacar de tu meta también es parte del dinoplan.
2. A veces se necesita la plata. Anotemos el retiro sin dinodrama.
3. ¿Cuánto sacas de tu meta? Lo dejo dinoanotado.
4. No pasa nada, dinoamigo. Después seguimos juntando.
5. Registrar el retiro mantiene tus dinonúmeros al día.
6. Usar lo ahorrado para lo que importa también es dinoéxito.

**Nueva categoría** (`category.new`, pose `ecoNotebook`)

1. Ordenemos tus dinocosas con una categoría nueva.
2. ¿Falta una categoría? Créala a tu dinomedida.
3. Ponle un nombre que entiendas al tiro. ¡Dinoorden!
4. Con buenas categorías, Saurio hace mejor su dinoanálisis.
5. ¿Mascotas, hobbies o dinolujos? Tú eliges cómo ordenar.
6. Una categoría más y tus dinocosas quedan ordenaditas.

**Editar (cualquier formulario)** (`form.edit`, pose `ecoPoint`)

1. Corrijamos lo que haga falta, sin dinoapuro.
2. Tranqui, todo se puede ajustar, dinoamigo.
3. Revisemos este dato y lo dejamos dinoperfecto.
4. Un cambio chiquito y quedamos al día. ¡Dinoarreglo!
5. Equivocarse es parte del dinocamino. Ajustemos.
6. Cambia lo que necesites; yo guardo la dinoversión nueva.

**Después de guardar (Sprint 8)** (`form.saved`, pose `ecoHappy`, aviso de 3
segundos en la pantalla de destino)

1. ¡Listo, dinoamigo! Quedó guardado.
2. ¡Dinoanotado! Tus números siguen al día.
3. Guardadito. ¡Eso es puro dinoorden!
4. ¡Bacán! Un dinopaso más para ordenar tus lucas.
5. Quedó registrado. ¡Dinoéxito!
6. ¡Hecho! Saurio ya puede revisarlo en su dinoanálisis.

**Al intentar guardar con errores (Sprint 8)** (`form.error`, pose
`ecoDoubt`; el mensaje bajo cada campo sigue siendo normal)

1. Tranqui, dinoamigo: falta un dato. Te llevo al campo.
2. Casi, casi. Revisemos el campo marcado, sin dinodrama.
3. Ups, algo quedó a medias. Lo arreglamos al tiro, dinoamigo.
4. Un dato más y quedamos dinolistos.
5. No pasa nada: te marqué lo que falta. ¡Dinoánimo!
6. Mira el campo en rojo; con eso quedamos dinoperfectos.

**Ayuda por campo (Sprint 8, D5)** (ícono «?», pose `ecoPoint`)

| Campo | Texto |
| --- | --- |
| Monto | Escribe el monto sin puntos; yo los pongo. Solo pesos enteros, dinoamigo. |
| Cuenta | Es de dónde salió o a dónde llegó la plata. Así tus dinosaldos cuadran. |
| Categoría | Te muestro primero las que más usas. Toca «Más» para ver todas tus dinocategorías. |
| Saldo inicial | Lo que tiene la cuenta hoy. Si no lo sabes, déjalo vacío y lo ajustamos después, sin dinoapuro. |

**Primera cuenta (Sprint 8, CA8.9)** (pose `ecoPoint`): ¡Hola, dinoamigo!
Empecemos por tu primera cuenta: el banco, la cuenta RUT o la plata en
efectivo.

### 6.1 Bienvenida (Sprint 1; reemplazada en el Sprint 9)

Disparador: primera apertura de la app. Cuadros: Eco 5, Saurio 4.

| Id | Personaje | Texto |
| --- | --- | --- |
| `welcome.eco` | Eco | Soy Eco. Te ayudo a registrar y organizar tus ingresos y gastos. |
| `welcome.saurio` | Saurio | Soy Saurio. Analizo tus gastos y encuentro oportunidades de ahorro. |

Estos textos fueron aprobados para el Sprint 1. Por la decisión D4 del
Sprint 7, se reemplazan por los del documento de mejoras cuando se rehaga la
bienvenida y el onboarding (Sprint 9):

- Eco: «¡Hola! Soy Eco. Voy a ayudarte a ordenar tus lucas y llevar tus
  cuentas al día».
- Saurio: «¡Y yo soy Saurio! Me encargaré de analizar tus gastos y buscar
  oportunidades para ahorrar. ¡Activando el dinoanálisis!».
- Eco: «¡Vamos paso a paso! No necesitas saber de finanzas para empezar».

**Implementado en el Sprint 9:** la bienvenida muestra a Eco (saludo) y
Saurio (calculadora) juntos con las dos primeras frases; la tercera abre el
onboarding.

### 6.1b Onboarding en 3 pasos (Sprint 9)

| Id | Paso | Personaje | Texto |
| --- | --- | --- | --- |
| `onboarding.intro` | Inicio | Eco | ¡Vamos paso a paso! No necesitas saber de finanzas para empezar. Son tres pasos cortos. |
| `onboarding.income` | 1 de 3 | Eco | ¿Cuánto te llega al mes, dinoamigo? Anota lo líquido, lo que llega a tu cuenta. Si hoy no tienes ingresos, pon 0. |
| `onboarding.expenses` | 2 de 3 | Eco | ¿Qué pagas todos los meses? Marca lo que aplique y anota cuánto. También puedes omitirlo. |
| `onboarding.summary.eco` | 3 de 3 | Eco (feliz) | ¡Listo! Esto es lo que anotamos. Son estimaciones: tus saldos solo cambian cuando confirmas un pago. |
| `onboarding.summary.saurio` | 3 de 3 | Saurio (destello) | ¡Con esto ya puedo empezar mi dinoanálisis! |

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

### 6.4 Pagos pendientes próximos (Sprint 3)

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

### 6.4b Saurio en Inicio (Sprint 9, RN-002c)

Un solo mensaje, elegido por `HomeAlert`. Lo entre llaves sale de los datos.

| Id | Disparador | Pose | Texto |
| --- | --- | --- | --- |
| `home.overdue.1` | Un vencimiento atrasado | Calendario | {nombre} venció el {fecha}. Si ya lo resolviste, márcalo y lo saco de la cuenta. |
| `home.overdue.n` | Varios atrasados | Calendario | Tienes {n} vencimientos atrasados; el más antiguo es {nombre}, del {fecha}. |
| `home.soon` | Vence en 0 a 3 días | Calendario | {nombre} ({monto} estimado) vence hoy / mañana / en {n} días. |
| `home.missing.accounts` | Sin cuentas | Idea | Agrega tus cuentas y calculo el disponible con tu saldo real. |
| `home.missing.income` | Ingreso sin responder | Idea | Cuéntame cuánto te llega al mes y estimo mejor lo que te queda. |
| `home.missing.movements` | Sin movimientos en el mes | Idea | Aún no anotas movimientos este mes. Cuando lo hagas, te digo cómo vas. |
| `home.ontrack` | Todo al día | Destello | ¡Vas bien! Nada atrasado y tus presupuestos en regla. Dinoanálisis completo. |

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

**Sprint 9:** `goal.done.eco` y `goal.done.saurio` se muestran juntos (Eco
feliz y Saurio celebrando) en el detalle de la meta la primera vez que el
ahorro llega al objetivo, una sola vez por meta.

### 6.8 Oportunidades de ahorro (implementado en el Sprint 10)

Reglas: RN-013 y RN-014 de `BUSINESS_RULES.md`. Solo con datos de al menos
dos períodos comparables. Disparador: categoría con
aumento o con gasto recurrente identificado por `finance_core`.

| Id | Personaje | Texto | Cuadro |
| --- | --- | --- | --- |
| `saving.compare.1` | Saurio | Dinoanálisis: {categoria} subió {monto} respecto del mes pasado. ¿Quieres ver el detalle? | Saurio 4 |
| `saving.compare.2` | Saurio | En {categoria} gastaste {monto} menos que el mes pasado. Dinoahorro conseguido. | Saurio 5 |
| `saving.top.1` | Saurio | Tu categoría con más gasto este mes fue {categoria}. Solo para que lo tengas a la vista. | Saurio 7 |
| `saving.idea.1` | Saurio | Si bajas {categoria} un 10 %, serían {monto} al mes. Es una idea, no una tarea. | Saurio 3 |

Frases de apoyo del dinoanálisis (Sprint 10), Saurio:

| Id | Disparador | Texto |
| --- | --- | --- |
| `analysis.intro` | Con historia, mes en curso | Dinoanálisis del mes listo. |
| `analysis.intro.past` | Con historia, mes cerrado | Dinoanálisis listo. |
| `analysis.empty` | Sin gastos en el período | No hay gastos en este período todavía. |
| `analysis.nochanges` | Nada cumple RN-013 | Ninguna categoría cambió mucho respecto del mes pasado. |
| `analysis.noidea` | RN-014 sin idea | Por ahora no veo una categoría variable donde proponerte un ahorro. |

### 6.9 Dinolujos (activados en el Sprint 11, RN-015)

Ver sección 7. Se muestran en el dinoanálisis del mes en curso:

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
| `empty.movements.1` | Movimientos | 2 (con personaje en el 9) | Eco | Nada por aquí todavía. Tu primer movimiento te espera. | Eco libreta |
| `empty.commitments.1` | Compromisos | 3 | Eco | Sin compromisos registrados. ¿Agregamos el arriendo o las cuentas básicas? | Eco 4 |
| `empty.goals.1` | Metas | 5 (con personaje en el 9) | Eco | Sin dinometas por ahora. Cuando quieras, armamos una. | Eco monedas |
| `empty.budgets.1` | Presupuestos | 9 | Saurio | Aún no tienes presupuestos. Ponle un límite mensual a una categoría para ver cuánto te queda. | Saurio calculadora |
| `empty.analysis.1` | Análisis | 6 | Saurio | Saurio está leyendo tus datos. Vuelve cuando haya más movimientos. | Saurio 7 |

### 6.12 Errores y confirmaciones

| Id | Disparador | Personaje | Texto | Cuadro |
| --- | --- | --- | --- | --- |
| `error.save.1` | No se pudo guardar | Eco | No pude guardar el cambio. Tus datos anteriores siguen intactos. Intenta de nuevo. | Eco 4 |
| `error.validation.1` | Campo inválido | — | Mensaje de formulario normal bajo el campo, sin humor. Eco acompaña arriba con `form.error` (Sprint 8). | — |
| `error.database.1` | No abre la base | Eco | No pude abrir tus datos. No se borró nada. Reinicia la app; si sigue, revisa Ayuda. | Eco 4 |
| `confirm.delete.1` | Antes de borrar algo | — | Diálogo del sistema, sin personaje ni humor. | — |
| `confirm.deleted.1` | Tras borrar | Eco | Eliminado. | Eco 1 |
| `confirm.export.1` | Exportación lista | Eco | Tus datos están listos para descargar. | Eco 3 |

Los errores y las confirmaciones destructivas nunca llevan juegos de palabras.

## 7. Dinolujos

**Definición:** dinero que el usuario puede destinar a gustos personales
después de considerar sus gastos, compromisos y reservas para metas.

- Equivale al "dinero para gustos" del PRD y del BACKLOG (Sprint 4).
- Se calcula con RN-015 (aprobada el 2026-12-11): disponible estimado menos
  lo apartado en metas y lo que queda por gastar de los presupuestos.
- El mensaje muestra la cifra calculada y «¿Cómo se calculó?» con el
  desglose. Si el resultado es cero o negativo se usa `treat.none.1`.
- Sin cuentas, Saurio pide agregarlas: «Agrega tus cuentas y calculo tus
  dinolujos con tu saldo real.»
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

- Catálogo como datos en `app/lib/features/companions/application/`
  (`dialogue_catalog.dart`), con identificadores estables. Implementado en el
  Sprint 7 para los formularios; ver el [ADR 0010](adr/0010-personajes-y-dialogos.md).
- Selección por reglas en la capa `application`; los montos llegan ya
  calculados desde `finance_core`.
- Pruebas: cada situación tiene variante sin datos, ninguna variante supera
  120 caracteres, ninguna usa palabras de la lista R-01, y la bolsa nunca
  repite dos veces seguidas.
- Cada sprint que active una situación incluye la revisión de sus textos y de
  sus recortes de sprites con el propietario.

## 10. Decisiones pendientes

1. ~~Aprobar este catálogo inicial y el tono~~ Aprobado el 2026-12-10, con
   chilenismos suaves (D2) y Eco en los formularios (D1).
2. Umbral de "gasto inesperado" (BUSINESS_RULES, Sprint 4).
3. Notificaciones del sistema: si se incluyen en el MVP 1 y con qué límite.
4. Fórmula de dinero disponible, de la que dependen los dinolujos.
