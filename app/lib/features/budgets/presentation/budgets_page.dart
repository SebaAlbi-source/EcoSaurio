import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../dashboard/application/dashboard_providers.dart';
import '../../dashboard/presentation/dashboard_page.dart';
import '../application/budgets_providers.dart';
import 'budget_tile.dart';

/// Presupuestos del mes (US-20).
class BudgetsPage extends ConsumerWidget {
  const BudgetsPage({super.key});

  static const emptyMessage =
      'Aún no tienes presupuestos. Ponle un límite mensual a una categoría '
      'para ver cuánto te queda.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(budgetsViewProvider);
    final month = ref.watch(selectedMonthProvider);
    final notifier = ref.read(selectedMonthProvider.notifier);
    final isCurrent = ref.watch(dashboardViewProvider).value?.isCurrentMonth;
    return Scaffold(
      appBar: AppBar(title: const Text('Presupuestos')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-budgets',
        key: const Key('add-budget'),
        onPressed: () => context.push('/home/budgets/new'),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo'),
      ),
      body: view.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(
          child: Text('No se pudieron cargar los presupuestos.'),
        ),
        data: (data) => ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  key: const Key('budgets-month-prev'),
                  tooltip: 'Mes anterior',
                  icon: const Icon(Icons.chevron_left),
                  onPressed: notifier.previous,
                ),
                Text(
                  DashboardPage.monthLabel(month),
                  key: const Key('budgets-month-label'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                IconButton(
                  key: const Key('budgets-month-next'),
                  tooltip: 'Mes siguiente',
                  icon: const Icon(Icons.chevron_right),
                  onPressed: isCurrent ?? true ? null : notifier.next,
                ),
              ],
            ),
            if (data.statuses.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text(emptyMessage, textAlign: TextAlign.center),
              ),
            for (final s in data.statuses)
              BudgetTile(
                status: s,
                categoryName: data.categoryNames[s.budget.categoryId] ?? '',
              ),
            if (data.statuses.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Cuenta solo lo que ya gastaste (movimientos confirmados). '
                  'Los compromisos sin pagar se muestran aparte.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
