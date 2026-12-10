import 'package:meta/meta.dart';

import '../money/currency.dart';
import '../money/money.dart';
import '../movements/movement.dart';
import '../time/local_date.dart';
import 'commitment.dart';

enum OccurrenceStatus { pending, overdue, paid, skipped }

/// Un vencimiento concreto de un compromiso.
@immutable
final class Occurrence {
  const Occurrence({
    required this.commitment,
    required this.dueDate,
    required this.status,
    this.resolution,
  });

  final Commitment commitment;
  final LocalDate dueDate;
  final OccurrenceStatus status;
  final Resolution? resolution;
}

/// Totales estimados de un mes (D7): lo que vence en el mes calendario, sin
/// prorratear frecuencias. Son estimaciones, no movimientos.
@immutable
final class MonthEstimate {
  const MonthEstimate({
    required this.expectedIncome,
    required this.commitments,
  });

  final Money expectedIncome;
  final Money commitments;
}

/// Calendario de vencimientos (US-14, US-15, US-16).
abstract final class CommitmentAgenda {
  /// Días que cubre [upcoming] por defecto.
  static const upcomingDays = 30;

  /// Vencimientos de compromisos **activos** entre [from] y [to], con su
  /// estado a la fecha [today]. Los resueltos se incluyen con su estado.
  static List<Occurrence> between(
    Iterable<Commitment> commitments,
    Iterable<Resolution> resolutions,
    LocalDate from,
    LocalDate to,
    LocalDate today,
  ) {
    final resolved = {
      for (final r in resolutions) (r.commitmentId, r.dueDate): r,
    };
    final result = <Occurrence>[];
    for (final c in commitments.where((c) => c.isActive)) {
      final start = c.activeFrom.isAfter(from) ? c.activeFrom : from;
      for (final due in c.schedule.dueDatesBetween(start, to)) {
        final r = resolved[(c.id, due)];
        final status = switch (r?.status) {
          ResolutionStatus.paid => OccurrenceStatus.paid,
          ResolutionStatus.skipped => OccurrenceStatus.skipped,
          null =>
            due.isBefore(today)
                ? OccurrenceStatus.overdue
                : OccurrenceStatus.pending,
        };
        result.add(
          Occurrence(
            commitment: c,
            dueDate: due,
            status: status,
            resolution: r,
          ),
        );
      }
    }
    result.sort((a, b) {
      final byDate = a.dueDate.compareTo(b.dueDate);
      return byDate != 0
          ? byDate
          : a.commitment.name.compareTo(b.commitment.name);
    });
    return result;
  }

  /// Atrasados: vencimientos anteriores a [today] sin resolver (D3).
  static List<Occurrence> overdue(
    Iterable<Commitment> commitments,
    Iterable<Resolution> resolutions,
    LocalDate today,
  ) {
    final active = commitments.where((c) => c.isActive).toList();
    if (active.isEmpty) return const [];
    final earliest = active
        .map((c) => c.activeFrom)
        .reduce((a, b) => a.isBefore(b) ? a : b);
    return between(
      active,
      resolutions,
      earliest,
      today.addDays(-1),
      today,
    ).where((o) => o.status == OccurrenceStatus.overdue).toList();
  }

  /// Pendientes desde [today] hasta [today] + [days] días.
  static List<Occurrence> upcoming(
    Iterable<Commitment> commitments,
    Iterable<Resolution> resolutions,
    LocalDate today, {
    int days = upcomingDays,
  }) => between(
    commitments,
    resolutions,
    today,
    today.addDays(days),
    today,
  ).where((o) => o.status == OccurrenceStatus.pending).toList();

  /// Estimación del mes calendario de [anyDay] (D7).
  static MonthEstimate month(
    Iterable<Commitment> commitments,
    LocalDate anyDay,
    Currency currency,
  ) {
    final first = LocalDate(anyDay.year, anyDay.month, 1);
    final last = LocalDate(
      anyDay.year,
      anyDay.month,
      LocalDate.daysInMonth(anyDay.year, anyDay.month),
    );
    final occurrences = between(commitments, const [], first, last, first);
    Money sum(CommitmentKind kind) => Money.sum(
      occurrences
          .where((o) => o.commitment.kind == kind)
          .map((o) => o.commitment.estimatedAmount),
      currency,
    );
    return MonthEstimate(
      expectedIncome: sum(CommitmentKind.income),
      commitments: sum(CommitmentKind.expense),
    );
  }

