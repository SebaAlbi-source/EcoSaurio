import '../money/currency.dart';
import '../money/money.dart';
import '../movements/movement.dart';
import 'account.dart';

/// Cálculo de saldos (RN-004).
abstract final class AccountBalances {
  /// Saldo actual de [account]:
  ///
  /// `saldo inicial + ingresos − gastos + transferencias recibidas −
  /// transferencias enviadas`
  ///
  /// Solo cuentan los movimientos confirmados de esa cuenta. [movements] no
  /// debe incluir eliminados (los repositorios ya los excluyen). El saldo
  /// inicial no se modifica: el saldo actual siempre se calcula.
  static Money currentBalance(
    Account account, [
    Iterable<Movement> movements = const [],
  ]) => Money.sum([
    account.initialBalance,
    ...movements
        .where((m) => m.accountId == account.id && m.isConfirmed)
        .map((m) => m.signedAmount),
  ], account.currency);

  /// Suma de los saldos actuales de las cuentas **activas** en [currency].
  /// Las cuentas desactivadas no participan.
  static Money totalOfActive(
    Iterable<Account> accounts,
    Currency currency, [
    Iterable<Movement> movements = const [],
  ]) {
    final byAccount = <String, List<Movement>>{};
    for (final m in movements) {
      (byAccount[m.accountId] ??= []).add(m);
    }
    return Money.sum(
      accounts
          .where((a) => a.isActive && a.currency == currency)
          .map((a) => currentBalance(a, byAccount[a.id] ?? const [])),
      currency,
    );
  }
}
