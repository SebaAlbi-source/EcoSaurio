import 'package:ecosaurio/core/formatting/money_input.dart';
import 'package:flutter/services.dart';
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

  group('MoneyInputFormatter (Sprint 7, CA7.9)', () {
    TextEditingValue type(
      MoneyInputFormatter f,
      String text, {
      int? cursor,
      String old = '',
    }) => f.formatEditUpdate(
      TextEditingValue(text: old),
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: cursor ?? text.length),
      ),
    );

    test('pone puntos de miles al escribir', () {
      final f = MoneyInputFormatter();
      expect(type(f, '1').text, '1');
      expect(type(f, '1500').text, '1.500');
      expect(type(f, '150000').text, '150.000');
      expect(type(f, '1250000').text, '1.250.000');
      expect(type(f, '1.250.0001').text, '12.500.001');
    });

    test('quita lo que no es dígito y los ceros a la izquierda', () {
      final f = MoneyInputFormatter();
      expect(type(f, '1,5').text, '15');
      expect(type(f, r'$ 20 000').text, '20.000');
      expect(type(f, '007').text, '7');
      expect(type(f, '0').text, '0');
      expect(type(f, '').text, '');
    });

    test('el signo menos solo si se permite', () {
      expect(type(MoneyInputFormatter(), '-5000').text, '5.000');
      final f = MoneyInputFormatter(allowNegative: true);
      expect(type(f, '-5000').text, '-5.000');
      expect(type(f, '-').text, '-');
    });

    test('lo formateado se lee igual con parseClp', () {
      final f = MoneyInputFormatter(allowNegative: true);
      for (final raw in ['1', '999', '1000', '123456789', '-15000']) {
        final shown = type(f, raw).text;
        expect(MoneyInput.parseClp(shown), int.parse(raw), reason: raw);
      }
    });

    test('mantiene el cursor junto a los mismos dígitos', () {
      final f = MoneyInputFormatter();
      // Se escribe un 9 al inicio de "1.000": queda "19.000" y el cursor
      // después del 9.
      final v = type(f, '91.000', cursor: 1, old: '1.000');
      expect(v.text, '91.000');
      expect(v.selection.baseOffset, 1);
      expect(type(f, '1234').selection.baseOffset, '1.234'.length);
    });

    test('no deja pasar más dígitos que el máximo', () {
      final f = MoneyInputFormatter();
      final v = f.formatEditUpdate(
        const TextEditingValue(text: '1'),
        const TextEditingValue(text: '12345678901234567'),
      );
      expect(v.text, '1');
    });

    test('texto inicial', () {
      expect(MoneyInputFormatter.format(150000), '150.000');
      expect(MoneyInputFormatter.format(-20000), '-20.000');
      expect(MoneyInputFormatter.format(0), '0');
    });
  });
}