  /// Suma estimada de los vencimientos del tipo [kind] en el mes de
  /// [anyDay] que siguen sin resolver (pendientes o atrasados) a la fecha
  /// [today]. Lo pagado u omitido no cuenta.
  static Money unresolvedInMonth(
    Iterable<Commitment> commitments,
    Iterable<Resolution> resolutions,
    LocalDate anyDay,
    LocalDate today,
    CommitmentKind kind,
    Currency currency,
  ) => Money.sum(
    between(
          commitments.where((c) => c.kind == kind),
          resolutions,
          anyDay.firstOfMonth,
          anyDay.lastOfMonth,
          today,
        )
        .where(
          (o) =>
              o.status == OccurrenceStatus.pending ||
              o.status == OccurrenceStatus.overdue,
        )
        .map((o) => o.commitment.estimatedAmount),
    currency,
  );

  /// Movimientos que se pueden asociar a un vencimiento (D6): confirmados,
  /// del mismo tipo, sin enlace, a [maxDays] días o menos. Los de la misma
  /// categoría primero, luego los más cercanos a la fecha.
  static List<Movement> candidates(
    Commitment commitment,
    LocalDate dueDate,
    Iterable<Movement> movements,
    Set<String> linkedMovementIds, {
    int maxDays = 7,
  }) {
    final kind = commitment.kind == CommitmentKind.income
        ? MovementKind.income
        : MovementKind.expense;
    final result = movements
        .where(
          (m) =>
              m.kind == kind &&
              m.isConfirmed &&
              !linkedMovementIds.contains(m.id) &&
              dueDate.daysUntil(m.date).abs() <= maxDays,
        )
        .toList();
    int score(Movement m) =>
        (m.categoryId == commitment.categoryId ? 0 : 100) +
        dueDate.daysUntil(m.date).abs();
    result.sort((a, b) => score(a).compareTo(score(b)));
    return result;
  }
}

/// Etiqueta de estado de un vencimiento para la tarjeta de pago pendiente
/// (Sprint 8, D3).
enum DueLabel {
  /// Venció y no se resolvió.
  overdue,

  /// Vence hoy.
  dueToday,

  /// Vence dentro de [DueStatus.soonDays] días.
  dueSoon,

  /// Pagado o recibido.
  paid,

  /// Omitido.
  skipped,

  /// Falta más de [DueStatus.soonDays] días: sin etiqueta.
  later,
}

/// Estado visible de un vencimiento a la fecha de hoy (D3).
@immutable
final class DueStatus {
  const DueStatus._(this.label, this.daysLeft);

  /// Días hasta el vencimiento que cuentan como «pronto».
  static const soonDays = 7;

  /// Calcula el estado de [occurrence] a la fecha [today].
  factory DueStatus.of(Occurrence occurrence, LocalDate today) {
    final days = today.daysUntil(occurrence.dueDate);
    final label = switch (occurrence.status) {
      OccurrenceStatus.paid => DueLabel.paid,
      OccurrenceStatus.skipped => DueLabel.skipped,
      OccurrenceStatus.overdue => DueLabel.overdue,
      OccurrenceStatus.pending when days < 0 => DueLabel.overdue,
      OccurrenceStatus.pending when days == 0 => DueLabel.dueToday,
      OccurrenceStatus.pending when days <= soonDays => DueLabel.dueSoon,
      OccurrenceStatus.pending => DueLabel.later,
    };
    return DueStatus._(label, days);
  }

  final DueLabel label;

  /// Días hasta el vencimiento; negativo si ya pasó.
  final int daysLeft;

  /// Orden de las tarjetas: atrasados primero, luego hoy, pronto, más
  /// adelante y al final los resueltos.
  int get priority => switch (label) {
    DueLabel.overdue => 0,
    DueLabel.dueToday => 1,
    DueLabel.dueSoon => 2,
    DueLabel.later => 3,
    DueLabel.paid => 4,
    DueLabel.skipped => 5,
  };

  /// Ordena [occurrences] por [priority] y luego por fecha y nombre, sin
  /// cambiar la lista original.
  static List<Occurrence> sortForCards(
    Iterable<Occurrence> occurrences,
    LocalDate today,
  ) {
    final list = occurrences.toList();
    list.sort((a, b) {
      final byPriority = DueStatus.of(
        a,
        today,
      ).priority.compareTo(DueStatus.of(b, today).priority);
      if (byPriority != 0) return byPriority;
      final byDate = a.dueDate.compareTo(b.dueDate);
      return byDate != 0
          ? byDate
          : a.commitment.name.compareTo(b.commitment.name);
    });
    return list;
  }
}
