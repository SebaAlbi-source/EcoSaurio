import 'package:meta/meta.dart';

import '../accounts/account.dart';
import '../accounts/account_balances.dart';
import '../commitments/commitment.dart';
import '../commitments/commitment_agenda.dart';
import '../money/currency.dart';
import '../money/money.dart';
import '../movements/movement.dart';
import '../time/local_date.dart';

/// Dinero disponible estimado del mes en curso y su desglose (RN-005).
@immutable
final class AvailableMoney {
  const AvailableMoney({
    required this.balance,
    required this.expectedIncome,
    required this.pendingCommitments,
  });

  /// A: saldo actual de las cuentas activas (RN-004).
  final Money balance;

  /// B: ingresos esperados sin confirmar desde hoy hasta fin de mes.
  final Money expectedIncome;

  /// C: compromisos de gasto atrasados y pendientes hasta fin de mes.
  final Money pendingCommitments;

  /// A + B − C. Puede ser negativo.
  Money get total => balance + expectedIncome - pendingCommitments;

  /// Fórmula aprobada el 2026-12-09 (RN-005):
  ///
  /// `saldo actual de cuentas activas + ingresos esperados pendientes hasta
  /// fin de mes − compromisos atrasados y pendientes hasta fin de mes`
  ///
  /// El saldo ya contiene lo pagado y lo recibido, así que los movimientos
  /// del mes no se vuelven a contar. Un vencimiento pagado u omitido no
  /// cuenta. Los ingresos esperados atrasados no cuentan.
  static AvailableMoney estimate({
    required Iterable<Account> accounts,
    required Iterable<Movement> movements,
    required Iterable<Commitment> commitments,
    required Iterable<Resolution> resolutions,
    required LocalDate today,
    required Currency currency,
  }) {
    final active = commitments
        .where((c) => c.estimatedAmount.currency == currency)
        .toList();
    final untilEndOfMonth = CommitmentAgenda.between(
      active,
      resolutions,
      today,
      today.lastOfMonth,
      today,
    ).where((o) => o.status == OccurrenceStatus.pending);
    final overdue = CommitmentAgenda.overdue(active, resolutions, today);

    Money sum(Iterable<Occurrence> occurrences, CommitmentKind kind) =>
        Money.sum(
          occurrences
              .where((o) => o.commitment.kind == kind)
              .map((o) => o.commitment.estimatedAmount),
          currency,
        );

    return AvailableMoney(
      balance: AccountBalances.totalOfActive(accounts, currency, movements),
      expectedIncome: sum(untilEndOfMonth, CommitmentKind.income),
      pendingCommitments:
          sum(overdue, CommitmentKind.expense) +
          sum(untilEndOfMonth, CommitmentKind.expense),
    );
  }
}
