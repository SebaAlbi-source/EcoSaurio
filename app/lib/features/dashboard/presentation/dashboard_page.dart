import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/money_format.dart';
import '../../../core/companions/character_pose.dart';
import '../../../core/widgets/sprite_animation.dart';
import '../../../core/companions/companion_header.dart';
import '../../budgets/application/budgets_providers.dart';
import '../../budgets/presentation/budget_tile.dart';
import '../../goals/application/goals_providers.dart';
import '../../commitments/presentation/commitments_page.dart';
import '../../goals/presentation/goal_progress_tile.dart';
import '../application/dashboard_providers.dart';
import 'home_alert_labels.dart';

/// Si «Ver más» de Inicio está abierto. Se recuerda al cambiar de pestaña.
final dashboardMoreProvider = NotifierProvider<_MoreNotifier, bool>(
  _MoreNotifier.new,
);

class _MoreNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

/// Inicio: dinero disponible estimado (US-18), lo que comenta Saurio, los
/// próximos pagos con «Ya lo pagué» y cómo va el mes (US-17). Categorías
/// (US-19), presupuestos y metas quedan bajo «Ver más» (Sprint 9, D4).
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  static const monthNames = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];

  static String monthLabel(LocalDate month) {
    final name = monthNames[month.month - 1];
    return '${name[0].toUpperCase()}${name.substring(1)} ${month.year}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(dashboardViewProvider);
    final month = ref.watch(selectedMonthProvider);
    final notifier = ref.read(selectedMonthProvider.notifier);
    final more = ref.watch(dashboardMoreProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inicio'),
        actions: [
          IconButton(
            key: const Key('open-settings'),
            tooltip: 'Ajustes',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/home/settings'),
          ),
        ],
      ),
      body: view.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            const Center(child: Text('No se pudo cargar el resumen.')),
        // Columna sin construcción diferida: Inicio es corto y así todo lo
        // de la pantalla existe para lectores de pantalla y pruebas.
        data: (data) => SingleChildScrollView(
          key: const Key('dashboard-list'),
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    key: const Key('month-prev'),
                    tooltip: 'Mes anterior',
                    icon: const Icon(Icons.chevron_left),
                    onPressed: notifier.previous,
                  ),
                  Text(
                    monthLabel(month),
                    key: const Key('month-label'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  IconButton(
                    key: const Key('month-next'),
                    tooltip: 'Mes siguiente',
                    icon: const Icon(Icons.chevron_right),
                    onPressed: data.isCurrentMonth ? null : notifier.next,
                  ),
                ],
              ),
              if (data.available case final available?)
                _AvailableCard(
                  available: available,
                  reserved: ref.watch(goalsViewProvider).value?.reserved,
                ),
              if (ref.watch(homeAlertProvider) case final alert?)
                _SaurioCard(alert: alert),
              if (data.isCurrentMonth)
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: TextButton.icon(
                      key: const Key('open-analysis'),
                      icon: const Icon(Icons.insights_outlined),
                      label: const Text('Ver dinoanálisis'),
                      onPressed: () => context.push('/home/analysis'),
                    ),
                  ),
                ),
              for (final hint in data.hints) _HintTile(hint: hint),
              if (data.payments.isNotEmpty) _PaymentsSection(view: data),
              _SummaryCard(view: data),
              Center(
                child: TextButton.icon(
                  key: const Key('dashboard-more'),
                  onPressed: ref.read(dashboardMoreProvider.notifier).toggle,
                  icon: Icon(more ? Icons.expand_less : Icons.expand_more),
                  label: Text(more ? 'Ver menos' : 'Ver más'),
                ),
              ),
              if (more) ...[
                Card(
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: ListTile(
                    key: const Key('open-analysis-more'),
                    leading: const Icon(Icons.insights_outlined),
                    title: const Text('Dinoanálisis de Saurio'),
                    subtitle: const Text(
                      'Mayor gasto, cambios y una idea de ahorro.',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/home/analysis'),
                  ),
                ),
                _CategoriesCard(view: data),
                const _BudgetsCard(),
                const _GoalsCard(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, this.valueKey, {this.strong = false});

  final String label;
  final Money value;
  final Key valueKey;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final style = strong ? textTheme.titleMedium : textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: 12),
          Text(MoneyFormat.format(value), key: valueKey, style: style),
        ],
      ),
    );
  }
}

