import 'package:finance_core/finance_core.dart';
import 'package:test/test.dart';

LocalDate d(String iso) => LocalDate.parse(iso);

var _n = 0;
Movement expense(
  String day,
  int amount,
  String category, {
  MovementStatus status = MovementStatus.confirmed,
}) => Movement(
  id: 'm${_n++}',
  kind: MovementKind.expense,
  amount: Money.clp(amount),
  date: d(day),
  accountId: 'A',
  categoryId: category,
  status: status,
);

Commitment rent({CommitmentStatus status = CommitmentStatus.active}) =>
    Commitment(
      id: 'rent',
      kind: CommitmentKind.expense,
      name: 'Arriendo',
      categoryId: 'housing',
      estimatedAmount: const Money.clp(300000),
      schedule: Schedule(d('2026-10-05'), Frequency.monthly),
      activeFrom: d('2026-10-01'),
      status: status,
    );

void main() {
  const clp = Currency.clp;

  group('RN-013 / D2: períodos comparables', () {
    test('mes en curso: hasta hoy contra los mismos días del anterior', () {
      final (now, before) = MonthComparison.periods(
        d('2026-12-01'),
        d('2026-12-10'),
      );
      expect(now, Period(d('2026-12-01'), d('2026-12-10')));
      expect(before, Period(d('2026-11-01'), d('2026-11-10')));
    });

    test('si el anterior es más corto, se corta en su último día', () {
      final (_, before) = MonthComparison.periods(
        d('2027-03-01'),
        d('2027-03-31'),
      );
      expect(before, Period(d('2027-02-01'), d('2027-02-28')));
    });

    test('mes cerrado: completo contra el anterior completo', () {
      final (now, before) = MonthComparison.periods(
        d('2026-11-01'),
        d('2026-12-10'),
      );
      expect(now, Period(d('2026-11-01'), d('2026-11-30')));
      expect(before, Period(d('2026-10-01'), d('2026-10-31')));
    });
  });

  group('RN-013 / D4: cambios por categoría', () {
    final current = Period(d('2026-12-01'), d('2026-12-10'));
    final previous = Period(d('2026-11-01'), d('2026-11-10'));

    test(r'umbral: 10 % y $5.000 a la vez', () {
      final movements = [
        // Comida: 100.000 → 110.000 (+10 %, +10.000): cuenta.
        expense('2026-11-03', 100000, 'food'),
        expense('2026-12-03', 110000, 'food'),
        // Ocio: 10.000 → 14.000 (+40 %, pero +4.000): no cuenta.
        expense('2026-11-03', 10000, 'fun'),
        expense('2026-12-03', 14000, 'fun'),
        // Transporte: 200.000 → 190.000 (−5 %, −10.000): no cuenta.
        expense('2026-11-03', 200000, 'bus'),
        expense('2026-12-03', 190000, 'bus'),
      ];
      final changes = MonthComparison.changes(
        movements,
        current,
        previous,
        clp,
      );
      expect(changes.map((c) => c.categoryId), ['food']);
      expect(changes.single.difference, const Money.clp(10000));
      expect(changes.single.percent, 10);
      expect(changes.single.increased, isTrue);
    });

    test('baja, categoría nueva y solo los 3 mayores', () {
      final movements = [
        expense('2026-11-02', 80000, 'a'),
        expense('2026-12-02', 20000, 'a'), // −60.000, −75 %
        expense('2026-12-02', 50000, 'b'), // nueva, +50.000
        expense('2026-11-02', 30000, 'c'),
        expense('2026-12-02', 70000, 'c'), // +40.000
        expense('2026-11-02', 10000, 'd'),
        expense('2026-12-02', 20000, 'd'), // +10.000, cuarto
      ];
      final changes = MonthComparison.changes(
        movements,
        current,
        previous,
        clp,
      );
      expect(changes.map((c) => c.categoryId), ['a', 'b', 'c']);
      expect(changes[0].increased, isFalse);
      expect(changes[0].percent, 75);
      expect(changes[1].isNew, isTrue);
      expect(changes[1].percent, isNull);
    });

    test('fuera del rango, candidatos y transferencias no cuentan', () {
      final t = Transfer.create(
        id: 't',
        outId: 't-out',
        inId: 't-in',
        fromAccountId: 'A',
        toAccountId: 'B',
        amount: const Money.clp(90000),
        date: d('2026-12-02'),
      );
      final movements = [
        expense('2026-11-20', 90000, 'food'), // después del día 10
        expense('2026-12-02', 90000, 'food', status: MovementStatus.candidate),
        t.out,
        t.into,
      ];
      expect(
        MonthComparison.changes(movements, current, previous, clp),
        isEmpty,
      );
    });
  });

  group('D3: historia mínima', () {
    final previous = Period(d('2026-11-01'), d('2026-11-10'));

    test('sin 28 días desde el primer movimiento no hay historia', () {
      final movements = [expense('2026-11-13', 1000, 'food')];
      expect(
        MonthComparison.hasHistory(movements, previous, d('2026-12-10'), clp),
        isFalse,
      );
    });

    test('con 28 días pero sin gasto en el período anterior, tampoco', () {
      final movements = [expense('2026-11-12', 1000, 'food')];
      expect(
        MonthComparison.hasHistory(movements, previous, d('2026-12-10'), clp),
        isFalse,
      );
    });

    test('con gasto en el período anterior y 28 días, sí', () {
      final movements = [expense('2026-11-05', 1000, 'food')];
      expect(
        MonthComparison.hasHistory(movements, previous, d('2026-12-10'), clp),
        isTrue,
      );
    });
  });

  group('RN-014: ahorro posible', () {
    test('10 % de la mayor categoría variable, redondeado a \$100', () {
      final movements = [
        expense('2026-11-05', 300000, 'housing'), // fija: tiene pago pendiente
        expense('2026-11-06', 123456, 'food'),
        expense('2026-11-07', 50000, 'fun'),
      ];
      final idea = MonthComparison.savingIdea(
        movements,
        [rent()],
        d('2026-12-01'),
        clp,
      )!;
      expect(idea.categoryId, 'food');
      expect(idea.base, const Money.clp(123456));
      expect(idea.amount, const Money.clp(12300));
    });

    test('un pago pendiente pausado no hace fija la categoría', () {
      final movements = [expense('2026-11-05', 300000, 'housing')];
      final idea = MonthComparison.savingIdea(
        movements,
        [rent(status: CommitmentStatus.paused)],
        d('2026-12-01'),
        clp,
      );
      expect(idea?.amount, const Money.clp(30000));
    });

    test(r'sin una categoría variable sobre $10.000 no hay idea', () {
      final movements = [expense('2026-11-05', 10000, 'food')];
      expect(
        MonthComparison.savingIdea(movements, const [], d('2026-12-01'), clp),
        isNull,
      );
    });
  });

  group('MonthAnalysis', () {
    test('sin historia: mayor gasto sí, comparaciones e idea no', () {
      final a = MonthAnalysis.of(
        movements: [expense('2026-12-02', 5000, 'food')],
        commitments: const [],
        month: d('2026-12-01'),
        today: d('2026-12-10'),
        currency: clp,
      );
      expect(a.top?.categoryId, 'food');
      expect(a.top?.percent, 100);
      expect(a.hasHistory, isFalse);
      expect(a.changes, isEmpty);
      expect(a.idea, isNull);
    });

    test('con historia: el mayor gasto solo mira hasta hoy', () {
      final a = MonthAnalysis.of(
        movements: [
          expense('2026-10-20', 60000, 'food'),
          expense('2026-11-05', 60000, 'food'),
          expense('2026-12-02', 20000, 'food'),
          expense('2026-12-05', 30000, 'fun'),
        ],
        commitments: const [],
        month: d('2026-12-01'),
        today: d('2026-12-10'),
        currency: clp,
      );
      expect(a.top?.categoryId, 'fun');
      expect(a.hasHistory, isTrue);
      expect(
        [for (final c in a.changes) (c.categoryId, c.difference.minorUnits)],
        [('food', -40000), ('fun', 30000)],
      );
      expect(a.idea?.categoryId, 'food');
      expect(a.idea?.amount, const Money.clp(6000));
    });
  });
}
