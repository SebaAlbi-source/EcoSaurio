import 'package:meta/meta.dart';

import '../money/currency.dart';
import '../money/money.dart';
import '../movements/movement.dart';
import '../time/local_date.dart';
import 'month_summary.dart';

/// Gasto de una categoría en un mes, con su porcentaje entero.
@immutable
final class CategoryShare {
  const CategoryShare({
    required this.categoryId,
    required this.amount,
    required this.percent,
  });

  final String categoryId;
  final Money amount;

  /// De 0 a 100. Los porcentajes de un desglose suman 100.
  final int percent;
}

/// Gastos por categoría (US-19, RF-008).
abstract final class CategoryBreakdown {
  /// Gastos confirmados del mes de [anyDay], por categoría, de mayor a menor.
  /// Los porcentajes usan el método del resto mayor para sumar 100. Lista
  /// vacía si no hay gastos.
  static List<CategoryShare> expensesOf(
    Iterable<Movement> movements,
    LocalDate anyDay,
    Currency currency,
  ) {
    final totals = <String, int>{};
    for (final m in MonthSummary.movementsOfMonth(
      movements,
      anyDay,
      currency,
    )) {
      if (m.kind != MovementKind.expense || m.categoryId == null) continue;
      totals[m.categoryId!] =
          (totals[m.categoryId!] ?? 0) + m.amount.minorUnits;
    }
    final entries = totals.entries.toList()
      ..sort((a, b) {
        final byAmount = b.value.compareTo(a.value);
        return byAmount != 0 ? byAmount : a.key.compareTo(b.key);
      });
    final percents = largestRemainder([for (final e in entries) e.value]);
    return [
      for (var i = 0; i < entries.length; i++)
        CategoryShare(
          categoryId: entries[i].key,
          amount: Money(entries[i].value, currency),
          percent: percents[i],
        ),
    ];
  }

  /// Porcentajes enteros de [values] (no negativos) que suman 100. Los
  /// puntos que sobran van a los mayores restos; a igual resto, al primero.
  static List<int> largestRemainder(List<int> values) {
    final total = values.fold<int>(0, (a, b) => a + b);
    if (total <= 0) return List.filled(values.length, 0);
    final floors = [for (final v in values) v * 100 ~/ total];
    final remainders = [for (final v in values) v * 100 % total];
    var missing = 100 - floors.fold<int>(0, (a, b) => a + b);
    final order = List.generate(values.length, (i) => i)
      ..sort((a, b) {
        final byRemainder = remainders[b].compareTo(remainders[a]);
        return byRemainder != 0 ? byRemainder : a.compareTo(b);
      });
    for (final i in order) {
      if (missing == 0) break;
      floors[i]++;
      missing--;
    }
    return floors;
  }
}
