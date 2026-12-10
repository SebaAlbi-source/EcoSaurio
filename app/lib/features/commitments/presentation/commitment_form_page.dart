import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/money_input.dart';
import '../../../core/persistence/today.dart';
import '../../accounts/application/accounts_providers.dart';
import '../../categories/application/categories_providers.dart';
import '../../movements/presentation/date_field.dart';
import '../../movements/presentation/movement_labels.dart';
import '../application/commitments_providers.dart';
import '../application/commitments_service.dart';
import 'commitment_labels.dart';
import '../../companions/application/dialogue_catalog.dart';
import '../../companions/presentation/eco_form_header.dart';

/// Crear o editar un compromiso o ingreso esperado (US-15). Al editar,
/// permite pausar, reanudar y finalizar.
class CommitmentFormPage extends ConsumerStatefulWidget {
  const CommitmentFormPage({super.key, this.kind, this.commitmentId})
    : assert((kind == null) != (commitmentId == null));

  final CommitmentKind? kind;
  final String? commitmentId;

  @override
  ConsumerState<CommitmentFormPage> createState() => _CommitmentFormPageState();
}

class _CommitmentFormPageState extends ConsumerState<CommitmentFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _amount = TextEditingController();
  final _every = TextEditingController(text: '1');
  late CommitmentKind _kind;
  Commitment? _original;
  String? _categoryId;
  String? _accountId;
  Frequency _frequency = Frequency.monthly;
  ScheduleUnit _unit = ScheduleUnit.month;
  late LocalDate _firstDue;
  String? _error;
  bool _loaded = false;
  bool _saving = false;

  bool get _isEditing => widget.commitmentId != null;

  @override
  void initState() {
    super.initState();
    _firstDue = ref.read(todayProvider)();
    if (_isEditing) {
      _load();
    } else {
      _kind = widget.kind!;
      _loaded = true;
    }
  }

  Future<void> _load() async {
    final c = await ref
        .read(commitmentRepositoryProvider)
        .getById(widget.commitmentId!);
    if (!mounted) return;
    if (c == null) {
      context.pop();
      return;
    }
    setState(() {
      _original = c;
      _kind = c.kind;
      _name.text = c.name;
      _amount.text = MoneyInputFormatter.format(c.estimatedAmount.minorUnits);
      _categoryId = c.categoryId;
      _accountId = c.accountId;
      _frequency = c.schedule.frequency;
      _unit = c.schedule.unit;
      _every.text = c.schedule.every.toString();
      _firstDue = c.schedule.firstDue;
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _every.dispose();
    super.dispose();
  }

  Schedule get _schedule => Schedule(
    _firstDue,
    _frequency,
    every: int.tryParse(_every.text.trim()) ?? 0,
    unit: _unit,
  );

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final service = ref.read(commitmentsServiceProvider);
    final amount = Money.clp(MoneyInput.parseClp(_amount.text)!);
    final result = _isEditing
        ? await service.update(
            id: widget.commitmentId!,
            name: _name.text,
            amount: amount,
            categoryId: _categoryId!,
            schedule: _schedule,
            accountId: _accountId,
          )
        : await service.create(
            kind: _kind,
            name: _name.text,
            amount: amount,
            categoryId: _categoryId!,
            schedule: _schedule,
            accountId: _accountId,
          );
    _handle(result);
  }

  void _handle(CommitmentCommandResult result) {
    if (!mounted) return;
    setState(() => _saving = false);
    switch (result) {
      case CommitmentDone() || CommitmentNotFound():
        context.pop();
      case CommitmentRejected(:final violation):
        setState(() => _error = CommitmentLabels.violation(violation));
      case PaymentRejected(:final violation):
        setState(() => _error = MovementLabels.violation(violation));
    }
  }

  /// Finalizar no se deshace desde la lista de vencimientos: se pide
  /// confirmación. Pausar no la pide porque se reanuda con un toque.
  Future<void> _confirmEnd() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('¿Finalizar ${_original!.name}?'),
        content: const Text(
          'Dejará de generar vencimientos. Lo que ya pagaste se conserva.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            key: const Key('confirm-end'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text('Finalizar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _status(ref.read(commitmentsServiceProvider).end);
    }
  }

  Future<void> _status(
    Future<CommitmentCommandResult> Function(String id) action,
  ) async => _handle(await action(widget.commitmentId!));

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsStreamProvider).value ?? const [];
    final categories = ref.watch(categoriesStreamProvider).value ?? const [];
    final today = ref.watch(todayProvider)();
    final service = ref.read(commitmentsServiceProvider);
    final categoryKind = _loaded && _kind == CommitmentKind.income
        ? CategoryKind.income
        : CategoryKind.expense;
    final title = !_loaded
        ? ''
        : _isEditing
        ? 'Editar ${CommitmentLabels.kind(_kind)}'
        : _kind == CommitmentKind.income
        ? 'Nuevo ingreso esperado'
        : 'Nuevo pago pendiente';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Column(
        children: [
          EcoFormHeader(
            situation: _isEditing
                ? CompanionSituation.edit
                : widget.kind == CommitmentKind.income
                ? CompanionSituation.expectedIncomeNew
                : CompanionSituation.paymentNew,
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
                          key: const Key('field-name'),
                          controller: _name,
                          decoration: const InputDecoration(
                            labelText: 'Nombre',
                          ),
                          maxLength: CommitmentRules.maxNameLength,
                          textCapitalization: TextCapitalization.sentences,
                          validator: (v) => (v ?? '').trim().isEmpty
                              ? CommitmentLabels.violation(
                                  CommitmentRuleViolation.emptyName,
                                )
                              : null,
                        ),
                        TextFormField(
                          key: const Key('field-amount'),
                          controller: _amount,
                          decoration: const InputDecoration(
                            labelText: 'Monto estimado',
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
                        DropdownButtonFormField<String>(
                          key: const Key('field-category'),
                          initialValue: _categoryId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Categoría',
                          ),
                          items: [
                            for (final c in categories)
                              if (c.kind == categoryKind &&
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
                        DropdownButtonFormField<Frequency>(
                          key: const Key('field-frequency'),
                          initialValue: _frequency,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Frecuencia',
                          ),
                          items: [
                            for (final f in Frequency.values)
                              DropdownMenuItem(
                                value: f,
                                child: Text(CommitmentLabels.frequency(f)),
                              ),
                          ],
                          onChanged: (f) => setState(() => _frequency = f!),
                        ),
                        if (_frequency == Frequency.custom)
                          Row(
                            children: [
                              const Text('Cada '),
                              SizedBox(
                                width: 64,
                                child: TextFormField(
                                  key: const Key('field-every'),
                                  controller: _every,
                                  keyboardType: TextInputType.number,
                                  validator: (v) {
                                    final n = int.tryParse((v ?? '').trim());
                                    return n == null ||
                                            n < 1 ||
                                            n > CommitmentRules.maxEvery
                                        ? '1 a ${CommitmentRules.maxEvery}'
                                        : null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: DropdownButtonFormField<ScheduleUnit>(
                                  key: const Key('field-unit'),
                                  initialValue: _unit,
                                  items: [
                                    for (final u in ScheduleUnit.values)
                                      DropdownMenuItem(
                                        value: u,
                                        child: Text(CommitmentLabels.unit(u)),
                                      ),
                                  ],
                                  onChanged: (u) => setState(() => _unit = u!),
                                ),
                              ),
                            ],
                          ),
                        const SizedBox(height: 16),
                        DateField(
                          key: const Key('field-first-due'),
                          label: _frequency == Frequency.once
                              ? 'Vencimiento'
                              : 'Primer vencimiento',
                          value: _firstDue,
                          today: today,
                          allowFuture: true,
                          onChanged: (d) => setState(() => _firstDue = d),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String?>(
                          key: const Key('field-account'),
                          initialValue: _accountId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Cuenta prevista (opcional)',
                          ),
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text('Sin cuenta'),
                            ),
                            for (final a in accounts)
                              if (a.isActive || a.id == _accountId)
                                DropdownMenuItem(
                                  value: a.id,
                                  child: Text(a.name),
                                ),
                          ],
                          onChanged: (id) => setState(() => _accountId = id),
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          key: const Key('save-commitment'),
                          onPressed: _saving ? null : _submit,
                          child: const Text('Guardar'),
                        ),
                        if (_original != null) ...[
                          const SizedBox(height: 24),
                          Text(
                            'Estado: ${CommitmentLabels.status(_original!.status)}',
                            key: const Key('commitment-status'),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              if (_original!.status == CommitmentStatus.active)
                                OutlinedButton(
                                  key: const Key('pause-commitment'),
                                  onPressed: () => _status(service.pause),
                                  child: const Text('Pausar'),
                                ),
                              if (_original!.status != CommitmentStatus.active)
                                OutlinedButton(
                                  key: const Key('resume-commitment'),
                                  onPressed: () => _status(service.resume),
                                  child: const Text('Reanudar'),
                                ),
                              if (_original!.status != CommitmentStatus.ended)
                                OutlinedButton(
                                  key: const Key('end-commitment'),
                                  onPressed: _confirmEnd,
                                  child: const Text('Finalizar'),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
