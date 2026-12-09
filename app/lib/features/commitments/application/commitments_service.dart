import 'package:finance_core/finance_core.dart';

sealed class CommitmentCommandResult {
  const CommitmentCommandResult();
}

final class CommitmentDone extends CommitmentCommandResult {
  const CommitmentDone();
}

final class CommitmentRejected extends CommitmentCommandResult {
  const CommitmentRejected(this.violation);
  final CommitmentRuleViolation violation;
}

/// El pago no cumple las reglas de movimientos (monto, fecha, cuenta...).
final class PaymentRejected extends CommitmentCommandResult {
  const PaymentRejected(this.violation);
  final MovementRuleViolation violation;
}

final class CommitmentNotFound extends CommitmentCommandResult {
  const CommitmentNotFound();
}

/// Casos de uso de compromisos e ingresos esperados (US-12 a US-16).
class CommitmentsService {
  CommitmentsService(
    this._commitments,
    this._movements,
    this._accounts,
    this._categories, {
    required this._newId,
    required this._today,
  });

  final CommitmentRepository _commitments;
  final MovementRepository _movements;
  final AccountRepository _accounts;
  final CategoryRepository _categories;
  final String Function() _newId;
  final LocalDate Function() _today;

  Future<Category?> _category(String id) async =>
      (await _categories.getAll()).where((c) => c.id == id).firstOrNull;

  Future<CommitmentRuleViolation?> _validate({
    required CommitmentKind kind,
    required String name,
    required Money amount,
    required String categoryId,
    required Schedule schedule,
    required String? accountId,
  }) async => CommitmentRules.validate(
    kind: kind,
    name: name,
    amount: amount,
    category: await _category(categoryId),
    schedule: schedule,
    account: accountId == null ? null : await _accounts.getById(accountId),
    accountGiven: accountId != null,
  );

  Future<CommitmentCommandResult> create({
    required CommitmentKind kind,
    required String name,
    required Money amount,
    required String categoryId,
    required Schedule schedule,
    String? accountId,
  }) async {
    final violation = await _validate(
      kind: kind,
      name: name,
      amount: amount,
      categoryId: categoryId,
      schedule: schedule,
      accountId: accountId,
    );
    if (violation != null) return CommitmentRejected(violation);
    await _commitments.save(
      Commitment(
        id: _newId(),
        kind: kind,
        name: CommitmentRules.normalizeName(name),
        categoryId: categoryId,
        estimatedAmount: amount,
        schedule: schedule,
        activeFrom: schedule.firstDue,
        accountId: accountId,
      ),
    );
    return const CommitmentDone();
  }

  Future<CommitmentCommandResult> update({
    required String id,
    required String name,
    required Money amount,
    required String categoryId,
    required Schedule schedule,
    String? accountId,
  }) async {
    final current = await _commitments.getById(id);
    if (current == null) return const CommitmentNotFound();
    final violation = await _validate(
      kind: current.kind,
      name: name,
      amount: amount,
      categoryId: categoryId,
      schedule: schedule,
      accountId: accountId,
    );
    if (violation != null) return CommitmentRejected(violation);
    final scheduleMoved = schedule.firstDue != current.schedule.firstDue;
    await _commitments.save(
      current.copyWith(
        name: CommitmentRules.normalizeName(name),
        estimatedAmount: amount,
        categoryId: categoryId,
        schedule: schedule,
        activeFrom: scheduleMoved ? schedule.firstDue : null,
        accountId: accountId,
        clearAccount: accountId == null,
      ),
    );
    return const CommitmentDone();
  }

  Future<CommitmentCommandResult> _setStatus(
    String id,
    CommitmentStatus status,
  ) async {
    final current = await _commitments.getById(id);
    if (current == null) return const CommitmentNotFound();
    await _commitments.save(
      current.copyWith(
        status: status,
        // Al reanudar, lo que venció durante la pausa no queda atrasado.
        activeFrom: status == CommitmentStatus.active && !current.isActive
            ? _today()
            : null,
      ),
    );
    return const CommitmentDone();
  }

  Future<CommitmentCommandResult> pause(String id) =>
      _setStatus(id, CommitmentStatus.paused);

