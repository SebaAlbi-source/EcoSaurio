import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/persistence/today.dart';
import '../../categories/application/categories_providers.dart';
import '../../commitments/application/commitments_providers.dart';
import '../../dashboard/application/dashboard_providers.dart';
import '../../movements/application/movements_providers.dart';

/// Lo que muestra el dinoanálisis (Sprint 10). Los montos vienen de
/// `MonthAnalysis` en `finance_core`.
class AnalysisView {
  AnalysisView({
    required this.analysis,
    required List<Category> categories,
    required this.month,
    required this.isCurrentMonth,
  }) : categoryNames = {for (final c in categories) c.id: c.name};

  final MonthAnalysis analysis;
  final Map<String, String> categoryNames;
  final LocalDate month;
  final bool isCurrentMonth;

  String name(String categoryId) => categoryNames[categoryId] ?? '';
}

/// Usa el mismo mes que Inicio.
final analysisViewProvider = Provider<AsyncValue<AnalysisView>>((ref) {
  final movements = ref.watch(movementsStreamProvider);
  final commitments = ref.watch(commitmentsStreamProvider);
  final categories = ref.watch(categoriesStreamProvider);
  final month = ref.watch(selectedMonthProvider);
  final today = ref.watch(todayProvider)();
  return combineAsync([movements, commitments, categories], () {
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
    );
  });
});
