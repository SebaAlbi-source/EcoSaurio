import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/persistence/clock.dart';
import '../../../core/persistence/database_provider.dart';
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

/// Lo que muestra la lista de cuentas. Los montos vienen calculados por
/// `finance_core`; la interfaz solo los formatea.
class AccountsOverview {
  AccountsOverview(List<Account> all)
    : active = all.where((a) => a.isActive).toList(),
      inactive = all.where((a) => !a.isActive).toList(),
      totalOfActive = AccountBalances.totalOfActive(all, Currency.clp);

  final List<Account> active;
  final List<Account> inactive;
  final Money totalOfActive;

  Money balanceOf(Account account) => AccountBalances.currentBalance(account);
}

final accountsOverviewProvider = StreamProvider<AccountsOverview>(
  (ref) =>
      ref.watch(accountRepositoryProvider).watchAll().map(AccountsOverview.new),
);
