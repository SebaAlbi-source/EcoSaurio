import '../categories/category.dart';
import 'movement.dart';

/// Persistencia de movimientos y transferencias. Las implementaciones excluyen
/// los eliminados (borrado lógico) y registran cada cambio en el historial.
abstract interface class MovementRepository {
  Stream<List<Movement>> watchAll();

  Future<List<Movement>> getAll();

  Future<Movement?> getById(String id);

  Future<Transfer?> getTransfer(String transferId);

  /// Inserta o actualiza un ingreso o gasto.
  Future<void> save(Movement movement);

  /// Inserta o actualiza ambos lados en una sola transacción.
  Future<void> saveTransfer(Transfer transfer);

  /// Borrado lógico de un ingreso o gasto.
  Future<void> delete(String movementId);

  /// Borrado lógico de ambos lados en una sola transacción.
  Future<void> deleteTransfer(String transferId);
}

abstract interface class CategoryRepository {
  Stream<List<Category>> watchAll();

  Future<List<Category>> getAll();

  Future<void> save(Category category);
}
