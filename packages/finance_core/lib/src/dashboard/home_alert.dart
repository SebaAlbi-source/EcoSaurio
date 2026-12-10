import 'package:meta/meta.dart';

import '../commitments/commitment_agenda.dart';
import '../time/local_date.dart';

/// Lo que Saurio comenta en Inicio (Sprint 9, D5). Hay un solo mensaje a la
/// vez; se elige por prioridad.
sealed class HomeAlert {
  const HomeAlert();

  /// Días de anticipación para avisar de un vencimiento.
  static const soonDays = 3;

  /// Elige el mensaje, en este orden: pagos atrasados; algo que vence en
  /// [soonDays] días o menos; datos que faltan (cuentas, ingreso mensual,
  /// movimientos del mes); y si nada de eso pasa y ningún presupuesto está
  /// excedido, «vas bien». Si hay un presupuesto excedido y nada más, no hay
  /// mensaje: esa tarjeta ya lo dice.
  static HomeAlert? choose({
    required LocalDate today,
    required List<Occurrence> overdue,
    required List<Occurrence> upcoming,
    required bool hasAccounts,
    required bool incomeAnswered,
    required bool hasMovementsThisMonth,
    required bool anyBudgetExceeded,
  }) {
    if (overdue.isNotEmpty) {
      return OverdueAlert(overdue.length, overdue.first);
    }
    final soon = [
      for (final o in upcoming)
        if (o.status == OccurrenceStatus.pending &&
            today.daysUntil(o.dueDate) >= 0 &&
            today.daysUntil(o.dueDate) <= soonDays)
          o,
    ]..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    if (soon.isNotEmpty) {
      return DueSoonAlert(soon.first, today.daysUntil(soon.first.dueDate));
    }
    if (!hasAccounts) return const MissingDataAlert(MissingData.accounts);
    if (!incomeAnswered) return const MissingDataAlert(MissingData.income);
    if (!hasMovementsThisMonth) {
      return const MissingDataAlert(MissingData.movements);
    }
    if (anyBudgetExceeded) return null;
    return const OnTrackAlert();
  }
}

/// Hay [count] vencimientos atrasados; [first] es el más antiguo.
@immutable
final class OverdueAlert extends HomeAlert {
  const OverdueAlert(this.count, this.first);

  final int count;
  final Occurrence first;
}

/// [occurrence] vence en [daysLeft] días (0 = hoy).
@immutable
final class DueSoonAlert extends HomeAlert {
  const DueSoonAlert(this.occurrence, this.daysLeft);

  final Occurrence occurrence;
  final int daysLeft;
}

enum MissingData { accounts, income, movements }

@immutable
final class MissingDataAlert extends HomeAlert {
  const MissingDataAlert(this.missing);

  final MissingData missing;
}

/// Nada atrasado, nada urgente, datos al día y presupuestos en regla.
@immutable
final class OnTrackAlert extends HomeAlert {
  const OnTrackAlert();
}
