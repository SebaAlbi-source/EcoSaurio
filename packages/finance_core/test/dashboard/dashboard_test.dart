import 'package:finance_core/finance_core.dart';
import 'package:test/test.dart';

LocalDate d(String iso) => LocalDate.parse(iso);

Account account(
  String id,
  int balance, {
  AccountStatus status = AccountStatus.active,
}) => Account(
  id: id,
  name: id,
  type: AccountType.checking,
  initialBalance: Money.clp(balance),
  status: status,
);

Movement movement(
  String id,
  MovementKind kind,
  int amount,
  String day, {
  String accountId = 'A',
  String? category,
  MovementStatus status = MovementStatus.confirmed,
}) => Movement(
  id: id,
  kind: kind,
  amount: Money.clp(amount),
  date: d(day),
  accountId: accountId,
  categoryId:
      category ??
      (kind == MovementKind.income ? 'base-in-salary' : 'base-ex-food'),
  status: status,
);

Commitment commitment(
  String id,
  String firstDue,
  int amount, {
  CommitmentKind kind = CommitmentKind.expense,
  CommitmentStatus status = CommitmentStatus.active,
  String? accountId,
}) => Commitment(
  id: id,
  kind: kind,
  name: id,
  categoryId: kind == CommitmentKind.income
      ? 'base-in-salary'
      : 'base-ex-housing',
  estimatedAmount: Money.clp(amount),
  schedule: Schedule(d(firstDue), Frequency.monthly),
  activeFrom: d('2026-11-01'),
  status: status,
  accountId: accountId,
);

Resolution paid(String commitmentId, String due, String movementId) =>
    Resolution(
      id: 'r-$commitmentId-$due',
      commitmentId: commitmentId,
      dueDate: d(due),
      status: ResolutionStatus.paid,
      movementId: movementId,
    );

