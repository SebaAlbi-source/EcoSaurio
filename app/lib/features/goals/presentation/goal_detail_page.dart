import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/companions/character_pose.dart';
import '../../../core/companions/companion_header.dart';
import '../../../core/formatting/date_format.dart';
import '../../../core/formatting/money_format.dart';
import '../../accounts/application/accounts_providers.dart';
import '../application/goals_providers.dart';
import 'goal_progress_tile.dart';

/// Detalle de una meta: avance, aportes y acciones.
class GoalDetailPage extends ConsumerWidget {
  const GoalDetailPage({super.key, required this.goalId});

  final String goalId;

  /// `goal.done.eco` y `goal.done.saurio` de CHARACTER_VOICE (6.7).
  static String celebrationEco(String goal) => '¡Dinoéxito! Cumpliste $goal.';
  static String celebrationSaurio(Money saved) =>
      'Juntaste ${MoneyFormat.format(saved)}. Lo calculé dos veces: es real.';

  Future<bool> _confirm(
    BuildContext context,
    String title,
    String body,
    String action,
    Key key,
  ) async =>
      await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              key: key,
              onPressed: () => Navigator.of(dialog).pop(true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(goalsViewProvider).value;
    final p = view?.byId(goalId);
    final accounts = ref.watch(accountsStreamProvider).value ?? const [];
    final service = ref.read(goalsServiceProvider);
    final textTheme = Theme.of(context).textTheme;
    if (view == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (p == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Esta meta ya no existe.')),
      );
    }
    final g = p.goal;
    final account = accounts.where((a) => a.id == g.accountId).firstOrNull;
    final hint = GoalProgressTile.suggestion(p);
    return Scaffold(
      appBar: AppBar(
        title: Text(g.name),
        actions: [
          IconButton(
            key: const Key('edit-goal'),
            tooltip: 'Editar',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push('/savings/goals/$goalId/edit'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          if (g.isActive &&
              p.reached &&
              ref.watch(goalCelebratedProvider(goalId)).value == false)
            _Celebration(goalId: goalId, name: g.name, saved: p.saved),
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    MoneyFormat.format(p.saved),
                    key: const Key('goal-saved'),
                    style: textTheme.headlineMedium,
                  ),
                  Text(
                    'de ${MoneyFormat.format(g.targetAmount)} · '
                    '${p.percent} %',
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Falta ${MoneyFormat.format(p.remaining)}',
                    key: const Key('goal-remaining'),
                  ),
                  if (hint.isNotEmpty) Text(hint, key: const Key('goal-hint')),
                  if (account != null) Text('Se guarda en ${account.name}'),
                  if (!g.isActive)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text('Meta cumplida'),
                    )
                  else if (p.reached)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        '¡Llegaste a tu meta! Puedes marcarla como cumplida.',
                        key: Key('goal-reached'),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (g.isActive) ...[
                  FilledButton(
                    key: const Key('goal-contribute'),
                    onPressed: () =>
                        context.push('/savings/goals/$goalId/contribute'),
                    child: const Text('Aportar'),
                  ),
                  OutlinedButton(
                    key: const Key('goal-withdraw'),
                    onPressed: p.saved.isPositive
                        ? () => context.push('/savings/goals/$goalId/withdraw')
                        : null,
                    child: const Text('Retirar'),
                  ),
                  OutlinedButton(
                    key: const Key('complete-goal'),
                    onPressed: () => service.complete(goalId),
                    child: const Text('Marcar como cumplida'),
                  ),
                ] else
                  OutlinedButton(
                    key: const Key('reopen-goal'),
                    onPressed: () => service.reopen(goalId),
                    child: const Text('Reabrir'),
                  ),
                TextButton(
                  key: const Key('delete-goal'),
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  onPressed: () async {
                    final ok = await _confirm(
                      context,
                      '¿Eliminar ${g.name}?',
                      'Se borran sus aportes. Las transferencias entre tus '
                          'cuentas se conservan.',
                      'Eliminar',
                      const Key('confirm-delete-goal'),
                    );
                    if (ok) {
                      await service.delete(goalId);
                      if (context.mounted) context.pop();
                    }
                  },
                  child: const Text('Eliminar meta'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
            child: Text('Aportes', style: textTheme.titleSmall),
          ),
          if (view.contributionsOf(goalId).isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('Aún no hay aportes.'),
            ),
          for (final c in view.contributionsOf(goalId))
            ListTile(
              key: Key('contribution-${c.id}'),
              title: Text(
                c.amount.isNegative
                    ? 'Retiro ${MoneyFormat.format(c.amount.abs())}'
                    : 'Aporte ${MoneyFormat.format(c.amount)}',
              ),
              subtitle: Text(
                [
                  DateText.short(c.date),
                  if (c.transferId != null) 'Transferencia entre cuentas',
                  if (c.note != null) c.note!,
                ].join(' · '),
              ),
              trailing: IconButton(
                key: Key('delete-contribution-${c.id}'),
                tooltip: 'Eliminar',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final ok = await _confirm(
                    context,
                    '¿Eliminar este ${c.amount.isNegative ? 'retiro' : 'aporte'}?',
                    c.transferId != null
                        ? 'También se elimina su transferencia y los saldos '
                              'vuelven a como estaban.'
                        : 'Tus saldos no cambian.',
                    'Eliminar',
                    const Key('confirm-delete-contribution'),
                  );
                  if (ok) await service.deleteContribution(c.id);
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// Eco y Saurio celebran la meta alcanzada. Se marca como vista al
/// mostrarse, para no repetirla (Sprint 9, D6).
class _Celebration extends ConsumerStatefulWidget {
  const _Celebration({
    required this.goalId,
    required this.name,
    required this.saved,
  });

  final String goalId;
  final String name;
  final Money saved;

  @override
  ConsumerState<_Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends ConsumerState<_Celebration> {
  @override
  void initState() {
    super.initState();
    ref.read(goalCelebrationRepositoryProvider).markCelebrated(widget.goalId);
  }

  @override
  Widget build(BuildContext context) => Padding(
    key: const Key('goal-celebration'),
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
    child: CompanionScene(
      ecoPose: CharacterPose.ecoHappy,
      saurioPose: CharacterPose.saurioCelebrate,
      ecoText: GoalDetailPage.celebrationEco(widget.name),
      saurioText: GoalDetailPage.celebrationSaurio(widget.saved),
      height: 96,
    ),
  );
}
