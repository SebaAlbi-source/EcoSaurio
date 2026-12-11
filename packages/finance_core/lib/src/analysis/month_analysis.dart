import 'package:meta/meta.dart';

import '../commitments/commitment.dart';
import '../dashboard/category_breakdown.dart';
import '../money/currency.dart';
import '../money/money.dart';
import '../movements/movement.dart';
import '../time/local_date.dart';

/// Rango de fechas, ambos extremos incluidos.
@immutable
final class Period {
  const Period(this.from, this.to);

  final LocalDate from;
  final LocalDate to;

  bool contains(LocalDate date) => !date.isBefore(from) && !date.isAfter(to);

  @override
  bool operator ==(Object other) =>
      other is Period && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);

  @override
  String toString() => 'Period($from, $to)';
}

/// Cambio de gasto de una categoría entre dos períodos (RN-013).
@immutable
final class CategoryChange {
  const CategoryChange({
    required this.categoryId,
    required this.current,
    required this.previous,
  });

  final String categoryId;
  final Money current;
  final Money previous;

  /// Actual menos anterior: positivo si subió.
  Money get difference => current - previous;

  bool get increased => difference.isPositive;

  /// No hubo gasto en el período anterior: sin porcentaje.
  bool get isNew => !previous.isPositive;

  /// Porcentaje entero de la diferencia, redondeado hacia abajo. Nulo si la
  /// categoría es nueva.
  int? get percent =>
      isNew ? null : difference.abs().minorUnits * 100 ~/ previous.minorUnits;
}

/// Idea de ahorro posible (RN-014). Es una estimación, no una tarea.
@immutable
final class SavingIdea {
  const SavingIdea({
    required this.categoryId,
    required this.base,
    required this.amount,
  });

  final String categoryId;

  /// Gasto de la categoría en el mes anterior completo.
  final Money base;

  /// El 10 % de [base], redondeado hacia abajo a $100.
  final Money amount;
}

/// Comparación de meses (RN-013) e idea de ahorro (RN-014). Dart puro.
abstract final class MonthComparison {
  /// D4: una categoría cambió si la diferencia es de al menos [minPercent] %
  /// y de al menos [minAmount] unidades (pesos en CLP).
  static const minPercent = 10;
  static const minAmount = 5000;

  /// Cuántos cambios se muestran.
  static const maxChanges = 3;

  /// D3: días desde el primer movimiento para tener historia.
  static const minHistoryDays = 28;

  /// RN-014: porcentaje de la idea, gasto mínimo y redondeo.
  static const ideaPercent = 10;
  static const ideaMinBase = 10000;
  static const ideaRounding = 100;

  /// Período del mes de [month] que se analiza y su comparable del mes
  /// anterior (D2). El mes en curso va hasta [today] y se compara con los
  /// mismos días del mes anterior (o hasta su último día, si es más corto).
  /// Un mes cerrado se compara completo con el anterior completo.
  static (Period current, Period previous) periods(
    LocalDate month,
    LocalDate today,
  ) {
    final first = month.firstOfMonth;
    final previousFirst = first.addMonths(-1);
    if (first == today.firstOfMonth) {
      final lastDay = LocalDate.daysInMonth(
        previousFirst.year,
        previousFirst.month,
      );
      final day = today.day < lastDay ? today.day : lastDay;
      return (
        Period(first, today),
        Period(
          previousFirst,
          LocalDate(previousFirst.year, previousFirst.month, day),
        ),
      );
    }
    return (
      Period(first, first.lastOfMonth),
      Period(previousFirst, previousFirst.lastOfMonth),
    );
  }

  /// Gastos confirmados por categoría en [period]. Las transferencias no
  /// cuentan (RN-007).
  static Map<String, int> expensesByCategory(
    Iterable<Movement> movements,
    Period period,
    Currency currency,
  ) {
    final totals = <String, int>{};
    for (final m in movements) {
      if (!m.isConfirmed ||
          m.kind != MovementKind.expense ||
          m.categoryId == null ||
          m.amount.currency != currency ||
          !period.contains(m.date)) {
        continue;
      }
      totals[m.categoryId!] =
          (totals[m.categoryId!] ?? 0) + m.amount.minorUnits;
    }
    return totals;
  }

  /// Si el cambio cumple D4.
  static bool isSignificant(CategoryChange change) {
    final diff = change.difference.abs().minorUnits;
    if (diff < minAmount) return false;
    if (change.isNew) return true;
    return diff * 100 >= minPercent * change.previous.minorUnits;
  }

