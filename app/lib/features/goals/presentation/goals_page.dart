import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../application/goals_providers.dart';
import 'goal_progress_tile.dart';
import '../../../core/companions/character_pose.dart';
import '../../../core/companions/companion_empty_state.dart';

/// Metas de ahorro (US-21).
class GoalsPage extends ConsumerWidget {
  const GoalsPage({super.key});

  /// `empty.goals.1` de CHARACTER_VOICE.
  static const emptyMessage =
      'Sin dinometas por ahora. Cuando quieras, armamos una.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(goalsViewProvider);
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-goals',
        key: const Key('add-goal'),
        onPressed: () => context.push('/savings/goals/new'),
        icon: const Icon(Icons.add),
        label: const Text('Nueva'),
      ),
      body: view.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            const Center(child: Text('No se pudieron cargar las metas.')),
        data: (data) => ListView(
          padding: const EdgeInsets.only(top: 8, bottom: 96),
          children: [
            if (data.progress.isEmpty)
              const CompanionEmptyState(
                key: Key('empty-goals'),
                pose: CharacterPose.ecoCoins,
                text: emptyMessage,
              ),
            for (final p in data.active) GoalProgressTile(progress: p),
            if (data.completed.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(
                  'Cumplidas (${data.completed.length})',
                  style: textTheme.titleSmall,
                ),
              ),
              for (final p in data.completed) GoalProgressTile(progress: p),
            ],
          ],
        ),
      ),
    );
  }
}
