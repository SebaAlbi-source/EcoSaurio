import 'package:finance_core/finance_core.dart';

import '../../../core/widgets/forms/choice_chips_field.dart';
import '../../movements/application/movements_providers.dart';
import '../../../core/widgets/forms/field_help_button.dart';
import '../../../core/widgets/forms/form_reveal.dart';
import '../../../core/widgets/forms/sticky_save_bar.dart';
import '../../../features/companions/presentation/save_confirmation.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/money_input.dart';
import '../../../core/persistence/today.dart';
import '../../categories/application/categories_providers.dart';
import '../application/budgets_providers.dart';
import '../application/budgets_service.dart';
import 'budget_labels.dart';
import '../../companions/application/dialogue_catalog.dart';
import '../../companions/presentation/eco_form_header.dart';

/// Crear un presupuesto o cambiar su límite.
class BudgetFormPage extends ConsumerStatefulWidget {
  const BudgetFormPage({super.key, this.budgetId});

  final String? budgetId;

  @override
  ConsumerState<BudgetFormPage> createState() => _BudgetFormPageState();
}

class _BudgetFormPageState extends ConsumerState<BudgetFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  String? _categoryId;
  Budget? _original;
  String? _error;
  bool _loaded = false;
  bool _saving = false;
  int _errorCount = 0;
  bool _announce = false;

  bool get _isEditing => widget.budgetId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _load();
    } else {
      _loaded = true;
    }
  }

  Future<void> _load() async {
    final b = await ref
        .read(budgetRepositoryProvider)
        .getById(widget.budgetId!);
    if (!mounted) return;
    if (b == null) {
      context.pop();
      return;
    }
    final limit = b.limitFor(ref.read(todayProvider)());
    setState(() {
      _original = b;
      _categoryId = b.categoryId;
      _amount.text = limit == null
          ? ''
          : MoneyInputFormatter.format(limit.minorUnits);
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _handle(BudgetCommandResult result) {
    if (!mounted) return;
    setState(() => _saving = false);
    switch (result) {
      case BudgetDone():
        if (_announce) announceSaved(context, ref);
        context.pop();
      case BudgetNotFound():
        context.pop();
      case BudgetRejected(:final violation):
        setState(() {
          _error = BudgetLabels.violation(violation);
          _errorCount++;
        });
    }
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!validateAndReveal(_formKey.currentState!)) {
      setState(() => _errorCount++);
      return;
    }
    _announce = true;
    setState(() => _saving = true);
    final service = ref.read(budgetsServiceProvider);
    final amount = Money.clp(MoneyInput.parseClp(_amount.text)!);
    _handle(
      _isEditing
          ? await service.changeLimit(
              budgetId: widget.budgetId!,
              monthlyLimit: amount,
            )
          : await service.create(
              categoryId: _categoryId!,
              monthlyLimit: amount,
            ),
    );
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('¿Eliminar este presupuesto?'),
        content: const Text('Tus gastos no cambian.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            key: const Key('confirm-delete-budget'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      _handle(await ref.read(budgetsServiceProvider).delete(widget.budgetId!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesStreamProvider).value ?? const [];
    final budgets = ref.watch(budgetsStreamProvider).value ?? const [];
    final taken = {for (final b in budgets) b.categoryId};
    final categoryName = {for (final c in categories) c.id: c.name};
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar presupuesto' : 'Nuevo presupuesto'),
      ),
      body: Column(
        children: [
          EcoFormHeader(
            situation: _isEditing
                ? CompanionSituation.edit
                : CompanionSituation.budgetNew,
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
                          if (_isEditing)
                            InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Categoría',
                              ),
                              child: Text(
                                categoryName[_original?.categoryId] ?? '',
                              ),
                            )
                          else
                            ChoiceChipsField<String>(
                              key: const Key('field-category'),
                              label: 'Categoría',
                              chipKeyPrefix: 'category',
                              value: _categoryId,
                              maxVisible: 6,
                              options: [
                                for (final c in byUsage(
                                  categories,
                                  ref.watch(categoryUsageProvider),
                                ))
                                  if (c.kind == CategoryKind.expense &&
                                      !c.archived &&
                                      (!taken.contains(c.id) ||
                                          c.id == _categoryId))
                                    ChipOption(c.id, c.name),
                              ],
                              validator: (v) => v == null
                                  ? BudgetLabels.violation(
                                      BudgetRuleViolation.invalidCategory,
                                    )
                                  : null,
                              onChanged: (id) =>
                                  setState(() => _categoryId = id),
                            ),
                          const SizedBox(height: 16),
                          TextFormField(
                            key: const Key('field-limit'),
                            controller: _amount,
                            decoration: InputDecoration(
                              labelText: 'Límite mensual',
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
                                  ? BudgetLabels.violation(
                                      BudgetRuleViolation.nonPositiveAmount,
                                    )
                                  : null;
                            },
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _isEditing
                                ? 'El nuevo límite rige desde este mes. Los meses '
                                      'anteriores conservan el suyo.'
                                : 'Se repite todos los meses.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          if (_isEditing) ...[
                            const SizedBox(height: 12),
                            OutlinedButton(
                              key: const Key('delete-budget'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Theme.of(context)
                                    .colorScheme
                                    .error,
                                side: BorderSide(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                              onPressed: _saving ? null : _delete,
                              child: const Text('Eliminar presupuesto'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
          ),
          StickySaveBar(
            buttonKey: const Key('save-budget'),
            onPressed: _saving ? null : _submit,
          ),
        ],
      ),
    );
  }
}
