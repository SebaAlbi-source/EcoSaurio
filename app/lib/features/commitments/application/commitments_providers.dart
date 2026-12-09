import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/persistence/clock.dart';
import '../../../core/persistence/database_provider.dart';
import '../../../core/persistence/today.dart';
import '../../accounts/application/accounts_providers.dart';
import '../../categories/application/categories_providers.dart';
import '../../movements/application/movements_providers.dart';
import '../data/drift_commitment_repository.dart';
import 'commitments_service.dart';

final commitmentRepositoryProvider = Provider<CommitmentRepository>(
  (ref) => DriftCommitmentRepository(
    ref.watch(appDatabaseProvider).requireValue,
    clock: ref.watch(clockProvider),
  ),
);

final commitmentsServiceProvider = Provider<CommitmentsService>(
  (ref) => CommitmentsService(
    ref.watch(commitmentRepositoryProvider),
    ref.watch(movementRepositoryProvider),
    ref.watch(accountRepositoryProvider),
    ref.watch(categoryRepositoryProvider),
    newId: const Uuid().v7,
    today: ref.watch(todayProvider),
  ),
);

final commitmentsStreamProvider = StreamProvider<List<Commitment>>(
  (ref) => ref.watch(commitmentRepositoryProvider).watchAll(),
);

final resolutionsStreamProvider = StreamProvider<List<Resolution>>(
  (ref) => ref.watch(commitmentRepositoryProvider).watchResolutions(),
);

/// Lo que muestra la sección Compromisos. Fechas y sumas vienen de
/// `finance_core`; todo es estimación (RN-002, RN-003).
class CommitmentsView {
  CommitmentsView({
    required this.commitments,
    required List<Resolution> resolutions,
    required LocalDate today,
  }) : overdue = CommitmentAgenda.overdue(commitments, resolutions, today),
       upcoming = CommitmentAgenda.upcoming(commitments, resolutions, today),
       month = CommitmentAgenda.month(commitments, today, Currency.clp);

  final List<Commitment> commitments;
  final List<Occurrence> overdue;
  final List<Occurrence> upcoming;
  final MonthEstimate month;

  List<Commitment> ofKind(CommitmentKind kind) =>
      commitments.where((c) => c.kind == kind).toList();
}

final commitmentsViewProvider = Provider<AsyncValue<CommitmentsView>>((ref) {
  final commitments = ref.watch(commitmentsStreamProvider);
  final resolutions = ref.watch(resolutionsStreamProvider);
  // Las resoluciones dependen de los movimientos (un pago eliminado reabre el
  // vencimiento), así que se vuelve a leer cuando cambian.
  ref.watch(movementsStreamProvider);
  final today = ref.watch(todayProvider)();
  return combineAsync(
    [commitments, resolutions],
    () => CommitmentsView(
      commitments: commitments.requireValue,
      resolutions: resolutions.requireValue,
      today: today,
    ),
  );
});

/// Nombre del compromiso al que quedó enlazado cada movimiento, por id del
/// movimiento. Sirve para mostrar el vínculo en el historial.
final linkedCommitmentNamesProvider = Provider<Map<String, String>>((ref) {
  final commitments = ref.watch(commitmentsStreamProvider).value ?? const [];
  final resolutions = ref.watch(resolutionsStreamProvider).value ?? const [];
  final names = {for (final c in commitments) c.id: c.name};
  return {
    for (final r in resolutions)
      if (r.movementId != null && names[r.commitmentId] != null)
        r.movementId!: names[r.commitmentId]!,
  };
});
