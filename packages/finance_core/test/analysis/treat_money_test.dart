import 'package:finance_core/finance_core.dart';
import 'package:test/test.dart';

BudgetStatus budget(int limit, int spent, {int pending = 0}) => BudgetStatus(
  budget: const Budget(id: 'b', categoryId: 'c', limits: []),
  limit: Money.clp(limit),
  spent: Money.clp(spent),
  pendingCommitments: Money.clp(pending),
);

TreatMoney treat(int available, int goals, List<BudgetStatus> budgets) =>
    TreatMoney.of(
      available: AvailableMoney(
        balance: Money.clp(available),
        expectedIncome: const Money.clp(0),
        pendingCommitments: const Money.clp(0),
      ),
      reservedInGoals: Money.clp(goals),
      budgets: budgets,
      currency: Currency.clp,
    );

void main() {
  group('RN-015: dinolujos', () {
    test(r'CA11.1: $500.000 − $100.000 en metas − $150.000 por gastar', () {
      final t = treat(500000, 100000, [budget(200000, 50000)]);
      expect(t.budgetsLeft, const Money.clp(150000));
      expect(t.total, const Money.clp(250000));
      expect(t.hasTreats, isTrue);
    });

    test('CA11.2: el pago pendiente del presupuesto no se resta dos veces', () {
      // Límite 200.000, gastado 50.000 y 100.000 pendientes (ya restados en
      // el disponible): quedan 50.000 por gastar.
      final t = treat(500000, 0, [budget(200000, 50000, pending: 100000)]);
      expect(t.budgetsLeft, const Money.clp(50000));
      expect(t.total, const Money.clp(450000));
    });

    test('un presupuesto excedido no suma negativo', () {
      final t = treat(100000, 0, [budget(50000, 80000), budget(30000, 10000)]);
      expect(t.budgetsLeft, const Money.clp(20000));
      expect(t.total, const Money.clp(80000));
    });

    test('CA11.3: si no queda nada, no hay dinolujos', () {
      final t = treat(100000, 80000, [budget(50000, 0)]);
      expect(t.total, const Money.clp(-30000));
      expect(t.hasTreats, isFalse);
      expect(treat(0, 0, const []).hasTreats, isFalse);
    });

    test('sin metas ni presupuestos es el disponible', () {
      expect(treat(320000, 0, const []).total, const Money.clp(320000));
    });
  });
}
