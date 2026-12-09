import 'package:meta/meta.dart';

import '../categories/category.dart';
import '../money/currency.dart';
import '../money/money.dart';
import '../text/text_key.dart';
import '../time/local_date.dart';
import 'movement.dart';

/// Tipos que se pueden filtrar en el historial.
enum MovementFilterKind { income, expense, transfer }

/// Filtros combinables del historial (US-09). Un campo nulo no filtra.
@immutable
final class MovementFilter {
  const MovementFilter({
    this.from,
    this.to,
    this.accountId,
    this.categoryId,
    this.kinds = const {},
    this.text = '',
  });

  final LocalDate? from;
  final LocalDate? to;
  final String? accountId;
  final String? categoryId;

  /// Vacío = todos los tipos.
  final Set<MovementFilterKind> kinds;
  final String text;

  bool get isEmpty =>
      from == null &&
      to == null &&
      accountId == null &&
      categoryId == null &&
      kinds.isEmpty &&
      text.trim().isEmpty;
}

/// Totales de un conjunto de movimientos, sin transferencias (RN-007).
@immutable
final class MovementTotals {
  const MovementTotals({required this.income, required this.expense});

  final Money income;
  final Money expense;

  Money get net => income - expense;
}

abstract final class MovementQuery {
  /// Más recientes primero: por fecha y, a igual fecha, el último registrado.
  static int newestFirst(Movement a, Movement b) {
    final byDate = b.date.compareTo(a.date);
    if (byDate != 0) return byDate;
    final byRecorded = b.recordedAt.compareTo(a.recordedAt);
    if (byRecorded != 0) return byRecorded;
    return b.id.compareTo(a.id);
  }

  /// Aplica [filter] y ordena. [categories] da el nombre para la búsqueda.
  static List<Movement> apply(
    Iterable<Movement> movements,
    MovementFilter filter, {
    Map<String, Category> categories = const {},
  }) {
    final needle = TextKey.search(filter.text);
    bool matches(Movement m) {
      if (filter.from != null && m.date.isBefore(filter.from!)) return false;
      if (filter.to != null && m.date.isAfter(filter.to!)) return false;
      if (filter.accountId != null && m.accountId != filter.accountId) {
        return false;
      }
      if (filter.categoryId != null && m.categoryId != filter.categoryId) {
        return false;
      }
      if (filter.kinds.isNotEmpty && !filter.kinds.contains(_filterKind(m))) {
        return false;
      }
      if (needle.isNotEmpty) {
        final haystack = [
          m.description ?? '',
          categories[m.categoryId]?.name ?? '',
        ].map(TextKey.search).join(' ');
        if (!haystack.contains(needle)) return false;
      }
      return true;
    }

    return movements.where(matches).toList()..sort(newestFirst);
  }

  /// Ingresos y gastos confirmados de [movements]; ignora transferencias.
  static MovementTotals totals(
    Iterable<Movement> movements,
    Currency currency,
  ) {
    final confirmed = movements.where(
      (m) => m.isConfirmed && m.amount.currency == currency,
    );
    return MovementTotals(
      income: Money.sum(
        confirmed
            .where((m) => m.kind == MovementKind.income)
            .map((m) => m.amount),
        currency,
      ),
      expense: Money.sum(
        confirmed
            .where((m) => m.kind == MovementKind.expense)
            .map((m) => m.amount),
        currency,
      ),
    );
  }

  static MovementFilterKind _filterKind(Movement m) => switch (m.kind) {
    MovementKind.income => MovementFilterKind.income,
    MovementKind.expense => MovementFilterKind.expense,
    MovementKind.transferOut ||
    MovementKind.transferIn => MovementFilterKind.transfer,
  };
}
