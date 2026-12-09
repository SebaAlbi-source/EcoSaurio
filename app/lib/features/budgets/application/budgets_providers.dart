import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/persistence/clock.dart';
import '../../../core/persistence/database_provider.dart';
import '../../../core/persistence/today.dart';
import '../../categories/application/categories_providers.dart';
import '../../commitments/application/commitments_providers.dart';
import '../../dashboard/application/dashboard_providers.dart';
import '../../movements/application/movements_providers.dart';
import '../data/drift_budget_repository.dart';
import 'budgets_service.dart';

final budgetRepositoryProvider = Provider<BudgetRepository>(
  (ref) => DriftBudgetRepository(
    ref.watch(appDatabaseProvider).requireValue,
    clock: ref.watch(clockProvider),
  ),
);

final budgetsServiceProvider = Provider<BudgetsService>(
  (ref) => BudgetsService(
    ref.watch(budgetRepositoryProvider),
    ref.watch(categoryRepositoryProvider),
    newId: const Uuid().v7,
    today: ref.watch(todayProvider),
  ),
);

final budgetsStreamProvider = StreamProvider<List<Budget>>(
  (ref) => ref.watch(budgetRepositoryProvider).watchAll(),
);

/// Presupuestos del mes elegido en Inicio, con nombres de categoría.
class BudgetsView {
  BudgetsView({
    required this.statuses,
    required List<Category> categories,
    required this.budgets,
  }) : categoryNames = {for (final c in categories) c.id: c.name};

  final List<BudgetStatus> statuses;
  final List<Budget> budgets;
  final Map<String, String> categoryNames;
}

final budgetsViewProvider = Provider<AsyncValue<BudgetsView>>((ref) {
  final budgets = ref.watch(budgetsStreamProvider);
  final movements = ref.watch(movementsStreamProvider);
  final commitments = ref.watch(commitmentsStreamProvider);
  final resolutions = ref.watch(resolutionsStreamProvider);
  final categories = ref.watch(categoriesStreamProvider);
  final month = ref.watch(selectedMonthProvider);
  final today = ref.watch(todayProvider)();
  return combineAsync(
    [budgets, movements, commitments, resolutions, categories],
    () => BudgetsView(
      statuses: BudgetReport.of(
        budgets: budgets.requireValue,
        movements: movements.requireValue,
        commitments: commitments.requireValue,
        resolutions: resolutions.requireValue,
        anyDay: month,
        today: today,
        currency: Currency.clp,
      ),
      categories: categories.requireValue,
      budgets: budgets.requireValue,
    ),
  );
});
