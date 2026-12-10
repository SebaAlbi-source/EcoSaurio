import 'package:finance_core/finance_core.dart';
import 'package:test/test.dart';

LocalDate d(String iso) => LocalDate.parse(iso);

Occurrence occurrence(String name, String due, OccurrenceStatus status) =>
    Occurrence(
      commitment: Commitment(
        id: name,
        kind: CommitmentKind.expense,
        name: name,
        categoryId: 'base-ex-housing',
        estimatedAmount: const Money.clp(10000),
        schedule: Schedule(d(due), Frequency.monthly),
        activeFrom: d(due),
        status: CommitmentStatus.active,
      ),
      dueDate: d(due),
      status: status,
    );

void main() {
  final today = d('2026-12-10');

  DueStatus of(String due, [OccurrenceStatus s = OccurrenceStatus.pending]) =>
      DueStatus.of(occurrence('x', due, s), today);

  group('Estado de un pago pendiente (Sprint 8, D3)', () {
    test('atrasado, hoy, pronto y más adelante', () {
      expect(
        of('2026-12-09', OccurrenceStatus.overdue).label,
        DueLabel.overdue,
      );
      expect(of('2026-12-09').label, DueLabel.overdue);
      expect(of('2026-12-10').label, DueLabel.dueToday);
      expect(of('2026-12-11').label, DueLabel.dueSoon);
      expect(of('2026-12-17').label, DueLabel.dueSoon);
      expect(of('2026-12-18').label, DueLabel.later);
    });

    test('días restantes, negativos si ya pasó', () {
      expect(of('2026-12-13').daysLeft, 3);
      expect(of('2026-12-07', OccurrenceStatus.overdue).daysLeft, -3);
      expect(of('2027-01-01').daysLeft, 22);
    });

    test('resueltos: pagado y omitido, aunque la fecha haya pasado', () {
      expect(of('2026-12-01', OccurrenceStatus.paid).label, DueLabel.paid);
      expect(of('2026-12-20', OccurrenceStatus.paid).label, DueLabel.paid);
      expect(
        of('2026-12-01', OccurrenceStatus.skipped).label,
        DueLabel.skipped,
      );
    });

    test('orden de tarjetas: atrasados, hoy, pronto, después, resueltos', () {
      final sorted = DueStatus.sortForCards([
        occurrence('pagado', '2026-12-01', OccurrenceStatus.paid),
        occurrence('lejos', '2026-12-30', OccurrenceStatus.pending),
        occurrence('pronto', '2026-12-12', OccurrenceStatus.pending),
        occurrence('hoy', '2026-12-10', OccurrenceStatus.pending),
        occurrence('atrasado-b', '2026-12-05', OccurrenceStatus.overdue),
        occurrence('atrasado-a', '2026-12-05', OccurrenceStatus.overdue),
        occurrence('omitido', '2026-12-02', OccurrenceStatus.skipped),
      ], today);
      expect(sorted.map((o) => o.commitment.name), [
        'atrasado-a',
        'atrasado-b',
        'hoy',
        'pronto',
        'lejos',
        'pagado',
        'omitido',
      ]);
    });
  });
}
