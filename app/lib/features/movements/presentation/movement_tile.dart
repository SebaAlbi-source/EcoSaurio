import 'package:finance_core/finance_core.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/date_format.dart';
import '../../../core/formatting/money_format.dart';
import '../application/movements_providers.dart';

/// Una fila del historial. Tocarla abre la edición.
class MovementTile extends StatelessWidget {
  const MovementTile({super.key, required this.entry, this.showAccount = true});

  final MovementEntry entry;
  final bool showAccount;

  @override
  Widget build(BuildContext context) {
    final m = entry.movement;
    final colors = Theme.of(context).colorScheme;
    final title = switch (m.kind) {
      MovementKind.income || MovementKind.expense => entry.categoryName ?? '',
      MovementKind.transferOut => 'Transferencia a ${entry.counterpartName}',
      MovementKind.transferIn => 'Transferencia de ${entry.counterpartName}',
    };
    final details = [
      DateText.short(m.date),
      if (showAccount) entry.accountName,
      if (m.description != null) m.description!,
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
