import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/companions/character_pose.dart';
import '../../../core/formatting/money_format.dart';
import '../../../core/widgets/sprite_animation.dart';
import '../application/accounts_providers.dart';
import 'account_labels.dart';

/// Lista de cuentas con el total de las activas (US-05).
class AccountsPage extends ConsumerWidget {
  const AccountsPage({super.key});

  static const emptyMessage =
      'Eco: todavía no tienes cuentas activas. Crea la primera para empezar.';

  /// Sin ninguna cuenta (Sprint 8, T15).
  static const firstAccountMessage =
      '¡Hola, dinoamigo! Empecemos por tu primera cuenta: el banco, la '
      'cuenta RUT o la plata en efectivo.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(accountsOverviewProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Mis cuentas')),
      floatingActionButton: FloatingActionButton.extended(
        // Cada pestaña tiene su botón: etiqueta propia para las transiciones.
        heroTag: 'fab-accounts',
        onPressed: () => context.push('/accounts/new'),
        icon: const Icon(Icons.add),
        label: const Text('Nueva cuenta'),
      ),
      body: overview.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            const Center(child: Text('No se pudieron cargar las cuentas.')),
        data: (data) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            _TotalCard(total: data.totalOfActive),
            const SizedBox(height: 16),
            if (data.active.isEmpty && data.inactive.isEmpty)
              const _FirstAccount()
            else if (data.active.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(emptyMessage, textAlign: TextAlign.center),
              ),
            for (final account in data.active)
              _AccountTile(account: account, balance: data.balanceOf(account)),
            if (data.inactive.isNotEmpty)
              ExpansionTile(
                key: const Key('inactive-section'),
                title: Text('Desactivadas (${data.inactive.length})'),
                children: [
                  for (final account in data.inactive)
                    _AccountTile(
                      account: account,
                      balance: data.balanceOf(account),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Pantalla de primera cuenta: Eco señala el botón (Sprint 8, CA8.9).
class _FirstAccount extends StatelessWidget {
  const _FirstAccount();

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: const Key('first-account'),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ExcludeSemantics(
            child: SpriteAnimation.pose(
              CharacterPose.ecoPoint,
              height: 120,
              animate: !MediaQuery.of(context).disableAnimations,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            AccountsPage.firstAccountMessage,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('create-first-account'),
            icon: const Icon(Icons.add),
            label: const Text('Crear mi primera cuenta'),
            onPressed: () => context.push('/accounts/new'),
          ),
        ],
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.total});

  final Money total;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total en cuentas activas', style: textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              MoneyFormat.format(total),
              key: const Key('accounts-total'),
              style: textTheme.headlineMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({required this.account, required this.balance});

  final Account account;
  final Money balance;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      key: Key('account-${account.id}'),
      title: Text(account.name),
      subtitle: Text(AccountLabels.type(account.type)),
      trailing: Text(MoneyFormat.format(balance)),
      onTap: () => context.push('/accounts/${account.id}'),
    );
  }
}