void main() {
  final today = d('2026-12-09');

  AvailableMoney estimate({
    List<Account>? accounts,
    List<Movement> movements = const [],
    List<Commitment> commitments = const [],
    List<Resolution> resolutions = const [],
  }) => AvailableMoney.estimate(
    accounts: accounts ?? [account('A', 500000)],
    movements: movements,
    commitments: commitments,
    resolutions: resolutions,
    today: today,
    currency: Currency.clp,
  );

  final salary = commitment(
    'sueldo',
    '2026-11-30',
    900000,
    kind: CommitmentKind.income,
  );
  final rent = commitment('arriendo', '2026-12-05', 300000);

  group('Dinero disponible (RN-005)', () {
    test('CA18.1: saldo + sueldo por llegar − arriendo atrasado', () {
      final a = estimate(commitments: [salary, rent]);
      expect(a.balance, const Money.clp(500000));
      expect(a.expectedIncome, const Money.clp(900000));
      expect(a.pendingCommitments, const Money.clp(300000));
      expect(a.total, const Money.clp(1100000));
    });

    test('CA18.2: pagar el arriendo por más baja A y lo saca de C', () {
      final a = estimate(
        commitments: [salary, rent],
        movements: [movement('m1', MovementKind.expense, 310000, '2026-12-09')],
        resolutions: [paid('arriendo', '2026-12-05', 'm1')],
      );
      expect(a.balance, const Money.clp(190000));
      expect(a.pendingCommitments, const Money.zero(Currency.clp));
      expect(a.total, const Money.clp(1090000));
    });

    test('CA18.3: asociar un gasto ya anotado no cambia A y sale de C', () {
      final spent = [
        movement('m1', MovementKind.expense, 300000, '2026-12-04'),
      ];
      final before = estimate(commitments: [rent], movements: spent);
      final after = estimate(
        commitments: [rent],
        movements: spent,
        resolutions: [paid('arriendo', '2026-12-05', 'm1')],
      );
      expect(after.balance, before.balance);
      expect(before.total, const Money.clp(-100000));
      expect(after.total, const Money.clp(200000));
    });

    test('CA18.4: puede ser negativo', () {
      final a = estimate(accounts: [account('A', 100000)], commitments: [rent]);
      expect(a.total, const Money.clp(-200000));
      expect(a.total.isNegative, isTrue);
    });

    test('CA18.5: no cuentan cuentas desactivadas, pausados ni omitidos', () {
      final a = estimate(
        accounts: [
          account('A', 500000),
          account('B', 70000, status: AccountStatus.inactive),
        ],
        commitments: [
          rent,
          commitment(
            'gym',
            '2026-12-20',
            30000,
            status: CommitmentStatus.paused,
          ),
          commitment(
            'club',
            '2026-12-25',
            10000,
            status: CommitmentStatus.ended,
          ),
        ],
        resolutions: [
          Resolution(
            id: 'x',
            commitmentId: 'arriendo',
            dueDate: d('2026-12-05'),
            status: ResolutionStatus.skipped,
          ),
        ],
      );
      expect(a.total, const Money.clp(500000));
    });

    test('solo hasta fin de mes; el próximo mes no cuenta', () {
      final a = estimate(
        commitments: [
          commitment('luz', '2026-12-31', 40000),
          commitment('agua', '2027-01-01', 20000),
        ],
      );
      expect(a.pendingCommitments, const Money.clp(40000));
    });

    test('lo que vence hoy cuenta como pendiente', () {
      final a = estimate(
        commitments: [
          commitment('luz', '2026-12-09', 40000),
          commitment('bono', '2026-12-09', 60000, kind: CommitmentKind.income),
        ],
      );
      expect(a.pendingCommitments, const Money.clp(40000));
      expect(a.expectedIncome, const Money.clp(60000));
    });

    test('un ingreso esperado atrasado no cuenta', () {
      final a = estimate(
        commitments: [
          commitment(
            'honorario',
            '2026-12-01',
            200000,
            kind: CommitmentKind.income,
          ),
        ],
      );
      expect(a.expectedIncome, const Money.zero(Currency.clp));
    });

    test('atrasados de meses anteriores sí cuentan en C', () {
      final a = estimate(commitments: [commitment('tv', '2026-11-15', 20000)]);
      // 15 nov y 15 dic: uno atrasado y uno pendiente del mes.
      expect(a.pendingCommitments, const Money.clp(40000));
    });

    test('sin cuenta prevista cuenta igual; transferencias no cambian A', () {
      final transfer = Transfer.create(
        id: 't1',
        fromAccountId: 'A',
        toAccountId: 'B',
        amount: const Money.clp(100000),
        date: d('2026-12-02'),
        outId: 'o',
        inId: 'i',
      );
      final a = estimate(
        accounts: [account('A', 500000), account('B', 0)],
        movements: [transfer.out, transfer.into],
        commitments: [rent],
      );
      expect(a.balance, const Money.clp(500000));
      expect(a.total, const Money.clp(200000));
    });

    test('movimientos candidatos no cambian A', () {
      final a = estimate(
        movements: [
          movement(
            'c',
            MovementKind.expense,
            90000,
            '2026-12-03',
            status: MovementStatus.candidate,
          ),
        ],
      );
      expect(a.balance, const Money.clp(500000));
    });
  });

  group('Resumen del mes (US-17)', () {
    final movements = [
      movement('i1', MovementKind.income, 800000, '2026-12-01'),
      movement('e1', MovementKind.expense, 300000, '2026-12-05'),
      movement('e2', MovementKind.expense, 50000, '2026-12-31'),
      movement('old', MovementKind.expense, 99000, '2026-11-30'),
      movement('next', MovementKind.income, 1000, '2027-01-01'),
      movement(
        'cand',
        MovementKind.expense,
        5000,
        '2026-12-02',
        status: MovementStatus.candidate,
      ),
    ];

    test('CA17.1: ingresos, gastos y balance sin transferencias', () {
      final transfer = Transfer.create(
        id: 't1',
        fromAccountId: 'A',
        toAccountId: 'B',
        amount: const Money.clp(100000),
        date: d('2026-12-02'),
        outId: 'o',
        inId: 'i',
      );
      final s = MonthSummary.of(
        [
          ...movements,
          ...[transfer.out, transfer.into],
        ],
        today,
        Currency.clp,
      );
      expect(s.income, const Money.clp(800000));
      expect(s.expense, const Money.clp(350000));
      expect(s.balance, const Money.clp(450000));
    });

    test('CA17.2: otro mes muestra solo lo de ese mes', () {
      final s = MonthSummary.of(movements, d('2026-11-01'), Currency.clp);
      expect(s.income, const Money.zero(Currency.clp));
      expect(s.expense, const Money.clp(99000));
    });

    test('compromisos sin resolver del mes, aparte de lo real', () {
      final rentPaid = paid('arriendo', '2026-12-05', 'e1');
      final light = commitment('luz', '2026-11-20', 40000);
      Money pending(List<Resolution> resolutions, String month) =>
          CommitmentAgenda.unresolvedInMonth(
            [rent, light],
            resolutions,
            d(month),
            today,
            CommitmentKind.expense,
            Currency.clp,
          );
      expect(pending(const [], '2026-12-01'), const Money.clp(340000));
      expect(pending([rentPaid], '2026-12-01'), const Money.clp(40000));
      // Noviembre: la luz del 20 quedó atrasada.
      expect(pending(const [], '2026-11-01'), const Money.clp(40000));
    });

    test('CA17.3: fijo = enlazado a un compromiso; variable = el resto', () {
      final s = MonthSummary.of(
        movements,
        today,
        Currency.clp,
        linkedMovementIds: {'e1'},
      );
      expect(s.fixedExpense, const Money.clp(300000));
      expect(s.variableExpense, const Money.clp(50000));
    });
  });

  group('Gastos por categoría (US-19)', () {
    test('CA19.1: de mayor a menor y porcentajes que suman 100', () {
      final shares = CategoryBreakdown.expensesOf(
        [
          movement('a', MovementKind.expense, 100, '2026-12-01'),
          movement(
            'b',
            MovementKind.expense,
            100,
            '2026-12-02',
            category: 'base-ex-transport',
          ),
          movement(
            'c',
            MovementKind.expense,
            100,
            '2026-12-03',
            category: 'base-ex-housing',
          ),
          movement(
            'd',
            MovementKind.expense,
            50,
            '2026-12-03',
            category: 'base-ex-housing',
          ),
          movement('i', MovementKind.income, 999, '2026-12-03'),
        ],
        today,
        Currency.clp,
      );
      expect(shares.map((s) => s.categoryId), [
        'base-ex-housing',
        'base-ex-food',
        'base-ex-transport',
      ]);
      expect(shares.first.amount, const Money.clp(150));
      expect(shares.map((s) => s.percent), [43, 29, 28]);
      expect(shares.fold<int>(0, (a, s) => a + s.percent), 100);
    });

    test('CA19.2: sin gastos, lista vacía', () {
      expect(
        CategoryBreakdown.expensesOf(const [], today, Currency.clp),
        isEmpty,
      );
    });

    test('resto mayor: tres tercios suman 100', () {
      expect(CategoryBreakdown.largestRemainder([1, 1, 1]), [34, 33, 33]);
      expect(CategoryBreakdown.largestRemainder([1]), [100]);
      expect(CategoryBreakdown.largestRemainder([0, 0]), [0, 0]);
    });
  });

  test('LocalDate: primer y último día del mes', () {
    expect(d('2028-02-10').lastOfMonth, d('2028-02-29'));
    expect(d('2026-12-09').firstOfMonth, d('2026-12-01'));
  });
}
