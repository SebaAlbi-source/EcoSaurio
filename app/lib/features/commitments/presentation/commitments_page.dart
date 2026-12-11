import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/date_format.dart';
import '../../../core/formatting/money_format.dart';
import '../application/commitments_providers.dart';
import 'commitment_labels.dart';

/// Compromisos e ingresos esperados: estimación del mes, atrasados, próximos
/// vencimientos y la lista (US-14, US-15).
class CommitmentsPage extends ConsumerWidget {
  const CommitmentsPage({super.key});

  static const emptyMessage =
      'Aún no tienes pagos pendientes. Eco te puede ayudar a anotar los '
      'habituales.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(commitmentsViewProvider);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        // Cada pestaña tiene su botón: etiqueta propia para las transiciones.
        heroTag: 'fab-commitments',
        key: const Key('add-commitment'),
        onPressed: () => _chooseKind(context),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo'),
      ),
      body: view.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(
          child: Text('No se pudieron cargar los pagos pendientes.'),
        ),
        data: (data) => ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            MonthEstimateCard(estimate: data.month),
            if (data.commitments.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text(emptyMessage, textAlign: TextAlign.center),
              ),
            if (data.overdue.isNotEmpty) ...[
              const _Header('Atrasados'),
              for (final o in data.overdue)
                PaymentCard(occurrence: o, today: data.today),
            ],
            if (data.upcoming.isNotEmpty) ...[
              const _Header('Próximos 30 días'),
              for (final o in data.upcoming)
                PaymentCard(occurrence: o, today: data.today),
            ],
            if (data.resolvedThisMonth.isNotEmpty) ...[
              const _Header('Ya resueltos'),
              for (final o in data.resolvedThisMonth)
                PaymentCard(occurrence: o, today: data.today),
            ],
            if (data.ofKind(CommitmentKind.expense).isNotEmpty) ...[
              const _Header('Tus pagos pendientes'),
              for (final c in data.ofKind(CommitmentKind.expense))
                _CommitmentTile(commitment: c),
            ],
            if (data.ofKind(CommitmentKind.income).isNotEmpty) ...[
              const _Header('Ingresos esperados'),
              for (final c in data.ofKind(CommitmentKind.income))
                _CommitmentTile(commitment: c),
            ],
          ],
        ),
      ),
    );
  }

  static void _chooseKind(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const Key('add-commitment-expense'),
              leading: const Icon(Icons.event_note_outlined),
              title: const Text('Pago pendiente (gasto habitual)'),
              onTap: () {
                Navigator.of(sheet).pop();
                context.push('/movements/payments/new/expense');
              },
            ),
            ListTile(
              key: const Key('add-commitment-income'),
              leading: const Icon(Icons.savings_outlined),
              title: const Text('Ingreso esperado'),
              onTap: () {
                Navigator.of(sheet).pop();
                context.push('/movements/payments/new/income');
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Estimación del mes en curso (D7). No es dinero disponible.
class MonthEstimateCard extends StatelessWidget {
  const MonthEstimateCard({super.key, required this.estimate});

  final MonthEstimate estimate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    Widget cell(String label, Money value, Key key) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: textTheme.labelMedium),
          Text(
            MoneyFormat.format(value),
            key: key,
            style: textTheme.titleMedium,
          ),
        ],
      ),
    );
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Lo que vence este mes', style: textTheme.titleSmall),
            const SizedBox(height: 8),
            Row(
              children: [
                cell(
                  'Ingresos esperados',
                  estimate.expectedIncome,
                  const Key('estimate-income'),
                ),
                cell(
                  'Por pagar',
                  estimate.commitments,
                  const Key('estimate-commitments'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Suma todo lo que vence en el mes, pagado o no. Son '
              'estimaciones: no cambian tus saldos hasta que confirmas un pago. '
              'Lo que falta pagar está en Inicio.',
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );
}

/// Un vencimiento como tarjeta con su estado (Sprint 8, CA8.7). Los que
/// faltan por resolver tienen el botón «Ya lo pagué» (o «Ya llegó»), que abre
/// la confirmación con el monto estimado ya puesto (D4).
class PaymentCard extends StatelessWidget {
  const PaymentCard({super.key, required this.occurrence, required this.today});

  final Occurrence occurrence;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final o = occurrence;
    final c = o.commitment;
    final income = c.kind == CommitmentKind.income;
    final status = DueStatus.of(o, today);
    final label = CommitmentLabels.due(status, income: income);
    final resolved =
        status.label == DueLabel.paid || status.label == DueLabel.skipped;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final (Color background, Color foreground) = switch (status.label) {
      DueLabel.overdue => (scheme.errorContainer, scheme.onErrorContainer),
      DueLabel.dueToday || DueLabel.dueSoon => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      _ => (scheme.secondaryContainer, scheme.onSecondaryContainer),
    };
    final route = '/movements/payments/${c.id}/pay/${o.dueDate.toIso()}';
    final id = '${c.id}-${o.dueDate.toIso()}';
    return Card(
      key: Key('occurrence-$id'),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: resolved ? null : () => context.push(route),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    income ? Icons.south_west : Icons.event_note_outlined,
                    color: status.label == DueLabel.overdue
                        ? scheme.error
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(c.name, style: textTheme.titleMedium)),
                  Text(
                    MoneyFormat.format(c.estimatedAmount),
                    style: textTheme.titleMedium,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const SizedBox(width: 36),
                  Expanded(
                    child: Text(
                      '${o.dueDate.isBefore(today) ? 'Venció el' : 'Vence el'} '
                      '${DateText.short(o.dueDate)} · estimado',
                      style: textTheme.bodySmall,
                    ),
                  ),
                  if (label != null)
                    Container(
                      key: Key('due-label-$id'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: background,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        label,
                        style: textTheme.labelMedium?.copyWith(
                          color: foreground,
                        ),
                      ),
                    ),
                ],
              ),
              if (!resolved)
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.tonal(
                    key: Key('pay-$id'),
                    onPressed: () => context.push(route),
                    child: Text(CommitmentLabels.resolveAction(income: income)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CommitmentTile extends StatelessWidget {
  const _CommitmentTile({required this.commitment});

  final Commitment commitment;

  @override
  Widget build(BuildContext context) {
    final c = commitment;
    final details = [
      CommitmentLabels.schedule(c.schedule),
      if (!c.isActive) CommitmentLabels.status(c.status),
    ].join(' · ');
    return ListTile(
      key: Key('commitment-${c.id}'),
      title: Text(c.name),
      subtitle: Text(details),
      trailing: Text(MoneyFormat.format(c.estimatedAmount)),
      onTap: () => context.push('/movements/payments/${c.id}/edit'),
    );
  }
}
