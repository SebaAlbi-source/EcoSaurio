import 'package:finance_core/finance_core.dart';
import 'package:test/test.dart';

LocalDate d(String iso) => LocalDate.parse(iso);

void main() {
  group('Ingreso mensual (RN-002b)', () {
    test('un total: una sola fuente; 0 no crea ninguna', () {
      const plan = MonthlyIncomePlan.total(Money.clp(900000), payDay: 30);
      expect(plan.validate(), isNull);
      expect(plan.total, const Money.clp(900000));
      expect(plan.sources.single.name, MonthlyIncomePlan.singleSourceName);
      const zero = MonthlyIncomePlan.total(Money.clp(0), payDay: 30);
      expect(zero.validate(), isNull);
      expect(zero.sources, isEmpty);
      expect(
        const MonthlyIncomePlan.total(Money.clp(-1), payDay: 30).validate(),
        MonthlyIncomeViolation.negativeTotal,
      );
    });

    test(
      'con desglose, el total es la suma de las partes (sin doble conteo)',
      () {
        const plan = MonthlyIncomePlan.breakdown([
          IncomePart(' Sueldo ', Money.clp(800000)),
          IncomePart('Arriendo', Money.clp(250000)),
        ], payDay: 5);
        expect(plan.validate(), isNull);
        expect(plan.total, const Money.clp(1050000));
        expect(plan.sources.map((p) => p.name), ['Sueldo', 'Arriendo']);
        expect(
          Money.sum(plan.sources.map((p) => p.amount), Currency.clp),
          plan.total,
        );
      },
    );

    test('validación de partes y día', () {
      MonthlyIncomeViolation? v(List<IncomePart> parts, {int day = 30}) =>
          MonthlyIncomePlan.breakdown(parts, payDay: day).validate();
      expect(
        v([const IncomePart(' ', Money.clp(1))]),
        MonthlyIncomeViolation.emptyPartName,
      );
      expect(
        v([IncomePart('x' * 41, const Money.clp(1))]),
        MonthlyIncomeViolation.partNameTooLong,
      );
      expect(
        v([const IncomePart('Sueldo', Money.clp(0))]),
        MonthlyIncomeViolation.nonPositivePart,
      );
      expect(
        v([
          const IncomePart('Sueldo', Money.clp(1)),
          const IncomePart('sueldo', Money.clp(2)),
        ]),
        MonthlyIncomeViolation.duplicatePartName,
      );
      expect(
        v([const IncomePart('Sueldo', Money.clp(1))], day: 0),
        MonthlyIncomeViolation.invalidPayDay,
      );
      expect(
        v([const IncomePart('Sueldo', Money.clp(1))], day: 32),
        MonthlyIncomeViolation.invalidPayDay,
      );
    });

    test(
      'primer vencimiento: este mes si no pasó; meses cortos al último día',
      () {
        const p30 = MonthlyIncomePlan.total(Money.clp(1), payDay: 30);
        expect(p30.firstDue(d('2026-12-10')), d('2026-12-30'));
        expect(p30.firstDue(d('2026-12-30')), d('2026-12-30'));
        expect(p30.firstDue(d('2026-12-31')), d('2027-01-30'));
        expect(p30.firstDue(d('2027-02-10')), d('2027-02-28'));
        const p5 = MonthlyIncomePlan.total(Money.clp(1), payDay: 5);
        expect(p5.firstDue(d('2026-12-10')), d('2027-01-05'));
      },
    );
  });
}
