import 'package:finance_core/finance_core.dart';
import 'package:test/test.dart';

void main() {
  group('Money', () {
    test('guarda pesos chilenos como enteros exactos', () {
      const salary = Money.clp(1250000);
      expect(salary.minorUnits, 1250000);
      expect(salary.currency, Currency.clp);
    });

    test('suma y resta sin errores de punto flotante', () {
      final total = Money.sum(
        List.filled(1000, const Money.clp(1999)),
        Currency.clp,
      );
      expect(total, const Money.clp(1999000));
      expect(total - const Money.clp(999000), const Money.clp(1000000));
    });

    test('suma vacía es cero', () {
      expect(Money.sum(const [], Currency.clp), const Money.zero(Currency.clp));
    });

    test('compara montos', () {
      expect(const Money.clp(100) < const Money.clp(200), isTrue);
      expect(const Money.clp(200) >= const Money.clp(200), isTrue);
      expect(const Money.clp(-5).abs(), const Money.clp(5));
      expect((-const Money.clp(5)).isNegative, isTrue);
    });

    test('maneja montos grandes sin desbordar', () {
      const big = Money.clp(9000000000000000);
      expect(big + const Money.clp(1), const Money.clp(9000000000000001));
    });

    test('igualdad por valor', () {
      expect(const Money.clp(10), const Money.clp(10));
      expect(const Money.clp(10).hashCode, const Money.clp(10).hashCode);
    });
  });

  group('Currency', () {
    test('CLP no tiene decimales', () {
      expect(Currency.clp.minorUnitDigits, 0);
    });

    test('busca por código y rechaza monedas no soportadas', () {
      expect(Currency.fromCode('CLP'), Currency.clp);
      expect(() => Currency.fromCode('USD'), throwsArgumentError);
    });
  });

  group('MovementOrigin', () {
    test('solo los detectados requieren confirmación', () {
      expect(MovementOrigin.manual.requiresUserConfirmation, isFalse);
      expect(MovementOrigin.recurrence.requiresUserConfirmation, isFalse);
      expect(MovementOrigin.detected.requiresUserConfirmation, isTrue);
    });
  });
}
