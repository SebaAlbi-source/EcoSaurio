import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/money_format.dart';
import '../../movements/application/movements_providers.dart';
import '../../movements/presentation/movement_tile.dart';
import '../application/accounts_providers.dart';
import 'account_labels.dart';

/// Detalle de una cuenta: saldo actual, saldo inicial y sus movimientos.
class AccountDetailPage extends ConsumerWidget {
  const AccountDetailPage({super.key, required this.accountId});

  final String accountId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(accountsOverviewProvider);
    final movements = ref.watch(movementsViewProvider);
    return overview.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, _) => const Scaffold(
        body: Center(child: Text('No se pudo cargar la cuenta.')),
      ),
      data: (data) {
        final account = [
          ...data.active,
          ...data.inactive,
        ].where((a) => a.id == accountId).firstOrNull;
        if (account == null) {
          return const Scaffold(
            body: Center(child: Text('La cuenta no existe.')),
          );
        }
        final entries = (movements.value?.allEntries ?? const [])
            .where((e) => e.movement.accountId == accountId)
            .toList();
        final textTheme = Theme.of(context).textTheme;
        return Scaffold(
          appBar: AppBar(
            title: Text(account.name),
            actions: [
              IconButton(
                key: const Key('edit-account'),
                tooltip: 'Editar cuenta',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => context.push('/accounts/$accountId/edit'),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        account.isActive
                            ? AccountLabels.type(account.type)
                            : '${AccountLabels.type(account.type)} · Desactivada',
                        style: textTheme.labelLarge,
                      ),
                      const SizedBox(height: 4),
                      Text('Saldo actual', style: textTheme.titleSmall),
                      Text(
                        MoneyFormat.format(data.balanceOf(account)),
                        key: const Key('account-balance'),
                        style: textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Saldo inicial: '
                        '${MoneyFormat.format(account.initialBalance)}',
                        key: const Key('account-initial'),
                      ),
                    ],
                  ),
                ),
              ),
              if (entries.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Esta cuenta aún no tiene movimientos.',
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final e in entries)
                MovementTile(entry: e, showAccount: false),
            ],
          ),
        );
      },
    );
  }
}
