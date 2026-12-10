import 'package:finance_core/finance_core.dart';
import 'package:test/test.dart';

LocalDate d(String iso) => LocalDate.parse(iso);

Occurrence occ(String name, String due, OccurrenceStatus status) => Occurrence(
  commitment: Commitment(
    id: name,
    kind: CommitmentKind.expense,
    name: name,
    categoryId: 'base-ex-housing',
    estimatedAmount: const Money.clp(1000),
    schedule: Schedule(d(due), Frequency.monthly),
    activeFrom: d(due),
  ),
  dueDate: d(due),
  status: status,
);

void main() {
  final today = d('2026-12-10');

  HomeAlert? choose({
    List<Occurrence> overdue = const [],
    List<Occurrence> upcoming = const [],
    bool accounts = true,
    bool income = true,
    bool movements = true,
    bool exceeded = false,
  }) => HomeAlert.choose(
    today: today,
    overdue: overdue,
    upcoming: upcoming,
    hasAccounts: accounts,
    incomeAnswered: income,
    hasMovementsThisMonth: movements,
    anyBudgetExceeded: exceeded,
  );

  group('Mensaje de Saurio en Inicio (Sprint 9, D5)', () {
    test('los atrasados van primero, aunque falten datos', () {
      final a = choose(
        overdue: [
          occ('agua', '2026-12-01', OccurrenceStatus.overdue),
          occ('luz', '2026-12-03', OccurrenceStatus.overdue),
        ],
        upcoming: [occ('arriendo', '2026-12-10', OccurrenceStatus.pending)],
        income: false,
      );
      expect(a, isA<OverdueAlert>());
      expect((a! as OverdueAlert).count, 2);
      expect((a as OverdueAlert).first.commitment.name, 'agua');
    });

    test('vence pronto: hasta 3 días, el más cercano', () {
      final a = choose(
        upcoming: [
          occ('luz', '2026-12-13', OccurrenceStatus.pending),
          occ('agua', '2026-12-11', OccurrenceStatus.pending),
        ],
      );
      expect((a! as DueSoonAlert).occurrence.commitment.name, 'agua');
      expect((a as DueSoonAlert).daysLeft, 1);
      expect(
        choose(upcoming: [occ('x', '2026-12-14', OccurrenceStatus.pending)]),
        isA<OnTrackAlert>(),
      );
    });

    test('datos que faltan, en orden: cuentas, ingreso, movimientos', () {
      MissingData? m(HomeAlert? a) => (a as MissingDataAlert?)?.missing;
      expect(m(choose(accounts: false, income: false)), MissingData.accounts);
      expect(m(choose(income: false, movements: false)), MissingData.income);
      expect(m(choose(movements: false)), MissingData.movements);
    });

    test('vas bien solo sin presupuestos excedidos', () {
      expect(choose(), isA<OnTrackAlert>());
      expect(choose(exceeded: true), isNull);
    });
  });
}
