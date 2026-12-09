import 'package:ecosaurio/core/formatting/money_format.dart';
import 'package:finance_core/finance_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatea CLP con punto de miles y sin decimales', () {
    expect(MoneyFormat.format(const Money.clp(1250000)), r'$1.250.000');
    expect(MoneyFormat.format(const Money.clp(0)), r'$0');
    expect(MoneyFormat.format(const Money.clp(999)), r'$999');
  });

  test('muestra el signo de montos negativos', () {
    expect(MoneyFormat.format(const Money.clp(-15000)), r'-$15.000');
  });
}
