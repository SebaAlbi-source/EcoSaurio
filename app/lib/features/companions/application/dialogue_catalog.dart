import '../../../core/companions/character_pose.dart';

/// Situaciones en que Eco acompaña al usuario: los formularios (Sprint 7),
/// la confirmación al guardar y los errores (Sprint 8). Cada una tiene su
/// bolsa de frases.
enum CompanionSituation {
  expenseNew('expense.new', CharacterPose.ecoNotebook),
  incomeNew('income.new', CharacterPose.ecoNotebook),
  transferNew('transfer.new', CharacterPose.ecoPoint),
  accountNew('account.new', CharacterPose.ecoWave),
  paymentNew('payment.new', CharacterPose.ecoNotebook),
  expectedIncomeNew('expected_income.new', CharacterPose.ecoNotebook),
  paymentResolve('payment.resolve', CharacterPose.ecoPoint),
  budgetNew('budget.new', CharacterPose.ecoPoint),
  goalNew('goal.new', CharacterPose.ecoWave),
  contribution('goal.contribution', CharacterPose.ecoNotebook),
  withdrawal('goal.withdrawal', CharacterPose.ecoPoint),
  categoryNew('category.new', CharacterPose.ecoNotebook),
  edit('form.edit', CharacterPose.ecoPoint),

  /// Después de guardar (Sprint 8, D2).
  saved('form.saved', CharacterPose.ecoHappy),

  /// Al intentar guardar con errores (Sprint 8, T16).
  formError('form.error', CharacterPose.ecoDoubt);

  const CompanionSituation(this.id, this.pose);

  /// Prefijo de los ids de sus frases (`situacion.variante`).
  final String id;
  final CharacterPose pose;
}

/// Una frase del catálogo (docs/CHARACTER_VOICE.md).
class DialogueLine {
  const DialogueLine(this.id, this.situation, this.text);

  final String id;
  final CompanionSituation situation;
  final String text;

  CharacterPose get pose => situation.pose;
}

/// Catálogo de frases de Eco para los formularios (decisión D1 del Sprint 7:
/// Eco aparece siempre, con frase distinta y una palabra dino en cada una).
///
/// Reglas que verifican las pruebas: al menos 6 frases por situación, cada
/// una con una palabra dino, sin montos ni números (R-06) y de hasta 120
/// caracteres.
abstract final class DialogueCatalog {
  static const minLinesPerSituation = 6;
  static const maxLength = 120;

  static List<DialogueLine> linesFor(CompanionSituation situation) => [
    for (final (i, text) in _texts[situation]!.indexed)
      DialogueLine('${situation.id}.${i + 1}', situation, text),
  ];

  static DialogueLine? byId(String id) {
    for (final situation in CompanionSituation.values) {
      for (final line in linesFor(situation)) {
        if (line.id == id) return line;
      }
    }
    return null;
  }

