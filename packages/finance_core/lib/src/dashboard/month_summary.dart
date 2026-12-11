import 'package:meta/meta.dart';

import '../money/currency.dart';
import '../money/money.dart';
import '../movements/movement.dart';
import '../time/local_date.dart';

/// Lo real de un mes calendario (US-17): solo movimientos confirmados y sin
/// transferencias (RN-007).
@immutable
final class MonthSummary {
  const MonthSummary({
    required this.income,
    required this.expense,
    required this.fixedExpense,
  });

  final Money income;
  final Money expense;

  /// Gastos enlazados a un compromiso (D5).
  final Money fixedExpense;

  /// Gastos no enlazados a un compromiso (D5).
  Money get variableExpense => expense - fixedExpense;

  /// Ingresos recibidos − gastos pagados.
  Money get balance => income - expense;

  /// Resumen del mes de [anyDay]. [linkedMovementIds] son los movimientos
  /// que pagan un vencimiento de compromiso.
  static MonthSummary of(
    Iterable<Movement> movements,
    LocalDate anyDay,
    Currency currency, {
    Set<String> linkedMovementIds = const {},
  }) {
    final inMonth = movementsOfMonth(movements, anyDay, currency);
    Money sum(Iterable<Movement> list) =>
        Money.sum(list.map((m) => m.amount), currency);
    final expenses = inMonth.where((m) => m.kind == MovementKind.expense);
    return MonthSummary(
      income: sum(inMonth.where((m) => m.kind == MovementKind.income)),
      expense: sum(expenses),
      fixedExpense: sum(
        expenses.where((m) => linkedMovementIds.contains(m.id)),
      ),
    );
  }

  /// Ingresos y gastos confirmados del mes de [anyDay] en [currency].
  static List<Movement> movementsOfMonth(
    Iterable<Movement> movements,
    LocalDate anyDay,
    Currency currency,
  ) {
    final first = anyDay.firstOfMonth;
    final last = anyDay.lastOfMonth;
    return movements
        .where(
          (m) =>
              m.isConfirmed &&
              m.amount.currency == currency &&
              (m.kind == MovementKind.income ||
                  m.kind == MovementKind.expense) &&
              !m.date.isBefore(first) &&
              !m.date.isAfter(last),
        )
        .toList();
  }
}
