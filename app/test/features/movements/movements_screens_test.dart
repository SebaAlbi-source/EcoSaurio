import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/features/accounts/data/drift_account_repository.dart';
import 'package:ecosaurio/features/movements/data/drift_movement_repository.dart';
import 'package:ecosaurio/features/movements/presentation/movement_labels.dart';
import 'package:ecosaurio/features/movements/presentation/movements_page.dart';
import 'package:ecosaurio/features/welcome/data/welcome_repository.dart';
import 'package:finance_core/finance_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = memoryDatabase();
    await WelcomeRepository(db).markSeen();
  });

  Future<void> seedAccounts(Map<String, int> accounts) async {
    final repo = DriftAccountRepository(db, clock: () => 1);
    var i = 0;
    for (final MapEntry(key: name, value: balance) in accounts.entries) {
      await repo.save(
        Account(
          id: 'acc${i++}',
          name: name,
          type: AccountType.demand,
          initialBalance: Money.clp(balance),
          status: AccountStatus.active,
        ),
      );
    }
  }

  Future<void> seedMovements(List<Movement> movements) async {
    final repo = DriftMovementRepository(db, clock: () => 2);
    for (final m in movements) {
      await repo.save(m);
    }
  }

  Movement expense(
    String id,
    int amount, {
    String account = 'acc0',
    String category = 'base-ex-food',
    String? description,
    String day = '2026-12-01',
  }) => Movement(
    id: id,
    kind: MovementKind.expense,
    amount: Money.clp(amount),
    date: LocalDate.parse(day),
    accountId: account,
    categoryId: category,
    description: description,
  );

  String text(WidgetTester tester, String key) =>
      tester.widget<Text>(find.byKey(Key(key))).data!;

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> choose(WidgetTester tester, String field, String option) async {
    await tap(tester, find.byKey(Key(field)));
    await tap(tester, find.text(option).last);
  }

  Future<void> goToMovements(WidgetTester tester) =>
      tap(tester, find.byKey(const Key('nav-movements')));

  Future<void> goToAccounts(WidgetTester tester) =>
      tap(tester, find.byKey(const Key('nav-accounts')));

  testWidgets('sin movimientos muestra el estado vacío y totales en \$0', (
    tester,
  ) async {
    await pumpEcosaurio(tester, db);
    await openAccounts(tester);
    await goToMovements(tester);
    expect(find.text(MovementsPage.emptyMessage), findsOneWidget);
    expect(text(tester, 'total-income'), r'$0');
    expect(text(tester, 'total-expense'), r'$0');
    await disposeEcosaurio(tester, db);
  });

  testWidgets('registra un gasto y el saldo de la cuenta baja (CA8.1)', (
    tester,
  ) async {
    await onDb(tester, () => seedAccounts({'Banco': 100000}));
    await pumpEcosaurio(tester, db);
    await openAccounts(tester);
    await goToMovements(tester);

    await tap(tester, find.byKey(const Key('add-movement')));
    await tap(tester, find.byKey(const Key('add-expense')));
    expect(find.text('Nuevo gasto'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('field-amount')), '20.000');
    await choose(tester, 'field-account', 'Banco');
    await choose(tester, 'field-category', 'Alimentación');
    await tester.enterText(
      find.byKey(const Key('field-description')),
      'Almacén',
    );
    await tap(tester, find.byKey(const Key('save-movement')));

    expect(find.text('Alimentación'), findsOneWidget);
    expect(text(tester, 'total-expense'), r'$20.000');
    await goToAccounts(tester);
    expect(text(tester, 'accounts-total'), r'$80.000');
    await disposeEcosaurio(tester, db);
  });

  testWidgets('un monto cero no se guarda', (tester) async {
    await onDb(tester, () => seedAccounts({'Banco': 0}));
    await pumpEcosaurio(tester, db);
    await openAccounts(tester);
    await goToMovements(tester);
    await tap(tester, find.byKey(const Key('add-movement')));
    await tap(tester, find.byKey(const Key('add-income')));
    await tester.enterText(find.byKey(const Key('field-amount')), '0');
    await tap(tester, find.byKey(const Key('save-movement')));
    expect(find.text(MovementLabels.invalidAmount), findsOneWidget);
    expect(find.text('Nuevo ingreso'), findsOneWidget);
    await disposeEcosaurio(tester, db);
  });

  testWidgets(
    'la transferencia mueve saldo sin cambiar el total (CA6.1, CA6.2)',
    (tester) async {
      await onDb(tester, () => seedAccounts({'Banco': 100000, 'Efectivo': 0}));
      await pumpEcosaurio(tester, db);
      await openAccounts(tester);
      await goToMovements(tester);

      await tap(tester, find.byKey(const Key('add-movement')));
      await tap(tester, find.byKey(const Key('add-transfer')));
      await choose(tester, 'field-from', 'Banco');
      await choose(tester, 'field-to', 'Efectivo');
      await tester.enterText(find.byKey(const Key('field-amount')), '30000');
      await tap(tester, find.byKey(const Key('save-transfer')));

      expect(find.text('Transferencia a Efectivo'), findsOneWidget);
      expect(find.text('Transferencia de Banco'), findsOneWidget);
      expect(text(tester, 'total-income'), r'$0');
      expect(text(tester, 'total-expense'), r'$0');

      await goToAccounts(tester);
      expect(text(tester, 'accounts-total'), r'$100.000');
      expect(find.text(r'$70.000'), findsOneWidget);
      expect(find.text(r'$30.000'), findsOneWidget);
      await disposeEcosaurio(tester, db);
    },
  );

  testWidgets('no transfiere a la misma cuenta (CA6.4)', (tester) async {
    await onDb(tester, () => seedAccounts({'Banco': 100000}));
    await pumpEcosaurio(tester, db);
    await openAccounts(tester);
    await goToMovements(tester);
    await tap(tester, find.byKey(const Key('add-movement')));
    await tap(tester, find.byKey(const Key('add-transfer')));
    await choose(tester, 'field-from', 'Banco');
    await choose(tester, 'field-to', 'Banco');
    await tester.enterText(find.byKey(const Key('field-amount')), '1000');
    await tap(tester, find.byKey(const Key('save-transfer')));
    expect(
      find.text(MovementLabels.violation(MovementRuleViolation.sameAccount)),
      findsOneWidget,
    );
    await disposeEcosaurio(tester, db);
  });

  testWidgets('busca sin tildes y filtra por tipo (CA9.1, CA9.2)', (
    tester,
  ) async {
    await onDb(tester, () async {
      await seedAccounts({'Banco': 0});
      await seedMovements([
        expense('e1', 1000, description: 'Almacén de la esquina'),
        expense('e2', 2000, category: 'base-ex-transport'),
        Movement(
          id: 'i1',
          kind: MovementKind.income,
          amount: const Money.clp(500000),
          date: LocalDate(2026, 11, 30),
          accountId: 'acc0',
          categoryId: 'base-in-salary',
        ),
      ]);
    });
    await pumpEcosaurio(tester, db);
    await openAccounts(tester);
    await goToMovements(tester);
    expect(find.byKey(const Key('movement-e1')), findsOneWidget);
    expect(text(tester, 'total-expense'), r'$3.000');

    await tester.enterText(
      find.byKey(const Key('movements-search')),
      'ALMACEN',
    );
    await settle(tester);
    expect(find.byKey(const Key('movement-e1')), findsOneWidget);
    expect(find.byKey(const Key('movement-e2')), findsNothing);
    expect(text(tester, 'total-expense'), r'$1.000');

    await tap(tester, find.byKey(const Key('filter-clear')));
    await tap(tester, find.byKey(const Key('filter-income')));
    expect(find.byKey(const Key('movement-i1')), findsOneWidget);
    expect(find.byKey(const Key('movement-e1')), findsNothing);
    expect(text(tester, 'total-income'), r'$500.000');

    await tap(tester, find.byKey(const Key('filter-clear')));
    await tester.enterText(find.byKey(const Key('movements-search')), 'xyz');
    await settle(tester);
    expect(find.text(MovementsPage.noResultsMessage), findsOneWidget);
    await disposeEcosaurio(tester, db);
  });

  testWidgets(
    'edita y elimina un gasto; el saldo se recalcula (CA10.1, CA10.2)',
    (tester) async {
      await onDb(tester, () async {
        await seedAccounts({'Banco': 100000});
        await seedMovements([expense('e1', 10000)]);
      });
      await pumpEcosaurio(tester, db);
      await openAccounts(tester);
      expect(text(tester, 'accounts-total'), r'$90.000');
      await goToMovements(tester);

      await tap(tester, find.byKey(const Key('movement-e1')));
      expect(find.text('Editar gasto'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('field-amount')), '25000');
      await tap(tester, find.byKey(const Key('save-movement')));
      expect(text(tester, 'total-expense'), r'$25.000');

      await tap(tester, find.byKey(const Key('movement-e1')));
      await tap(tester, find.byKey(const Key('delete-movement')));
      await tap(tester, find.byKey(const Key('confirm-delete')));
      expect(find.byKey(const Key('movement-e1')), findsNothing);
      expect(find.text(MovementsPage.emptyMessage), findsOneWidget);

      await goToAccounts(tester);
      expect(text(tester, 'accounts-total'), r'$100.000');
      await disposeEcosaurio(tester, db);
    },
  );

  testWidgets('el detalle de la cuenta muestra saldo, inicial y movimientos', (
    tester,
  ) async {
    await onDb(tester, () async {
      await seedAccounts({'Banco': 100000, 'Otra': 0});
      await seedMovements([
        expense('e1', 10000),
        expense('e2', 5000, account: 'acc1'),
      ]);
    });
    await pumpEcosaurio(tester, db);
    await openAccounts(tester);
    await tap(tester, find.text('Banco'));
    expect(text(tester, 'account-balance'), r'$90.000');
    expect(text(tester, 'account-initial'), r'Saldo inicial: $100.000');
    expect(find.byKey(const Key('movement-e1')), findsOneWidget);
    expect(find.byKey(const Key('movement-e2')), findsNothing);
    await disposeEcosaurio(tester, db);
  });

  testWidgets(
    'crea una categoría propia y rechaza un nombre repetido (CA11.2)',
    (tester) async {
      await pumpEcosaurio(tester, db);
      await openAccounts(tester);
      await goToMovements(tester);
      await tap(tester, find.byKey(const Key('open-categories')));
      expect(find.text('Alimentación'), findsOneWidget);

      await tap(tester, find.byKey(const Key('add-category-expense')));
      await tester.enterText(
        find.byKey(const Key('field-category-name')),
        'Café',
      );
      await tap(tester, find.byKey(const Key('save-category')));
      expect(find.text('Café'), findsOneWidget);

      await tap(tester, find.byKey(const Key('add-category-expense')));
      await tester.enterText(
        find.byKey(const Key('field-category-name')),
        ' alimentación ',
      );
      await tap(tester, find.byKey(const Key('save-category')));
      expect(
        find.text(MovementLabels.category(CategoryRuleViolation.duplicateName)),
        findsOneWidget,
      );
      await disposeEcosaurio(tester, db);
    },
  );
}
