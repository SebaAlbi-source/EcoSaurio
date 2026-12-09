/// Lectura de montos escritos por el usuario.
///
/// Es entrada de datos, no cálculo: convierte texto en pesos enteros o
/// devuelve `null` si el texto no es un monto válido.
abstract final class MoneyInput {
  /// Máximo absoluto aceptado: mil billones de pesos.
  static const maxAbsolute = 1000000000000000;

  static final _plain = RegExp(r'^-?\d+$');
  static final _grouped = RegExp(r'^-?\d{1,3}(\.\d{3})+$');

  /// Acepta `1250000`, `1.250.000`, `-15000`, `0`, con o sin `$` y espacios
  /// exteriores. Rechaza decimales (`1,5`), letras y separadores mal puestos.
  static int? parseClp(String raw) {
    var text = raw.trim().replaceFirst(r'$', '');
    if (text.startsWith(r'-$')) text = '-${text.substring(2)}';
    text = text.replaceAll(' ', '');
    if (!_plain.hasMatch(text) && !_grouped.hasMatch(text)) return null;
    final value = int.tryParse(text.replaceAll('.', ''));
    if (value == null || value.abs() > maxAbsolute) return null;
    return value;
  }
}
