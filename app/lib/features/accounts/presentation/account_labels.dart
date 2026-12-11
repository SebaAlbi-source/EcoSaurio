import 'package:finance_core/finance_core.dart';

/// Textos en español para la interfaz de cuentas.
abstract final class AccountLabels {
  static String type(AccountType type) => switch (type) {
    AccountType.checking => 'Cuenta corriente',
    AccountType.demand => 'Cuenta vista',
    AccountType.savings => 'Cuenta de ahorro',
    AccountType.cash => 'Efectivo',
    AccountType.other => 'Otra',
  };

  static String violation(
    AccountRuleViolation violation,
  ) => switch (violation) {
    AccountRuleViolation.emptyName => 'Escribe un nombre para la cuenta.',
    AccountRuleViolation.nameTooLong =>
      'El nombre puede tener hasta ${AccountRules.maxNameLength} caracteres.',
    AccountRuleViolation.duplicateActiveName =>
      'Ya tienes una cuenta activa con ese nombre.',
  };

  static const invalidAmount =
      'Escribe un monto en pesos sin decimales, por ejemplo 150000 o -15.000.';
}
