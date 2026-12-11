import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../movements/presentation/movement_labels.dart';
import '../application/categories_providers.dart';
import '../application/categories_service.dart';
import '../../companions/application/dialogue_catalog.dart';
import '../../companions/presentation/eco_form_header.dart';

/// Categorías de ingreso y gasto (US-11). Las base no cambian; las propias se
/// crean, renombran y archivan.
class CategoriesPage extends ConsumerWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesStreamProvider);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Categorías'),
          bottom: const TabBar(
            tabs: [
              Tab(key: Key('tab-expense'), text: 'Gastos'),
              Tab(key: Key('tab-income'), text: 'Ingresos'),
            ],
          ),
        ),
        body: categories.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const Center(
            child: Text('No se pudieron cargar las categorías.'),
          ),
          data: (all) => TabBarView(
            children: [
              _CategoryList(kind: CategoryKind.expense, all: all),
              _CategoryList(kind: CategoryKind.income, all: all),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryList extends ConsumerWidget {
  const _CategoryList({required this.kind, required this.all});

  final CategoryKind kind;
  final List<Category> all;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ofKind = all.where((c) => c.kind == kind).toList();
    final active = ofKind.where((c) => !c.archived);
    final archived = ofKind.where((c) => c.archived).toList();
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        ListTile(
          key: Key('add-category-${kind.name}'),
          leading: const Icon(Icons.add),
          title: const Text('Nueva categoría'),
          onTap: () => _edit(context, ref, kind: kind),
        ),
        for (final c in active) _tile(context, ref, c),
        if (archived.isNotEmpty)
          ExpansionTile(
            key: Key('archived-${kind.name}'),
            title: Text('Archivadas (${archived.length})'),
            children: [for (final c in archived) _tile(context, ref, c)],
          ),
      ],
    );
  }

  Widget _tile(BuildContext context, WidgetRef ref, Category c) => ListTile(
    key: Key('category-${c.id}'),
    title: Text(c.name),
    subtitle: c.isBase ? const Text('Base') : null,
    trailing: c.isBase ? null : const Icon(Icons.edit_outlined),
    onTap: c.isBase ? null : () => _edit(context, ref, existing: c),
  );

  static Future<void> _edit(
    BuildContext context,
    WidgetRef ref, {
    CategoryKind? kind,
    Category? existing,
  }) => showDialog<void>(
    context: context,
    builder: (_) => _CategoryDialog(kind: kind, existing: existing),
  );
}

class _CategoryDialog extends ConsumerStatefulWidget {
  const _CategoryDialog({this.kind, this.existing});

  final CategoryKind? kind;
  final Category? existing;

  @override
  ConsumerState<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends ConsumerState<_CategoryDialog> {
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late bool _archived = widget.existing?.archived ?? false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final service = ref.read(categoriesServiceProvider);
    final existing = widget.existing;
    final result = existing == null
        ? await service.create(name: _name.text, kind: widget.kind!)
        : await service.update(
            id: existing.id,
            name: _name.text,
            archived: _archived,
          );
    if (!mounted) return;
    switch (result) {
      case CategorySaved() || CategoryNotFound():
        Navigator.of(context).pop();
      case CategoryRejected(:final violation):
        setState(() => _error = MovementLabels.category(violation));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.existing == null ? 'Nueva categoría' : 'Editar categoría',
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          EcoFormHeader(
            situation: widget.existing == null
                ? CompanionSituation.categoryNew
                : CompanionSituation.edit,
            compact: true,
          ),
          TextField(
            key: const Key('field-category-name'),
            controller: _name,
            autofocus: true,
            maxLength: CategoryRules.maxNameLength,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: 'Nombre', errorText: _error),
          ),
          if (widget.existing != null)
            SwitchListTile(
              key: const Key('field-archived'),
              contentPadding: EdgeInsets.zero,
              title: const Text('Archivada'),
              subtitle: const Text(
                'No se ofrece para movimientos nuevos. Los existentes la '
                'conservan.',
              ),
              value: _archived,
              onChanged: (v) => setState(() => _archived = v),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const Key('save-category'),
          onPressed: _save,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
