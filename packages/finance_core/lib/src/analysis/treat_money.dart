import 'package:meta/meta.dart';

import '../budgets/budget.dart';
import '../dashboard/available_money.dart';
import '../money/currency.dart';
import '../money/money.dart';

/// Dinolujos (RN-015): lo que queda este mes para gustos personales sin
/// tocar lo planeado. Es una estimación.
@immutable
final class TreatMoney {
  const TreatMoney({
    required this.available,
    required this.reservedInGoals,
    required this.budgetsLeft,
  });

  /// A: disponible estimado del mes en curso (RN-005).
  final Money available;

  /// B: apartado en metas activas (RN-012).
  final Money reservedInGoals;

  /// C: lo que queda por gastar de los presupuestos, sin contar dos veces los
  /// pagos pendientes que el disponible ya restó (D2).
  final Money budgetsLeft;

  /// A − B − C. Puede ser 0 o negativo: entonces no hay dinolujos.
  Money get total => available - reservedInGoals - budgetsLeft;

  bool get hasTreats => total.isPositive;

  factory TreatMoney.of({
    required AvailableMoney available,
    required Money reservedInGoals,
    required Iterable<BudgetStatus> budgets,
    required Currency currency,
  }) => TreatMoney(
    available: available.total,
    reservedInGoals: reservedInGoals,
    budgetsLeft: budgetsLeftOf(budgets, currency),
  );

  /// Σ max(0, límite − gastado − pendientes) por presupuesto.
  static Money budgetsLeftOf(
    Iterable<BudgetStatus> budgets,
    Currency currency,
  ) {
    var sum = 0;
    for (final b in budgets) {
      if (b.limit.currency != currency) continue;
      final left =
          b.limit.minorUnits -
          b.spent.minorUnits -
          b.pendingCommitments.minorUnits;
      if (left > 0) sum += left;
    }
    return Money(sum, currency);
  }
}
