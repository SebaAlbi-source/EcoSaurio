import 'package:finance_core/finance_core.dart';

sealed class BudgetCommandResult {
  const BudgetCommandResult();
}

final class BudgetDone extends BudgetCommandResult {
  const BudgetDone();
}

final class BudgetRejected extends BudgetCommandResult {
  const BudgetRejected(this.violation);
  final BudgetRuleViolation violation;
}

final class BudgetNotFound extends BudgetCommandResult {
  const BudgetNotFound();
}

/// Casos de uso de presupuestos (US-20).
class BudgetsService {
  BudgetsService(
    this._budgets,
    this._categories, {
    required this._newId,
    required this._today,
  });

  final BudgetRepository _budgets;
  final CategoryRepository _categories;
  final String Function() _newId;
  final LocalDate Function() _today;

  Future<BudgetCommandResult> create({
    required String categoryId,
    required Money monthlyLimit,
  }) async {
    final category = (await _categories.getAll())
        .where((c) => c.id == categoryId)
        .firstOrNull;
    final violation = BudgetRules.validate(
      category: category,
      amount: monthlyLimit,
      existing: await _budgets.getAll(),
    );
    if (violation != null) return BudgetRejected(violation);
    await _budgets.create(
      Budget(
        id: _newId(),
        categoryId: categoryId,
        limits: [
          BudgetLimit(
            id: _newId(),
            fromMonth: _today().firstOfMonth,
            amount: monthlyLimit,
          ),
        ],
      ),
    );
    return const BudgetDone();
  }

  /// Cambia el límite desde el mes en curso (D1). Los meses anteriores
  /// conservan el suyo.
  Future<BudgetCommandResult> changeLimit({
    required String budgetId,
    required Money monthlyLimit,
  }) async {
    final budget = await _budgets.getById(budgetId);
    if (budget == null) return const BudgetNotFound();
    if (!monthlyLimit.isPositive) {
      return const BudgetRejected(BudgetRuleViolation.nonPositiveAmount);
    }
    await _budgets.saveLimit(
      budgetId,
      BudgetLimit(
        id: _newId(),
        fromMonth: _today().firstOfMonth,
        amount: monthlyLimit,
      ),
    );
    return const BudgetDone();
  }

  Future<BudgetCommandResult> delete(String budgetId) async {
    if (await _budgets.getById(budgetId) == null) {
      return const BudgetNotFound();
    }
    await _budgets.delete(budgetId);
    return const BudgetDone();
  }
}
