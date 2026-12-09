import 'package:finance_core/finance_core.dart';

/// Resultado de una operación sobre movimientos o transferencias.
sealed class MovementCommandResult {
  const MovementCommandResult();
}

final class MovementSaved extends MovementCommandResult {
  const MovementSaved();
}

final class MovementRejected extends MovementCommandResult {
  const MovementRejected(this.violation);
  final MovementRuleViolation violation;
}

final class MovementNotFound extends MovementCommandResult {
  const MovementNotFound();
}

/// Casos de uso de ingresos, gastos y transferencias. Valida con
/// `finance_core` y guarda; no calcula dinero.
class MovementsService {
  MovementsService(
    this._movements,
    this._accounts,
    this._categories, {
    required this._newId,
    required this._today,
  });

  final MovementRepository _movements;
  final AccountRepository _accounts;
  final CategoryRepository _categories;
  final String Function() _newId;
  final LocalDate Function() _today;

  Future<Category?> _category(String? id) async {
    if (id == null) return null;
    for (final c in await _categories.getAll()) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// Registra un ingreso o un gasto confirmado, de origen manual.
  Future<MovementCommandResult> create({
    required MovementKind kind,
    required Money amount,
    required LocalDate date,
    required String accountId,
    required String categoryId,
    String? description,
  }) async {
    final violation = MovementRules.validateIncomeOrExpense(
      kind: kind,
      amount: amount,
      date: date,
      today: _today(),
      account: await _accounts.getById(accountId),
      category: await _category(categoryId),
      description: description,
    );
    if (violation != null) return MovementRejected(violation);
    await _movements.save(
      Movement(
        id: _newId(),
        kind: kind,
        amount: amount,
        date: date,
        accountId: accountId,
        categoryId: categoryId,
        description: MovementRules.normalizeDescription(description),
      ),
    );
    return const MovementSaved();
  }

  /// Edita un ingreso o gasto. La cuenta original y la nueva deben estar
  /// activas (D2).
  Future<MovementCommandResult> update({
    required String id,
    required Money amount,
    required LocalDate date,
    required String accountId,
    required String categoryId,
    String? description,
  }) async {
    final current = await _movements.getById(id);
    if (current == null || current.kind.isTransfer) {
      return const MovementNotFound();
    }
    final original = await _accounts.getById(current.accountId);
    if (original == null || !original.isActive) {
      return const MovementRejected(MovementRuleViolation.inactiveAccount);
    }
    final violation = MovementRules.validateIncomeOrExpense(
      kind: current.kind,
      amount: amount,
      date: date,
      today: _today(),
      account: await _accounts.getById(accountId),
      category: await _category(categoryId),
      description: description,
      previousCategoryId: current.categoryId,
    );
    if (violation != null) return MovementRejected(violation);
    final text = MovementRules.normalizeDescription(description);
    await _movements.save(
      current.copyWith(
        amount: amount,
        date: date,
        accountId: accountId,
        categoryId: categoryId,
        description: text,
        clearDescription: text == null,
      ),
    );
    return const MovementSaved();
  }

  /// Elimina (lógicamente) un ingreso o gasto.
  Future<MovementCommandResult> delete(String id) async {
    final current = await _movements.getById(id);
    if (current == null || current.kind.isTransfer) {
      return const MovementNotFound();
    }
    final account = await _accounts.getById(current.accountId);
    if (account == null || !account.isActive) {
      return const MovementRejected(MovementRuleViolation.inactiveAccount);
    }
    await _movements.delete(id);
    return const MovementSaved();
  }

  /// Transfiere entre dos cuentas propias activas. Ambos lados se guardan
  /// juntos o ninguno.
  Future<MovementCommandResult> createTransfer({
    required String fromAccountId,
    required String toAccountId,
    required Money amount,
    required LocalDate date,
    String? description,
  }) async {
    final violation = MovementRules.validateTransfer(
      amount: amount,
      date: date,
      today: _today(),
      from: await _accounts.getById(fromAccountId),
      to: await _accounts.getById(toAccountId),
      description: description,
    );
    if (violation != null) return MovementRejected(violation);
    await _movements.saveTransfer(
      Transfer.create(
        id: _newId(),
        outId: _newId(),
        inId: _newId(),
        fromAccountId: fromAccountId,
        toAccountId: toAccountId,
        amount: amount,
        date: date,
        description: MovementRules.normalizeDescription(description),
      ),
    );
    return const MovementSaved();
  }

  /// Edita ambos lados de una transferencia a la vez (CA10.3).
  Future<MovementCommandResult> updateTransfer({
    required String transferId,
    required String fromAccountId,
    required String toAccountId,
    required Money amount,
    required LocalDate date,
    String? description,
  }) async {
    final current = await _movements.getTransfer(transferId);
    if (current == null) return const MovementNotFound();
    for (final id in [current.fromAccountId, current.toAccountId]) {
      final account = await _accounts.getById(id);
      if (account == null || !account.isActive) {
        return const MovementRejected(MovementRuleViolation.inactiveAccount);
      }
    }
    final violation = MovementRules.validateTransfer(
      amount: amount,
      date: date,
      today: _today(),
      from: await _accounts.getById(fromAccountId),
      to: await _accounts.getById(toAccountId),
      description: description,
    );
    if (violation != null) return MovementRejected(violation);
    await _movements.saveTransfer(
      Transfer.create(
        id: transferId,
        outId: current.out.id,
        inId: current.into.id,
        fromAccountId: fromAccountId,
        toAccountId: toAccountId,
        amount: amount,
        date: date,
        description: MovementRules.normalizeDescription(description),
      ),
    );
    return const MovementSaved();
  }

  /// Elimina (lógicamente) ambos lados de una transferencia.
  Future<MovementCommandResult> deleteTransfer(String transferId) async {
    final current = await _movements.getTransfer(transferId);
    if (current == null) return const MovementNotFound();
    for (final id in [current.fromAccountId, current.toAccountId]) {
      final account = await _accounts.getById(id);
      if (account == null || !account.isActive) {
        return const MovementRejected(MovementRuleViolation.inactiveAccount);
      }
    }
    await _movements.deleteTransfer(transferId);
    return const MovementSaved();
  }
}
