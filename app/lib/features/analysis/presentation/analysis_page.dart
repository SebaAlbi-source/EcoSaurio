import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/companions/character_pose.dart';
import '../../../core/companions/companion_header.dart';
import '../../../core/formatting/date_format.dart';
import '../../../core/formatting/money_format.dart';
import '../../movements/application/movements_providers.dart';
import '../application/analysis_providers.dart';
import 'analysis_labels.dart';

/// Dinoanálisis de Saurio (US-23, US-37): mayor gasto, cambios respecto del
/// mes anterior (RN-013) e idea de ahorro (RN-014).
class AnalysisPage extends ConsumerWidget {
  const AnalysisPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(analysisViewProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Dinoanálisis')),
      body: view.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            const Center(child: Text('No se pudo cargar el dinoanálisis.')),
        data: (data) => _Body(view: data),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.view});

  final AnalysisView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = view.analysis;
    final textTheme = Theme.of(context).textTheme;
    final top = a.top;
    final range =
        '${DateText.short(a.current.from)} al ${DateText.short(a.current.to)}'
        ' · comparado con ${DateText.short(a.previous.from)} al '
        '${DateText.short(a.previous.to)}';
    // Columna sin construcción diferida: la pantalla es corta.
    return SingleChildScrollView(
      key: const Key('analysis-list'),
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CompanionHeader(
            key: const Key('analysis-saurio'),
            pose: a.hasHistory
                ? CharacterPose.saurioChart
                : CharacterPose.saurioRead,
            text: a.hasHistory
                ? (view.isCurrentMonth
                      ? AnalysisLabels.intro
                      : AnalysisLabels.introPast)
                : AnalysisLabels.missingHistory,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              range,
              key: const Key('analysis-range'),
              style: textTheme.bodySmall,
            ),
          ),
          _Section(
            title: 'Mayor gasto',
            children: [
              if (top == null)
                const _Finding(
                  key: Key('analysis-top-empty'),
                  text: AnalysisLabels.noExpenses,
                )
              else
                _Finding(
                  key: const Key('analysis-top'),
                  text: AnalysisLabels.top(
                    view.name(top.categoryId),
                    currentMonth: view.isCurrentMonth,
                  ),
                  detail: AnalysisLabels.topDetail(top),
                  tag: 'Dato',
                ),
            ],
          ),
          if (view.isCurrentMonth) _TreatSection(view: view),
          if (a.hasHistory) ...[
            _Section(
              title: 'Respecto del mes pasado',
              children: [
                if (a.changes.isEmpty)
                  const _Finding(
                    key: Key('analysis-no-changes'),
                    text: AnalysisLabels.noChanges,
                  ),
                for (final c in a.changes)
                  _Finding(
                    key: Key('analysis-change-${c.categoryId}'),
                    text: AnalysisLabels.change(view.name(c.categoryId), c),
                    detail: AnalysisLabels.changeDetail(c),
                    tag: 'Dato',
                    icon: c.increased ? Icons.trending_up : Icons.trending_down,
                    onTap: () {
                      ref
                          .read(movementFilterProvider.notifier)
                          .set(
                            MovementFilter(
                              categoryId: c.categoryId,
                              from: a.current.from,
                              to: a.current.to,
                            ),
                          );
                      context.go('/movements');
                    },
                  ),
              ],
            ),
            _Section(
              title: 'Idea de ahorro',
              children: [
                if (a.idea case final idea?)
                  _Finding(
                    key: const Key('analysis-idea'),
                    text: AnalysisLabels.idea(view.name(idea.categoryId), idea),
                    detail: AnalysisLabels.ideaDetail(idea),
                    tag: 'Estimado',
                    icon: Icons.lightbulb_outline,
                  )
                else
                  const _Finding(
                    key: Key('analysis-no-idea'),
                    text: AnalysisLabels.noIdea,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Dinolujos del mes en curso con su cálculo a la vista (RN-015, D4).
class _TreatSection extends StatelessWidget {
  const _TreatSection({required this.view});

  final AnalysisView view;

  @override
  Widget build(BuildContext context) {
    final treat = view.treat;
    return _Section(
      title: 'Dinolujos',
      children: [
        if (treat == null)
          const _Finding(
            key: Key('treat-needs-accounts'),
            text: AnalysisLabels.treatNeedsAccounts,
          )
        else ...[
          _Finding(
            key: const Key('treat'),
            text: treat.hasTreats
                ? AnalysisLabels.treat(treat.total, view.today)
                : AnalysisLabels.noTreats,
            tag: 'Estimado',
            icon: Icons.icecream_outlined,
          ),
          ExpansionTile(
            key: const Key('treat-how'),
            title: const Text(AnalysisLabels.howCalculated),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            children: [
              _Line(
                'Disponible estimado',
                MoneyFormat.format(treat.available),
                'treat-available',
              ),
              _Line(
                '− Apartado en metas',
                MoneyFormat.format(treat.reservedInGoals),
                'treat-goals',
              ),
              _Line(
                '− Por gastar en presupuestos',
                MoneyFormat.format(treat.budgetsLeft),
                'treat-budgets',
              ),
              const Divider(),
              // Sin dinolujos no se muestra una cifra negativa (CA11.3).
              _Line(
                '= Dinolujos',
                treat.hasTreats
                    ? MoneyFormat.format(treat.total)
                    : 'No alcanza este mes',
                'treat-total',
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, this.valueKey);

  final String label;
  final String value;
  final String valueKey;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(value, key: Key(valueKey)),
      ],
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(title, style: Theme.of(context).textTheme.titleSmall),
        ),
        ...children,
        const SizedBox(height: 8),
      ],
    ),
  );
}

/// Un hallazgo: la frase completa de Saurio, el dato que la respalda y si es
/// dato o estimación (CA10.8: se lee como un solo texto).
class _Finding extends StatelessWidget {
  const _Finding({
    super.key,
    required this.text,
    this.detail,
    this.tag,
    this.icon,
    this.onTap,
  });

  final String text;
  final String? detail;
  final String? tag;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final subtitle = [?detail, ?tag].join(' · ');
    return MergeSemantics(
      child: ListTile(
        leading: icon == null ? null : Icon(icon),
        title: Text(text),
        subtitle: subtitle.isEmpty ? null : Text(subtitle),
        trailing: onTap == null ? null : const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
