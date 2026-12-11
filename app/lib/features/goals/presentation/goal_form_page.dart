import 'package:finance_core/finance_core.dart';

import '../../../core/widgets/forms/choice_chips_field.dart';
import '../../../core/widgets/forms/field_help_button.dart';
import '../../../core/widgets/forms/form_reveal.dart';
import '../../../core/widgets/forms/sticky_save_bar.dart';
import '../../../features/companions/presentation/save_confirmation.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/money_input.dart';
import '../../../core/persistence/today.dart';
import '../../accounts/application/accounts_providers.dart';
import '../../movements/presentation/date_field.dart';
import '../application/goals_providers.dart';
import '../application/goals_service.dart';
import 'goal_labels.dart';
import '../../companions/application/dialogue_catalog.dart';
import '../../companions/presentation/eco_form_header.dart';

/// Crear o editar una meta de ahorro.
class GoalFormPage extends ConsumerStatefulWidget {
  const GoalFormPage({super.key, this.goalId});

  final String? goalId;

  @override
  ConsumerState<GoalFormPage> createState() => _GoalFormPageState();
}

class _GoalFormPageState extends ConsumerState<GoalFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _amount = TextEditingController();
  bool _hasDate = false;
  late LocalDate _date;
  String? _accountId;
  String? _error;
  bool _loaded = false;
  bool _saving = false;
  int _errorCount = 0;

  bool get _isEditing => widget.goalId != null;

  @override
  void initState() {
    super.initState();
    _date = ref.read(todayProvider)().addMonths(6);
    if (_isEditing) {
      _load();
    } else {
      _loaded = true;
    }
  }

  Future<void> _load() async {
    final g = await ref.read(goalRepositoryProvider).getById(widget.goalId!);
    if (!mounted) return;
    if (g == null) {
      context.pop();
      return;
    }
    setState(() {
      _name.text = g.name;
      _amount.text = MoneyInputFormatter.format(g.targetAmount.minorUnits);
      _hasDate = g.targetDate != null;
      if (g.targetDate != null) _date = g.targetDate!;
      _accountId = g.accountId;
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!validateAndReveal(_formKey.currentState!)) {
      setState(() => _errorCount++);
      return;
    }
    setState(() => _saving = true);
    final service = ref.read(goalsServiceProvider);
    final target = Money.clp(MoneyInput.parseClp(_amount.text)!);
    final date = _hasDate ? _date : null;
    final result = _isEditing
        ? await service.update(
            id: widget.goalId!,
            name: _name.text,
            target: target,
            targetDate: date,
            accountId: _accountId,
          )
        : await service.create(
            name: _name.text,
            target: target,
            targetDate: date,
            accountId: _accountId,
          );
    if (!mounted) return;
    setState(() => _saving = false);
    switch (result) {
      case GoalDone():
        announceSaved(context, ref);
        context.pop();
      case GoalNotFound():
        context.pop();
      case GoalRejected(:final violation):
        setState(() {
          _error = GoalLabels.violation(violation);
          _errorCount++;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsStreamProvider).value ?? const [];
    final today = ref.watch(todayProvider)();
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Editar meta' : 'Nueva meta')),
      body: Column(
        children: [
          EcoFormHeader(
            situation: _isEditing
                ? CompanionSituation.edit
                : CompanionSituation.goalNew,
            errorCount: _errorCount,
          ),
          Expanded(
            child: !_loaded
                ? const Center(child: CircularProgressIndicator())
                : Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                            maxLength: GoalRules.maxNameLength,
                            textCapitalization: TextCapitalization.sentences,
                            validator: (v) => (v ?? '').trim().isEmpty
                                ? GoalLabels.violation(
                                    GoalRuleViolation.emptyName,
                                  )
                                : null,
                          ),
                          TextFormField(
                            key: const Key('field-target'),
                            controller: _amount,
                            decoration: InputDecoration(
                              labelText: 'Monto objetivo',
                              prefixText: r'$ ',
                              suffixIcon: FieldHelpButton(
                                key: const Key('help-amount'),
                                text: DialogueCatalog.help(
                                  FieldHelpTopic.amount,
                                ),
                              ),
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: [MoneyInputFormatter()],
                            validator: (v) {
                              final value = MoneyInput.parseClp(v ?? '');
                              return value == null || value <= 0
                                  ? GoalLabels.violation(
                                      GoalRuleViolation.nonPositiveAmount,
                                    )
                                  : null;
                            },
                          ),
                          const SizedBox(height: 8),
                          SwitchListTile(
                            key: const Key('field-has-date'),
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Con fecha deseada'),
                            value: _hasDate,
                            onChanged: (v) => setState(() => _hasDate = v),
                          ),
                          if (_hasDate)
                            DateField(
                              key: const Key('field-target-date'),
                              label: 'Fecha deseada',
                              value: _date,
                              today: today,
                              allowFuture: true,
                              notBefore: today,
                              onChanged: (d) => setState(() => _date = d),
                            ),
                          const SizedBox(height: 16),
                          ChoiceChipsField<String?>(
                            key: const Key('field-account'),
                            label: 'Cuenta donde ahorras (opcional)',
                            chipKeyPrefix: 'account',
                            idOf: (id) => id ?? 'none',
                            value: _accountId,
                            options: [
                              const ChipOption(null, 'Sin cuenta'),
                              for (final a in accounts)
                                if (a.isActive || a.id == _accountId)
                                  ChipOption(a.id, a.name),
                            ],
                            onChanged: (id) => setState(() => _accountId = id),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
          StickySaveBar(
            buttonKey: const Key('save-goal'),
            onPressed: _saving ? null : _submit,
          ),
        ],
      ),
    );
  }
}
