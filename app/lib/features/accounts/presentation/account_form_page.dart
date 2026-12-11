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
import '../application/accounts_providers.dart';
import '../application/accounts_service.dart';
import 'account_labels.dart';
import '../../companions/application/dialogue_catalog.dart';
import '../../companions/presentation/eco_form_header.dart';

/// Formulario para crear (US-03) o editar (US-04) una cuenta.
///
/// Al crear no se muestra el estado: toda cuenta nueva queda activa. Activar
/// y desactivar solo está disponible al editar.
class AccountFormPage extends ConsumerStatefulWidget {
  const AccountFormPage({super.key, this.accountId});

  /// `null` para crear.
  final String? accountId;

  bool get isEditing => accountId != null;

  @override
  ConsumerState<AccountFormPage> createState() => _AccountFormPageState();
}

class _AccountFormPageState extends ConsumerState<AccountFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _balance = TextEditingController();
  AccountType _type = AccountType.checking;
  AccountStatus _status = AccountStatus.active;
  String? _nameError;
  bool _loaded = false;
  bool _saving = false;
  int _errorCount = 0;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      _load();
    } else {
      _loaded = true;
    }
  }

  Future<void> _load() async {
    final account = await ref
        .read(accountRepositoryProvider)
        .getById(widget.accountId!);
    if (!mounted) return;
    if (account == null) {
      context.pop();
      return;
    }
    setState(() {
      _name.text = account.name;
      _balance.text = MoneyInputFormatter.format(
        account.initialBalance.minorUnits,
      );
      _type = account.type;
      _status = account.status;
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _balance.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _nameError = null);
    if (!validateAndReveal(_formKey.currentState!)) {
      setState(() => _errorCount++);
      return;
    }
    setState(() => _saving = true);
    final service = ref.read(accountsServiceProvider);
    final balance = Money.clp(_parseBalance(_balance.text)!);
    final result = widget.isEditing
        ? await service.update(
            id: widget.accountId!,
            name: _name.text,
            type: _type,
            initialBalance: balance,
            status: _status,
          )
        : await service.create(
            name: _name.text,
            type: _type,
            initialBalance: balance,
          );
    if (!mounted) return;
    setState(() => _saving = false);
    switch (result) {
      case AccountSaved():
        announceSaved(context, ref);
        context.pop();
      case AccountRejected(:final violation):
        setState(() {
          _nameError = AccountLabels.violation(violation);
          _errorCount++;
        });
      case AccountNotFound():
        context.pop();
    }
  }

  /// Vacío vale 0: el campo parte sin el «0» que había que borrar.
  static int? _parseBalance(String text) =>
      text.trim().isEmpty ? 0 : MoneyInput.parseClp(text);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Editar cuenta' : 'Nueva cuenta'),
      ),
      body: Column(
        children: [
          EcoFormHeader(
            situation: widget.isEditing
                ? CompanionSituation.edit
                : CompanionSituation.accountNew,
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
                          TextFormField(
                            key: const Key('field-name'),
                            controller: _name,
                            decoration: InputDecoration(
                              labelText: 'Nombre',
                              errorText: _nameError,
                            ),
                            maxLength: AccountRules.maxNameLength,
                            textCapitalization: TextCapitalization.sentences,
                            validator: (value) =>
                                AccountRules.normalizeName(value ?? '').isEmpty
                                ? AccountLabels.violation(
                                    AccountRuleViolation.emptyName,
                                  )
                                : null,
                          ),
                          const SizedBox(height: 8),
                          ChoiceChipsField<AccountType>(
                            key: const Key('field-type'),
                            label: 'Tipo de cuenta',
                            chipKeyPrefix: 'type',
                            idOf: (type) => type.name,
                            value: _type,
                            options: [
                              for (final type in AccountType.values)
                                ChipOption(type, AccountLabels.type(type)),
                            ],
                            onChanged: (type) => setState(() => _type = type),
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<Currency>(
                            key: const Key('field-currency'),
                            initialValue: Currency.clp,
                            decoration: const InputDecoration(
                              labelText: 'Moneda',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: Currency.clp,
                                child: Text('CLP · Peso chileno'),
                              ),
                            ],
                            onChanged: null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            key: const Key('field-balance'),
                            controller: _balance,
                            decoration: InputDecoration(
                              labelText: 'Saldo inicial',
                              prefixText: r'$ ',
                              hintText: '0',
                              suffixIcon: FieldHelpButton(
                                key: const Key('help-balance'),
                                text: DialogueCatalog.help(
                                  FieldHelpTopic.openingBalance,
                                ),
                              ),
                              helperText: 'Puede ser positivo, cero o negativo. Vacío es 0.',
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                              signed: true,
                            ),
                            inputFormatters: [
                              MoneyInputFormatter(allowNegative: true),
                            ],
                            validator: (value) =>
                                _parseBalance(value ?? '') == null
                                ? AccountLabels.invalidAmount
                                : null,
                          ),
                          if (widget.isEditing) ...[
                            const SizedBox(height: 16),
                            SwitchListTile(
                              key: const Key('field-active'),
                              title: const Text('Cuenta activa'),
                              subtitle: const Text(
                                'Las cuentas desactivadas conservan sus datos y no '
                                'suman al total.',
                              ),
                              value: _status == AccountStatus.active,
                              onChanged: (active) => setState(
                                () => _status = active
                                    ? AccountStatus.active
                                    : AccountStatus.inactive,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
          ),
          StickySaveBar(
            buttonKey: const Key('save-account'),
            onPressed: _saving ? null : _submit,
          ),
        ],
      ),
    );
  }
}
