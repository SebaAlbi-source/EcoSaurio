import 'package:finance_core/finance_core.dart';
import 'package:intl/intl.dart';

/// Formatea montos para mostrarlos al usuario.
///
/// Es presentación: no hace cálculos. CLP se muestra como `$1.250.000`.
abstract final class MoneyFormat {
  static String format(Money money) {
    final digits = money.currency.minorUnitDigits;
    final number = NumberFormat.decimalPatternDigits(
      locale: 'es_CL',
      decimalDigits: digits,
    );
    final sign = money.isNegative ? '-' : '';
    final absolute = money.abs().minorUnits;
    final text = digits == 0
        ? number.format(absolute)
        : _formatWithMinorUnits(number, absolute, digits);
    return '$sign\$$text';
  }

  static String _formatWithMinorUnits(NumberFormat f, int units, int digits) {
    // Solo para monedas con decimales (no existen en el MVP). Se separa la
    // parte entera y la decimal con enteros para no pasar por double.
    final divisor = _pow10(digits);
    final whole = units ~/ divisor;
    final minor = (units % divisor).toString().padLeft(digits, '0');
    final wholeText = NumberFormat.decimalPattern(f.locale).format(whole);
    return '$wholeText${f.symbols.DECIMAL_SEP}$minor';
  }

  static int _pow10(int n) {
    var result = 1;
    for (var i = 0; i < n; i++) {
      result *= 10;
    }
    return result;
  }
}
