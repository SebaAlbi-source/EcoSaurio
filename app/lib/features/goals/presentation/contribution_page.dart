import 'package:finance_core/finance_core.dart';

import '../../../core/widgets/forms/choice_chips_field.dart';
import '../../../core/widgets/forms/field_help_button.dart';
import '../../../core/widgets/forms/form_reveal.dart';
import '../../../core/widgets/forms/sticky_save_bar.dart';
import '../../../features/companions/presentation/save_confirmation.dart';
import '../../../core/widgets/forms/collapsible_note_field.dart';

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

/// Aportar a una meta o retirar de ella (D4).
class ContributionPage extends ConsumerStatefulWidget {
  const ContributionPage({
    super.key,
    required this.goalId,
    required this.withdraw,
  });

  final String goalId;
  final bool withdraw;

  @override
  ConsumerState<ContributionPage> createState() => _ContributionPageState();
}

class _ContributionPageState extends ConsumerState<ContributionPage> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  late LocalDate _date = ref.read(todayProvider)();
  bool _move = false;
  String? _fromId;
  String? _error;
  bool _saving = false;
  int _errorCount = 0;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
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
    final amount = Money.clp(MoneyInput.parseClp(_amount.text)!);
    final result = widget.withdraw
        ? await service.withdraw(
            goalId: widget.goalId,
            amount: amount,
            date: _date,
            note: _note.text,
          )
        : await service.contribute(
            goalId: widget.goalId,
            amount: amount,
            date: _date,
            note: _note.text,
            fromAccountId: _move ? _fromId : null,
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
    final goal = ref.watch(goalsViewProvider).value?.byId(widget.goalId)?.goal;
    final accounts = ref.watch(accountsStreamProvider).value ?? const [];
    final today = ref.watch(todayProvider)();
    final goalAccount = accounts
        .where((a) => a.id == goal?.accountId)
        .firstOrNull;
    final canMove =
        !widget.withdraw && goalAccount != null && goalAccount.isActive;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.withdraw ? 'Retirar de' : 'Aportar a'} ${goal?.name ?? ''}',
        ),
      ),
      body: Column(
        children: [
          EcoFormHeader(
            situation: widget.withdraw
                ? CompanionSituation.withdrawal
                : CompanionSituation.contribution,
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
                      decoration: InputDecoration(
                        labelText: 'Monto',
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
                            ? GoalLabels.violation(
                                GoalRuleViolation.zeroContribution,
                              )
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
                    const SizedBox(height: 8),
                    CollapsibleNoteField(
                      fieldKey: const Key('field-note'),
                      controller: _note,
                      maxLength: 60,
                    ),
                    if (canMove) ...[
                      SwitchListTile(
                        key: const Key('field-move'),
                        contentPadding: EdgeInsets.zero,
                        title: Text('Mover el dinero a ${goalAccount.name}'),
                        subtitle: const Text(
                          'Crea una transferencia entre tus cuentas. No cuenta como '
                          'gasto.',
                        ),
                        value: _move,
                        onChanged: (v) => setState(() => _move = v),
                      ),
                      if (_move)
                        ChoiceChipsField<String>(
                          key: const Key('field-from'),
                          label: 'Desde',
                          chipKeyPrefix: 'from',
                          value: _fromId,
                          options: [
                            for (final a in accounts)
                              if (a.isActive && a.id != goalAccount.id)
                                ChipOption(a.id, a.name),
                          ],
                          validator: (v) =>
                              v == null ? 'Elige una cuenta.' : null,
                          onChanged: (id) => setState(() => _fromId = id),
                        ),
                    ] else if (!widget.withdraw)
                      Text(
                        'El aporte queda apartado en la meta; tus saldos no cambian.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
            ),
          ),
          StickySaveBar(
            buttonKey: const Key('save-contribution'),
            label: widget.withdraw ? 'Retirar' : 'Aportar',
            onPressed: _saving ? null : _submit,
          ),
        ],
      ),
    );
  }
}
