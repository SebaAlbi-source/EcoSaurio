import 'package:finance_core/finance_core.dart';

import '../../../core/widgets/forms/choice_chips_field.dart';
import '../../../core/widgets/forms/field_help_button.dart';
import '../../../core/widgets/forms/form_reveal.dart';
import '../../../features/companions/presentation/save_confirmation.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/date_format.dart';
import '../../../core/formatting/money_format.dart';
import '../../../core/formatting/money_input.dart';
import '../../../core/persistence/today.dart';
import '../../accounts/application/accounts_providers.dart';
import '../../categories/application/categories_providers.dart';
import '../../movements/application/movements_providers.dart';
import '../../movements/presentation/date_field.dart';
import '../../movements/presentation/movement_labels.dart';
import '../application/commitments_providers.dart';
import '../application/commitments_service.dart';
import 'commitment_labels.dart';
import '../../companions/application/dialogue_catalog.dart';
import '../../companions/presentation/eco_form_header.dart';

/// Resolver un vencimiento (US-16): confirmar el pago creando el movimiento,
/// asociar uno que ya existe, u omitirlo.
class PaymentPage extends ConsumerStatefulWidget {
  const PaymentPage({
    super.key,
    required this.commitmentId,
    required this.dueDate,
  });

  final String commitmentId;
  final LocalDate dueDate;

  @override
  ConsumerState<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends ConsumerState<PaymentPage> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  Commitment? _commitment;
  late LocalDate _date;
  String? _accountId;
  String? _categoryId;
  String? _error;
  bool _saving = false;
  int _errorCount = 0;

  @override
  void initState() {
    super.initState();
    _date = ref.read(todayProvider)();
    _load();
  }

