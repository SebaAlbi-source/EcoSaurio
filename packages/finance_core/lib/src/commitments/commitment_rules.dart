import '../accounts/account.dart';
import '../categories/category.dart';
import '../money/money.dart';
import 'commitment.dart';

enum CommitmentRuleViolation {
  emptyName,
  nameTooLong,
  nonPositiveAmount,
  invalidCategory,

  /// La cuenta prevista está desactivada o no existe.
  inactiveAccount,

  /// Personalizada fuera de 1 a 99.
  invalidInterval,

  /// El vencimiento ya está resuelto.
  alreadyResolved,

  /// El movimiento ya está enlazado a otro vencimiento (CA16.3).
  movementAlreadyLinked,

  /// El movimiento no sirve para este compromiso (otro tipo o no confirmado).
  movementNotEligible,
}

abstract final class CommitmentRules {
  static const maxNameLength = 40;
  static const maxEvery = 99;

  static String normalizeName(String raw) => raw.trim();

  static CommitmentRuleViolation? validate({
    required CommitmentKind kind,
    required String name,
    required Money amount,
    required Category? category,
    required Schedule schedule,
    required Account? account,
    required bool accountGiven,
  }) {
    final text = normalizeName(name);
    if (text.isEmpty) return CommitmentRuleViolation.emptyName;
    if (text.length > maxNameLength) return CommitmentRuleViolation.nameTooLong;
    if (!amount.isPositive) return CommitmentRuleViolation.nonPositiveAmount;
    final expected = kind == CommitmentKind.income
        ? CategoryKind.income
        : CategoryKind.expense;
    if (category == null || category.kind != expected) {
      return CommitmentRuleViolation.invalidCategory;
    }
    if (schedule.every < 1 || schedule.every > maxEvery) {
      return CommitmentRuleViolation.invalidInterval;
    }
    if (accountGiven && (account == null || !account.isActive)) {
      return CommitmentRuleViolation.inactiveAccount;
    }
    return null;
  }
}
