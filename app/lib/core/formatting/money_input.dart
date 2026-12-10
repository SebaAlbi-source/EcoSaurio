import 'package:flutter/services.dart';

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

/// Pone los puntos de miles mientras se escribe un monto (`150000` →
/// `150.000`). Es presentación: el valor se sigue leyendo con
/// [MoneyInput.parseClp]. Acepta solo dígitos y, si [allowNegative], un
/// signo menos al inicio.
class MoneyInputFormatter extends TextInputFormatter {
  MoneyInputFormatter({this.allowNegative = false});

  final bool allowNegative;

  /// Dígitos de [MoneyInput.maxAbsolute].
  static const _maxDigits = 16;

  /// Texto inicial de un campo de monto: `150000` → `150.000`.
  static String format(int value) {
    final digits = value.abs().toString();
    return '${value < 0 ? '-' : ''}${_group(digits)}';
  }

  static String _group(String digits) {
    final out = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) out.write('.');
      out.write(digits[i]);
    }
    return out.toString();
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    final negative = allowNegative && text.trimLeft().startsWith('-');
    var digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    digits = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (digits.length > _maxDigits) return oldValue;
    final formatted = '${negative ? '-' : ''}${_group(digits)}';
    // El cursor queda con la misma cantidad de dígitos a su derecha.
    final cursor = newValue.selection.isValid
        ? newValue.selection.extentOffset.clamp(0, text.length)
        : text.length;
    final digitsAfter = text
        .substring(cursor)
        .replaceAll(RegExp(r'[^0-9]'), '')
        .length;
    var offset = formatted.length;
    for (var seen = 0; offset > 0 && seen < digitsAfter; offset--) {
      if (RegExp(r'\d').hasMatch(formatted[offset - 1])) seen++;
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
