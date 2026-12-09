import 'package:finance_core/finance_core.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/money_format.dart';
import 'budget_labels.dart';

/// Un presupuesto del mes: barra, consumo, límite y lo que queda.
class BudgetTile extends StatelessWidget {
  const BudgetTile({
    super.key,
    required this.status,
    required this.categoryName,
    this.dense = false,
  });

  final BudgetStatus status;
  final String categoryName;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final s = status;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final color = switch (s.state) {
      BudgetState.normal => colors.primary,
      BudgetState.near => colors.tertiary,
      BudgetState.exceeded => colors.error,
    };
    final shown = s.percentUsed > 100 ? 100 : s.percentUsed;
    final remaining = s.remaining.isNegative
        ? 'Superaste el límite por ${MoneyFormat.format(s.remaining.abs())}'
        : 'Te quedan ${MoneyFormat.format(s.remaining)}';
    return InkWell(
      key: Key('budget-${s.budget.id}'),
      onTap: () => context.push('/home/budgets/${s.budget.id}/edit'),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: dense ? 6 : 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              categoryName,
              style: textTheme.titleSmall,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${MoneyFormat.format(s.spent)} de '
              '${MoneyFormat.format(s.limit)} · ${s.percentUsed} %',
              key: Key('budget-used-${s.budget.id}'),
            ),
            const SizedBox(height: 6),
            // Barra proporcional al porcentaje entero (máximo 100).
            Row(
              children: [
                if (shown > 0)
                  Expanded(
                    flex: shown,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                if (shown < 100)
                  Expanded(
                    flex: 100 - shown,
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
            const SizedBox(height: 4),
            Text(
              [
                remaining,
                if (s.state != BudgetState.normal &&
                    s.state != BudgetState.exceeded)
                  BudgetLabels.state(s.state),
              ].join(' · '),
              key: Key('budget-remaining-${s.budget.id}'),
              style: TextStyle(
                color: s.state == BudgetState.normal ? null : color,
              ),
            ),
            if (s.pendingCommitments.isPositive && !dense)
              Text(
                'y ${MoneyFormat.format(s.pendingCommitments)} por pagar en '
                'compromisos',
                key: Key('budget-pending-${s.budget.id}'),
                style: textTheme.bodySmall,
              ),
          ],
        ),
      ),
    );
  }
}
