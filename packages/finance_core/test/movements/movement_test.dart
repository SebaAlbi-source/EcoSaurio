import 'package:finance_core/finance_core.dart';
import 'package:test/test.dart';

final today = LocalDate(2026, 12, 9);

Account account(String id, {int initial = 0, bool active = true}) => Account(
  id: id,
  name: id,
  type: AccountType.demand,
  initialBalance: Money.clp(initial),
  status: active ? AccountStatus.active : AccountStatus.inactive,
);

Movement income(
  String id,
  String accountId,
  int amount, {
  String day = '2026-12-01',
}) => Movement(
  id: id,
  kind: MovementKind.income,
  amount: Money.clp(amount),
  date: LocalDate.parse(day),
  accountId: accountId,
  categoryId: 'base-in-salary',
);

Movement expense(
  String id,
  String accountId,
  int amount, {
  String day = '2026-12-02',
  String category = 'base-ex-food',
  String? description,
  int recordedAt = 0,
}) => Movement(
  id: id,
  kind: MovementKind.expense,
  amount: Money.clp(amount),
  date: LocalDate.parse(day),
  accountId: accountId,
  categoryId: category,
  description: description,
  recordedAt: recordedAt,
);

Transfer transfer(String id, String from, String to, int amount) =>
    Transfer.create(
      id: id,
      outId: '$id-out',
      inId: '$id-in',
      fromAccountId: from,
      toAccountId: to,
      amount: Money.clp(amount),
      date: LocalDate(2026, 12, 3),
    );

