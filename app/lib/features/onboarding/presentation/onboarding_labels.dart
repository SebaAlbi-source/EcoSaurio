import 'package:finance_core/finance_core.dart';

import '../../commitments/presentation/commitment_labels.dart';

/// Textos de error del onboarding (Sprint 9).
abstract final class OnboardingLabels {
  static String violation(Object violation) => switch (violation) {
    MonthlyIncomeViolation.negativeTotal => 'El ingreso no puede ser negativo.',
    MonthlyIncomeViolation.emptyPartName => 'Cada parte necesita un nombre.',
    MonthlyIncomeViolation.partNameTooLong =>
      'Un nombre puede tener hasta ${CommitmentRules.maxNameLength} '
          'caracteres.',
    MonthlyIncomeViolation.nonPositivePart =>
      'Cada parte debe ser mayor que 0.',
    MonthlyIncomeViolation.duplicatePartName =>
      'Hay dos partes con el mismo nombre.',
    MonthlyIncomeViolation.invalidPayDay => 'El día debe ser de 1 a 31.',
    CommitmentRuleViolation v => CommitmentLabels.violation(v),
    _ => 'No se pudo guardar. Intenta de nuevo.',
  };
}
