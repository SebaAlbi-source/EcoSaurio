import '../text/text_key.dart';
import 'account.dart';

/// Motivos por los que una operación sobre cuentas no es válida.
enum AccountRuleViolation {
  /// El nombre está vacío (o solo tiene espacios).
  emptyName,

  /// El nombre supera [AccountRules.maxNameLength] caracteres.
  nameTooLong,

  /// Ya existe otra cuenta **activa** con el mismo nombre.
  duplicateActiveName,
}

/// Reglas de las cuentas (PLAN del Sprint 1, sección 3).
abstract final class AccountRules {
  static const maxNameLength = 40;

  /// Nombre tal como se guarda: sin espacios exteriores.
  static String normalizeName(String raw) => raw.trim();

  /// Clave para comparar nombres: sin espacios exteriores y sin distinguir
  /// mayúsculas de minúsculas. `" Ahorro "` y `"ahorro"` son iguales.
  static String nameKey(String raw) => TextKey.of(raw);

  /// Valida el nombre de una cuenta que quedará **activa**.
  ///
  /// [others] son las demás cuentas existentes; se ignora la cuenta con id
  /// [selfId] (la que se está editando).
  static AccountRuleViolation? validateName(
    String raw, {
    required Iterable<Account> others,
    String? selfId,
  }) {
    final name = normalizeName(raw);
    if (name.isEmpty) return AccountRuleViolation.emptyName;
    if (name.length > maxNameLength) return AccountRuleViolation.nameTooLong;
    final key = nameKey(name);
    final clash = others.any(
      (a) => a.id != selfId && a.isActive && nameKey(a.name) == key,
    );
    return clash ? AccountRuleViolation.duplicateActiveName : null;
  }

  /// Valida un cambio sobre una cuenta existente.
  ///
  /// Si la cuenta quedará activa (sigue activa o se reactiva), su nombre no
  /// puede coincidir con otra cuenta activa. Una cuenta que queda desactivada
  /// solo necesita un nombre no vacío y dentro del largo.
  static AccountRuleViolation? validateUpdate(
    Account updated, {
    required Iterable<Account> others,
  }) {
    if (updated.isActive) {
      return validateName(updated.name, others: others, selfId: updated.id);
    }
    return validateName(updated.name, others: const []);
  }
}
