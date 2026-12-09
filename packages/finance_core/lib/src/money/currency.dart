import 'package:meta/meta.dart';

/// Moneda según ISO 4217, con la cantidad de decimales de su unidad mínima.
@immutable
final class Currency {
  const Currency._(this.code, this.minorUnitDigits);

  /// Peso chileno. No tiene decimales: la unidad mínima es el peso.
  static const Currency clp = Currency._('CLP', 0);

  /// Monedas soportadas hoy. Agregar una moneda es una decisión de producto.
  static const List<Currency> supported = [clp];

  /// Código ISO 4217, por ejemplo `CLP`.
  final String code;

  /// Decimales de la unidad mínima (0 para CLP, 2 para USD).
  final int minorUnitDigits;

  /// Busca una moneda soportada por su código.
  static Currency fromCode(String code) {
    for (final currency in supported) {
      if (currency.code == code) return currency;
    }
    throw ArgumentError.value(code, 'code', 'Moneda no soportada');
  }

  @override
  bool operator ==(Object other) => other is Currency && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => code;
}
