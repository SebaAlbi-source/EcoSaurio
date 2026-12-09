import '../money/currency.dart';
import '../money/money.dart';
import 'account.dart';

/// Cálculo de saldos (RN-004).
abstract final class AccountBalances {
  /// Saldo actual de una cuenta.
  ///
  /// Sprint 1: aún no existen movimientos, así que es el saldo inicial. Cuando
  /// lleguen los movimientos, esta función sumará ingresos y transferencias
  /// recibidas y restará gastos y transferencias enviadas, sin modificar el
  /// saldo inicial guardado.
  static Money currentBalance(Account account) => account.initialBalance;

  /// Suma de los saldos actuales de las cuentas **activas** en [currency].
  /// Las cuentas desactivadas no participan.
  static Money totalOfActive(Iterable<Account> accounts, Currency currency) =>
      Money.sum(
        accounts
            .where((a) => a.isActive && a.currency == currency)
            .map(currentBalance),
        currency,
      );
}
