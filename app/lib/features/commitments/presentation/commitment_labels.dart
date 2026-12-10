import 'package:finance_core/finance_core.dart';

/// Textos en español para compromisos.
abstract final class CommitmentLabels {
  static String frequency(Frequency f) => switch (f) {
    Frequency.once => 'Una vez',
    Frequency.weekly => 'Semanal',
    Frequency.biweekly => 'Quincenal (cada 2 semanas)',
    Frequency.monthly => 'Mensual',
    Frequency.bimonthly => 'Bimestral',
    Frequency.quarterly => 'Trimestral',
    Frequency.semiannual => 'Semestral',
    Frequency.annual => 'Anual',
    Frequency.custom => 'Personalizada',
  };

  static String unit(ScheduleUnit u) => switch (u) {
    ScheduleUnit.day => 'días',
    ScheduleUnit.week => 'semanas',
    ScheduleUnit.month => 'meses',
  };

  static String schedule(Schedule s) => s.frequency == Frequency.custom
      ? 'Cada ${s.every} ${unit(s.unit)}'
      : frequency(s.frequency);

  static String status(CommitmentStatus s) => switch (s) {
    CommitmentStatus.active => 'Activo',
    CommitmentStatus.paused => 'Pausado',
    CommitmentStatus.ended => 'Finalizado',
  };

  static String kind(CommitmentKind k) =>
      k == CommitmentKind.income ? 'ingreso esperado' : 'pago pendiente';

  static String violation(CommitmentRuleViolation v) => switch (v) {
    CommitmentRuleViolation.emptyName => 'Escribe un nombre.',
    CommitmentRuleViolation.nameTooLong =>
      'El nombre puede tener hasta ${CommitmentRules.maxNameLength} caracteres.',
    CommitmentRuleViolation.nonPositiveAmount =>
      'El monto estimado debe ser mayor que cero.',
    CommitmentRuleViolation.invalidCategory => 'Elige una categoría.',
    CommitmentRuleViolation.inactiveAccount =>
      'La cuenta prevista está desactivada.',
    CommitmentRuleViolation.invalidInterval =>
      'Elige un intervalo entre 1 y ${CommitmentRules.maxEvery}.',
    CommitmentRuleViolation.alreadyResolved =>
      'Este vencimiento ya está resuelto.',
    CommitmentRuleViolation.movementAlreadyLinked =>
      'Ese movimiento ya está asociado a otro vencimiento.',
    CommitmentRuleViolation.movementNotEligible =>
      'Ese movimiento no corresponde a este pago pendiente.',
  };

  /// Etiqueta de estado de una tarjeta de pago pendiente (Sprint 8, D3).
  /// Nula cuando falta más de una semana.
  static String? due(DueStatus status, {required bool income}) =>
      switch (status.label) {
        DueLabel.overdue => 'Atrasado',
        DueLabel.dueToday => income ? 'Llega hoy' : 'Vence hoy',
        DueLabel.dueSoon when status.daysLeft == 1 =>
          income ? 'Llega mañana' : 'Vence mañana',
        DueLabel.dueSoon =>
          '${income ? 'Llega' : 'Vence'} en ${status.daysLeft} días',
        DueLabel.paid => income ? 'Recibido' : 'Pagado',
        DueLabel.skipped => 'Omitido',
        DueLabel.later => null,
      };

  /// Botón de la tarjeta para marcar un vencimiento como resuelto.
  static String resolveAction({required bool income}) =>
      income ? 'Ya llegó' : 'Ya lo pagué';
}