  Future<CommitmentCommandResult> resume(String id) =>
      _setStatus(id, CommitmentStatus.active);

  Future<CommitmentCommandResult> end(String id) =>
      _setStatus(id, CommitmentStatus.ended);

  /// Comprueba que [dueDate] es un vencimiento real y sin resolver.
  Future<(Commitment?, CommitmentCommandResult?)> _open(
    String commitmentId,
    LocalDate dueDate,
  ) async {
    final c = await _commitments.getById(commitmentId);
    if (c == null || !c.isActive) return (null, const CommitmentNotFound());
    final isDue =
        c.schedule.dueDatesBetween(dueDate, dueDate).isNotEmpty &&
        !dueDate.isBefore(c.activeFrom);
    if (!isDue) return (null, const CommitmentNotFound());
    final resolved = (await _commitments.getResolutions()).any(
      (r) => r.commitmentId == commitmentId && r.dueDate == dueDate,
    );
    if (resolved) {
      return (
        null,
        const CommitmentRejected(CommitmentRuleViolation.alreadyResolved),
      );
    }
    return (c, null);
  }

  /// Confirma el pago creando el movimiento (CA16.1).
  Future<CommitmentCommandResult> confirm({
    required String commitmentId,
    required LocalDate dueDate,
    required Money amount,
    required LocalDate date,
    required String accountId,
    required String categoryId,
    String? description,
  }) async {
    final (c, error) = await _open(commitmentId, dueDate);
    if (c == null) return error!;
    final kind = c.kind == CommitmentKind.income
        ? MovementKind.income
        : MovementKind.expense;
    final violation = MovementRules.validateIncomeOrExpense(
      kind: kind,
      amount: amount,
      date: date,
      today: _today(),
      account: await _accounts.getById(accountId),
      category: await _category(categoryId),
      description: description,
    );
    if (violation != null) return PaymentRejected(violation);
    final movementId = _newId();
    await _commitments.confirmWithNewMovement(
      Resolution(
        id: _newId(),
        commitmentId: c.id,
        dueDate: dueDate,
        status: ResolutionStatus.paid,
        movementId: movementId,
      ),
      Movement(
        id: movementId,
        kind: kind,
        amount: amount,
        date: date,
        accountId: accountId,
        categoryId: categoryId,
        description: MovementRules.normalizeDescription(description) ?? c.name,
        origin: MovementOrigin.recurrence,
      ),
    );
    return const CommitmentDone();
  }

  /// Enlaza un movimiento existente sin crear otro (CA16.2, CA16.3).
  Future<CommitmentCommandResult> associate({
    required String commitmentId,
    required LocalDate dueDate,
    required String movementId,
  }) async {
    final (c, error) = await _open(commitmentId, dueDate);
    if (c == null) return error!;
    final movement = await _movements.getById(movementId);
    final kind = c.kind == CommitmentKind.income
        ? MovementKind.income
        : MovementKind.expense;
    if (movement == null || movement.kind != kind || !movement.isConfirmed) {
      return const CommitmentRejected(
        CommitmentRuleViolation.movementNotEligible,
      );
    }
    final linked = (await _commitments.getResolutions()).any(
      (r) => r.movementId == movementId,
    );
    if (linked) {
      return const CommitmentRejected(
        CommitmentRuleViolation.movementAlreadyLinked,
      );
    }
    await _commitments.saveResolution(
      Resolution(
        id: _newId(),
        commitmentId: c.id,
        dueDate: dueDate,
        status: ResolutionStatus.paid,
        movementId: movementId,
      ),
    );
    return const CommitmentDone();
  }

  /// Marca el vencimiento como omitido (sin pago).
  Future<CommitmentCommandResult> skip({
    required String commitmentId,
    required LocalDate dueDate,
  }) async {
    final (c, error) = await _open(commitmentId, dueDate);
    if (c == null) return error!;
    await _commitments.saveResolution(
      Resolution(
        id: _newId(),
        commitmentId: c.id,
        dueDate: dueDate,
        status: ResolutionStatus.skipped,
      ),
    );
    return const CommitmentDone();
  }
}
