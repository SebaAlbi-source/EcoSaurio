import 'package:finance_core/finance_core.dart';
import 'package:test/test.dart';

LocalDate d(String iso) => LocalDate.parse(iso);

Movement expense(
  String id,
  int amount,
  String day, {
  String category = 'base-ex-food',
  MovementStatus status = MovementStatus.confirmed,
}) => Movement(
  id: id,
  kind: MovementKind.expense,
  amount: Money.clp(amount),
  date: d(day),
  accountId: 'A',
  categoryId: category,
  status: status,
);

Budget food({List<(String, int)> limits = const [('2026-11-01', 200000)]}) =>
    Budget(
      id: 'b1',
      categoryId: 'base-ex-food',
      limits: [
        for (final (i, (from, amount)) in limits.indexed)
          BudgetLimit(id: 'l$i', fromMonth: d(from), amount: Money.clp(amount)),
      ],
    );

void main() {
  final today = d('2026-12-09');

  List<BudgetStatus> report(
    List<Budget> budgets,
    List<Movement> movements, {
    List<Commitment> commitments = const [],
    String month = '2026-12-01',
  }) => BudgetReport.of(
    budgets: budgets,
    movements: movements,
    commitments: commitments,
    resolutions: const [],
    anyDay: d(month),
    today: today,
    currency: Currency.clp,
  );

  test(
    'CA20.1: \$200.000 con \$150.000 confirmados: 75 %, quedan \$50.000',
    () {
      final s = report(
        [food()],
        [expense('a', 100000, '2026-12-02'), expense('b', 50000, '2026-12-31')],
      ).single;
      expect(s.spent, const Money.clp(150000));
      expect(s.remaining, const Money.clp(50000));
      expect(s.percentUsed, 75);
      expect(s.state, BudgetState.normal);
    },
  );

  test('CA20.2: excedido muestra lo que se pasó', () {
    final s = report([food()], [expense('a', 230000, '2026-12-02')]).single;
    expect(s.percentUsed, 115);
    expect(s.remaining, const Money.clp(-30000));
    expect(s.state, BudgetState.exceeded);
  });

  test('D3: cerca desde el 80 %; justo en el límite no está excedido', () {
    BudgetState state(int spent) =>
        report([food()], [expense('a', spent, '2026-12-02')]).single.state;
    expect(state(159999), BudgetState.normal);
    expect(state(160000), BudgetState.near);
    expect(state(200000), BudgetState.near);
    expect(state(200001), BudgetState.exceeded);
  });

  test('CA20.3: un cambio de límite rige desde su mes', () {
    final b = food(limits: [('2026-11-01', 200000), ('2026-12-01', 250000)]);
    expect(b.limitFor(d('2026-11-30')), const Money.clp(200000));
    expect(b.limitFor(d('2026-12-15')), const Money.clp(250000));
    expect(b.limitFor(d('2027-03-01')), const Money.clp(250000));
    expect(b.limitFor(d('2026-10-31')), isNull);
    expect(report([b], const [], month: '2026-10-01'), isEmpty);
  });

  test('CA20.4: compromisos pendientes aparte, sin sumar al consumo', () {
    final s = report(
      [food()],
      [expense('a', 50000, '2026-12-02')],
      commitments: [
        Commitment(
          id: 'super',
          kind: CommitmentKind.expense,
          name: 'Supermercado',
          categoryId: 'base-ex-food',
          estimatedAmount: const Money.clp(80000),
          schedule: Schedule(d('2026-12-20'), Frequency.monthly),
          activeFrom: d('2026-12-01'),
          status: CommitmentStatus.active,
        ),
      ],
    ).single;
    expect(s.spent, const Money.clp(50000));
    expect(s.pendingCommitments, const Money.clp(80000));
  });

  test('CA20.5: no cuentan otras categorías, otros meses ni candidatos', () {
    final transfer = Transfer.create(
      id: 't',
      outId: 'o',
      inId: 'i',
      fromAccountId: 'A',
      toAccountId: 'B',
      amount: const Money.clp(70000),
      date: d('2026-12-03'),
    );
    final s = report(
      [food()],
      [
        expense('a', 10000, '2026-12-02'),
        expense('b', 99000, '2026-12-02', category: 'base-ex-transport'),
        expense('c', 99000, '2026-11-30'),
        expense('d', 99000, '2026-12-05', status: MovementStatus.candidate),
        transfer.out,
        transfer.into,
      ],
    ).single;
    expect(s.spent, const Money.clp(10000));
  });

  test('ordena del más usado al menos usado', () {
    final transport = Budget(
      id: 'b2',
      categoryId: 'base-ex-transport',
      limits: [
        BudgetLimit(
          id: 'x',
          fromMonth: d('2026-12-01'),
          amount: const Money.clp(10000),
        ),
      ],
    );
    final list = report(
      [food(), transport],
      [expense('a', 9000, '2026-12-02', category: 'base-ex-transport')],
    );
    expect(list.map((s) => s.budget.id), ['b2', 'b1']);
  });

  group('Reglas', () {
    const foodCategory = Category(
      id: 'base-ex-food',
      name: 'Alimentación',
      kind: CategoryKind.expense,
      isBase: true,
    );
    BudgetRuleViolation? check({
      Category? category = foodCategory,
      int amount = 1000,
      List<Budget> existing = const [],
      String? editingId,
    }) => BudgetRules.validate(
      category: category,
      amount: Money.clp(amount),
      existing: existing,
      editingId: editingId,
    );

    test('válido', () => expect(check(), isNull));
    test('monto > 0', () {
      expect(check(amount: 0), BudgetRuleViolation.nonPositiveAmount);
    });
    test('categoría de gasto activa', () {
      expect(check(category: null), BudgetRuleViolation.invalidCategory);
      expect(
        check(
          category: const Category(
            id: 'base-in-salary',
            name: 'Sueldo',
            kind: CategoryKind.income,
          ),
        ),
        BudgetRuleViolation.invalidCategory,
      );
      expect(
        check(
          category: const Category(
            id: 'x',
            name: 'Vieja',
            kind: CategoryKind.expense,
            archived: true,
          ),
        ),
        BudgetRuleViolation.invalidCategory,
      );
    });
    test('un presupuesto por categoría', () {
      expect(check(existing: [food()]), BudgetRuleViolation.duplicateCategory);
      expect(check(existing: [food()], editingId: 'b1'), isNull);
    });
  });
}
