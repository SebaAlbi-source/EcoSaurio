import 'package:finance_core/finance_core.dart';

/// Resultado de una operación sobre cuentas.
sealed class AccountCommandResult {
  const AccountCommandResult();
}

final class AccountSaved extends AccountCommandResult {
  const AccountSaved(this.account);
  final Account account;
}

final class AccountRejected extends AccountCommandResult {
  const AccountRejected(this.violation);
  final AccountRuleViolation violation;
}

final class AccountNotFound extends AccountCommandResult {
  const AccountNotFound();
}

/// Casos de uso de cuentas. Aplica las reglas de `finance_core` y guarda.
class AccountsService {
  AccountsService(this._repository, {required this._newId});

  final AccountRepository _repository;
  final String Function() _newId;

  /// Crea una cuenta. Toda cuenta nueva queda **activa**; no se acepta otro
  /// estado (PLAN Sprint 1, CA3.1).
  Future<AccountCommandResult> create({
    required String name,
    required AccountType type,
    required Money initialBalance,
  }) async {
    final others = await _repository.getAll();
    final violation = AccountRules.validateName(name, others: others);
    if (violation != null) return AccountRejected(violation);
    final account = Account(
      id: _newId(),
      name: AccountRules.normalizeName(name),
      type: type,
      initialBalance: initialBalance,
      status: AccountStatus.active,
    );
    await _repository.save(account);
    return AccountSaved(account);
  }

  /// Edita nombre, tipo, saldo inicial y estado de una cuenta existente.
  Future<AccountCommandResult> update({
    required String id,
    required String name,
    required AccountType type,
    required Money initialBalance,
    required AccountStatus status,
  }) async {
    final current = await _repository.getById(id);
    if (current == null) return const AccountNotFound();
    final updated = current.copyWith(
      name: AccountRules.normalizeName(name),
      type: type,
      initialBalance: initialBalance,
      status: status,
    );
    final others = (await _repository.getAll()).where((a) => a.id != id);
    final violation = AccountRules.validateUpdate(updated, others: others);
    if (violation != null) return AccountRejected(violation);
    await _repository.save(updated);
    return AccountSaved(updated);
  }
}
