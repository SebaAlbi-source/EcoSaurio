import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/persistence/database_provider.dart';
import '../../../core/persistence/today.dart';
import '../../commitments/application/commitments_providers.dart';
import '../../commitments/application/commitments_service.dart';
import '../data/onboarding_repository.dart';

final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => OnboardingRepository(ref.watch(appDatabaseProvider).requireValue),
);

/// Si ya se respondió el ingreso mensual. Se invalida al guardarlo.
final incomeAnsweredProvider = FutureProvider<bool>(
  (ref) => ref.watch(onboardingRepositoryProvider).incomeAnswered(),
);

/// Un gasto habitual elegido en el onboarding (Sprint 9, D3).
class UsualExpense {
  const UsualExpense({
    required this.categoryId,
    required this.name,
    required this.amount,
    required this.day,
  });

  final String categoryId;
  final String name;
  final Money amount;
  final int day;
}

/// Guarda lo que se responde en el onboarding como ingresos esperados y
/// pagos pendientes mensuales. Nada cambia saldos (RN-002, RN-003).
class OnboardingService {
  OnboardingService(this._ref);

  final Ref _ref;

  static const incomeCategoryId = 'base-in-salary';

  /// Guarda el ingreso mensual: una fuente por parte, o ninguna si es 0.
  /// Devuelve la primera regla que no se cumple, si hay.
  Future<Object?> saveIncome(MonthlyIncomePlan plan) async {
    final violation = plan.validate();
    if (violation != null) return violation;
    final today = _ref.read(todayProvider)();
    final service = _ref.read(commitmentsServiceProvider);
    for (final source in plan.sources) {
      final result = await service.create(
        kind: CommitmentKind.income,
        name: source.name,
        amount: source.amount,
        categoryId: incomeCategoryId,
        schedule: Schedule(plan.firstDue(today), Frequency.monthly),
        accountId: null,
      );
      if (result is CommitmentRejected) return result.violation;
    }
    await _ref.read(onboardingRepositoryProvider).markIncomeAnswered();
    _ref.invalidate(incomeAnsweredProvider);
    return null;
  }

  /// Guarda los gastos habituales elegidos.
  Future<Object?> saveExpenses(List<UsualExpense> expenses) async {
    final today = _ref.read(todayProvider)();
    final service = _ref.read(commitmentsServiceProvider);
    for (final e in expenses) {
      final result = await service.create(
        kind: CommitmentKind.expense,
        name: e.name,
        amount: e.amount,
        categoryId: e.categoryId,
        schedule: Schedule(
          Schedule.nextMonthlyDue(today, e.day),
          Frequency.monthly,
        ),
        accountId: null,
      );
      if (result is CommitmentRejected) return result.violation;
    }
    return null;
  }
}

final onboardingServiceProvider = Provider<OnboardingService>(
  OnboardingService.new,
);
