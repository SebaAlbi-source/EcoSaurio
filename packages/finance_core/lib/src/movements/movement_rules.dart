import '../accounts/account.dart';
import '../categories/category.dart';
import '../money/money.dart';
import '../time/local_date.dart';
import 'movement.dart';

enum MovementRuleViolation {
  /// El monto debe ser mayor que cero.
  nonPositiveAmount,

  /// No se aceptan fechas futuras (D1): lo futuro es un compromiso.
  futureDate,

  /// La cuenta no existe o está desactivada (también al editar, D2).
  inactiveAccount,

  /// Falta la categoría o no es del tipo del movimiento.
  invalidCategory,

  /// La categoría está archivada y no es la que ya tenía el movimiento.
  archivedCategory,

  descriptionTooLong,

  /// La moneda del monto no coincide con la de la cuenta.
  currencyMismatch,

  /// Transferencia hacia la misma cuenta.
  sameAccount,
}

/// Reglas de ingresos, gastos y transferencias (PLAN del Sprint 2).
abstract final class MovementRules {
  static const maxDescriptionLength = 80;

  static String? normalizeDescription(String? raw) {
    final text = raw?.trim() ?? '';
    return text.isEmpty ? null : text;
  }

  /// Valida un ingreso o gasto nuevo o editado.
  ///
  /// [previousCategoryId] es la categoría que tenía el movimiento antes de
  /// editarlo: si sigue igual, se acepta aunque esté archivada.
  static MovementRuleViolation? validateIncomeOrExpense({
    required MovementKind kind,
    required Money amount,
    required LocalDate date,
    required LocalDate today,
    required Account? account,
    required Category? category,
    String? description,
    String? previousCategoryId,
  }) {
    assert(!kind.isTransfer, 'Usar validateTransfer');
    final common = _common(amount, date, today, account, description);
    if (common != null) return common;
    final expected = kind == MovementKind.income
        ? CategoryKind.income
        : CategoryKind.expense;
    if (category == null || category.kind != expected) {
      return MovementRuleViolation.invalidCategory;
    }
    if (category.archived && category.id != previousCategoryId) {
      return MovementRuleViolation.archivedCategory;
    }
    return null;
  }

  /// Valida una transferencia nueva o editada.
  static MovementRuleViolation? validateTransfer({
    required Money amount,
    required LocalDate date,
    required LocalDate today,
    required Account? from,
    required Account? to,
    String? description,
  }) {
    final common = _common(amount, date, today, from, description);
    if (common != null) return common;
    if (to == null || !to.isActive) {
      return MovementRuleViolation.inactiveAccount;
    }
    if (to.currency != amount.currency) {
      return MovementRuleViolation.currencyMismatch;
    }
    if (from!.id == to.id) return MovementRuleViolation.sameAccount;
    return null;
  }

  static MovementRuleViolation? _common(
    Money amount,
    LocalDate date,
    LocalDate today,
    Account? account,
    String? description,
  ) {
    if (!amount.isPositive) return MovementRuleViolation.nonPositiveAmount;
    if (date.isAfter(today)) return MovementRuleViolation.futureDate;
    if (account == null || !account.isActive) {
      return MovementRuleViolation.inactiveAccount;
    }
    if (account.currency != amount.currency) {
      return MovementRuleViolation.currencyMismatch;
    }
    final text = normalizeDescription(description);
    if (text != null && text.length > maxDescriptionLength) {
      return MovementRuleViolation.descriptionTooLong;
    }
    return null;
  }
}
