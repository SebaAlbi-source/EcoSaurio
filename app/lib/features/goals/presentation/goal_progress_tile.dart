import 'package:finance_core/finance_core.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/date_format.dart';
import '../../../core/formatting/money_format.dart';

/// Una meta con su barra de avance. Tocarla abre su detalle.
class GoalProgressTile extends StatelessWidget {
  const GoalProgressTile({super.key, required this.progress});

  final GoalProgress progress;

  static String suggestion(GoalProgress p) {
    final perMonth = p.monthlySuggestion;
    if (perMonth == null) return '';
    return 'Para llegar al ${DateText.short(p.goal.targetDate!)}: '
        '${MoneyFormat.format(perMonth)} al mes';
  }

  @override
  Widget build(BuildContext context) {
    final p = progress;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final hint = suggestion(p);
    return InkWell(
      key: Key('goal-${p.goal.id}'),
      onTap: () => context.push('/savings/goals/${p.goal.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              p.goal.name,
              style: textTheme.titleSmall,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${MoneyFormat.format(p.saved)} de '
              '${MoneyFormat.format(p.goal.targetAmount)} · ${p.percent} %',
              key: Key('goal-progress-${p.goal.id}'),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                if (p.percent > 0)
                  Expanded(
                    flex: p.percent,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                if (p.percent < 100)
                  Expanded(
                    flex: 100 - p.percent,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
              ],
            ),
            if (p.goal.isActive && p.reached)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text('¡Llegaste a tu meta!'),
              )
            else if (hint.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  hint,
                  key: Key('goal-suggestion-${p.goal.id}'),
                  style: textTheme.bodySmall,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
