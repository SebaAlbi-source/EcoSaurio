import 'package:ecosaurio/core/formatting/money_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('acepta enteros positivos, cero y negativos', () {
    expect(MoneyInput.parseClp('150000'), 150000);
    expect(MoneyInput.parseClp('0'), 0);
    expect(MoneyInput.parseClp('-15000'), -15000);
  });

  test('acepta separador de miles chileno, signo peso y espacios', () {
    expect(MoneyInput.parseClp('1.250.000'), 1250000);
    expect(MoneyInput.parseClp(r' $1.250.000 '), 1250000);
    expect(MoneyInput.parseClp(r'-$15.000'), -15000);
  });

  test('rechaza decimales, letras y separadores mal puestos', () {
    for (final text in ['', '1,5', '12.5', '1.25.000', 'abc', '--5', '1e6']) {
      expect(MoneyInput.parseClp(text), isNull, reason: text);
    }
  });

  test('rechaza montos fuera de rango', () {
    expect(MoneyInput.parseClp('9999999999999999'), isNull);
  });
}
