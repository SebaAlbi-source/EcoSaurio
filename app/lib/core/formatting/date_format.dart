import 'package:finance_core/finance_core.dart';

/// Fechas en español corto, por ejemplo "9 dic 2026". Presentación pura.
abstract final class DateText {
  static const _months = [
    'ene',
    'feb',
    'mar',
    'abr',
    'may',
    'jun',
    'jul',
    'ago',
    'sep',
    'oct',
    'nov',
    'dic',
  ];

  static String short(LocalDate date) =>
      '${date.day} ${_months[date.month - 1]} ${date.year}';
}
