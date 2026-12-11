import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/persistence/today.dart';
import '../../budgets/application/budgets_providers.dart';
import '../../categories/application/categories_providers.dart';
import '../../commitments/application/commitments_providers.dart';
import '../../dashboard/application/dashboard_providers.dart';
import '../../goals/application/goals_providers.dart';
import '../../movements/application/movements_providers.dart';

/// Lo que muestra el dinoanálisis (Sprint 10). Los montos vienen de
/// `MonthAnalysis` en `finance_core`.
class AnalysisView {
  AnalysisView({
    required this.analysis,
    required List<Category> categories,
    required this.month,
    required this.isCurrentMonth,
    required this.hasAccounts,
    required this.today,
    this.treat,
  }) : categoryNames = {for (final c in categories) c.id: c.name};

  final MonthAnalysis analysis;
  final Map<String, String> categoryNames;
  final LocalDate month;
  final bool isCurrentMonth;
  final bool hasAccounts;
  final LocalDate today;

  /// Dinolujos (RN-015): solo en el mes en curso y con cuentas (D3, D5).
  final TreatMoney? treat;

  String name(String categoryId) => categoryNames[categoryId] ?? '';
}

/// Usa el mismo mes que Inicio.
final analysisViewProvider = Provider<AsyncValue<AnalysisView>>((ref) {
  final movements = ref.watch(movementsStreamProvider);
  final commitments = ref.watch(commitmentsStreamProvider);
  final categories = ref.watch(categoriesStreamProvider);
  final month = ref.watch(selectedMonthProvider);
  final today = ref.watch(todayProvider)();
  final dashboard = ref.watch(dashboardViewProvider);
  final goals = ref.watch(goalsViewProvider);
  final budgets = ref.watch(budgetsViewProvider);
  return combineAsync(
    [movements, commitments, categories, dashboard, goals, budgets],
    () {
      final home = dashboard.requireValue;
      final available = home.available;
      return AnalysisView(
        analysis: MonthAnalysis.of(
          movements: movements.requireValue,
          commitments: commitments.requireValue,
          month: month,
          today: today,
          currency: Currency.clp,
        ),
        categories: categories.requireValue,
        month: month,
        isCurrentMonth: month == today.firstOfMonth,
        hasAccounts: home.hasAccounts,
        today: today,
        treat: available != null && home.hasAccounts
            ? TreatMoney.of(
                available: available,
                reservedInGoals: goals.requireValue.reserved,
                budgets: budgets.requireValue.statuses,
                currency: Currency.clp,
              )
            : null,
      );
    },
  );
});
