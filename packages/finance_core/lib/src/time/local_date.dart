import 'package:meta/meta.dart';

/// Fecha de calendario local, sin hora ni zona horaria.
///
/// Los movimientos guardan fechas de negocio (`YYYY-MM-DD`), no instantes: un
/// gasto del 31 de enero es del 31 de enero aunque el teléfono cambie de zona.
@immutable
final class LocalDate implements Comparable<LocalDate> {
  LocalDate(this.year, this.month, this.day) {
    final check = DateTime.utc(year, month, day);
    if (check.year != year || check.month != month || check.day != day) {
      throw ArgumentError('Fecha inválida: $year-$month-$day');
    }
  }

  /// Fecha local de un [DateTime] (se usan sus campos tal cual).
  factory LocalDate.fromDateTime(DateTime value) =>
      LocalDate(value.year, value.month, value.day);

  /// Lee `YYYY-MM-DD`.
  factory LocalDate.parse(String iso) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(iso);
    if (match == null) throw FormatException('Fecha inválida', iso);
    return LocalDate(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
  }

  final int year;
  final int month;
  final int day;

  /// `YYYY-MM-DD`, que además ordena bien como texto.
  String toIso() =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  DateTime toDateTime() => DateTime(year, month, day);

  /// Suma [days] días de calendario (puede ser negativo).
  LocalDate addDays(int days) {
    final d = DateTime.utc(year, month, day + days);
    return LocalDate(d.year, d.month, d.day);
  }

  /// Suma [months] meses. Si el día no existe en el mes de destino, usa el
  /// último día de ese mes (31 de enero + 1 mes = 28 o 29 de febrero).
  LocalDate addMonths(int months) {
    final index = year * 12 + (month - 1) + months;
    final y = index ~/ 12;
    final m = index % 12 + 1;
    final last = daysInMonth(y, m);
    return LocalDate(y, m, day > last ? last : day);
  }

  /// Días entre esta fecha y [other] (positivo si [other] es posterior).
  int daysUntil(LocalDate other) => DateTime.utc(
    other.year,
    other.month,
    other.day,
  ).difference(DateTime.utc(year, month, day)).inDays;

  /// Primer día del mes de esta fecha.
  LocalDate get firstOfMonth => LocalDate(year, month, 1);

  /// Último día del mes de esta fecha.
  LocalDate get lastOfMonth => LocalDate(year, month, daysInMonth(year, month));

  static int daysInMonth(int year, int month) =>
      DateTime.utc(year, month + 1, 0).day;

  bool isAfter(LocalDate other) => compareTo(other) > 0;
  bool isBefore(LocalDate other) => compareTo(other) < 0;

  @override
  int compareTo(LocalDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      other is LocalDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIso();
}
