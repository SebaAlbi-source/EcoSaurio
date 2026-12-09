import 'package:meta/meta.dart';

import '../accounts/account.dart';
import '../money/currency.dart';
import '../money/money.dart';
import '../movements/movement.dart';
import '../time/local_date.dart';

enum GoalStatus { active, completed }

/// Meta de ahorro (US-21, RF-010).
@immutable
final class Goal {
  const Goal({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.status,
    this.targetDate,
    this.accountId,
  });

  final String id;
  final String name;
  final Money targetAmount;
  final GoalStatus status;
  final LocalDate? targetDate;

  /// Cuenta donde se guarda el dinero, si la persona la indica.
  final String? accountId;

  bool get isActive => status == GoalStatus.active;

  Goal copyWith({
    String? name,
    Money? targetAmount,
    GoalStatus? status,
    LocalDate? targetDate,
    bool clearTargetDate = false,
    String? accountId,
    bool clearAccount = false,
  }) => Goal(
    id: id,
    name: name ?? this.name,
    targetAmount: targetAmount ?? this.targetAmount,
    status: status ?? this.status,
    targetDate: clearTargetDate ? null : targetDate ?? this.targetDate,
    accountId: clearAccount ? null : accountId ?? this.accountId,
  );
}

/// Aporte a una meta (D4). Positivo aporta, negativo retira. No es un gasto;
/// si se movió dinero, [transferId] apunta a la transferencia propia.
@immutable
final class GoalContribution {
  const GoalContribution({
    required this.id,
    required this.goalId,
    required this.amount,
    required this.date,
    this.note,
    this.transferId,
  });

  final String id;
  final String goalId;
  final Money amount;
  final LocalDate date;
  final String? note;
  final String? transferId;
}

/// Avance de una meta.
@immutable
final class GoalProgress {
  const GoalProgress._({
    required this.goal,
    required this.saved,
    required this.monthlySuggestion,
  });

  /// Calcula el avance de [goal] con sus [contributions] a la fecha [today].
  factory GoalProgress.of(
    Goal goal,
    Iterable<GoalContribution> contributions,
    LocalDate today,
  ) {
    final saved = savedOf(goal, contributions);
    final remaining = _remaining(goal, saved);
    Money? suggestion;
    final date = goal.targetDate;
    if (date != null && goal.isActive && remaining.isPositive) {
      final months =
          (date.year * 12 + date.month) - (today.year * 12 + today.month) + 1;
      final count = months < 1 ? 1 : months;
      final perMonth = (remaining.minorUnits + count - 1) ~/ count;
      suggestion = Money(perMonth, remaining.currency);
    }
    return GoalProgress._(
      goal: goal,
      saved: saved,
      monthlySuggestion: suggestion,
    );
  }

  final Goal goal;

  /// Suma de aportes menos retiros.
  final Money saved;

  /// Aporte mensual para llegar a la fecha deseada (lo que falta ÷ meses
  /// que quedan, incluido el actual, hacia arriba). Nulo sin fecha, si ya se
  /// llegó o si está cumplida.
  final Money? monthlySuggestion;

  /// Lo que falta para el objetivo, mínimo cero.
  Money get remaining => _remaining(goal, saved);

  /// Ahorrado × 100 ÷ objetivo, entero hacia abajo, hasta 100.
  int get percent {
    final p = saved.minorUnits * 100 ~/ goal.targetAmount.minorUnits;
    return p > 100 ? 100 : (p < 0 ? 0 : p);
  }

  bool get reached => saved >= goal.targetAmount;

  static Money _remaining(Goal goal, Money saved) {
    final r = goal.targetAmount - saved;
    return r.isNegative ? Money.zero(r.currency) : r;
  }

  /// Lo ahorrado en [goal].
  static Money savedOf(Goal goal, Iterable<GoalContribution> contributions) =>
      Money.sum(
        contributions.where((c) => c.goalId == goal.id).map((c) => c.amount),
        goal.targetAmount.currency,
      );

  /// Total apartado en metas activas (línea informativa de Inicio, D5).
  static Money reservedInActive(
    Iterable<Goal> goals,
    Iterable<GoalContribution> contributions,
    Currency currency,
  ) => Money.sum(
    goals
        .where((g) => g.isActive && g.targetAmount.currency == currency)
        .map((g) => savedOf(g, contributions)),
    currency,
  );
}

enum GoalRuleViolation {
  emptyName,
  nameTooLong,
  nonPositiveAmount,

  /// La fecha deseada ya pasó.
  pastTargetDate,

  /// La cuenta está desactivada o no existe.
  inactiveAccount,

  /// Un aporte de $0.
  zeroContribution,

  /// Aportes con fecha futura.
  futureDate,

  /// El retiro deja lo ahorrado bajo cero (CA21.3).
  withdrawalTooLarge,

  /// Para mover dinero la meta necesita cuenta, y el origen debe ser otra
  /// cuenta activa.
  invalidTransfer,
}

abstract final class GoalRules {
  static const maxNameLength = 40;

  static String normalizeName(String raw) => raw.trim();

  static GoalRuleViolation? validateGoal({
    required String name,
    required Money targetAmount,
    required LocalDate? targetDate,
    required LocalDate today,
    required Account? account,
    required bool accountGiven,
  }) {
    final text = normalizeName(name);
    if (text.isEmpty) return GoalRuleViolation.emptyName;
    if (text.length > maxNameLength) return GoalRuleViolation.nameTooLong;
    if (!targetAmount.isPositive) return GoalRuleViolation.nonPositiveAmount;
    if (targetDate != null && targetDate.isBefore(today)) {
      return GoalRuleViolation.pastTargetDate;
    }
    if (accountGiven && (account == null || !account.isActive)) {
      return GoalRuleViolation.inactiveAccount;
    }
    return null;
  }

  /// [fromAccount] es la cuenta de origen si se mueve dinero (solo aportes).
  static GoalRuleViolation? validateContribution({
    required Goal goal,
    required Money saved,
    required Money amount,
    required LocalDate date,
    required LocalDate today,
    Account? goalAccount,
    Account? fromAccount,
    bool moveMoney = false,
  }) {
    if (amount.isZero) return GoalRuleViolation.zeroContribution;
    if (date.isAfter(today)) return GoalRuleViolation.futureDate;
    if ((saved + amount).isNegative) {
      return GoalRuleViolation.withdrawalTooLarge;
    }
    if (moveMoney) {
      if (amount.isNegative ||
          goalAccount == null ||
          !goalAccount.isActive ||
          fromAccount == null ||
          !fromAccount.isActive ||
          fromAccount.id == goalAccount.id ||
          fromAccount.currency != goalAccount.currency) {
        return GoalRuleViolation.invalidTransfer;
      }
    }
    return null;
  }
}

/// Persistencia de metas y aportes.
abstract interface class GoalRepository {
  Stream<List<Goal>> watchAll();

  Future<List<Goal>> getAll();

  Future<Goal?> getById(String id);

  Future<void> save(Goal goal);

  /// Eliminación lógica de la meta y sus aportes. Las transferencias reales
  /// no se tocan.
  Future<void> delete(String goalId);

  /// Aportes vigentes: excluye los que tenían transferencia y esta se
  /// eliminó.
  Stream<List<GoalContribution>> watchContributions();

  Future<List<GoalContribution>> getContributions();

  /// Guarda el aporte y, si viene, su transferencia, en una sola
  /// transacción.
  Future<void> addContribution(
    GoalContribution contribution, [
    Transfer? transfer,
  ]);

  /// Elimina el aporte y su transferencia, si tiene (CA21.5).
  Future<void> deleteContribution(String contributionId);
}