  static const Map<CompanionSituation, List<String>> _texts = {
    CompanionSituation.expenseNew: [
      '¿Dinocompras del día? Anotémoslas al tiro.',
      '¿Fue dinocomida, transporte o algo más? Cuéntame y lo anoto.',
      'Un dinogasto anotado es un misterio menos. ¡Vamos!',
      '¿Pagaste alguna cuenta? Registremos ese dinogasto.',
      'Tranqui, dinoamigo: anotar tus gastos es el primer paso para ordenarte.',
      '¿En qué se fueron esas dinolucas? Anotémoslo juntos.',
      'Cuéntame qué compraste y lo dejo dinoanotado.',
    ],
    CompanionSituation.incomeNew: [
      '¡Buena! Llegó dinodinero. Registrémoslo.',
      '¿Sueldo, transferencia o unas lucas extra? Dinoanotemos ese ingreso.',
      'Cada ingreso cuenta, dinoamigo. ¡A anotarlo!',
      '¡Bacán! Más dinodinero para ordenar. ¿Cuánto llegó?',
      'Un ingreso anotado es un dinopaso hacia tus metas.',
      '¿Te pagaron algo? Dejémoslo dinoregistrado.',
    ],
    CompanionSituation.transferNew: [
      'Plata de una cuenta tuya a otra: sigue siendo tuya, dinoamigo.',
      'Dinomudanza de lucas: elige desde dónde y hacia dónde.',
      'Ojo: pasar plata entre tus cuentas no es un gasto. ¡Dinodato!',
      '¿Moviste plata entre tus cuentas? Anotémoslo como dinotransferencia.',
      'Tus lucas cambian de casa, pero no de dueño. ¡Dinooperación en marcha!',
      'Elige las dos cuentas y el monto. ¡Dinofácil!',
    ],
    CompanionSituation.accountNew: [
      '¡Hola, dinoamigo! Agreguemos una cuenta: del banco o efectivo.',
      '¿Tienes más de una? Sin drama, agreguemos todas tus dinocuentas.',
      'Ponle a tu dinocuenta un nombre que reconozcas al tiro.',
      'La plata en efectivo también cuenta. ¡Dinoanótala!',
      'Vamos paso a paso: primero tus cuentas, después tus dinolucas.',
      '¿Cuenta RUT, corriente o de ahorro? Todas caben en tu dinocartera.',
    ],
    CompanionSituation.paymentNew: [
      '¿Arriendo, luz, agua o internet? Dinoanotémoslo para que no se pase.',
      'Anota lo que tienes que pagar más adelante. ¡Dinorecordatorio activado!',
      'Así no se te pasa ninguna cuenta, dinoamigo.',
      'Un pago pendiente todavía no es gasto. Lo guardo como dinoaviso.',
      '¿Suscripciones o gastos comunes? Todo ordenadito en tu dinolista.',
      'Ponle fecha y te lo recuerdo. ¡Dinomemoria al rescate!',
    ],
    CompanionSituation.expectedIncomeNew: [
      '¿Esperas tu sueldo u otro ingreso? Dinoanotémoslo como esperado.',
      'Un ingreso esperado no suma hasta que llega. ¡Dinoregla!',
      'Anota cuándo te llega la plata y la tengo en mi dinoradar.',
      'Cuando llegue, lo confirmas y queda como dinodinero recibido.',
      '¿Sueldo, pensión o un arriendo que te pagan? Todo cabe aquí, dinoamigo.',
      'Así sabemos con qué lucas cuentas este mes. ¡Dinoplan!',
    ],
    CompanionSituation.paymentResolve: [
      '¡Una dinocuenta menos! Confirma el monto que pagaste.',
      '¿Ya lo pagaste? Lo paso a tus gastos una sola vez. ¡Dinopromesa!',
      'Revisa el monto real y listo. ¡Vamos avanzando, dinoamigo!',
      'Si ya lo anotaste en movimientos, asócialo y no se duplica. ¡Dinotruco!',
      'Pagar a tiempo es puro dinoéxito. Confirmemos.',
      '¿Lo pagaste o lo saltamos esta vez? Tú decides, dinoamigo.',
    ],
    CompanionSituation.budgetNew: [
      'Ponle un dinolímite a una categoría y te cuento cómo vas.',
      '¿Cuánto quieres gastar en dinocomida este mes? Pongámosle tope.',
      'Un presupuesto no es castigo, es un dinomapa para tus lucas.',
      'Elige la categoría y el monto. Yo llevo la dinocuenta.',
      'Con un dinolímite sabes cuánto te queda, sin sorpresas.',
      '¿Dinolujos, salidas o transporte? Elige qué quieres ordenar.',
    ],
    CompanionSituation.goalNew: [
      '¿Qué dinosueño quieres juntar? Ponle nombre y monto.',
      'Una dinometa clara se cumple más fácil. ¡Vamos!',
      '¿Vacaciones, un notebook o un fondo para imprevistos? Anotemos tu dinometa.',
      'Paso a paso se llega lejos, dinoamigo. ¿Cuál es tu meta?',
      'Ponle fecha si quieres; sin apuro, a tu dinoritmo.',
      '¡Bacán! Una nueva dinometa en camino.',
    ],
    CompanionSituation.contribution: [
      'Un dinopaso más hacia tu meta. ¿Cuánto apartas hoy?',
      '¡Cada aporte cuenta, dinoamigo!',
      'Guardemos unas lucas en tu dinoalcancía.',
      '¡Dinoahorro en marcha! Anota tu aporte.',
      'Poquito a poco se llena la dinoalcancía.',
      'Apartar plata para tu meta es puro dinoéxito.',
    ],
    CompanionSituation.withdrawal: [
      'Tranqui, sacar de tu meta también es parte del dinoplan.',
      'A veces se necesita la plata. Anotemos el retiro sin dinodrama.',
      '¿Cuánto sacas de tu meta? Lo dejo dinoanotado.',
      'No pasa nada, dinoamigo. Después seguimos juntando.',
      'Registrar el retiro mantiene tus dinonúmeros al día.',
      'Usar lo ahorrado para lo que importa también es dinoéxito.',
    ],
    CompanionSituation.categoryNew: [
      'Ordenemos tus dinocosas con una categoría nueva.',
      '¿Falta una categoría? Créala a tu dinomedida.',
      'Ponle un nombre que entiendas al tiro. ¡Dinoorden!',
      'Con buenas categorías, Saurio hace mejor su dinoanálisis.',
      '¿Mascotas, hobbies o dinolujos? Tú eliges cómo ordenar.',
      'Una categoría más y tus dinocosas quedan ordenaditas.',
    ],
    CompanionSituation.edit: [
      'Corrijamos lo que haga falta, sin dinoapuro.',
      'Tranqui, todo se puede ajustar, dinoamigo.',
      'Revisemos este dato y lo dejamos dinoperfecto.',
      'Un cambio chiquito y quedamos al día. ¡Dinoarreglo!',
      'Equivocarse es parte del dinocamino. Ajustemos.',
      'Cambia lo que necesites; yo guardo la dinoversión nueva.',
    ],
    CompanionSituation.saved: [
      '¡Listo, dinoamigo! Quedó guardado.',
      '¡Dinoanotado! Tus números siguen al día.',
      'Guardadito. ¡Eso es puro dinoorden!',
      '¡Bacán! Un dinopaso más para ordenar tus lucas.',
      'Quedó registrado. ¡Dinoéxito!',
      '¡Hecho! Saurio ya puede revisarlo en su dinoanálisis.',
    ],
    CompanionSituation.formError: [
      'Tranqui, dinoamigo: falta un dato. Te llevo al campo.',
      'Casi, casi. Revisemos el campo marcado, sin dinodrama.',
      'Ups, algo quedó a medias. Lo arreglamos al tiro, dinoamigo.',
      'Un dato más y quedamos dinolistos.',
      'No pasa nada: te marqué lo que falta. ¡Dinoánimo!',
      'Mira el campo en rojo; con eso quedamos dinoperfectos.',
    ],
  };

  /// Ayuda corta de Eco para un campo (Sprint 8, D5).
  static String help(FieldHelpTopic topic) => switch (topic) {
    FieldHelpTopic.amount =>
      'Escribe el monto sin puntos; yo los pongo. Solo pesos enteros, '
          'dinoamigo.',
    FieldHelpTopic.account =>
      'Es de dónde salió o a dónde llegó la plata. Así tus dinosaldos '
          'cuadran.',
    FieldHelpTopic.category =>
      'Te muestro primero las que más usas. Toca «Más» para ver todas tus '
          'dinocategorías.',
    FieldHelpTopic.openingBalance =>
      'Lo que tiene la cuenta hoy. Si no lo sabes, déjalo vacío y lo '
          'ajustamos después, sin dinoapuro.',
  };
}

/// Campos con ayuda a pedido (Sprint 8, D5).
enum FieldHelpTopic { amount, account, category, openingBalance }
