import 'account.dart';

/// Contrato de persistencia de cuentas. Lo implementa la capa de datos de la
/// app; el dominio no sabe cómo se guarda.
abstract interface class AccountRepository {
  /// Todas las cuentas no borradas, activas y desactivadas.
  Stream<List<Account>> watchAll();

  Future<List<Account>> getAll();

  Future<Account?> getById(String id);

  /// Inserta o actualiza.
  Future<void> save(Account account);
}
