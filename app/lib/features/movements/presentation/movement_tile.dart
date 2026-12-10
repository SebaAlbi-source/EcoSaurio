import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/date_format.dart';
import '../../../core/formatting/money_format.dart';
import '../../commitments/application/commitments_providers.dart';
import '../application/movements_providers.dart';

/// Una fila del historial. Tocarla abre la edición. Si el movimiento paga un
/// compromiso, lo indica.
class MovementTile extends ConsumerWidget {
  const MovementTile({super.key, required this.entry, this.showAccount = true});

  final MovementEntry entry;
  final bool showAccount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = entry.movement;
    final commitment = ref.watch(linkedCommitmentNamesProvider)[m.id];
    final colors = Theme.of(context).colorScheme;
    final title = switch (m.kind) {
      MovementKind.income || MovementKind.expense => entry.categoryName ?? '',
      MovementKind.transferOut => 'Transferencia a ${entry.counterpartName}',
      MovementKind.transferIn => 'Transferencia de ${entry.counterpartName}',
    };
    final details = [
      DateText.short(m.date),
      if (showAccount) entry.accountName,
      if (commitment != null)
        'Pago pendiente: $commitment'
      else if (m.description != null)
        m.description!,
      if (commitment != null &&
          m.description != null &&
          m.description != commitment)
        m.description!,
    ].join(' · ');
    final amount = MoneyFormat.format(m.signedAmount);
    return ListTile(
      key: Key('movement-${m.id}'),
      leading: Icon(switch (m.kind) {
        MovementKind.income => Icons.south_west,
        MovementKind.expense => Icons.north_east,
        _ => Icons.swap_horiz,
      }),
      title: Text(title),
      subtitle: Text(details),
      trailing: Text(
        m.kind.sign > 0 ? '+$amount' : amount,
        style: TextStyle(
          color: m.kind == MovementKind.income ? colors.primary : null,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: () => context.push(
        m.transferId != null
            ? '/movements/transfer/${m.transferId}'
            : '/movements/${m.id}/edit',
      ),
    );
  }
}
