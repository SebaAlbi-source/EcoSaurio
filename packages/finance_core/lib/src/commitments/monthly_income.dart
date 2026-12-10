import 'package:meta/meta.dart';

import '../money/currency.dart';
import '../money/money.dart';
import '../time/local_date.dart';
import 'commitment.dart';
import 'commitment_rules.dart';

/// Una parte del ingreso mensual (sueldo, arriendo, pensión…).
@immutable
final class IncomePart {
  const IncomePart(this.name, this.amount);

  final String name;
  final Money amount;
}

enum MonthlyIncomeViolation {
  /// El total no puede ser negativo (0 sí se acepta).
  negativeTotal,

  /// Una parte sin nombre.
  emptyPartName,

  /// Una parte con más de [CommitmentRules.maxNameLength] caracteres.
  partNameTooLong,

  /// Una parte en 0 o negativa.
  nonPositivePart,

  /// Dos partes con el mismo nombre.
  duplicatePartName,

  /// Día de pago fuera de 1 a 31.
  invalidPayDay,
}

/// Ingreso mensual estimado (RN-002b, Sprint 9).
///
/// Es obligatorio en el onboarding y acepta 0. Puede ser un total o un
/// desglose en partes: con desglose, el total **es** la suma de las partes y
/// no se guarda aparte, así no hay doble conteo. Cada parte se guarda como un
/// ingreso esperado mensual; nada de esto suma a saldos hasta que se
/// confirma que llegó (RN-002).
@immutable
final class MonthlyIncomePlan {
  /// Un solo total, sin desglose.
  const MonthlyIncomePlan.total(Money total, {required this.payDay})
    : _total = total,
      parts = const [];

  /// Desglose en partes; el total es su suma.
  const MonthlyIncomePlan.breakdown(this.parts, {required this.payDay})
    : _total = null;

  /// Nombre del ingreso esperado cuando no hay desglose.
  static const singleSourceName = 'Ingreso mensual';

  /// Día de pago por defecto (D2): fin de mes.
  static const defaultPayDay = 30;

  final Money? _total;
  final List<IncomePart> parts;

  /// Día del mes en que llega; en meses más cortos, el último día.
  final int payDay;

  bool get hasBreakdown => _total == null;

  Money get total => hasBreakdown
      ? Money.sum(parts.map((p) => p.amount), Currency.clp)
      : _total!;

  MonthlyIncomeViolation? validate() {
    if (payDay < 1 || payDay > 31) return MonthlyIncomeViolation.invalidPayDay;
    if (!hasBreakdown) {
      return _total!.isNegative ? MonthlyIncomeViolation.negativeTotal : null;
    }
    final names = <String>{};
    for (final part in parts) {
      final name = CommitmentRules.normalizeName(part.name);
      if (name.isEmpty) return MonthlyIncomeViolation.emptyPartName;
      if (name.length > CommitmentRules.maxNameLength) {
        return MonthlyIncomeViolation.partNameTooLong;
      }
      if (!part.amount.isPositive) {
        return MonthlyIncomeViolation.nonPositivePart;
      }
      if (!names.add(name.toLowerCase())) {
        return MonthlyIncomeViolation.duplicatePartName;
      }
    }
    return null;
  }

  /// Los ingresos esperados que se crean: una por parte, o uno solo con el
  /// total. Con total 0 (o sin partes) no se crea ninguno.
  List<IncomePart> get sources {
    if (hasBreakdown) {
      return [
        for (final p in parts)
          IncomePart(CommitmentRules.normalizeName(p.name), p.amount),
      ];
    }
    return _total!.isPositive
        ? [IncomePart(singleSourceName, _total)]
        : const [];
  }

  /// Primer vencimiento desde [today]: el [payDay] de este mes si aún no
  /// pasa, si no el del mes siguiente.
  LocalDate firstDue(LocalDate today) => Schedule.nextMonthlyDue(today, payDay);
}