void main() {
  final a = account('A', initial: 100000);
  final b = account('B', initial: 20000);
  final food = BaseCategories.all.firstWhere((c) => c.id == 'base-ex-food');
  final salary = BaseCategories.all.firstWhere((c) => c.id == 'base-in-salary');

  group('Saldo actual RN-004', () {
    test('CA7.1: un ingreso sube el saldo y no cambia el saldo inicial', () {
      final movements = [income('i1', 'A', 100000)];
      expect(
        AccountBalances.currentBalance(a, movements),
        const Money.clp(200000),
      );
      expect(a.initialBalance, const Money.clp(100000));
    });

    test('CA8.1: un gasto baja el saldo', () {
      expect(
        AccountBalances.currentBalance(a, [expense('e1', 'A', 20000)]),
        const Money.clp(80000),
      );
    });

    test('CA6.1: transferir baja el origen, sube el destino, total igual', () {
      final t = transfer('t1', 'A', 'B', 50000);
      final movements = [t.out, t.into];
      expect(
        AccountBalances.currentBalance(a, movements),
        const Money.clp(50000),
      );
      expect(
        AccountBalances.currentBalance(b, movements),
        const Money.clp(70000),
      );
      expect(
        AccountBalances.totalOfActive([a, b], Currency.clp, movements),
        AccountBalances.totalOfActive([a, b], Currency.clp),
      );
    });

    test('CA-RN4: fórmula completa con todos los tipos', () {
      final t1 = transfer('t1', 'A', 'B', 30000);
      final t2 = transfer('t2', 'B', 'A', 5000);
      final movements = [
        income('i1', 'A', 400000),
        expense('e1', 'A', 120000),
        expense('e2', 'A', 15000),
        t1.out,
        t1.into,
        t2.out,
        t2.into,
        income('i2', 'B', 1000), // otra cuenta: no afecta a A
      ];
      // 100.000 + 400.000 − 120.000 − 15.000 + 5.000 − 30.000
      expect(
        AccountBalances.currentBalance(a, movements),
        const Money.clp(340000),
      );
      // 20.000 + 1.000 + 30.000 − 5.000
      expect(
        AccountBalances.currentBalance(b, movements),
        const Money.clp(46000),
      );
    });

    test('los candidatos no afectan el saldo', () {
      final candidate = Movement(
        id: 'c',
        kind: MovementKind.expense,
        amount: const Money.clp(9999),
        date: LocalDate(2026, 12, 1),
        accountId: 'A',
        categoryId: 'base-ex-food',
        origin: MovementOrigin.detected,
        status: MovementStatus.candidate,
      );
      expect(AccountBalances.currentBalance(a, [candidate]), a.initialBalance);
    });

    test(
      'las cuentas desactivadas no suman al total aunque tengan movimientos',
      () {
        final inactive = account('C', initial: 5000, active: false);
        expect(
          AccountBalances.totalOfActive(
            [a, inactive],
            Currency.clp,
            [income('i1', 'C', 1000000)],
          ),
          const Money.clp(100000),
        );
      },
    );

    test('editar el monto recalcula el saldo (CA10.1)', () {
      final original = expense('e1', 'A', 20000);
      final edited = original.copyWith(amount: const Money.clp(35000));
      expect(
        AccountBalances.currentBalance(a, [edited]),
        const Money.clp(65000),
      );
    });
  });

  group('Reglas de ingresos y gastos', () {
    MovementRuleViolation? check({
      MovementKind kind = MovementKind.expense,
      int amount = 1000,
      LocalDate? date,
      Account? acc,
      Category? category,
      bool noCategory = false,
      String? description,
      String? previousCategoryId,
    }) => MovementRules.validateIncomeOrExpense(
      kind: kind,
      amount: Money.clp(amount),
      date: date ?? today,
      today: today,
      account: acc ?? a,
      category: noCategory ? null : (category ?? food),
      description: description,
      previousCategoryId: previousCategoryId,
    );

    test('un gasto válido pasa', () => expect(check(), isNull));

    test('CA8.1: monto cero o negativo se rechaza', () {
      expect(check(amount: 0), MovementRuleViolation.nonPositiveAmount);
      expect(check(amount: -5), MovementRuleViolation.nonPositiveAmount);
    });

    test('CA8.2: no se aceptan fechas futuras; hoy sí', () {
      expect(
        check(date: LocalDate(2026, 12, 10)),
        MovementRuleViolation.futureDate,
      );
      expect(check(date: today), isNull);
    });

    test('CA8.2: no se acepta una cuenta desactivada (también al editar)', () {
      expect(
        check(acc: account('X', active: false)),
        MovementRuleViolation.inactiveAccount,
      );
    });

    test('la categoría debe ser del tipo del movimiento', () {
      expect(check(category: salary), MovementRuleViolation.invalidCategory);
      expect(check(noCategory: true), MovementRuleViolation.invalidCategory);
      expect(check(kind: MovementKind.income, category: salary), isNull);
    });

    test(
      'CA11.3: archivada no se usa en uno nuevo, pero se conserva al editar',
      () {
        const archived = Category(
          id: 'own',
          name: 'Café',
          kind: CategoryKind.expense,
          archived: true,
        );
        expect(
          check(category: archived),
          MovementRuleViolation.archivedCategory,
        );
        expect(check(category: archived, previousCategoryId: 'own'), isNull);
      },
    );

    test('descripción hasta 80 caracteres, sin contar espacios exteriores', () {
      expect(check(description: '  ${'x' * 80}  '), isNull);
      expect(
        check(description: 'x' * 81),
        MovementRuleViolation.descriptionTooLong,
      );
      expect(MovementRules.normalizeDescription('   '), isNull);
    });
  });

  group('Reglas de transferencias (CA6.4)', () {
    MovementRuleViolation? check({
      Account? from,
      Account? to,
      int amount = 1000,
    }) => MovementRules.validateTransfer(
      amount: Money.clp(amount),
      date: today,
      today: today,
      from: from ?? a,
      to: to ?? b,
    );

    test('válida entre dos cuentas activas', () => expect(check(), isNull));

    test('no a la misma cuenta', () {
      expect(check(to: a), MovementRuleViolation.sameAccount);
    });

    test('no desde ni hacia una desactivada', () {
      final off = account('X', active: false);
      expect(check(from: off), MovementRuleViolation.inactiveAccount);
      expect(check(to: off), MovementRuleViolation.inactiveAccount);
    });

    test('monto mayor que cero', () {
      expect(check(amount: 0), MovementRuleViolation.nonPositiveAmount);
    });

    test('ambos lados tienen el mismo monto, fecha y transferencia', () {
      final t = transfer('t', 'A', 'B', 7000);
      expect(t.out.amount, t.into.amount);
      expect(t.out.date, t.into.date);
      expect(t.out.transferId, 't');
      expect(t.into.transferId, 't');
      expect(t.out.categoryId, isNull);
      expect(t.out.kind, MovementKind.transferOut);
      expect(t.into.kind, MovementKind.transferIn);
    });
  });

  group('Historial, filtros y totales (US-09)', () {
    final t = transfer('t1', 'A', 'B', 50000);
    final movements = [
      expense(
        'e1',
        'A',
        3000,
        day: '2026-11-30',
        description: 'Almacén',
        recordedAt: 1,
      ),
      expense(
        'e2',
        'A',
        5000,
        day: '2026-12-05',
        category: 'base-ex-transport',
        recordedAt: 2,
      ),
      expense('e3', 'B', 7000, day: '2026-12-05', recordedAt: 3),
      income('i1', 'A', 400000, day: '2026-12-01'),
      t.out,
      t.into,
    ];
    final categories = {for (final c in BaseCategories.all) c.id: c};

    test(
      'CA9.1: más recientes primero; a igual fecha, el último registrado',
      () {
        final ids = MovementQuery.apply(
          movements,
          const MovementFilter(),
        ).map((m) => m.id).toList();
        expect(ids.take(2), ['e3', 'e2']);
        expect(ids.last, 'e1');
      },
    );

    test('CA9.1: filtros combinables', () {
      final result = MovementQuery.apply(
        movements,
        MovementFilter(
          from: LocalDate(2026, 12, 1),
          to: LocalDate(2026, 12, 31),
          accountId: 'A',
          kinds: const {MovementFilterKind.expense},
        ),
      );
      expect(result.map((m) => m.id), ['e2']);
    });

    test('filtra por categoría y por transferencias', () {
      expect(
        MovementQuery.apply(
          movements,
          const MovementFilter(categoryId: 'base-ex-food'),
        ).map((m) => m.id),
        ['e3', 'e1'],
      );
      expect(
        MovementQuery.apply(
          movements,
          const MovementFilter(kinds: {MovementFilterKind.transfer}),
        ),
        hasLength(2),
      );
    });

    test('CA9.2: la búsqueda ignora mayúsculas y tildes', () {
      final result = MovementQuery.apply(
        movements,
        const MovementFilter(text: 'ALMACEN'),
        categories: categories,
      );
      expect(result.map((m) => m.id), ['e1']);
    });

    test('la búsqueda también mira el nombre de la categoría', () {
      final result = MovementQuery.apply(
        movements,
        const MovementFilter(text: 'transporte'),
        categories: categories,
      );
      expect(result.map((m) => m.id), ['e2']);
    });

    test('CA6.2: los totales excluyen transferencias', () {
      final totals = MovementQuery.totals(movements, Currency.clp);
      expect(totals.income, const Money.clp(400000));
      expect(totals.expense, const Money.clp(15000));
      expect(totals.net, const Money.clp(385000));
    });
  });
}
