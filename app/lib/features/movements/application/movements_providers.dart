import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/persistence/clock.dart';
import '../../../core/persistence/database_provider.dart';
import '../../../core/persistence/today.dart';
import '../../accounts/application/accounts_providers.dart';
import '../../categories/application/categories_providers.dart';
import '../data/drift_movement_repository.dart';
import 'movements_service.dart';

final movementRepositoryProvider = Provider<MovementRepository>(
  (ref) => DriftMovementRepository(
    ref.watch(appDatabaseProvider).requireValue,
    clock: ref.watch(clockProvider),
  ),
);

final movementsServiceProvider = Provider<MovementsService>(
  (ref) => MovementsService(
    ref.watch(movementRepositoryProvider),
    ref.watch(accountRepositoryProvider),
    ref.watch(categoryRepositoryProvider),
    newId: const Uuid().v7,
    today: ref.watch(todayProvider),
  ),
);

/// Todos los movimientos no eliminados.
final movementsStreamProvider = StreamProvider<List<Movement>>(
  (ref) => ref.watch(movementRepositoryProvider).watchAll(),
);

/// Filtro activo del historial.
final movementFilterProvider =
    NotifierProvider<MovementFilterNotifier, MovementFilter>(
      MovementFilterNotifier.new,
    );

class MovementFilterNotifier extends Notifier<MovementFilter> {
  @override
  MovementFilter build() => const MovementFilter();

  void set(MovementFilter filter) => state = filter;
}

/// Una fila del historial, con lo necesario para mostrarla.
class MovementEntry {
  const MovementEntry({
    required this.movement,
    required this.accountName,
    this.categoryName,
    this.counterpartName,
  });

  final Movement movement;
  final String accountName;
  final String? categoryName;

  /// En transferencias, la otra cuenta.
  final String? counterpartName;
}

/// Historial filtrado y sus totales. Los cálculos vienen de `finance_core`.
class MovementsView {
  MovementsView({
    required List<Movement> movements,
    required List<Account> accounts,
    required List<Category> categories,
    required MovementFilter filter,
  }) {
    final accountNames = {for (final a in accounts) a.id: a.name};
    final categoriesById = {for (final c in categories) c.id: c};
    final legsByTransfer = <String, List<Movement>>{};
    for (final m in movements) {
      if (m.transferId != null) {
        (legsByTransfer[m.transferId!] ??= []).add(m);
      }
    }
    MovementEntry entry(Movement m) => MovementEntry(
      movement: m,
      accountName: accountNames[m.accountId] ?? '',
      categoryName: categoriesById[m.categoryId]?.name,
      counterpartName: m.transferId == null
          ? null
          : accountNames[legsByTransfer[m.transferId]!
                .firstWhere((o) => o.id != m.id, orElse: () => m)
                .accountId],
    );
    final result = MovementQuery.apply(
      movements,
      filter,
      categories: categoriesById,
    );
    totals = MovementQuery.totals(result, Currency.clp);
    entries = result.map(entry).toList();
    allEntries = MovementQuery.apply(
      movements,
      const MovementFilter(),
    ).map(entry).toList();
  }

  /// Resultado del filtro activo.
  late final List<MovementEntry> entries;

  /// Todos, sin filtro (para el detalle de una cuenta).
  late final List<MovementEntry> allEntries;
  late final MovementTotals totals;
}

/// Combina varios [AsyncValue]: datos solo cuando todos tienen datos.
AsyncValue<T> combineAsync<T>(
  List<AsyncValue<Object?>> values,
  T Function() build,
) {
  for (final v in values) {
    if (v case AsyncError(:final error, :final stackTrace)) {
      return AsyncError(error, stackTrace);
    }
  }
  if (values.every((v) => v.hasValue)) return AsyncData(build());
  return const AsyncLoading();
}

final movementsViewProvider = Provider<AsyncValue<MovementsView>>((ref) {
  final movements = ref.watch(movementsStreamProvider);
  final accounts = ref.watch(accountsStreamProvider);
  final categories = ref.watch(categoriesStreamProvider);
  final filter = ref.watch(movementFilterProvider);
  return combineAsync(
    [movements, accounts, categories],
    () => MovementsView(
      movements: movements.requireValue,
      accounts: accounts.requireValue,
      categories: categories.requireValue,
      filter: filter,
    ),
  );
});
