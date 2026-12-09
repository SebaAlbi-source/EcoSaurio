import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/persistence/clock.dart';
import '../../../core/persistence/database_provider.dart';
import '../../movements/application/movements_providers.dart';
import '../data/drift_account_repository.dart';
import 'accounts_service.dart';

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => DriftAccountRepository(
    ref.watch(appDatabaseProvider).requireValue,
    clock: ref.watch(clockProvider),
  ),
);

final accountsServiceProvider = Provider<AccountsService>(
  (ref) => AccountsService(
    ref.watch(accountRepositoryProvider),
    newId: const Uuid().v7,
  ),
);

final accountsStreamProvider = StreamProvider<List<Account>>(
  (ref) => ref.watch(accountRepositoryProvider).watchAll(),
);

/// Lo que muestra la lista de cuentas. Los montos vienen calculados por
/// `finance_core` (RN-004 completa); la interfaz solo los formatea.
class AccountsOverview {
  AccountsOverview(List<Account> all, [this._movements = const []])
    : active = all.where((a) => a.isActive).toList(),
      inactive = all.where((a) => !a.isActive).toList(),
      totalOfActive = AccountBalances.totalOfActive(
        all,
        Currency.clp,
        _movements,
      );

  final List<Account> active;
  final List<Account> inactive;
  final Money totalOfActive;
  final List<Movement> _movements;

  Money balanceOf(Account account) =>
      AccountBalances.currentBalance(account, _movements);
}

final accountsOverviewProvider = Provider<AsyncValue<AccountsOverview>>((ref) {
  final accounts = ref.watch(accountsStreamProvider);
  final movements = ref.watch(movementsStreamProvider);
  return combineAsync([
    accounts,
    movements,
  ], () => AccountsOverview(accounts.requireValue, movements.requireValue));
});
