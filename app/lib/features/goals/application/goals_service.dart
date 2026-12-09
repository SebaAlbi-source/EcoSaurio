import 'package:finance_core/finance_core.dart';

sealed class GoalCommandResult {
  const GoalCommandResult();
}

final class GoalDone extends GoalCommandResult {
  const GoalDone();
}

final class GoalRejected extends GoalCommandResult {
  const GoalRejected(this.violation);
  final GoalRuleViolation violation;
}

final class GoalNotFound extends GoalCommandResult {
  const GoalNotFound();
}

/// Casos de uso de metas de ahorro (US-21).
class GoalsService {
  GoalsService(
    this._goals,
    this._accounts, {
    required this._newId,
    required this._today,
  });

  final GoalRepository _goals;
  final AccountRepository _accounts;
  final String Function() _newId;
  final LocalDate Function() _today;

  Future<GoalRuleViolation?> _validate({
    required String name,
    required Money target,
    required LocalDate? targetDate,
    required String? accountId,
    LocalDate? keepDate,
  }) async => GoalRules.validateGoal(
    name: name,
    targetAmount: target,
    // Al editar, una fecha ya pasada que no se cambia se acepta.
    targetDate: targetDate == keepDate ? null : targetDate,
    today: _today(),
    account: accountId == null ? null : await _accounts.getById(accountId),
    accountGiven: accountId != null,
  );

  Future<GoalCommandResult> create({
    required String name,
    required Money target,
    LocalDate? targetDate,
    String? accountId,
  }) async {
    final violation = await _validate(
      name: name,
      target: target,
      targetDate: targetDate,
      accountId: accountId,
    );
    if (violation != null) return GoalRejected(violation);
    await _goals.save(
      Goal(
        id: _newId(),
        name: GoalRules.normalizeName(name),
        targetAmount: target,
        status: GoalStatus.active,
        targetDate: targetDate,
        accountId: accountId,
      ),
    );
    return const GoalDone();
  }

  Future<GoalCommandResult> update({
    required String id,
    required String name,
    required Money target,
    LocalDate? targetDate,
    String? accountId,
  }) async {
    final current = await _goals.getById(id);
    if (current == null) return const GoalNotFound();
    final violation = await _validate(
      name: name,
      target: target,
      targetDate: targetDate,
      accountId: accountId == current.accountId ? null : accountId,
      keepDate: current.targetDate,
    );
    if (violation != null) return GoalRejected(violation);
    await _goals.save(
      current.copyWith(
        name: GoalRules.normalizeName(name),
        targetAmount: target,
        targetDate: targetDate,
        clearTargetDate: targetDate == null,
        accountId: accountId,
        clearAccount: accountId == null,
      ),
    );
    return const GoalDone();
  }

  Future<GoalCommandResult> _setStatus(String id, GoalStatus status) async {
    final current = await _goals.getById(id);
    if (current == null) return const GoalNotFound();
    await _goals.save(current.copyWith(status: status));
    return const GoalDone();
  }

  Future<GoalCommandResult> complete(String id) =>
      _setStatus(id, GoalStatus.completed);

  Future<GoalCommandResult> reopen(String id) =>
      _setStatus(id, GoalStatus.active);

  Future<GoalCommandResult> delete(String id) async {
    if (await _goals.getById(id) == null) return const GoalNotFound();
    await _goals.delete(id);
    return const GoalDone();
  }

  /// Aporta [amount] (> 0). Con [fromAccountId], mueve el dinero a la cuenta
  /// de la meta con una transferencia propia (D4).
  Future<GoalCommandResult> contribute({
    required String goalId,
    required Money amount,
    required LocalDate date,
    String? note,
    String? fromAccountId,
  }) => _record(
    goalId: goalId,
    amount: amount,
    date: date,
    note: note,
    fromAccountId: fromAccountId,
  );

  /// Retira [amount] (> 0) de lo ahorrado. No mueve dinero.
  Future<GoalCommandResult> withdraw({
    required String goalId,
    required Money amount,
    required LocalDate date,
    String? note,
  }) => _record(goalId: goalId, amount: -amount, date: date, note: note);

  Future<GoalCommandResult> _record({
    required String goalId,
    required Money amount,
    required LocalDate date,
    String? note,
    String? fromAccountId,
  }) async {
    final goal = await _goals.getById(goalId);
    if (goal == null) return const GoalNotFound();
    final saved = GoalProgress.savedOf(goal, await _goals.getContributions());
    final goalAccount = goal.accountId == null
        ? null
        : await _accounts.getById(goal.accountId!);
    final from = fromAccountId == null
        ? null
        : await _accounts.getById(fromAccountId);
    final move = fromAccountId != null;
    final violation = GoalRules.validateContribution(
      goal: goal,
      saved: saved,
      amount: amount,
      date: date,
      today: _today(),
      goalAccount: goalAccount,
      fromAccount: from,
      moveMoney: move,
    );
    if (violation != null) return GoalRejected(violation);
    final text = note?.trim();
    final transfer = move
        ? Transfer.create(
            id: _newId(),
            outId: _newId(),
            inId: _newId(),
            fromAccountId: from!.id,
            toAccountId: goalAccount!.id,
            amount: amount,
            date: date,
            description: 'Meta: ${goal.name}',
          )
        : null;
    await _goals.addContribution(
      GoalContribution(
        id: _newId(),
        goalId: goalId,
        amount: amount,
        date: date,
        note: text == null || text.isEmpty ? null : text,
        transferId: transfer?.id,
      ),
      transfer,
    );
    return const GoalDone();
  }

  Future<GoalCommandResult> deleteContribution(String id) async {
    await _goals.deleteContribution(id);
    return const GoalDone();
  }
}
