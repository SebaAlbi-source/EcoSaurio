import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/date_format.dart';
import '../../../core/formatting/money_format.dart';
import '../../accounts/application/accounts_providers.dart';
import '../../categories/application/categories_providers.dart';
import '../application/movements_providers.dart';
import 'movement_tile.dart';
import '../../../core/companions/character_pose.dart';
import '../../../core/companions/companion_empty_state.dart';

/// Historial de movimientos con búsqueda y filtros (US-09).
class MovementsPage extends ConsumerWidget {
  const MovementsPage({super.key});

  /// `empty.movements.1` de CHARACTER_VOICE.
  static const emptyMessage =
      'Nada por aquí todavía. Tu primer movimiento te espera.';
  static const noResultsMessage = 'No hay movimientos con esos filtros.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(movementsViewProvider);
    final filter = ref.watch(movementFilterProvider);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        // Cada pestaña tiene su botón: etiqueta propia para las transiciones.
        heroTag: 'fab-movements',
        key: const Key('add-movement'),
        onPressed: () => _chooseKind(context),
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
      body: view.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            const Center(child: Text('No se pudieron cargar los movimientos.')),
        data: (data) => ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            const _FilterBar(),
            _TotalsRow(totals: data.totals),
            if (data.entries.isEmpty && filter.isEmpty)
              const CompanionEmptyState(
                key: Key('empty-movements'),
                pose: CharacterPose.ecoNotebook,
                text: emptyMessage,
              )
            else if (data.entries.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text(noResultsMessage, textAlign: TextAlign.center),
              ),
            for (final entry in data.entries) MovementTile(entry: entry),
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
              key: const Key('add-income'),
              leading: const Icon(Icons.south_west),
              title: const Text('Ingreso'),
              onTap: () {
                Navigator.of(sheet).pop();
                context.push('/movements/new/income');
              },
            ),
            ListTile(
              key: const Key('add-expense'),
              leading: const Icon(Icons.north_east),
              title: const Text('Gasto'),
              onTap: () {
                Navigator.of(sheet).pop();
                context.push('/movements/new/expense');
              },
            ),
            ListTile(
              key: const Key('add-transfer'),
              leading: const Icon(Icons.swap_horiz),
              title: const Text('Transferencia entre mis cuentas'),
              onTap: () {
                Navigator.of(sheet).pop();
                context.push('/movements/transfer/new');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalsRow extends StatelessWidget {
  const _TotalsRow({required this.totals});

  final MovementTotals totals;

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
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            cell('Ingresos', totals.income, const Key('total-income')),
            cell('Gastos', totals.expense, const Key('total-expense')),
          ],
        ),
      ),
    );
  }
}

class _FilterBar extends ConsumerStatefulWidget {
  const _FilterBar();

  @override
  ConsumerState<_FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends ConsumerState<_FilterBar> {
  late final _search = TextEditingController(
    text: ref.read(movementFilterProvider).text,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _update(MovementFilter Function(MovementFilter f) change) {
    final notifier = ref.read(movementFilterProvider.notifier);
    notifier.set(change(ref.read(movementFilterProvider)));
  }

  static MovementFilter _copy(
    MovementFilter f, {
    LocalDate? Function()? from,
    LocalDate? Function()? to,
    String? Function()? accountId,
    String? Function()? categoryId,
    Set<MovementFilterKind>? kinds,
    String? text,
  }) => MovementFilter(
    from: from == null ? f.from : from(),
    to: to == null ? f.to : to(),
    accountId: accountId == null ? f.accountId : accountId(),
    categoryId: categoryId == null ? f.categoryId : categoryId(),
    kinds: kinds ?? f.kinds,
    text: text ?? f.text,
  );

  Future<void> _pickDate({required bool isFrom}) async {
    final filter = ref.read(movementFilterProvider);
    final current = isFrom ? filter.from : filter.to;
    final picked = await showDatePicker(
      context: context,
      initialDate: (current ?? LocalDate.fromDateTime(DateTime.now()))
          .toDateTime(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    final date = LocalDate.fromDateTime(picked);
    _update(
      (f) => isFrom ? _copy(f, from: () => date) : _copy(f, to: () => date),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(movementFilterProvider);
    final accounts = ref.watch(accountsStreamProvider).value ?? const [];
    final categories = ref.watch(categoriesStreamProvider).value ?? const [];
    const kindLabels = {
      MovementFilterKind.income: 'Ingresos',
      MovementFilterKind.expense: 'Gastos',
      MovementFilterKind.transfer: 'Transferencias',
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            key: const Key('movements-search'),
            controller: _search,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              labelText: 'Buscar',
              hintText: 'Descripción o categoría',
            ),
            onChanged: (text) => _update((f) => _copy(f, text: text)),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final kind in MovementFilterKind.values)
                FilterChip(
                  key: Key('filter-${kind.name}'),
                  label: Text(kindLabels[kind]!),
                  selected: filter.kinds.contains(kind),
                  onSelected: (on) => _update(
                    (f) => _copy(
                      f,
                      kinds: on
                          ? {...f.kinds, kind}
                          : ({...f.kinds}..remove(kind)),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String?>(
                  key: const Key('filter-account'),
                  initialValue: filter.accountId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Cuenta'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Todas')),
                    for (final a in accounts)
                      DropdownMenuItem(value: a.id, child: Text(a.name)),
                  ],
                  onChanged: (id) =>
                      _update((f) => _copy(f, accountId: () => id)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String?>(
                  key: const Key('filter-category'),
                  initialValue: filter.categoryId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Categoría'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Todas')),
                    for (final c in categories)
                      DropdownMenuItem(value: c.id, child: Text(c.name)),
                  ],
                  onChanged: (id) =>
                      _update((f) => _copy(f, categoryId: () => id)),
                ),
              ),
            ],
          ),
          // Con las dos fechas puestas no caben en una fila: se reparten.
          Wrap(
            spacing: 4,
            children: [
              TextButton.icon(
                key: const Key('filter-from'),
                icon: const Icon(Icons.event),
                label: Text(
                  filter.from == null
                      ? 'Desde'
                      : 'Desde ${DateText.short(filter.from!)}',
                ),
                onPressed: () => _pickDate(isFrom: true),
              ),
              TextButton.icon(
                key: const Key('filter-to'),
                icon: const Icon(Icons.event),
                label: Text(
                  filter.to == null
                      ? 'Hasta'
                      : 'Hasta ${DateText.short(filter.to!)}',
                ),
                onPressed: () => _pickDate(isFrom: false),
              ),
              if (!filter.isEmpty)
                TextButton(
                  key: const Key('filter-clear'),
                  onPressed: () {
                    _search.clear();
                    ref
                        .read(movementFilterProvider.notifier)
                        .set(const MovementFilter());
                  },
                  child: const Text('Limpiar'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
