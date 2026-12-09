import '../movements/movement.dart';
import 'commitment.dart';

/// Persistencia de compromisos y de sus vencimientos resueltos.
abstract interface class CommitmentRepository {
  Stream<List<Commitment>> watchAll();

  Future<List<Commitment>> getAll();

  Future<Commitment?> getById(String id);

  Future<void> save(Commitment commitment);

  /// Resoluciones vigentes: excluye las de pagos cuyo movimiento se eliminó
  /// (CA16.4).
  Stream<List<Resolution>> watchResolutions();

  Future<List<Resolution>> getResolutions();

  /// Crea [payment] y la resolución que lo enlaza, en una sola transacción.
  Future<void> confirmWithNewMovement(Resolution resolution, Movement payment);

  /// Guarda una resolución (asociar un movimiento existente u omitir).
  Future<void> saveResolution(Resolution resolution);

  /// Deshace una resolución (vuelve a pendiente o atrasado). No elimina el
  /// movimiento enlazado.
  Future<void> deleteResolution(String resolutionId);
}
