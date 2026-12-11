import 'package:meta/meta.dart';

import '../categories/category.dart';
import '../commitments/commitment.dart';
import '../commitments/commitment_agenda.dart';
import '../money/currency.dart';
import '../money/money.dart';
import '../movements/movement.dart';
import '../time/local_date.dart';

/// Límite mensual de un presupuesto, vigente desde [fromMonth] (D1).
@immutable
final class BudgetLimit {
  BudgetLimit({
    required this.id,
    required LocalDate fromMonth,
    required this.amount,
  }) : fromMonth = fromMonth.firstOfMonth;

  final String id;

  /// Primer día del mes desde el que rige.
  final LocalDate fromMonth;
  final Money amount;
}

/// Presupuesto mensual de una categoría de gasto (US-20, RF-009). Se repite
/// cada mes; cada cambio de límite rige desde su mes.
@immutable
final class Budget {
  const Budget({
    required this.id,
    required this.categoryId,
    required this.limits,
  });

  final String id;
  final String categoryId;
  final List<BudgetLimit> limits;

  /// Límite vigente en el mes de [anyDay]: el último que empezó en ese mes o
  /// antes. Nulo si el presupuesto aún no existía.
  Money? limitFor(LocalDate anyDay) {
    final month = anyDay.firstOfMonth;
    BudgetLimit? best;
    for (final l in limits) {
      if (l.fromMonth.isAfter(month)) continue;
      if (best == null || l.fromMonth.isAfter(best.fromMonth)) best = l;
    }
    return best?.amount;
  }
}

/// Estado visual de un presupuesto (D3).
enum BudgetState {
  normal,

  /// Desde el 80 % del límite.
  near,

  /// Sobre el límite.
  exceeded,
}

/// Cómo va un presupuesto en un mes.
@immutable
final class BudgetStatus {
  const BudgetStatus({
    required this.budget,
    required this.limit,
    required this.spent,
    required this.pendingCommitments,
  });

  static const nearPercent = 80;

  final Budget budget;
  final Money limit;

  /// Gastos confirmados de la categoría en el mes.
  final Money spent;

  /// Compromisos de la categoría sin pagar en el mes. No suman al consumo
  /// (D2).
  final Money pendingCommitments;

  /// Límite − consumo. Negativo si se pasó.
  Money get remaining => limit - spent;

  /// Consumo × 100 ÷ límite, entero hacia abajo. Puede pasar de 100.
  int get percentUsed => spent.minorUnits * 100 ~/ limit.minorUnits;

  BudgetState get state => spent > limit
      ? BudgetState.exceeded
      : percentUsed >= nearPercent
      ? BudgetState.near
      : BudgetState.normal;
}

abstract final class BudgetReport {
  /// Estado de cada presupuesto vigente en el mes de [anyDay], del más usado
  /// al menos usado. [today] decide qué compromisos siguen sin pagar.
  static List<BudgetStatus> of({
    required Iterable<Budget> budgets,
    required Iterable<Movement> movements,
    required Iterable<Commitment> commitments,
    required Iterable<Resolution> resolutions,
    required LocalDate anyDay,
    required LocalDate today,
    required Currency currency,
  }) {
    final first = anyDay.firstOfMonth;
    final last = anyDay.lastOfMonth;
    final spentByCategory = <String, int>{};
    for (final m in movements) {
      if (m.kind != MovementKind.expense ||
          !m.isConfirmed ||
          m.categoryId == null ||
          m.amount.currency != currency ||
          m.date.isBefore(first) ||
          m.date.isAfter(last)) {
        continue;
      }
      spentByCategory[m.categoryId!] =
          (spentByCategory[m.categoryId!] ?? 0) + m.amount.minorUnits;
    }
    final result = <BudgetStatus>[];
    for (final b in budgets) {
      final limit = b.limitFor(anyDay);
      if (limit == null || limit.currency != currency) continue;
      result.add(
        BudgetStatus(
          budget: b,
          limit: limit,
          spent: Money(spentByCategory[b.categoryId] ?? 0, currency),
          pendingCommitments: CommitmentAgenda.unresolvedInMonth(
            commitments.where((c) => c.categoryId == b.categoryId),
            resolutions,
            anyDay,
            today,
            CommitmentKind.expense,
            currency,
          ),
        ),
      );
    }
    result.sort((a, b) {
      final byPercent = b.percentUsed.compareTo(a.percentUsed);
      return byPercent != 0
          ? byPercent
          : a.budget.categoryId.compareTo(b.budget.categoryId);
    });
    return result;
  }
}

enum BudgetRuleViolation {
  nonPositiveAmount,

  /// No es una categoría de gasto activa.
  invalidCategory,

  /// Ya hay un presupuesto para esa categoría.
  duplicateCategory,
}

abstract final class BudgetRules {
  static BudgetRuleViolation? validate({
    required Category? category,
    required Money amount,
    required Iterable<Budget> existing,
    String? editingId,
  }) {
    if (!amount.isPositive) return BudgetRuleViolation.nonPositiveAmount;
    if (category == null ||
        category.kind != CategoryKind.expense ||
        category.archived) {
      return BudgetRuleViolation.invalidCategory;
    }
    if (existing.any((b) => b.categoryId == category.id && b.id != editingId)) {
      return BudgetRuleViolation.duplicateCategory;
    }
    return null;
  }
}

/// Persistencia de presupuestos y sus límites.
abstract interface class BudgetRepository {
  Stream<List<Budget>> watchAll();

  Future<List<Budget>> getAll();

  Future<Budget?> getById(String id);

  /// Crea el presupuesto con su primer límite.
  Future<void> create(Budget budget);

  /// Guarda [limit] para [budgetId]: reemplaza el del mismo mes si existe.
  Future<void> saveLimit(String budgetId, BudgetLimit limit);

  /// Eliminación lógica.
  Future<void> delete(String budgetId);
}
