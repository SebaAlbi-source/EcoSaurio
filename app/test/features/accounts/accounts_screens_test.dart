import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/features/accounts/data/drift_account_repository.dart';
import 'package:ecosaurio/features/accounts/presentation/account_labels.dart';
import 'package:ecosaurio/features/accounts/presentation/accounts_page.dart';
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

  Future<void> seed(List<Account> accounts) async {
    final repo = DriftAccountRepository(db, clock: () => 1);
    for (final a in accounts) {
      await repo.save(a);
    }
  }

  Account acc(String id, String name, int balance, {bool active = true}) =>
      Account(
        id: id,
        name: name,
        type: AccountType.checking,
        initialBalance: Money.clp(balance),
        status: active ? AccountStatus.active : AccountStatus.inactive,
      );

  String total(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('accounts-total'))).data!;

  testWidgets('sin cuentas, el total es \$0 y Eco invita a crear una', (
    tester,
  ) async {
    await pumpEcosaurio(tester, db);
    await openAccounts(tester);
    expect(total(tester), r'$0');
    // Sin ninguna cuenta: Eco señala la primera (CA8.9).
    expect(find.text(AccountsPage.firstAccountMessage), findsOneWidget);
    await tester.tap(find.byKey(const Key('create-first-account')));
    await settle(tester);
    expect(find.text('Nueva cuenta'), findsWidgets);
    await disposeEcosaurio(tester, db);
  });

  testWidgets('el total suma solo las activas; las desactivadas van aparte', (
    tester,
  ) async {
    await onDb(
      tester,
      () => seed([
        acc('a', 'Corriente', 1250000),
        acc('b', 'Efectivo', -15000),
        acc('c', 'Antigua', 999000, active: false),
      ]),
    );
    await pumpEcosaurio(tester, db);
    await openAccounts(tester);

    expect(total(tester), r'$1.235.000');
    expect(find.text(r'$1.250.000'), findsOneWidget);
    expect(find.text(r'-$15.000'), findsOneWidget);
    expect(find.text('Desactivadas (1)'), findsOneWidget);
    expect(find.text('Antigua'), findsNothing);

    await tester.tap(find.text('Desactivadas (1)'));
    await settle(tester);
    expect(find.text('Antigua'), findsOneWidget);
    expect(find.text(r'$999.000'), findsOneWidget);

    await disposeEcosaurio(tester, db);
  });

  testWidgets('crear cuenta: sin campo de estado, queda activa y suma', (
    tester,
  ) async {
    await pumpEcosaurio(tester, db);
    await openAccounts(tester);
    await tester.tap(find.text('Nueva cuenta'));
    await settle(tester);

    expect(find.byKey(const Key('field-active')), findsNothing);
    expect(find.text('CLP · Peso chileno'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('field-name')), ' Ahorro ');
    await tester.enterText(find.byKey(const Key('field-balance')), '-25.000');
    await tester.tap(find.byKey(const Key('save-account')));
    await settle(tester);

    expect(find.text('Mis cuentas'), findsOneWidget);
    expect(find.text('Ahorro'), findsOneWidget);
    expect(total(tester), r'-$25.000');
    final saved = (await onDb(
      tester,
      DriftAccountRepository(db, clock: () => 0).getAll,
    ));
    expect(saved.single.status, AccountStatus.active);

    await disposeEcosaurio(tester, db);
  });

  testWidgets('crear cuenta: muestra errores de nombre y monto', (
    tester,
  ) async {
    await onDb(tester, () => seed([acc('a', 'Ahorro', 0)]));
    await pumpEcosaurio(tester, db);
    await openAccounts(tester);
    await tester.tap(find.text('Nueva cuenta'));
    await settle(tester);

    await tester.enterText(find.byKey(const Key('field-balance')), '-');
    await tester.tap(find.byKey(const Key('save-account')));
    await settle(tester);
    expect(
      find.text(AccountLabels.violation(AccountRuleViolation.emptyName)),
      findsOneWidget,
    );
    expect(find.text(AccountLabels.invalidAmount), findsOneWidget);

    await tester.enterText(find.byKey(const Key('field-name')), 'AHORRO ');
    await tester.enterText(find.byKey(const Key('field-balance')), '0');
    await tester.tap(find.byKey(const Key('save-account')));
    await settle(tester);
    expect(
      find.text(
        AccountLabels.violation(AccountRuleViolation.duplicateActiveName),
      ),
      findsOneWidget,
    );

    await disposeEcosaurio(tester, db);
  });

  testWidgets('editar: cambia el saldo inicial y desactiva', (tester) async {
    await onDb(
      tester,
      () => seed([acc('a', 'Banco', 100000), acc('b', 'Efectivo', 5000)]),
    );
    await pumpEcosaurio(tester, db);
    await openAccounts(tester);
    expect(total(tester), r'$105.000');

    await openEdit(tester, 'Banco');
    expect(find.text('Editar cuenta'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('field-balance')), '200000');
    await tester.tap(find.byKey(const Key('save-account')));
    await settle(tester);
    // Vuelve al detalle, que ya muestra el saldo nuevo.
    expect(find.text(r'Saldo inicial: $200.000'), findsOneWidget);
    await tester.tap(find.byKey(const Key('nav-accounts')));
    await settle(tester);
    expect(total(tester), r'$205.000');

    await openEdit(tester, 'Efectivo');
    await tester.ensureVisible(find.byKey(const Key('field-active')));
    await tester.tap(find.byKey(const Key('field-active')));
    await tester.tap(find.byKey(const Key('save-account')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('nav-accounts')));
    await settle(tester);
    expect(total(tester), r'$200.000');
    expect(find.text('Desactivadas (1)'), findsOneWidget);

    await disposeEcosaurio(tester, db);
  });

  testWidgets('editar: no reactiva si hay otra activa con el mismo nombre', (
    tester,
  ) async {
    await onDb(
      tester,
      () => seed([
        acc('a', 'Ahorro', 0),
        acc('b', ' ahorro', 1000, active: false),
      ]),
    );
    await pumpEcosaurio(tester, db);
    await openAccounts(tester);
    await tester.tap(find.text('Desactivadas (1)'));
    await settle(tester);
    await openEdit(tester, ' ahorro');

    await tester.ensureVisible(find.byKey(const Key('field-active')));
    await tester.tap(find.byKey(const Key('field-active')));
    await tester.tap(find.byKey(const Key('save-account')));
    await settle(tester);

    expect(find.text('Editar cuenta'), findsOneWidget);
    expect(
      find.text(
        AccountLabels.violation(AccountRuleViolation.duplicateActiveName),
      ),
      findsOneWidget,
    );

    await disposeEcosaurio(tester, db);
  });

  testWidgets('el aviso de guardado no tapa «Nueva cuenta»', (tester) async {
    await onDb(tester, () => seed([acc('A', 'Banco', 1000)]));
    await pumpEcosaurio(tester, db);
    await openAccounts(tester);
    await tester.tap(find.text('Nueva cuenta'));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('field-name')), 'Ahorro');
    await tester.enterText(find.byKey(const Key('field-balance')), '5000');
    await tester.tap(find.byKey(const Key('save-account')));
    await settle(tester);

    // Con el aviso a la vista, el botón sigue recibiendo el toque.
    expect(find.byKey(const Key('save-confirmation')), findsOneWidget);
    expect(find.text('Nueva cuenta').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Nueva cuenta'));
    await settle(tester);
    expect(find.byKey(const Key('field-name')), findsOneWidget);
    await disposeEcosaurio(tester, db);
  });
}

/// Abre el detalle de la cuenta [name] y luego su edición.
Future<void> openEdit(WidgetTester tester, String name) async {
  await tester.tap(find.text(name));
  await settle(tester);
  await tester.tap(find.byKey(const Key('edit-account')));
  await settle(tester);
}