  Future<void> _load() async {
    final c = await ref
        .read(commitmentRepositoryProvider)
        .getById(widget.commitmentId);
    if (!mounted) return;
    if (c == null) {
      context.pop();
      return;
    }
    final today = ref.read(todayProvider)();
    setState(() {
      _commitment = c;
      _amount.text = MoneyInputFormatter.format(c.estimatedAmount.minorUnits);
      _accountId = c.accountId;
      _categoryId = c.categoryId;
      // Si vence hoy o antes, se propone esa fecha; si es futura, hoy.
      _date = widget.dueDate.isAfter(today) ? today : widget.dueDate;
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _handle(CommitmentCommandResult result) {
    if (!mounted) return;
    setState(() => _saving = false);
    switch (result) {
      case CommitmentDone():
        announceSaved(context, ref);
        context.pop();
      case CommitmentNotFound():
        context.pop();
      case CommitmentRejected(:final violation):
        setState(() {
          _error = CommitmentLabels.violation(violation);
          _errorCount++;
        });
      case PaymentRejected(:final violation):
        setState(() {
          _error = MovementLabels.violation(violation);
          _errorCount++;
        });
    }
  }

  Future<void> _confirm() async {
    setState(() => _error = null);
    if (!validateAndReveal(_formKey.currentState!)) {
      setState(() => _errorCount++);
      return;
    }
    setState(() => _saving = true);
    _handle(
      await ref
          .read(commitmentsServiceProvider)
          .confirm(
            commitmentId: widget.commitmentId,
            dueDate: widget.dueDate,
            amount: Money.clp(MoneyInput.parseClp(_amount.text)!),
            date: _date,
            accountId: _accountId!,
            categoryId: _categoryId!,
          ),
    );
  }

  Future<void> _associate(String movementId) async {
    setState(() => _saving = true);
    _handle(
      await ref
          .read(commitmentsServiceProvider)
          .associate(
            commitmentId: widget.commitmentId,
            dueDate: widget.dueDate,
            movementId: movementId,
          ),
    );
  }

  Future<void> _skip() async {
    setState(() => _saving = true);
    _handle(
      await ref
          .read(commitmentsServiceProvider)
          .skip(commitmentId: widget.commitmentId, dueDate: widget.dueDate),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = _commitment;
    final accounts = ref.watch(accountsStreamProvider).value ?? const [];
    final categories = ref.watch(categoriesStreamProvider).value ?? const [];
    final movements = ref.watch(movementsStreamProvider).value ?? const [];
    final resolutions = ref.watch(resolutionsStreamProvider).value ?? const [];
    final today = ref.watch(todayProvider)();
    final textTheme = Theme.of(context).textTheme;
    if (c == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final isIncome = c.kind == CommitmentKind.income;
    final linked = {
      for (final r in resolutions)
        if (r.movementId != null) r.movementId!,
    };
    final candidates = CommitmentAgenda.candidates(
      c,
      widget.dueDate,
      movements,
      linked,
    );
    final categoryNames = {for (final cat in categories) cat.id: cat.name};
    final accountNames = {for (final a in accounts) a.id: a.name};
    return Scaffold(
      appBar: AppBar(title: Text(c.name)),
      body: Column(
        children: [
          EcoFormHeader(
            situation: CompanionSituation.paymentResolve,
            errorCount: _errorCount,
          ),
          Expanded(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${switch ((isIncome, widget.dueDate.isBefore(today))) {
                        (true, false) => 'Esperado',
                        (true, true) => 'Se esperaba',
                        (false, false) => 'Vence',
                        (false, true) => 'Venció',
                      }} el '
                      '${DateText.short(widget.dueDate)} · estimado '
                      '${MoneyFormat.format(c.estimatedAmount)}',
                      style: textTheme.titleSmall,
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
                    Text(
                      isIncome
                          ? 'Confirmar que lo recibiste'
                          : 'Confirmar el pago',
                      style: textTheme.titleMedium,
                    ),
                    TextFormField(
                      key: const Key('field-amount'),
                      controller: _amount,
                      decoration: InputDecoration(
                        labelText: 'Monto real',
                        prefixText: r'$ ',
                        suffixIcon: FieldHelpButton(
                          key: const Key('help-amount'),
                          text: DialogueCatalog.help(FieldHelpTopic.amount),
                        ),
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
                      label: isIncome ? 'Fecha en que llegó' : 'Fecha del pago',
                      value: _date,
                      today: today,
                      onChanged: (d) => setState(() => _date = d),
                    ),
                    const SizedBox(height: 16),
                    ChoiceChipsField<String>(
                      key: const Key('field-account'),
                      label: 'Cuenta',
                      chipKeyPrefix: 'account',
                      value:
                          accounts.any((a) => a.id == _accountId && a.isActive)
                          ? _accountId
                          : null,
                      options: [
                        for (final a in accounts)
                          if (a.isActive) ChipOption(a.id, a.name),
                      ],
                      validator: (v) => v == null ? 'Elige una cuenta.' : null,
                      onChanged: (id) => setState(() => _accountId = id),
                    ),
                    const SizedBox(height: 16),
                    ChoiceChipsField<String>(
                      key: const Key('field-category'),
                      label: 'Categoría',
                      chipKeyPrefix: 'category',
                      value: _categoryId,
                      maxVisible: 6,
                      options: [
                        for (final cat in byUsage(
                          categories,
                          ref.watch(categoryUsageProvider),
                        ))
                          if (cat.kind ==
                                  (isIncome
                                      ? CategoryKind.income
                                      : CategoryKind.expense) &&
                              (!cat.archived || cat.id == _categoryId))
                            ChipOption(cat.id, cat.name),
                      ],
                      validator: (v) =>
                          v == null ? 'Elige una categoría.' : null,
                      onChanged: (id) => setState(() => _categoryId = id),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      key: const Key('confirm-payment'),
                      onPressed: _saving ? null : _confirm,
                      child: Text(
                        isIncome ? 'Confirmar ingreso' : 'Confirmar pago',
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      isIncome
                          ? '¿Ya lo registraste?'
                          : '¿Ya registraste este gasto?',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    if (candidates.isEmpty)
                      const Text(
                        'No hay movimientos cercanos a esta fecha para asociar.',
                        key: Key('no-candidates'),
                      ),
                    for (final m in candidates)
                      ListTile(
                        key: Key('candidate-${m.id}'),
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          '${categoryNames[m.categoryId] ?? ''} · '
                          '${MoneyFormat.format(m.amount)}',
                        ),
                        subtitle: Text(
                          [
                            DateText.short(m.date),
                            accountNames[m.accountId] ?? '',
                            if (m.description != null) m.description!,
                          ].join(' · '),
                        ),
                        trailing: TextButton(
                          key: Key('associate-${m.id}'),
                          onPressed: _saving ? null : () => _associate(m.id),
                          child: const Text('Asociar'),
                        ),
                      ),
                    const SizedBox(height: 24),
                    OutlinedButton(
                      key: const Key('skip-occurrence'),
                      onPressed: _saving ? null : _skip,
                      child: const Text('Omitir este vencimiento'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
