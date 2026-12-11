import 'package:finance_core/finance_core.dart';

import '../../../core/formatting/money_format.dart';

/// Frases de Saurio del dinoanálisis (CHARACTER_VOICE 6.8 y 6.10). Los
/// nombres y montos vienen de `MonthAnalysis`.
abstract final class AnalysisLabels {
  static const intro = 'Dinoanálisis del mes listo.';
  static const introPast = 'Dinoanálisis listo.';

  /// `missing.analysis.1`.
  static const missingHistory =
      'Para un dinoanálisis necesito un poco más de historia. Sigue '
      'registrando y te cuento.';
  static const noExpenses = 'No hay gastos en este período todavía.';
  static const noChanges =
      'Ninguna categoría cambió mucho respecto del mes pasado.';
  static const noIdea =
      'Por ahora no veo una categoría variable donde proponerte un ahorro.';

  /// `saving.top.1`, con el mes en curso o uno cerrado.
  static String top(String category, {required bool currentMonth}) =>
      'Tu categoría con más gasto ${currentMonth ? 'este mes' : 'ese mes'} '
      'fue $category. Solo para que lo tengas a la vista.';

  static String topDetail(CategoryShare share) =>
      '${MoneyFormat.format(share.amount)} · ${share.percent} % de lo que '
      'gastaste';

  /// `saving.compare.1` (subió) y `saving.compare.2` (bajó).
  static String change(String category, CategoryChange change) {
    final amount = MoneyFormat.format(change.difference.abs());
    return change.increased
        ? 'Dinoanálisis: $category subió $amount respecto del mes pasado. '
              '¿Quieres ver el detalle?'
        : 'En $category gastaste $amount menos que el mes pasado. '
              'Dinoahorro conseguido.';
  }

  static String changeDetail(CategoryChange change) {
    final before = MoneyFormat.format(change.previous);
    final now = MoneyFormat.format(change.current);
    final percent = change.percent;
    return change.isNew
        ? 'Nueva: $before → $now'
        : '$before → $now · ${change.increased ? '+' : '−'}$percent %';
  }

  /// `saving.idea.1`.
  static String idea(String category, SavingIdea idea) =>
      'Si bajas $category un ${MonthComparison.ideaPercent} %, serían '
      '${MoneyFormat.format(idea.amount)} al mes. Es una idea, no una tarea.';

  static String ideaDetail(SavingIdea idea) =>
      'Estimado sobre ${MoneyFormat.format(idea.base)} gastados el mes '
      'pasado.';

  // Dinolujos (RN-015, CHARACTER_VOICE 6.9 y 7).

  /// `treat.available.1` y `.2`, alternados por día.
  static String treat(Money amount, LocalDate today) {
    final value = MoneyFormat.format(amount);
    return today.day.isOdd
        ? 'Con tus compromisos y metas cubiertos, te quedan $value para '
              'dinolujos este mes.'
        : 'Hice las cuentas: puedes darte un gusto de hasta $value sin tocar '
              'lo planeado.';
  }

  /// `treat.none.1`.
  static const noTreats =
      'Este mes no quedan dinolujos después de tus compromisos. El próximo '
      'vemos de nuevo.';
  static const treatNeedsAccounts =
      'Agrega tus cuentas y calculo tus dinolujos con tu saldo real.';
  static const howCalculated = '¿Cómo se calculó?';
}
