import 'package:meta/meta.dart';

import '../money/money.dart';
import '../time/local_date.dart';

/// Ingreso esperado o compromiso (gasto esperado). Ninguno afecta saldos
/// hasta que se confirma un pago (RN-002, RN-003).
enum CommitmentKind { income, expense }

enum CommitmentStatus {
  active,

  /// No genera vencimientos mientras esté pausado.
  paused,

  /// No genera más vencimientos; conserva su historial.
  ended,
}

/// Frecuencias de RF-006. [custom] usa [Schedule.every] y [Schedule.unit].
enum Frequency {
  once,
  weekly,

  /// Cada 2 semanas.
  biweekly,
  monthly,
  bimonthly,
  quarterly,
  semiannual,
  annual,
  custom,
}

enum ScheduleUnit { day, week, month }

/// Calendario de un compromiso: primer vencimiento y cada cuánto se repite.
@immutable
final class Schedule {
  const Schedule._(this.firstDue, this.frequency, this.every, this.unit);

  factory Schedule(
    LocalDate firstDue,
    Frequency frequency, {
    int every = 1,
    ScheduleUnit unit = ScheduleUnit.month,
  }) => switch (frequency) {
    Frequency.once => Schedule._(firstDue, frequency, 1, ScheduleUnit.day),
    Frequency.weekly => Schedule._(firstDue, frequency, 1, ScheduleUnit.week),
    Frequency.biweekly => Schedule._(firstDue, frequency, 2, ScheduleUnit.week),
    Frequency.monthly => Schedule._(firstDue, frequency, 1, ScheduleUnit.month),
    Frequency.bimonthly => Schedule._(
      firstDue,
      frequency,
      2,
      ScheduleUnit.month,
    ),
    Frequency.quarterly => Schedule._(
      firstDue,
      frequency,
      3,
      ScheduleUnit.month,
    ),
    Frequency.semiannual => Schedule._(
      firstDue,
      frequency,
      6,
      ScheduleUnit.month,
    ),
    Frequency.annual => Schedule._(firstDue, frequency, 12, ScheduleUnit.month),
    Frequency.custom => Schedule._(firstDue, frequency, every, unit),
  };

  final LocalDate firstDue;
  final Frequency frequency;

  /// Cada cuántas [unit] se repite (1 a 99 en personalizada).
  final int every;
  final ScheduleUnit unit;

  /// El vencimiento número [n] (0 = el primero). Los mensuales se calculan
  /// siempre desde el primero, así el 31 vuelve a ser 31 tras un febrero.
  /// Próxima fecha con el día [day] del mes desde [today] (incluido); en
  /// meses más cortos, el último día. Sirve para un primer vencimiento
  /// mensual (onboarding, Sprint 9).
  static LocalDate nextMonthlyDue(LocalDate today, int day) {
    LocalDate dayIn(int year, int month) {
      final last = LocalDate(year, month, 1).addMonths(1).addDays(-1).day;
      return LocalDate(year, month, day > last ? last : day);
    }

    final thisMonth = dayIn(today.year, today.month);
    if (!thisMonth.isBefore(today)) return thisMonth;
    final next = LocalDate(today.year, today.month, 1).addMonths(1);
    return dayIn(next.year, next.month);
  }

  LocalDate dueAt(int n) => switch (unit) {
    ScheduleUnit.day => firstDue.addDays(n * every),
    ScheduleUnit.week => firstDue.addDays(n * every * 7),
    ScheduleUnit.month => firstDue.addMonths(n * every),
  };

  /// Vencimientos dentro de [from]..[to], ambos incluidos.
  Iterable<LocalDate> dueDatesBetween(LocalDate from, LocalDate to) sync* {
    if (frequency == Frequency.once) {
      if (!firstDue.isBefore(from) && !firstDue.isAfter(to)) yield firstDue;
      return;
    }
    // Salta directo cerca de [from] para no recorrer años de vencimientos.
    var n = 0;
    if (from.isAfter(firstDue)) {
      final approxDays = firstDue.daysUntil(from);
      final step = switch (unit) {
        ScheduleUnit.day => every,
        ScheduleUnit.week => every * 7,
        ScheduleUnit.month => every * 31,
      };
      n = approxDays ~/ step;
      if (n > 0) n -= 1;
    }
    while (true) {
      final due = dueAt(n);
      if (due.isAfter(to)) return;
      if (!due.isBefore(from)) yield due;
      n++;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is Schedule &&
      other.firstDue == firstDue &&
      other.frequency == frequency &&
      other.every == every &&
      other.unit == unit;

  @override
  int get hashCode => Object.hash(firstDue, frequency, every, unit);
}

@immutable
final class Commitment {
  const Commitment({
    required this.id,
    required this.kind,
    required this.name,
    required this.categoryId,
    required this.estimatedAmount,
    required this.schedule,
    required this.activeFrom,
    this.accountId,
    this.status = CommitmentStatus.active,
  });

  final String id;
  final CommitmentKind kind;
  final String name;
  final String categoryId;

  /// Estimación. El pago real puede ser distinto (D2).
  final Money estimatedAmount;
  final Schedule schedule;

  /// Vencimientos anteriores a esta fecha no se consideran (al reanudar una
  /// pausa se mueve a la fecha de reanudación para no crear atrasados).
  final LocalDate activeFrom;
  final String? accountId;
  final CommitmentStatus status;

  bool get isActive => status == CommitmentStatus.active;

  Commitment copyWith({
    String? name,
    String? categoryId,
    Money? estimatedAmount,
    Schedule? schedule,
    LocalDate? activeFrom,
    String? accountId,
    bool clearAccount = false,
    CommitmentStatus? status,
  }) => Commitment(
    id: id,
    kind: kind,
    name: name ?? this.name,
    categoryId: categoryId ?? this.categoryId,
    estimatedAmount: estimatedAmount ?? this.estimatedAmount,
    schedule: schedule ?? this.schedule,
    activeFrom: activeFrom ?? this.activeFrom,
    accountId: clearAccount ? null : (accountId ?? this.accountId),
    status: status ?? this.status,
  );

  @override
  bool operator ==(Object other) =>
      other is Commitment &&
      other.id == id &&
      other.kind == kind &&
      other.name == name &&
      other.categoryId == categoryId &&
      other.estimatedAmount == estimatedAmount &&
      other.schedule == schedule &&
      other.activeFrom == activeFrom &&
      other.accountId == accountId &&
      other.status == status;

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    name,
    categoryId,
    estimatedAmount,
    schedule,
    activeFrom,
    accountId,
    status,
  );
}

enum ResolutionStatus { paid, skipped }

/// Lo que el usuario hizo con un vencimiento: pagarlo (con su movimiento) u
/// omitirlo. Los vencimientos sin resolución no se guardan.
@immutable
final class Resolution {
  const Resolution({
    required this.id,
    required this.commitmentId,
    required this.dueDate,
    required this.status,
    this.movementId,
  });

  final String id;
  final String commitmentId;
  final LocalDate dueDate;
  final ResolutionStatus status;

  /// Movimiento que pagó el vencimiento. Nulo si se omitió.
  final String? movementId;

  @override
  bool operator ==(Object other) =>
      other is Resolution &&
      other.id == id &&
      other.commitmentId == commitmentId &&
      other.dueDate == dueDate &&
      other.status == status &&
      other.movementId == movementId;

  @override
  int get hashCode =>
      Object.hash(id, commitmentId, dueDate, status, movementId);
}
