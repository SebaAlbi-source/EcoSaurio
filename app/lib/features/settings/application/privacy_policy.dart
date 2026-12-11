/// Política de privacidad en lenguaje simple (US-28). Es la fuente del texto;
/// `docs/PRIVACY_POLICY.md` lo repite y una prueba verifica que coincidan.
///
/// Texto informativo para la versión local (MVP 1). Requiere revisión legal
/// antes de publicar en tiendas.
abstract final class PrivacyPolicy {
  static const title = 'Política de privacidad de Ecosaurio';

  /// Fecha de esta versión del texto.
  static const version = '11 de diciembre de 2026';

  static const sections = <(String, String)>[
    (
      'Qué datos guarda',
      'Solo lo que tú registras: cuentas y saldos iniciales, ingresos, gastos '
          'y transferencias, pagos pendientes, presupuestos y metas de ahorro. '
          'Ecosaurio no te pide nombre, correo, RUT ni claves de tu banco.',
    ),
    (
      'Dónde quedan',
      'En este teléfono, en una base de datos cifrada. La clave que la '
          'protege está en el almacén seguro del sistema (Keystore en Android, '
          'Keychain en iPhone) y no sale del teléfono.',
    ),
    (
      'Qué no hacemos',
      'Esta versión no se conecta a internet: no envía tus datos a ningún '
          'servidor, no los vende ni los comparte, no muestra publicidad y no '
          'usa herramientas de seguimiento.',
    ),
    (
      'Comentarios',
      'Si usas Ajustes, Enviar comentarios, Ecosaurio abre tu app de correo '
          'con tu mensaje, la versión de la app y la del sistema del teléfono. '
          'Nada se envía hasta que tú tocas Enviar en tu correo, y el mensaje '
          'no incluye tus datos financieros. Solo lo usamos para mejorar la '
          'app.',
    ),
    (
      'Respaldos',
      'El respaldo automático de Android está desactivado para Ecosaurio, y '
          'en iPhone la clave no viaja en los respaldos de iCloud. Para '
          'respaldar o llevarte tus datos, usa Ajustes, Exportar mis datos. '
          'El archivo exportado no tiene contraseña: guárdalo en un lugar '
          'seguro.',
    ),
    (
      'Tus derechos',
      'La Ley 21.719 de protección de datos personales te da derecho a '
          'acceder a tus datos, llevártelos y pedir que se eliminen. En '
          'Ecosaurio lo haces tú, desde Ajustes: Exportar mis datos y Borrar '
          'todos mis datos. Borrar elimina la base y su clave del teléfono y '
          'no se puede deshacer.',
    ),
    (
      'Cambios',
      'Si una versión futura agrega una cuenta o sincronización por '
          'internet, esta política se actualizará y la app te lo dirá antes '
          'de usar esas funciones.',
    ),
  ];

  /// El texto completo en Markdown, tal como aparece en la documentación.
  static String markdown() {
    final buffer = StringBuffer('# $title\n\nVersión del $version.\n');
    for (final (heading, body) in sections) {
      buffer.write('\n## $heading\n\n$body\n');
    }
    return buffer.toString();
  }
}
