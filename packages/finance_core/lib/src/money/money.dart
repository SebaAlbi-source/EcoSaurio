import 'package:meta/meta.dart';

import 'currency.dart';

/// Un monto de dinero exacto.
///
/// Se guarda como un entero en la unidad mínima de la moneda: para CLP,
/// `$1.250.000` es `1250000`. Nunca se usa `double`, así que no hay errores de
/// redondeo de punto flotante. Las operaciones entre monedas distintas fallan.
@immutable
final class Money implements Comparable<Money> {
  const Money(this.minorUnits, this.currency);

  /// Atajo para pesos chilenos.
  const Money.clp(int pesos) : this(pesos, Currency.clp);

  /// Cero en la moneda indicada.
  const Money.zero(Currency currency) : this(0, currency);

  /// Monto en la unidad mínima de [currency].
  final int minorUnits;

  final Currency currency;

  bool get isZero => minorUnits == 0;
  bool get isNegative => minorUnits < 0;
  bool get isPositive => minorUnits > 0;

  Money operator +(Money other) {
    _checkSameCurrency(other);
    return Money(minorUnits + other.minorUnits, currency);
  }

  Money operator -(Money other) {
    _checkSameCurrency(other);
    return Money(minorUnits - other.minorUnits, currency);
  }

  Money operator -() => Money(-minorUnits, currency);

  bool operator <(Money other) => compareTo(other) < 0;
  bool operator <=(Money other) => compareTo(other) <= 0;
  bool operator >(Money other) => compareTo(other) > 0;
  bool operator >=(Money other) => compareTo(other) >= 0;

  /// Valor absoluto.
  Money abs() => isNegative ? -this : this;

  /// Suma una lista de montos de la misma moneda. Una lista vacía suma cero.
  static Money sum(Iterable<Money> values, Currency currency) {
    var total = Money.zero(currency);
    for (final value in values) {
      total += value;
    }
    return total;
  }

  @override
  int compareTo(Money other) {
    _checkSameCurrency(other);
    return minorUnits.compareTo(other.minorUnits);
  }

  void _checkSameCurrency(Money other) {
    if (other.currency != currency) {
      throw CurrencyMismatchError(currency, other.currency);
    }
  }

  @override
  bool operator ==(Object other) =>
      other is Money &&
      other.minorUnits == minorUnits &&
      other.currency == currency;

  @override
  int get hashCode => Object.hash(minorUnits, currency);

  /// Solo para depuración. Para mostrar montos al usuario usar el formateador
  /// de la app, que aplica el formato local.
  @override
  String toString() => '$minorUnits ${currency.code}';
}

/// Se intentó operar dos montos de monedas distintas.
final class CurrencyMismatchError extends StateError {
  CurrencyMismatchError(Currency a, Currency b)
    : super('No se pueden operar montos en $a y $b');
}
