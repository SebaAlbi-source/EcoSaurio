import 'package:finance_core/finance_core.dart';
import 'package:test/test.dart';

void main() {
  test('lee y escribe YYYY-MM-DD', () {
    final date = LocalDate.parse('2026-02-03');
    expect(date, LocalDate(2026, 2, 3));
    expect(date.toIso(), '2026-02-03');
  });

  test('rechaza fechas que no existen', () {
    expect(() => LocalDate(2026, 2, 30), throwsArgumentError);
    expect(() => LocalDate.parse('2026-2-3'), throwsFormatException);
  });

  test('ordena por calendario', () {
    expect(LocalDate(2026, 12, 31).isBefore(LocalDate(2027, 1, 1)), isTrue);
    expect(LocalDate(2026, 3, 1).isAfter(LocalDate(2026, 2, 28)), isTrue);
  });
}
