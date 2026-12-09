import 'package:finance_core/finance_core.dart';
import 'package:test/test.dart';

LocalDate d(String iso) => LocalDate.parse(iso);

Commitment commitment(
  String id,
  Schedule schedule, {
  CommitmentKind kind = CommitmentKind.expense,
  int amount = 50000,
  CommitmentStatus status = CommitmentStatus.active,
  LocalDate? activeFrom,
  String category = 'base-ex-housing',
}) => Commitment(
  id: id,
  kind: kind,
  name: id,
  categoryId: category,
  estimatedAmount: Money.clp(amount),
  schedule: schedule,
  activeFrom: activeFrom ?? schedule.firstDue,
  status: status,
);

List<String> dates(Schedule s, String from, String to) =>
    s.dueDatesBetween(d(from), d(to)).map((x) => x.toIso()).toList();

void main() {
  group('LocalDate', () {
    test('addMonths usa el último día en meses cortos (D5)', () {
      expect(d('2026-01-31').addMonths(1), d('2026-02-28'));
      expect(d('2028-01-31').addMonths(1), d('2028-02-29'));
      expect(d('2026-01-31').addMonths(3), d('2026-04-30'));
      expect(d('2026-12-15').addMonths(1), d('2027-01-15'));
      expect(d('2026-03-31').addMonths(-1), d('2026-02-28'));
    });

    test('addDays y daysUntil cruzan meses y años', () {
      expect(d('2026-12-30').addDays(3), d('2027-01-02'));
      expect(d('2026-03-01').daysUntil(d('2026-02-22')), -7);
    });
  });

  group('Calendario por frecuencia (CA15.1)', () {
    test('mensual del 31: vuelve al 31 después de febrero', () {
      final s = Schedule(d('2026-01-31'), Frequency.monthly);
      expect(dates(s, '2026-01-01', '2026-05-31'), [
        '2026-01-31',
        '2026-02-28',
        '2026-03-31',
        '2026-04-30',
        '2026-05-31',
      ]);
    });

    test('anual del 29 de febrero en años no bisiestos', () {
      final s = Schedule(d('2028-02-29'), Frequency.annual);
      expect(dates(s, '2028-01-01', '2032-12-31'), [
        '2028-02-29',
        '2029-02-28',
        '2030-02-28',
        '2031-02-28',
        '2032-02-29',
      ]);
    });

    test('semanal y quincenal', () {
      expect(
        dates(
          Schedule(d('2026-12-01'), Frequency.weekly),
          '2026-12-01',
          '2026-12-31',
        ),
        ['2026-12-01', '2026-12-08', '2026-12-15', '2026-12-22', '2026-12-29'],
      );
      expect(
        dates(
          Schedule(d('2026-12-01'), Frequency.biweekly),
          '2026-12-01',
          '2026-12-31',
        ),
        ['2026-12-01', '2026-12-15', '2026-12-29'],
      );
    });

    test('bimestral, trimestral y semestral', () {
      expect(
        dates(
          Schedule(d('2026-01-10'), Frequency.bimonthly),
          '2026-01-01',
          '2026-06-30',
        ),
        ['2026-01-10', '2026-03-10', '2026-05-10'],
      );
      expect(
        dates(
          Schedule(d('2026-01-10'), Frequency.quarterly),
          '2026-01-01',
          '2026-12-31',
        ),
        ['2026-01-10', '2026-04-10', '2026-07-10', '2026-10-10'],
      );
      expect(
        dates(
          Schedule(d('2026-01-10'), Frequency.semiannual),
          '2026-01-01',
          '2027-12-31',
        ),
        ['2026-01-10', '2026-07-10', '2027-01-10', '2027-07-10'],
      );
    });

    test('única vez', () {
      final s = Schedule(d('2026-12-20'), Frequency.once);
      expect(dates(s, '2026-12-01', '2027-12-31'), ['2026-12-20']);
      expect(dates(s, '2026-12-21', '2027-12-31'), isEmpty);
    });

    test('personalizada: cada 10 días, cada 3 semanas, cada 4 meses (D4)', () {
      expect(
        dates(
          Schedule(
            d('2026-12-01'),
            Frequency.custom,
            every: 10,
            unit: ScheduleUnit.day,
          ),
          '2026-12-01',
          '2026-12-31',
        ),
        ['2026-12-01', '2026-12-11', '2026-12-21', '2026-12-31'],
      );
      expect(
        dates(
          Schedule(
            d('2026-12-01'),
            Frequency.custom,
            every: 3,
            unit: ScheduleUnit.week,
          ),
          '2026-12-01',
          '2027-01-31',
        ),
        ['2026-12-01', '2026-12-22', '2027-01-12'],
      );
      expect(
        dates(
          Schedule(
            d('2026-01-31'),
            Frequency.custom,
            every: 4,
            unit: ScheduleUnit.month,
          ),
          '2026-01-01',
          '2026-12-31',
        ),
        ['2026-01-31', '2026-05-31', '2026-09-30'],
      );
    });

    test('desde una fecha lejana no se salta ningún vencimiento', () {
      final s = Schedule(d('2020-01-31'), Frequency.monthly);
      expect(dates(s, '2026-02-01', '2026-03-31'), [
        '2026-02-28',
        '2026-03-31',
      ]);
      final w = Schedule(d('2020-01-01'), Frequency.weekly);
      expect(dates(w, '2026-12-01', '2026-12-07'), hasLength(1));
    });
  });

  group('Estados y agenda', () {
    final today = d('2026-12-09');
    final rent = commitment(
      'Arriendo',
      Schedule(d('2026-11-05'), Frequency.monthly),
    );
    final salary = commitment(
      'Sueldo',
      Schedule(d('2026-11-30'), Frequency.monthly),
      kind: CommitmentKind.income,
      amount: 900000,
      category: 'base-in-salary',
    );

    test('CA16.5: pasado sin resolver es atrasado; omitido o pagado no', () {
      expect(
        CommitmentAgenda.overdue([rent], const [], today).map((o) => o.dueDate),
        [d('2026-11-05'), d('2026-12-05')],
      );
      final resolutions = [
        Resolution(
          id: 'r1',
          commitmentId: 'Arriendo',
          dueDate: d('2026-11-05'),
          status: ResolutionStatus.paid,
          movementId: 'm1',
        ),
        Resolution(
          id: 'r2',
          commitmentId: 'Arriendo',
          dueDate: d('2026-12-05'),
          status: ResolutionStatus.skipped,
        ),
      ];
      expect(CommitmentAgenda.overdue([rent], resolutions, today), isEmpty);
      final all = CommitmentAgenda.between(
        [rent],
        resolutions,
        d('2026-11-01'),
        d('2026-12-31'),
        today,
      );
      expect(all.map((o) => o.status), [
        OccurrenceStatus.paid,
        OccurrenceStatus.skipped,
      ]);
    });

    test('próximos 30 días, ordenados por fecha', () {
      final upcoming = CommitmentAgenda.upcoming(
        [rent, salary],
        const [],
        today,
      );
      expect(upcoming.map((o) => '${o.commitment.name} ${o.dueDate}'), [
        'Sueldo 2026-12-30',
        'Arriendo 2027-01-05',
      ]);
      expect(
        upcoming.every((o) => o.status == OccurrenceStatus.pending),
        isTrue,
      );
    });

    test('hoy cuenta como pendiente, no atrasado', () {
      final due = commitment('Luz', Schedule(today, Frequency.monthly));
      expect(CommitmentAgenda.overdue([due], const [], today), isEmpty);
      expect(
        CommitmentAgenda.upcoming([due], const [], today).first.dueDate,
        today,
      );
    });

    test('CA15.2: pausado y finalizado no generan vencimientos', () {
      for (final status in [CommitmentStatus.paused, CommitmentStatus.ended]) {
        final c = rent.copyWith(status: status);
        expect(CommitmentAgenda.overdue([c], const [], today), isEmpty);
        expect(CommitmentAgenda.upcoming([c], const [], today), isEmpty);
      }
    });

    test('CA15.2: al reanudar, lo anterior a activeFrom no queda atrasado', () {
      final resumed = rent.copyWith(activeFrom: today);
      expect(CommitmentAgenda.overdue([resumed], const [], today), isEmpty);
      expect(
        CommitmentAgenda.upcoming([resumed], const [], today).first.dueDate,
        d('2027-01-05'),
      );
    });
  });

  group('Resumen del mes (D7, CA14.1)', () {
    test('suma lo que vence en el mes, sin prorratear', () {
      final weekly = commitment(
        'Feria',
        Schedule(d('2026-12-01'), Frequency.weekly),
        amount: 10000,
      );
      final annual = commitment(
        'Permiso',
        Schedule(d('2027-03-31'), Frequency.annual),
        amount: 120000,
      );
      final salary = commitment(
        'Sueldo',
        Schedule(d('2026-11-30'), Frequency.monthly),
        kind: CommitmentKind.income,
        amount: 900000,
      );
      final paused = commitment(
        'Gym',
        Schedule(d('2026-12-02'), Frequency.monthly),
        status: CommitmentStatus.paused,
      );
      final dec = CommitmentAgenda.month(
        [weekly, annual, salary, paused],
        d('2026-12-09'),
        Currency.clp,
      );
      // 5 martes en diciembre de 2026.
      expect(dec.commitments, const Money.clp(50000));
      expect(dec.expectedIncome, const Money.clp(900000));
      final mar = CommitmentAgenda.month(
        [annual],
        d('2027-03-01'),
        Currency.clp,
      );
      expect(mar.commitments, const Money.clp(120000));
    });
  });

  group('Candidatos para asociar (D6, CA16.2)', () {
    final c = commitment(
      'Luz',
      Schedule(d('2026-12-10'), Frequency.monthly),
      category: 'base-ex-utilities',
    );
    Movement m(
      String id,
      String day, {
      String cat = 'base-ex-utilities',
      MovementKind kind = MovementKind.expense,
    }) => Movement(
      id: id,
      kind: kind,
      amount: const Money.clp(30000),
      date: d(day),
      accountId: 'A',
      categoryId: cat,
    );

    test(
      'mismo tipo, sin enlace, a 7 días o menos; misma categoría primero',
      () {
        final result = CommitmentAgenda.candidates(
          c,
          d('2026-12-10'),
          [
            m('lejos', '2026-12-18'),
            m('cerca-otra', '2026-12-10', cat: 'base-ex-food'),
            m('misma', '2026-12-15'),
            m('ingreso', '2026-12-10', kind: MovementKind.income),
            m('enlazado', '2026-12-10'),
          ],
          {'enlazado'},
        );
        expect(result.map((x) => x.id), ['misma', 'cerca-otra']);
      },
    );
  });

  group('Reglas', () {
    final schedule = Schedule(d('2026-12-10'), Frequency.monthly);
    final housing = BaseCategories.all.firstWhere(
      (c) => c.id == 'base-ex-housing',
    );
    final salary = BaseCategories.all.firstWhere(
      (c) => c.id == 'base-in-salary',
    );

    CommitmentRuleViolation? check({
      CommitmentKind kind = CommitmentKind.expense,
      String name = 'Arriendo',
      int amount = 1000,
      Category? category,
      Schedule? s,
      Account? account,
      bool accountGiven = false,
    }) => CommitmentRules.validate(
      kind: kind,
      name: name,
      amount: Money.clp(amount),
      category: category ?? housing,
      schedule: s ?? schedule,
      account: account,
      accountGiven: accountGiven,
    );

    test('válido sin cuenta prevista', () => expect(check(), isNull));
    test('nombre y monto', () {
      expect(check(name: '  '), CommitmentRuleViolation.emptyName);
      expect(check(name: 'x' * 41), CommitmentRuleViolation.nameTooLong);
      expect(check(amount: 0), CommitmentRuleViolation.nonPositiveAmount);
    });
    test('categoría del tipo correcto', () {
      expect(check(category: salary), CommitmentRuleViolation.invalidCategory);
      expect(check(kind: CommitmentKind.income, category: salary), isNull);
    });
    test('personalizada de 1 a 99', () {
      expect(
        check(s: Schedule(d('2026-12-10'), Frequency.custom, every: 0)),
        CommitmentRuleViolation.invalidInterval,
      );
      expect(
        check(s: Schedule(d('2026-12-10'), Frequency.custom, every: 100)),
        CommitmentRuleViolation.invalidInterval,
      );
    });
    test('cuenta prevista desactivada', () {
      const off = Account(
        id: 'X',
        name: 'X',
        type: AccountType.cash,
        initialBalance: Money.clp(0),
        status: AccountStatus.inactive,
      );
      expect(
        check(account: off, accountGiven: true),
        CommitmentRuleViolation.inactiveAccount,
      );
    });
  });
}
