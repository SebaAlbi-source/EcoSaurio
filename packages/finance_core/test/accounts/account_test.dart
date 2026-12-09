import 'package:finance_core/finance_core.dart';
import 'package:test/test.dart';

Account account(
  String id,
  String name, {
  int balance = 0,
  AccountStatus status = AccountStatus.active,
  AccountType type = AccountType.checking,
}) => Account(
  id: id,
  name: name,
  type: type,
  initialBalance: Money.clp(balance),
  status: status,
);

void main() {
  group('Saldo actual', () {
    test('es igual al saldo inicial: positivo, cero y negativo', () {
      expect(
        AccountBalances.currentBalance(account('a', 'A', balance: 150000)),
        const Money.clp(150000),
      );
      expect(
        AccountBalances.currentBalance(account('a', 'A')),
        const Money.clp(0),
      );
      expect(
        AccountBalances.currentBalance(account('a', 'A', balance: -20000)),
        const Money.clp(-20000),
      );
    });

    test('modificar el saldo inicial cambia el saldo actual y el total', () {
      final original = account('a', 'Banco', balance: 100000);
      final other = account('b', 'Efectivo', balance: 5000);
      expect(
        AccountBalances.totalOfActive([original, other], Currency.clp),
        const Money.clp(105000),
      );

      final edited = original.copyWith(initialBalance: const Money.clp(-30000));
      expect(AccountBalances.currentBalance(edited), const Money.clp(-30000));
      expect(
        AccountBalances.totalOfActive([edited, other], Currency.clp),
        const Money.clp(-25000),
      );
      // La edición no cambia la identidad ni el resto de los datos.
      expect(edited.id, original.id);
      expect(edited.name, original.name);
    });
  });

  group('Total de cuentas activas', () {
    test('suma solo las cuentas activas', () {
      final accounts = [
        account('a', 'Corriente', balance: 500000),
        account('b', 'Ahorro', balance: 1000000),
        account('c', 'Efectivo', balance: -15000),
      ];
      expect(
        AccountBalances.totalOfActive(accounts, Currency.clp),
        const Money.clp(1485000),
      );
    });

    test('excluye las cuentas desactivadas', () {
      final accounts = [
        account('a', 'Corriente', balance: 500000),
        account(
          'b',
          'Antigua',
          balance: 999999,
          status: AccountStatus.inactive,
        ),
      ];
      expect(
        AccountBalances.totalOfActive(accounts, Currency.clp),
        const Money.clp(500000),
      );
    });

    test('al reactivar, la cuenta vuelve a sumar', () {
      final inactive = account(
        'b',
        'Antigua',
        balance: 2000,
        status: AccountStatus.inactive,
      );
      final active = account('a', 'Corriente', balance: 1000);
      expect(
        AccountBalances.totalOfActive([active, inactive], Currency.clp),
        const Money.clp(1000),
      );
      final reactivated = inactive.copyWith(status: AccountStatus.active);
      expect(
        AccountBalances.totalOfActive([active, reactivated], Currency.clp),
        const Money.clp(3000),
      );
    });

    test('sin cuentas activas el total es cero', () {
      expect(
        AccountBalances.totalOfActive([
          account('a', 'A', balance: 10, status: AccountStatus.inactive),
        ], Currency.clp),
        const Money.zero(Currency.clp),
      );
      expect(
        AccountBalances.totalOfActive(const [], Currency.clp),
        const Money.zero(Currency.clp),
      );
    });
  });

  group('Nombre de cuenta', () {
    final existing = [account('a', 'Ahorro')];

    test('se guarda sin espacios exteriores', () {
      expect(AccountRules.normalizeName('  Cuenta RUT  '), 'Cuenta RUT');
    });

    test('vacío o solo espacios no es válido', () {
      expect(
        AccountRules.validateName('', others: const []),
        AccountRuleViolation.emptyName,
      );
      expect(
        AccountRules.validateName('   ', others: const []),
        AccountRuleViolation.emptyName,
      );
    });

    test('máximo 40 caracteres', () {
      expect(AccountRules.validateName('a' * 40, others: const []), isNull);
      expect(
        AccountRules.validateName('a' * 41, others: const []),
        AccountRuleViolation.nameTooLong,
      );
    });

    test('repetido entre activas ignorando mayúsculas y espacios', () {
      for (final name in ['Ahorro', 'ahorro', ' AHORRO ', '\tAhorro\n']) {
        expect(
          AccountRules.validateName(name, others: existing),
          AccountRuleViolation.duplicateActiveName,
          reason: name,
        );
      }
    });

    test('se permite repetir el nombre de una cuenta desactivada', () {
      final inactive = [account('a', 'Ahorro', status: AccountStatus.inactive)];
      expect(AccountRules.validateName('ahorro', others: inactive), isNull);
    });

    test('al editar, la cuenta no choca consigo misma', () {
      expect(
        AccountRules.validateName('AHORRO', others: existing, selfId: 'a'),
        isNull,
      );
    });

    test('los espacios internos sí distinguen nombres', () {
      expect(AccountRules.validateName('Aho rro', others: existing), isNull);
    });
  });

  group('Reactivación', () {
    test('no se reactiva si otra cuenta activa tiene el mismo nombre', () {
      final active = account('a', 'Ahorro');
      final inactive = account('b', ' ahorro ', status: AccountStatus.inactive);
      final reactivated = inactive.copyWith(status: AccountStatus.active);
      expect(
        AccountRules.validateUpdate(reactivated, others: [active]),
        AccountRuleViolation.duplicateActiveName,
      );
    });

    test('se reactiva si no hay otra activa con ese nombre', () {
      final inactive = account('b', 'Ahorro', status: AccountStatus.inactive);
      final reactivated = inactive.copyWith(status: AccountStatus.active);
      expect(
        AccountRules.validateUpdate(
          reactivated,
          others: [account('c', 'Ahorro', status: AccountStatus.inactive)],
        ),
        isNull,
      );
    });

    test('desactivar nunca choca por nombre', () {
      final active = account('a', 'Ahorro');
      final other = account('b', 'Ahorro', status: AccountStatus.inactive);
      expect(
        AccountRules.validateUpdate(
          active.copyWith(status: AccountStatus.inactive),
          others: [other],
        ),
        isNull,
      );
    });
  });
}
