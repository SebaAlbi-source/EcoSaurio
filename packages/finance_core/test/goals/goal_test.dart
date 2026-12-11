import 'package:finance_core/finance_core.dart';
import 'package:test/test.dart';

LocalDate d(String iso) => LocalDate.parse(iso);

Goal goal({
  int target = 1000000,
  String? date = '2027-06-30',
  GoalStatus status = GoalStatus.active,
  String? accountId,
}) => Goal(
  id: 'g',
  name: 'Viaje',
  targetAmount: Money.clp(target),
  status: status,
  targetDate: date == null ? null : d(date),
  accountId: accountId,
);

GoalContribution add(String id, int amount, {String goalId = 'g'}) =>
    GoalContribution(
      id: id,
      goalId: goalId,
      amount: Money.clp(amount),
      date: d('2026-12-01'),
    );

Account account(String id, {AccountStatus status = AccountStatus.active}) =>
    Account(
      id: id,
      name: id,
      type: AccountType.savings,
      initialBalance: const Money.clp(0),
      status: status,
    );

void main() {
  final today = d('2026-12-09');

  group('Avance (US-21)', () {
    test('CA21.1: 30 %, faltan \$700.000, \$100.000 al mes por 7 meses', () {
      final p = GoalProgress.of(goal(), [
        add('a', 200000),
        add('b', 100000),
        add('otra', 999999, goalId: 'x'),
      ], today);
      expect(p.saved, const Money.clp(300000));
      expect(p.percent, 30);
      expect(p.remaining, const Money.clp(700000));
      expect(p.monthlySuggestion, const Money.clp(100000));
      expect(p.reached, isFalse);
    });

    test('el aporte mensual se redondea hacia arriba al peso', () {
      final p = GoalProgress.of(goal(target: 100, date: '2027-02-01'), [
        add('a', 0 + 1),
      ], today);
      // Faltan 99 en 3 meses (dic, ene, feb): 33.
      expect(p.monthlySuggestion, const Money.clp(33));
      final q = GoalProgress.of(
        goal(target: 100, date: '2027-02-01'),
        const [],
        today,
      );
      expect(q.monthlySuggestion, const Money.clp(34));
    });

    test('fecha en el mes actual o ya pasada: todo lo que falta', () {
      expect(
        GoalProgress.of(
          goal(date: '2026-12-31'),
          const [],
          today,
        ).monthlySuggestion,
        const Money.clp(1000000),
      );
      expect(
        GoalProgress.of(
          goal(date: '2026-10-01'),
          const [],
          today,
        ).monthlySuggestion,
        const Money.clp(1000000),
      );
    });

    test('sin fecha, cumplida o lograda no hay aporte sugerido', () {
      expect(
        GoalProgress.of(goal(date: null), const [], today).monthlySuggestion,
        isNull,
      );
      expect(
        GoalProgress.of(
          goal(status: GoalStatus.completed),
          const [],
          today,
        ).monthlySuggestion,
        isNull,
      );
      final reached = GoalProgress.of(goal(), [add('a', 1200000)], today);
      expect(reached.monthlySuggestion, isNull);
      expect(reached.reached, isTrue);
      expect(reached.percent, 100);
      expect(reached.remaining, const Money.zero(Currency.clp));
    });

    test('los retiros restan', () {
      final p = GoalProgress.of(goal(), [
        add('a', 300000),
        add('b', -50000),
      ], today);
      expect(p.saved, const Money.clp(250000));
    });

    test('CA21.6: apartado solo en metas activas', () {
      final done = const Goal(
        id: 'h',
        name: 'Bici',
        targetAmount: Money.clp(100),
        status: GoalStatus.completed,
      );
      expect(
        GoalProgress.reservedInActive(
          [goal(), done],
          [add('a', 300000), add('b', 100, goalId: 'h')],
          Currency.clp,
        ),
        const Money.clp(300000),
      );
    });
  });

  group('Reglas de metas', () {
    GoalRuleViolation? check({
      String name = 'Viaje',
      int amount = 1000,
      String? date,
      Account? account,
      bool accountGiven = false,
    }) => GoalRules.validateGoal(
      name: name,
      targetAmount: Money.clp(amount),
      targetDate: date == null ? null : d(date),
      today: today,
      account: account,
      accountGiven: accountGiven,
    );

    test('válida, con fecha hoy y cuenta activa', () {
      expect(
        check(date: '2026-12-09', account: account('S'), accountGiven: true),
        isNull,
      );
    });
    test('nombre', () {
      expect(check(name: '  '), GoalRuleViolation.emptyName);
      expect(check(name: 'x' * 41), GoalRuleViolation.nameTooLong);
    });
    test('monto', () {
      expect(check(amount: 0), GoalRuleViolation.nonPositiveAmount);
    });
    test('fecha pasada', () {
      expect(check(date: '2026-12-08'), GoalRuleViolation.pastTargetDate);
    });
    test('cuenta desactivada', () {
      expect(
        check(
          account: account('S', status: AccountStatus.inactive),
          accountGiven: true,
        ),
        GoalRuleViolation.inactiveAccount,
      );
      expect(check(accountGiven: true), GoalRuleViolation.inactiveAccount);
    });
  });

  group('Reglas de aportes', () {
    GoalRuleViolation? check(
      int amount, {
      int saved = 0,
      String date = '2026-12-09',
      bool move = false,
      Account? goalAccount,
      Account? from,
    }) => GoalRules.validateContribution(
      goal: goal(accountId: goalAccount?.id),
      saved: Money.clp(saved),
      amount: Money.clp(amount),
      date: d(date),
      today: today,
      goalAccount: goalAccount,
      fromAccount: from,
      moveMoney: move,
    );

    test('aporte y retiro válidos', () {
      expect(check(1000), isNull);
      expect(check(-1000, saved: 1000), isNull);
    });
    test('cero y fecha futura', () {
      expect(check(0), GoalRuleViolation.zeroContribution);
      expect(check(1, date: '2026-12-10'), GoalRuleViolation.futureDate);
    });
    test('CA21.3: un retiro mayor que lo ahorrado se rechaza', () {
      expect(check(-1001, saved: 1000), GoalRuleViolation.withdrawalTooLarge);
    });
    test('mover dinero: necesita cuenta de la meta y otra cuenta activa', () {
      expect(
        check(100, move: true, goalAccount: account('S'), from: account('C')),
        isNull,
      );
      expect(
        check(100, move: true, from: account('C')),
        GoalRuleViolation.invalidTransfer,
      );
      expect(
        check(100, move: true, goalAccount: account('S'), from: account('S')),
        GoalRuleViolation.invalidTransfer,
      );
      expect(
        check(
          100,
          move: true,
          goalAccount: account('S'),
          from: account('C', status: AccountStatus.inactive),
        ),
        GoalRuleViolation.invalidTransfer,
      );
      expect(
        check(
          -100,
          saved: 500,
          move: true,
          goalAccount: account('S'),
          from: account('C'),
        ),
        GoalRuleViolation.invalidTransfer,
      );
    });
  });
}
