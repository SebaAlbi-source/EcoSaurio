import 'package:finance_core/finance_core.dart';

import '../../../core/companions/character_pose.dart';
import '../../../core/formatting/date_format.dart';
import '../../../core/formatting/money_format.dart';

/// Lo que dice Saurio en Inicio para cada [HomeAlert] (Sprint 9, D5). Los
/// montos y nombres salen del vencimiento; no se inventa ninguno (CA9.10).
abstract final class HomeAlertLabels {
  static const missingAccounts =
      'Agrega tus cuentas y calculo el disponible con tu saldo real.';
  static const missingIncome =
      'Cuéntame cuánto te llega al mes y estimo mejor lo que te queda.';
  static const missingMovements =
      'Aún no anotas movimientos este mes. Cuando lo hagas, te digo cómo vas.';
  static const onTrack =
      '¡Vas bien! Nada atrasado y tus presupuestos en regla. '
      'Dinoanálisis completo.';

  static String text(HomeAlert alert) => switch (alert) {
    OverdueAlert(count: 1, :final first) =>
      '${first.commitment.name} venció el ${DateText.short(first.dueDate)}. '
          'Si ya lo resolviste, márcalo y lo saco de la cuenta.',
    OverdueAlert(:final count, :final first) =>
      'Tienes $count vencimientos atrasados; el más antiguo es '
          '${first.commitment.name}, del ${DateText.short(first.dueDate)}.',
    DueSoonAlert(:final occurrence, :final daysLeft) =>
      '${occurrence.commitment.name} '
          '(${MoneyFormat.format(occurrence.commitment.estimatedAmount)} '
          'estimado) ${_when(daysLeft)}.',
    MissingDataAlert(missing: MissingData.accounts) => missingAccounts,
    MissingDataAlert(missing: MissingData.income) => missingIncome,
    MissingDataAlert(missing: MissingData.movements) => missingMovements,
    OnTrackAlert() => onTrack,
  };

  static String _when(int daysLeft) => switch (daysLeft) {
    0 => 'vence hoy',
    1 => 'vence mañana',
    _ => 'vence en $daysLeft días',
  };

  static CharacterPose pose(HomeAlert alert) => switch (alert) {
    OverdueAlert() || DueSoonAlert() => CharacterPose.saurioCalendar,
    MissingDataAlert() => CharacterPose.saurioIdea,
    OnTrackAlert() => CharacterPose.saurioSparkle,
  };

  /// Acción sugerida: texto del botón y ruta. Nula si no hay acción.
  static (String, String)? action(HomeAlert alert) => switch (alert) {
    OverdueAlert() ||
    DueSoonAlert() => ('Ver pagos pendientes', '/movements?tab=payments'),
    MissingDataAlert(missing: MissingData.accounts) => (
      'Agregar cuenta',
      '/accounts/new',
    ),
    MissingDataAlert(missing: MissingData.income) => (
      'Contarle a Eco',
      '/onboarding/steps',
    ),
    MissingDataAlert(missing: MissingData.movements) => (
      'Ir a Movimientos',
      '/movements',
    ),
    OnTrackAlert() => null,
  };
}
