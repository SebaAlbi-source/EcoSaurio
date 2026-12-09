import 'package:finance_core/finance_core.dart';
import 'package:test/test.dart';

void main() {
  const own = Category(id: 'c1', name: 'Café', kind: CategoryKind.expense);

  group('Lista base (CA11.1)', () {
    test('tiene 6 de ingreso y 9 de gasto, todas base y con ids únicos', () {
      final all = BaseCategories.all;
      expect(all.where((c) => c.kind == CategoryKind.income), hasLength(6));
      expect(all.where((c) => c.kind == CategoryKind.expense), hasLength(9));
      expect(all.every((c) => c.isBase && !c.archived), isTrue);
      expect(all.map((c) => c.id).toSet(), hasLength(all.length));
    });
  });

  group('Nombres (CA11.2)', () {
    final others = [...BaseCategories.all, own];

    test('no se repite dentro del mismo tipo, sin mayúsculas ni espacios', () {
      expect(
        CategoryRules.validateName(
          '  alimentación ',
          kind: CategoryKind.expense,
          others: others,
        ),
        CategoryRuleViolation.duplicateName,
      );
    });

    test('el mismo nombre sí puede existir en el otro tipo', () {
      expect(
        CategoryRules.validateName(
          'Café',
          kind: CategoryKind.income,
          others: others,
        ),
        isNull,
      );
    });

    test('vacío y demasiado largo', () {
      expect(
        CategoryRules.validateName(
          '  ',
          kind: CategoryKind.expense,
          others: others,
        ),
        CategoryRuleViolation.emptyName,
      );
      expect(
        CategoryRules.validateName(
          'x' * 31,
          kind: CategoryKind.expense,
          others: others,
        ),
        CategoryRuleViolation.nameTooLong,
      );
    });

    test('una archivada también ocupa el nombre', () {
      expect(
        CategoryRules.validateName(
          'café',
          kind: CategoryKind.expense,
          others: [own.copyWith(archived: true)],
        ),
        CategoryRuleViolation.duplicateName,
      );
    });
  });

  group('Cambios', () {
    test('la base no se renombra ni se archiva', () {
      final base = BaseCategories.all.first;
      expect(
        CategoryRules.validateUpdate(
          base,
          base.copyWith(name: 'Salario'),
          others: BaseCategories.all,
        ),
        CategoryRuleViolation.baseIsFixed,
      );
    });

    test('una propia se renombra conservando su propio nombre', () {
      expect(
        CategoryRules.validateUpdate(
          own,
          own.copyWith(name: 'CAFÉ'),
          others: [own],
        ),
        isNull,
      );
    });
  });
}