class _AvailableCard extends StatelessWidget {
  const _AvailableCard({required this.available, this.reserved});

  final AvailableMoney available;

  /// Apartado en metas activas: se informa, no se resta (D5 del Sprint 5).
  final Money? reserved;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final total = available.total;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dinero disponible estimado', style: textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              MoneyFormat.format(total),
              key: const Key('available-total'),
              style: textTheme.headlineMedium,
            ),
            if (total.isNegative)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Te faltarían ${MoneyFormat.format(total.abs())} para '
                  'cubrir los pagos pendientes del mes.',
                  key: const Key('available-short'),
                ),
              ),
            const SizedBox(height: 12),
            _Line(
              'Saldo en tus cuentas',
              available.balance,
              const Key('available-balance'),
            ),
            _Line(
              '+ Ingresos por recibir este mes',
              available.expectedIncome,
              const Key('available-income'),
            ),
            _Line(
              '− Pagos pendientes (con atrasados)',
              available.pendingCommitments,
              const Key('available-commitments'),
            ),
            if (reserved case final r? when r.isPositive)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'De tus cuentas, ${MoneyFormat.format(r)} está apartado '
                  'para metas.',
                  key: const Key('available-reserved'),
                ),
              ),
            const SizedBox(height: 8),
            Text(
              'Es una estimación hasta fin de mes. Cambia cuando confirmas '
              'pagos o ingresos.',
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _HintTile extends StatelessWidget {
  const _HintTile({required this.hint});

  final AssociationHint hint;

  @override
  Widget build(BuildContext context) {
    final o = hint.occurrence;
    return ListTile(
      key: Key('hint-${o.commitment.id}-${o.dueDate.toIso()}'),
      leading: const Icon(Icons.link),
      title: Text('¿Ya pagaste ${o.commitment.name}?'),
      subtitle: const Text(
        'Hay un gasto parecido sin asociar. Asócialo para no descontarlo dos '
        'veces.',
      ),
      onTap: () => context.push(
        '/movements/payments/${o.commitment.id}/pay/${o.dueDate.toIso()}',
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.view});

  final DashboardView view;

  @override
  Widget build(BuildContext context) {
    final s = view.summary;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Resumen del mes', style: textTheme.titleSmall),
            const SizedBox(height: 8),
            _Line('Ingresos recibidos', s.income, const Key('summary-income')),
            _Line('Gastos pagados', s.expense, const Key('summary-expense')),
            Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Column(
                children: [
                  _Line('Fijos', s.fixedExpense, const Key('summary-fixed')),
                  _Line(
                    'Variables',
                    s.variableExpense,
                    const Key('summary-variable'),
                  ),
                ],
              ),
            ),
            const Divider(),
            _Line(
              'Balance',
              s.balance,
              const Key('summary-balance'),
              strong: true,
            ),
            const SizedBox(height: 8),
            _Line(
              'Pagos pendientes sin pagar (estimado)',
              view.pendingCommitments,
              const Key('summary-pending'),
            ),
            Text(
              'Fijos son los gastos asociados a un pago pendiente. Las '
              'transferencias entre tus cuentas no cuentan.',
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// Hasta tres pagos atrasados o próximos, con «Ya lo pagué» (Sprint 9, D4).
class _PaymentsSection extends StatelessWidget {
  const _PaymentsSection({required this.view});

  final DashboardView view;

  @override
  Widget build(BuildContext context) => Column(
    key: const Key('home-payments'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(
          'Próximos pagos',
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ),
      for (final o in view.payments)
        PaymentCard(occurrence: o, today: view.today),
      Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.only(right: 8),
          child: TextButton(
            key: const Key('open-commitments'),
            onPressed: () => context.go('/movements?tab=payments'),
            child: const Text('Ver pagos pendientes'),
          ),
        ),
      ),
    ],
  );
}

/// Un solo comentario de Saurio, el más importante (Sprint 9, D5).
class _SaurioCard extends StatelessWidget {
  const _SaurioCard({required this.alert});

  final HomeAlert alert;

  @override
  Widget build(BuildContext context) {
    final action = HomeAlertLabels.action(alert);
    return Card(
      key: const Key('saurio-home'),
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CompanionHeader(
            pose: HomeAlertLabels.pose(alert),
            text: HomeAlertLabels.text(alert),
          ),
          if (action case (final label, final route))
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 0, 8, 8),
                child: TextButton(
                  key: const Key('saurio-home-action'),
                  onPressed: () => route.startsWith('/onboarding')
                      ? context.push(route)
                      : context.go(route),
                  child: Text(label),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoriesCard extends StatelessWidget {
  const _CategoriesCard({required this.view});

  final DashboardView view;

  /// Explicación en texto del gráfico (UX: gráficos sencillos con texto).
  static String explanation(
    CategoryShare top,
    String categoryName,
    LocalDate month,
  ) =>
      'Tu mayor gasto de ${DashboardPage.monthNames[month.month - 1]} fue '
      '$categoryName: ${MoneyFormat.format(top.amount)}, el ${top.percent} % '
      'de lo que gastaste.';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final shares = view.categoryShares;
    final animate = !MediaQuery.of(context).disableAnimations;
    String name(CategoryShare s) => view.categoryNames[s.categoryId] ?? '';
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SpriteAnimation(
                  frames: CharacterPose.saurioCalculator.frames,
                  semanticLabel: 'Saurio',
                  height: 56,
                  animate: animate,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Gastos por categoría',
                    style: textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (shares.isEmpty)
              const Text(
                'No hay gastos en este mes.',
                key: Key('category-empty'),
              )
            else ...[
              Text(
                explanation(shares.first, name(shares.first), view.month),
                key: const Key('category-explanation'),
              ),
              const SizedBox(height: 12),
              for (final s in shares)
                Padding(
                  key: Key('category-${s.categoryId}'),
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(name(s))),
                          Text(
                            '${MoneyFormat.format(s.amount)} · ${s.percent} %',
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // Barra de ancho proporcional al porcentaje entero.
                      Row(
                        children: [
                          if (s.percent > 0)
                            Expanded(
                              flex: s.percent,
                              child: Container(
                                height: 8,
                                decoration: BoxDecoration(
                                  color: colors.primary,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          if (s.percent < 100)
                            Expanded(
                              flex: 100 - s.percent,
                              child: const SizedBox(height: 8),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.openKey,
    required this.route,
    required this.children,
  });

  final String title;
  final Key openKey;
  final String route;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(title, style: Theme.of(context).textTheme.titleSmall),
        ),
        ...children,
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            key: openKey,
            onPressed: () => context.go(route),
            child: const Text('Ver todo'),
          ),
        ),
      ],
    ),
  );
}

/// Los 3 presupuestos más usados del mes elegido (D6 del Sprint 5).
class _BudgetsCard extends ConsumerWidget {
  const _BudgetsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(budgetsViewProvider).value;
    final statuses = view?.statuses ?? const [];
    return _SectionCard(
      title: 'Presupuestos',
      openKey: const Key('open-budgets'),
      route: '/savings?tab=budgets',
      children: [
        if (statuses.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('Ponle un límite mensual a una categoría.'),
          ),
        for (final s in statuses.take(3))
          BudgetTile(
            status: s,
            categoryName: view!.categoryNames[s.budget.categoryId] ?? '',
            dense: true,
          ),
      ],
    );
  }
}

/// Metas activas con su avance (D6 del Sprint 5).
class _GoalsCard extends ConsumerWidget {
  const _GoalsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(goalsViewProvider).value?.active ?? const [];
    return _SectionCard(
      title: 'Metas de ahorro',
      openKey: const Key('open-goals'),
      route: '/savings',
      children: [
        if (active.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('Crea una meta para ir apartando dinero.'),
          ),
        for (final p in active) GoalProgressTile(progress: p),
      ],
    );
  }
}
