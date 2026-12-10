import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/persistence/clock.dart';
import '../../../core/persistence/database_provider.dart';
import '../../../core/persistence/today.dart';
import '../../accounts/application/accounts_providers.dart';
import '../../movements/application/movements_providers.dart';
import '../data/drift_goal_repository.dart';
import '../data/goal_celebration_repository.dart';
import 'goals_service.dart';

final goalRepositoryProvider = Provider<GoalRepository>(
  (ref) => DriftGoalRepository(
    ref.watch(appDatabaseProvider).requireValue,
    clock: ref.watch(clockProvider),
  ),
);

final goalsServiceProvider = Provider<GoalsService>(
  (ref) => GoalsService(
    ref.watch(goalRepositoryProvider),
    ref.watch(accountRepositoryProvider),
    newId: const Uuid().v7,
    today: ref.watch(todayProvider),
  ),
);

final goalCelebrationRepositoryProvider = Provider<GoalCelebrationRepository>(
  (ref) =>
      GoalCelebrationRepository(ref.watch(appDatabaseProvider).requireValue),
);

/// Si la meta ya se celebró. Se descarta al salir del detalle, así que la
/// celebración se ve mientras esa pantalla siga abierta y nunca más.
final goalCelebratedProvider = FutureProvider.autoDispose.family<bool, String>(
  (ref, goalId) =>
      ref.watch(goalCelebrationRepositoryProvider).celebrated(goalId),
);

final goalsStreamProvider = StreamProvider<List<Goal>>(
  (ref) => ref.watch(goalRepositoryProvider).watchAll(),
);

final contributionsStreamProvider = StreamProvider<List<GoalContribution>>(
  (ref) => ref.watch(goalRepositoryProvider).watchContributions(),
);

/// Metas con su avance, calculado en `finance_core`.
class GoalsView {
  GoalsView({
    required List<Goal> goals,
    required this.contributions,
    required LocalDate today,
  }) : progress = [
         for (final g in goals) GoalProgress.of(g, contributions, today),
       ],
       reserved = GoalProgress.reservedInActive(
         goals,
         contributions,
         Currency.clp,
       );

  final List<GoalProgress> progress;
  final List<GoalContribution> contributions;

  /// Apartado en metas activas (línea informativa de Inicio, D5).
  final Money reserved;

  List<GoalProgress> get active =>
      progress.where((p) => p.goal.isActive).toList();

  List<GoalProgress> get completed =>
      progress.where((p) => !p.goal.isActive).toList();

  GoalProgress? byId(String id) =>
      progress.where((p) => p.goal.id == id).firstOrNull;

  /// Aportes de una meta, más recientes primero.
  List<GoalContribution> contributionsOf(String goalId) =>
      contributions.where((c) => c.goalId == goalId).toList()
        ..sort((a, b) => b.date.compareTo(a.date));
}

final goalsViewProvider = Provider<AsyncValue<GoalsView>>((ref) {
  final goals = ref.watch(goalsStreamProvider);
  final contributions = ref.watch(contributionsStreamProvider);
  // Un aporte deja de contar si se elimina su transferencia.
  ref.watch(movementsStreamProvider);
  final today = ref.watch(todayProvider)();
  return combineAsync(
    [goals, contributions],
    () => GoalsView(
      goals: goals.requireValue,
      contributions: contributions.requireValue,
      today: today,
    ),
  );
});
