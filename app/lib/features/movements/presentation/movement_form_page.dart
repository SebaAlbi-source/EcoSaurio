import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/money_input.dart';
import '../../../core/persistence/today.dart';
import '../../accounts/application/accounts_providers.dart';
import '../../categories/application/categories_providers.dart';
import '../application/movements_providers.dart';
import '../application/movements_service.dart';
import 'date_field.dart';
import 'movement_labels.dart';
import '../../companions/application/dialogue_catalog.dart';
import '../../companions/presentation/eco_form_header.dart';

/// Formulario para registrar (US-07, US-08) o editar (US-10) un ingreso o
/// gasto.
class MovementFormPage extends ConsumerStatefulWidget {
  const MovementFormPage({super.key, this.kind, this.movementId})
    : assert((kind == null) != (movementId == null));

  /// Para crear.
  final MovementKind? kind;

  /// Para editar.
  final String? movementId;

  @override
  ConsumerState<MovementFormPage> createState() => _MovementFormPageState();
}

class _MovementFormPageState extends ConsumerState<MovementFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _description = TextEditingController();
  late MovementKind _kind;
  late LocalDate _date;
  String? _accountId;
  String? _categoryId;
  Movement? _original;
  String? _error;
  bool _loaded = false;
  bool _saving = false;

  bool get _isEditing => widget.movementId != null;

  @override
  void initState() {
    super.initState();
    _date = ref.read(todayProvider)();
    if (_isEditing) {
      _load();
    } else {
      _kind = widget.kind!;
      _loaded = true;
    }
  }

  Future<void> _load() async {
    final m = await ref
        .read(movementRepositoryProvider)
        .getById(widget.movementId!);
    if (!mounted) return;
    if (m == null || m.kind.isTransfer) {
      context.pop();
      return;
    }
    setState(() {
      _original = m;
      _kind = m.kind;
      _amount.text = MoneyInputFormatter.format(m.amount.minorUnits);
      _description.text = m.description ?? '';
      _date = m.date;
      _accountId = m.accountId;
      _categoryId = m.categoryId;
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final service = ref.read(movementsServiceProvider);
    final amount = Money.clp(MoneyInput.parseClp(_amount.text)!);
    final result = _isEditing
        ? await service.update(
            id: widget.movementId!,
            amount: amount,
            date: _date,
            accountId: _accountId!,
            categoryId: _categoryId!,
            description: _description.text,
          )
        : await service.create(
            kind: _kind,
            amount: amount,
            date: _date,
            accountId: _accountId!,
            categoryId: _categoryId!,
            description: _description.text,
          );
    _handle(result);
  }

  Future<void> _delete() async {
    if (!await confirmDelete(context, 'este movimiento')) return;
    final result = await ref
        .read(movementsServiceProvider)
        .delete(widget.movementId!);
    _handle(result);
  }

  void _handle(MovementCommandResult result) {
    if (!mounted) return;
    setState(() => _saving = false);
    switch (result) {
      case MovementSaved() || MovementNotFound():
        context.pop();
      case MovementRejected(:final violation):
        setState(() => _error = MovementLabels.violation(violation));
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _isEditing
        ? 'Editar ${MovementLabels.kind(_original?.kind ?? MovementKind.expense).toLowerCase()}'
        : 'Nuevo ${MovementLabels.kind(_kind).toLowerCase()}';
    final accounts = ref.watch(accountsStreamProvider).value ?? const [];
    final categories = ref.watch(categoriesStreamProvider).value ?? const [];
    final today = ref.watch(todayProvider)();
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (_isEditing)
            IconButton(
              key: const Key('delete-movement'),
              tooltip: 'Eliminar',
              icon: const Icon(Icons.delete_outline),
              onPressed: _saving ? null : _delete,
            ),
        ],
      ),
      body: Column(
        children: [
          EcoFormHeader(
            situation: _isEditing
                ? CompanionSituation.edit
                : _kind == MovementKind.income
                ? CompanionSituation.incomeNew
                : CompanionSituation.expenseNew,
          ),
          Expanded(
            child: !_loaded
                ? const Center(child: CircularProgressIndicator())
                : Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              _error!,
                              key: const Key('form-error'),
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        TextFormField(
                          key: const Key('field-amount'),
                          controller: _amount,
                          decoration: const InputDecoration(
                            labelText: 'Monto',
                            prefixText: r'$ ',
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [MoneyInputFormatter()],
                          validator: (v) {
                            final value = MoneyInput.parseClp(v ?? '');
                            return value == null || value <= 0
                                ? MovementLabels.invalidAmount
                                : null;
                          },
                        ),
                        const SizedBox(height: 16),
                        DateField(
                          key: const Key('field-date'),
                          value: _date,
                          today: today,
                          onChanged: (d) => setState(() => _date = d),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          key: const Key('field-account'),
                          initialValue: _accountId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Cuenta',
                          ),
                          items: [
                            for (final a in accounts)
                              if (a.isActive || a.id == _accountId)
                                DropdownMenuItem(
                                  value: a.id,
                                  child: Text(a.name),
                                ),
                          ],
                          validator: (v) =>
                              v == null ? 'Elige una cuenta.' : null,
                          onChanged: (id) => setState(() => _accountId = id),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          key: const Key('field-category'),
                          initialValue: _categoryId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Categoría',
                          ),
                          items: [
                            for (final c in categories)
                              if (c.kind ==
                                      (_kind == MovementKind.income
                                          ? CategoryKind.income
                                          : CategoryKind.expense) &&
                                  (!c.archived || c.id == _categoryId))
                                DropdownMenuItem(
                                  value: c.id,
                                  child: Text(c.name),
                                ),
                          ],
                          validator: (v) =>
                              v == null ? 'Elige una categoría.' : null,
                          onChanged: (id) => setState(() => _categoryId = id),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          key: const Key('field-description'),
                          controller: _description,
                          decoration: const InputDecoration(
                            labelText: 'Descripción (opcional)',
                          ),
                          maxLength: MovementRules.maxDescriptionLength,
                          textCapitalization: TextCapitalization.sentences,
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          key: const Key('save-movement'),
                          onPressed: _saving ? null : _submit,
                          child: const Text('Guardar'),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