  /// Los cambios que cumplen D4, de mayor a menor diferencia en pesos; a
  /// igual diferencia, por id de categoría. Como máximo [maxChanges].
  static List<CategoryChange> changes(
    Iterable<Movement> movements,
    Period current,
    Period previous,
    Currency currency,
  ) {
    final now = expensesByCategory(movements, current, currency);
    final before = expensesByCategory(movements, previous, currency);
    final ids = {...now.keys, ...before.keys};
    final all =
        [
          for (final id in ids)
            CategoryChange(
              categoryId: id,
              current: Money(now[id] ?? 0, currency),
              previous: Money(before[id] ?? 0, currency),
            ),
        ].where(isSignificant).toList()..sort((a, b) {
          final byDiff = b.difference.abs().minorUnits.compareTo(
            a.difference.abs().minorUnits,
          );
          return byDiff != 0 ? byDiff : a.categoryId.compareTo(b.categoryId);
        });
    return all.take(maxChanges).toList();
  }

  /// D3: hay historia si hay algún gasto en [previous] y el primer
  /// movimiento confirmado tiene [minHistoryDays] días o más a [today].
  static bool hasHistory(
    Iterable<Movement> movements,
    Period previous,
    LocalDate today,
    Currency currency,
  ) {
    LocalDate? earliest;
    for (final m in movements) {
      if (!m.isConfirmed) continue;
      if (earliest == null || m.date.isBefore(earliest)) earliest = m.date;
    }
    if (earliest == null || earliest.daysUntil(today) < minHistoryDays) {
      return false;
    }
    return expensesByCategory(movements, previous, currency).isNotEmpty;
  }

  /// RN-014: sobre la categoría variable (sin pagos pendientes de gasto
  /// asociados) con más gasto en el mes anterior completo a [month].
  static SavingIdea? savingIdea(
    Iterable<Movement> movements,
    Iterable<Commitment> commitments,
    LocalDate month,
    Currency currency,
  ) {
    final fixed = {
      for (final c in commitments)
        if (c.kind == CommitmentKind.expense && c.isActive) c.categoryId,
    };
    final previousFirst = month.firstOfMonth.addMonths(-1);
    final totals = expensesByCategory(
      movements,
      Period(previousFirst, previousFirst.lastOfMonth),
      currency,
    )..removeWhere((id, _) => fixed.contains(id));
    if (totals.isEmpty) return null;
    final top = totals.entries.reduce(
      (a, b) =>
          b.value > a.value ||
              (b.value == a.value && b.key.compareTo(a.key) < 0)
          ? b
          : a,
    );
    if (top.value <= ideaMinBase) return null;
    final amount =
        top.value * ideaPercent ~/ 100 ~/ ideaRounding * ideaRounding;
    return SavingIdea(
      categoryId: top.key,
      base: Money(top.value, currency),
      amount: Money(amount, currency),
    );
  }
}

/// Todo lo que muestra el dinoanálisis de un mes (US-23).
@immutable
final class MonthAnalysis {
  const MonthAnalysis._({
    required this.current,
    required this.previous,
    required this.shares,
    required this.hasHistory,
    required this.changes,
    required this.idea,
  });

  factory MonthAnalysis.of({
    required Iterable<Movement> movements,
    required Iterable<Commitment> commitments,
    required LocalDate month,
    required LocalDate today,
    required Currency currency,
  }) {
    final (current, previous) = MonthComparison.periods(month, today);
    final history = MonthComparison.hasHistory(
      movements,
      previous,
      today,
      currency,
    );
    return MonthAnalysis._(
      current: current,
      previous: previous,
      shares: CategoryBreakdown.expensesOf(
        movements.where((m) => current.contains(m.date)),
        month,
        currency,
      ),
      hasHistory: history,
      changes: history
          ? MonthComparison.changes(movements, current, previous, currency)
          : const [],
      idea: history
          ? MonthComparison.savingIdea(movements, commitments, month, currency)
          : null,
    );
  }

  final Period current;
  final Period previous;

  /// Gasto por categoría del período actual, de mayor a menor.
  final List<CategoryShare> shares;
  final bool hasHistory;
  final List<CategoryChange> changes;
  final SavingIdea? idea;

  CategoryShare? get top => shares.isEmpty ? null : shares.first;
}
