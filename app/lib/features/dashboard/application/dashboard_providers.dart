import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/persistence/today.dart';
import '../../accounts/application/accounts_providers.dart';
import '../../categories/application/categories_providers.dart';
import '../../commitments/application/commitments_providers.dart';
import '../../budgets/application/budgets_providers.dart';
import '../../movements/application/movements_providers.dart';
import '../../onboarding/application/onboarding_providers.dart';

/// Mes que muestra Inicio: el primer día de ese mes. Parte en el actual.
final selectedMonthProvider =
    NotifierProvider<SelectedMonthNotifier, LocalDate>(
      SelectedMonthNotifier.new,
    );

class SelectedMonthNotifier extends Notifier<LocalDate> {
  @override
  LocalDate build() => ref.read(todayProvider)().firstOfMonth;

  void previous() => state = state.addMonths(-1);

  /// No avanza más allá del mes en curso.
  void next() {
    final current = ref.read(todayProvider)().firstOfMonth;
    if (state.isBefore(current)) state = state.addMonths(1);
  }
}

/// Un vencimiento que tiene un movimiento parecido sin asociar: puede que ya
/// esté pagado y se esté descontando dos veces (RN-005).
class AssociationHint {
  const AssociationHint(this.occurrence);

  final Occurrence occurrence;
}

/// Lo que muestra Inicio. Todos los montos vienen de `finance_core`.
class DashboardView {
  DashboardView({
    required List<Account> accounts,
    required List<Movement> movements,
    required List<Commitment> commitments,
    required List<Resolution> resolutions,
    required List<Category> categories,
    required this.month,
    required this.today,
  }) : isCurrentMonth = month == today.firstOfMonth,
       hasAccounts = accounts.isNotEmpty,
       hasIncomeCommitments = commitments.any(
         (c) => c.kind == CommitmentKind.income,
       ),
       hasMovementsThisMonth = movements.any(
         (m) => m.date.firstOfMonth == today.firstOfMonth,
       ),
       categoryNames = {for (final c in categories) c.id: c.name} {
    final linked = {
      for (final r in resolutions)
        if (r.movementId != null) r.movementId!,
    };
    summary = MonthSummary.of(
      movements,
      month,
      Currency.clp,
      linkedMovementIds: linked,
    );
    pendingCommitments = CommitmentAgenda.unresolvedInMonth(
      commitments,
      resolutions,
      month,
      today,
      CommitmentKind.expense,
      Currency.clp,
    );
    categoryShares = CategoryBreakdown.expensesOf(
      movements,
      month,
      Currency.clp,
    );
    if (isCurrentMonth) {
      available = AvailableMoney.estimate(
        accounts: accounts,
        movements: movements,
        commitments: commitments,
        resolutions: resolutions,
        today: today,
        currency: Currency.clp,
      );
      final toPay = [
        ...CommitmentAgenda.overdue(commitments, resolutions, today),
        ...CommitmentAgenda.between(
          commitments,
          resolutions,
          today,
          today.lastOfMonth,
          today,
        ).where((o) => o.status == OccurrenceStatus.pending),
      ].where((o) => o.commitment.kind == CommitmentKind.expense);
      hints = [
        for (final o in toPay)
          if (CommitmentAgenda.candidates(
            o.commitment,
            o.dueDate,
            movements,
            linked,
          ).isNotEmpty)
            AssociationHint(o),
      ];
      overdue = CommitmentAgenda.overdue(commitments, resolutions, today);
      upcoming = CommitmentAgenda.upcoming(commitments, resolutions, today);
      payments = DueStatus.sortForCards([
        ...overdue,
        ...upcoming.where((o) => o.status == OccurrenceStatus.pending),
      ], today).take(paymentCards).toList();
    } else {
      available = null;
      hints = const [];
      overdue = const [];
      upcoming = const [];
      payments = const [];
    }
  }

  final LocalDate month;
  final LocalDate today;
  final bool isCurrentMonth;
  final Map<String, String> categoryNames;
  late final MonthSummary summary;
  late final Money pendingCommitments;
  late final List<CategoryShare> categoryShares;

  /// Solo en el mes en curso (D4).
  late final AvailableMoney? available;
  late final List<AssociationHint> hints;
  late final List<Occurrence> overdue;
  late final List<Occurrence> upcoming;

  /// Los pagos que Inicio muestra con «Ya lo pagué»: atrasados primero
  /// (Sprint 9, D4).
  late final List<Occurrence> payments;
  static const paymentCards = 3;

  final bool hasAccounts;
  final bool hasIncomeCommitments;
  final bool hasMovementsThisMonth;
}

final dashboardViewProvider = Provider<AsyncValue<DashboardView>>((ref) {
  final accounts = ref.watch(accountsStreamProvider);
  final movements = ref.watch(movementsStreamProvider);
  final commitments = ref.watch(commitmentsStreamProvider);
  final resolutions = ref.watch(resolutionsStreamProvider);
  final categories = ref.watch(categoriesStreamProvider);
  final month = ref.watch(selectedMonthProvider);
  final today = ref.watch(todayProvider)();
  return combineAsync(
    [accounts, movements, commitments, resolutions, categories],
    () => DashboardView(
      accounts: accounts.requireValue,
      movements: movements.requireValue,
      commitments: commitments.requireValue,
      resolutions: resolutions.requireValue,
      categories: categories.requireValue,
      month: month,
      today: today,
    ),
  );
});

/// Lo que comenta Saurio en Inicio (Sprint 9, D5). Solo en el mes en curso.
final homeAlertProvider = Provider<HomeAlert?>((ref) {
  final view = ref.watch(dashboardViewProvider).value;
  if (view == null || !view.isCurrentMonth) return null;
  final answered = ref.watch(incomeAnsweredProvider).value;
  final budgets = ref.watch(budgetsViewProvider).value;
  if (answered == null || budgets == null) return null;
  return HomeAlert.choose(
    today: view.today,
    overdue: view.overdue,
    upcoming: view.upcoming,
    hasAccounts: view.hasAccounts,
    // Quien ya tenía ingresos registrados no necesita responder de nuevo.
    incomeAnswered: answered || view.hasIncomeCommitments,
    hasMovementsThisMonth: view.hasMovementsThisMonth,
    anyBudgetExceeded: budgets.statuses.any(
      (s) => s.state == BudgetState.exceeded,
    ),
  );
});
