// Flujo completo del Sprint 1 en un dispositivo o emulador Android real.
//
//   flutter test integration_test/accounts_flow_test.dart -d <dispositivo>
//
// Borra la base y la clave de la app en el dispositivo antes de empezar.
import 'dart:io';

import 'package:ecosaurio/app/ecosaurio_app.dart';
import 'package:ecosaurio/core/persistence/database_key_store.dart';
import 'package:ecosaurio/core/persistence/database_provider.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> reset() async {
    final dir = await getApplicationSupportDirectory();
    final file = File(p.join(dir.path, databaseFileName));
    if (file.existsSync()) file.deleteSync();
    await const FlutterSecureStorage().delete(
      key: DatabaseKeyStore.keyName,
      iOptions: DatabaseKeyStore.storageOptions.iOptions,
      aOptions: DatabaseKeyStore.storageOptions.aOptions,
    );
  }

  setUp(reset);

  String total(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('accounts-total'))).data!;

  testWidgets('bienvenida → crear → editar → desactivar → reactivar', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: EcosaurioApp()));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    // Bienvenida.
    expect(find.text('Bienvenido a Ecosaurio'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Comenzar'), 200);
    await tester.tap(find.text('Comenzar'));
    await tester.pumpAndSettle();
    expect(find.text('Mis cuentas'), findsOneWidget);
    expect(total(tester), r'$0');

    // Crear dos cuentas.
    Future<void> create(String name, String balance) async {
      await tester.tap(find.text('Nueva cuenta'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('field-name')), name);
      await tester.enterText(find.byKey(const Key('field-balance')), balance);
      await tester.tap(find.byKey(const Key('save-account')));
      await tester.pumpAndSettle();
    }

    await create('Cuenta corriente', '1.250.000');
    await create('Efectivo', '-15000');
    expect(total(tester), r'$1.235.000');

    // Editar saldo inicial.
    await tester.tap(find.text('Efectivo'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('field-balance')), '50000');
    await tester.tap(find.byKey(const Key('save-account')));
    await tester.pumpAndSettle();
    expect(total(tester), r'$1.300.000');

    // Desactivar.
    await tester.tap(find.text('Efectivo'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('field-active')));
    await tester.tap(find.byKey(const Key('save-account')));
    await tester.pumpAndSettle();
    expect(total(tester), r'$1.250.000');
    expect(find.text('Desactivadas (1)'), findsOneWidget);

    // Reactivar.
    await tester.tap(find.text('Desactivadas (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Efectivo'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('field-active')));
    await tester.tap(find.byKey(const Key('save-account')));
    await tester.pumpAndSettle();
    expect(total(tester), r'$1.300.000');

    await reset();
  });
}
