import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/money_input.dart';
import '../../../core/persistence/today.dart';
import '../../accounts/application/accounts_providers.dart';
import '../application/movements_providers.dart';
import '../application/movements_service.dart';
import 'date_field.dart';
import 'movement_labels.dart';
import '../../companions/application/dialogue_catalog.dart';
import '../../companions/presentation/eco_form_header.dart';

/// Formulario para transferir entre cuentas propias (US-06) o editar una
/// transferencia (US-10). Ambos lados se guardan juntos.
class TransferFormPage extends ConsumerStatefulWidget {
  const TransferFormPage({super.key, this.transferId});

  /// `null` para crear.
  final String? transferId;

  @override
  ConsumerState<TransferFormPage> createState() => _TransferFormPageState();
}

class _TransferFormPageState extends ConsumerState<TransferFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _description = TextEditingController();
  late LocalDate _date;
  String? _fromId;
  String? _toId;
  String? _error;
  bool _loaded = false;
  bool _saving = false;

  bool get _isEditing => widget.transferId != null;

  @override
  void initState() {
    super.initState();
    _date = ref.read(todayProvider)();
    if (_isEditing) {
      _load();
    } else {
      _loaded = true;
    }
  }

  Future<void> _load() async {
    final t = await ref
        .read(movementRepositoryProvider)
        .getTransfer(widget.transferId!);
    if (!mounted) return;
    if (t == null) {
      context.pop();
      return;
    }
    setState(() {
      _amount.text = MoneyInputFormatter.format(t.amount.minorUnits);
      _description.text = t.description ?? '';
      _date = t.date;
      _fromId = t.fromAccountId;
      _toId = t.toAccountId;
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
        ? await service.updateTransfer(
            transferId: widget.transferId!,
            fromAccountId: _fromId!,
            toAccountId: _toId!,
            amount: amount,
            date: _date,
            description: _description.text,
          )
        : await service.createTransfer(
            fromAccountId: _fromId!,
            toAccountId: _toId!,
            amount: amount,
            date: _date,
            description: _description.text,
          );
    _handle(result);
  }

  Future<void> _delete() async {
    if (!await confirmDelete(context, 'esta transferencia')) return;
    _handle(
      await ref
          .read(movementsServiceProvider)
          .deleteTransfer(widget.transferId!),
    );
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
    final accounts = ref.watch(accountsStreamProvider).value ?? const [];
    final today = ref.watch(todayProvider)();
    List<DropdownMenuItem<String>> items(String? selected) => [
      for (final a in accounts)
        if (a.isActive || a.id == selected)
          DropdownMenuItem(value: a.id, child: Text(a.name)),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Editar transferencia' : 'Nueva transferencia',
        ),
        actions: [
          if (_isEditing)
            IconButton(
              key: const Key('delete-transfer'),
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
                : CompanionSituation.transferNew,
          ),
          Expanded(
            child: !_loaded
                ? const Center(child: CircularProgressIndicator())
                : Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        const Text(
                          'Mover dinero entre tus cuentas no cuenta como ingreso ni '
                          'como gasto. Tu total no cambia.',
                        ),
                        const SizedBox(height: 16),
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
                        DropdownButtonFormField<String>(
                          key: const Key('field-from'),
                          initialValue: _fromId,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'Desde'),
                          items: items(_fromId),
                          validator: (v) =>
                              v == null ? 'Elige una cuenta.' : null,
                          onChanged: (id) => setState(() => _fromId = id),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          key: const Key('field-to'),
                          initialValue: _toId,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'Hacia'),
                          items: items(_toId),
                          validator: (v) =>
                              v == null ? 'Elige una cuenta.' : null,
                          onChanged: (id) => setState(() => _toId = id),
                        ),
                        const SizedBox(height: 16),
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
                        TextFormField(
                          key: const Key('field-description'),
                          controller: _description,
                          decoration: const InputDecoration(
                            labelText: 'Descripción (opcional)',
                          ),
                          maxLength: MovementRules.maxDescriptionLength,
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          key: const Key('save-transfer'),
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
