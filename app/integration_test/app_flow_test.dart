// Flujo completo de los Sprints 1 a 6 en un dispositivo o emulador real.
//
//   flutter test integration_test/app_flow_test.dart -d <dispositivo>
//
// Borra la base y la clave de la app en el dispositivo antes de empezar.
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';

import 'package:ecosaurio/app/ecosaurio_app.dart';
import 'package:ecosaurio/core/persistence/database_key_store.dart';
import 'package:ecosaurio/core/persistence/database_provider.dart';
import 'package:ecosaurio/features/settings/application/privacy_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart'
    show ChoiceChip, ListTile, ScaffoldMessenger, ScaffoldMessengerState;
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

  // El teclado en pantalla puede tapar el botón siguiente; se cierra antes de
  // cada toque para no depender de la configuración del dispositivo.
  Future<void> hideKeyboard(WidgetTester tester) async {
    final focus = FocusManager.instance.primaryFocus;
    if (focus != null && focus.context != null) {
      focus.unfocus();
      // El teclado se cierra con una animación del sistema; se espera a que
      // la pantalla recupere su alto.
      await tester.pump(const Duration(milliseconds: 600));
    }
    await tester.pumpAndSettle();
  }

  String total(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('accounts-total'))).data!;

  testWidgets('bienvenida, onboarding, cuentas, movimientos y compromisos', (
    tester,
  ) async {
    // Sprint 6: la hoja de compartir del sistema no se puede manejar desde la
    // prueba. Se usa el mismo guardado temporal de la app y se revisa el zip
    // en vez de abrir la hoja.
    List<String>? exportedFiles;
    Map<String, dynamic>? exportedJson;
    var tempExists = false;
    final sharer = ZipSharer(getTemporaryDirectory, (file) async {
      tempExists = file.existsSync();
      final archive = ZipDecoder().decodeBytes(file.readAsBytesSync());
      exportedFiles = [for (final f in archive.files) f.name];
      exportedJson = jsonDecode(
        utf8.decode(archive.findFile('ecosaurio.json')!.content),
      ) as Map<String, dynamic>;
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [exportSharerProvider.overrideWithValue(sharer.call)],
        child: const EcosaurioApp(),
      ),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    // Bienvenida.
    expect(find.text('Bienvenido a Ecosaurio'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Comenzar'), 200);
    await tester.tap(find.text('Comenzar'));
    await tester.pumpAndSettle();

    // Sprint 9: onboarding en 3 pasos. Ingreso total y Vivienda como gasto
    // habitual; ambos vencen hoy para que cuenten en el mes.
    Future<void> tapOnboarding(String key) async {
      await hideKeyboard(tester);
      final finder = find.byKey(Key(key));
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    final today = '${DateTime.now().day}';
    await tapOnboarding('onboarding-start');
    await tester.enterText(find.byKey(const Key('income-total')), '1.000.000');
    await tester.enterText(find.byKey(const Key('income-day')), today);
    await tapOnboarding('onboarding-next');
    await tapOnboarding('usual-base-ex-housing');
    await tester.enterText(
      find.byKey(const Key('usual-amount-base-ex-housing')),
      '300000',
    );
    await tester.enterText(
      find.byKey(const Key('usual-day-base-ex-housing')),
      today,
    );
    await tapOnboarding('onboarding-next');
    expect(
      tester.widget<Text>(find.byKey(const Key('estimate-commitments'))).data,
      r'$300.000',
    );
    await tapOnboarding('onboarding-done');

    // Sprint 4: la app llega a Inicio. Sin cuentas: disponible = sueldo por
    // llegar − vivienda pendiente.
    String keyText(String key) =>
        tester.widget<Text>(find.byKey(Key(key), skipOffstage: false)).data!;
    expect(keyText('available-total'), r'$700.000');
    await tester.tap(find.byKey(const Key('nav-accounts')));
    await tester.pumpAndSettle();
    expect(find.text('Mis cuentas'), findsOneWidget);
    expect(total(tester), r'$0');

    // Crear dos cuentas.
    Future<void> create(String name, String balance) async {
      // En el dispositivo, un toque justo después de cambiar de pestaña
      // puede perderse: se reintenta hasta que aparece el formulario.
      final form = find.byKey(const Key('field-name'));
      for (var i = 0; i < 3 && form.evaluate().isEmpty; i++) {
        await tester.tap(find.text('Nueva cuenta').last);
        await tester.pumpAndSettle(const Duration(milliseconds: 200));
      }
      await tester.enterText(form, name);
      await tester.enterText(find.byKey(const Key('field-balance')), balance);
      await hideKeyboard(tester);
      await tester.tap(find.byKey(const Key('save-account')));
      await tester.pumpAndSettle();
    }

    await create('Cuenta corriente', '1.250.000');
    await create('Efectivo', '-15000');
    expect(total(tester), r'$1.235.000');

    // El aviso de «guardado» (Sprint 8) puede tapar lo que se toca abajo.
    void dismissSnackBars() {
      for (final m in find.byType(ScaffoldMessenger).evaluate()) {
        final state = (m as StatefulElement).state as ScaffoldMessengerState;
        state.removeCurrentSnackBar();
      }
    }

    Future<void> tapKey(String key) async {
      dismissSnackBars();
      await hideKeyboard(tester);
      await tester.ensureVisible(find.byKey(Key(key)));
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }

    Future<void> tapText(String text) async {
      dismissSnackBars();
      await hideKeyboard(tester);
      await tester.ensureVisible(find.text(text).last);
      await tester.tap(find.text(text).last);
      await tester.pumpAndSettle();
    }

    // Campos de fichas (Sprint 8): toca la ficha o la busca en «Más».
    Future<void> pick(String field, String option) async {
      await hideKeyboard(tester);
      final chip = find.descendant(
        of: find.byKey(Key(field)),
        matching: find.widgetWithText(ChoiceChip, option),
      );
      if (chip.evaluate().isNotEmpty) {
        await tester.ensureVisible(chip);
        await tester.tap(chip);
      } else {
        await tapKey('${field.replaceFirst('field-', 'chip-')}-more');
        final row = find.widgetWithText(ListTile, option).last;
        await tester.ensureVisible(row);
        await tester.tap(row);
      }
      await tester.pumpAndSettle();
    }

    // Abre la cuenta, entra a editar, aplica el cambio, guarda y vuelve.
    Future<void> editAccount(
      String name,
      Future<void> Function() change,
    ) async {
      await tapText(name);
      await tapKey('edit-account');
      await change();
      await tapKey('save-account');
      await tapKey('nav-accounts');
    }

    String text(String key) => tester.widget<Text>(find.byKey(Key(key))).data!;

    // Editar saldo inicial.
    await editAccount('Efectivo', () async {
      await tester.enterText(find.byKey(const Key('field-balance')), '50000');
    });
    expect(total(tester), r'$1.300.000');

    // Desactivar.
    await editAccount('Efectivo', () => tapKey('field-active'));
    expect(total(tester), r'$1.250.000');
    expect(find.text('Desactivadas (1)'), findsOneWidget);

    // Reactivar.
    await tapText('Desactivadas (1)');
    await editAccount('Efectivo', () => tapKey('field-active'));
    expect(total(tester), r'$1.300.000');

    // Sprint 2: ingreso, gasto y transferencia.
    await tapKey('nav-movements');
    Future<void> addMovement(
      String kind,
      String amount,
      String account,
      String category,
    ) async {
      await tapKey('add-movement');
      await tapKey('add-$kind');
      await tester.enterText(find.byKey(const Key('field-amount')), amount);
      await pick('field-account', account);
      await pick('field-category', category);
      await tapKey('save-movement');
    }

    await addMovement('income', '800000', 'Cuenta corriente', 'Sueldo');
    await addMovement('expense', '45000', 'Efectivo', 'Alimentación');
    expect(text('total-income'), r'$800.000');
    expect(text('total-expense'), r'$45.000');

    await tapKey('add-movement');
    await tapKey('add-transfer');
    await pick('field-from', 'Cuenta corriente');
    await pick('field-to', 'Efectivo');
    await tester.enterText(find.byKey(const Key('field-amount')), '100000');
    await tapKey('save-transfer');
    // La transferencia no cambia ingresos ni gastos.
    expect(text('total-income'), r'$800.000');
    expect(text('total-expense'), r'$45.000');

    // Editar el gasto y luego eliminarlo.
    await tapText('Alimentación');
    await tester.enterText(find.byKey(const Key('field-amount')), '60000');
    await tapKey('save-movement');
    expect(text('total-expense'), r'$60.000');
    await tapText('Alimentación');
    await tapKey('delete-movement');
    await tapKey('confirm-delete');
    expect(text('total-expense'), r'$0');

    // Saldos: 1.300.000 + 800.000 = 2.100.000; la transferencia no cambia el
    // total. Cuenta corriente: 1.250.000 + 800.000 − 100.000 = 1.950.000.
    await tapKey('nav-accounts');
    expect(total(tester), r'$2.100.000');
    expect(find.text(r'$1.950.000'), findsOneWidget);
    expect(find.text(r'$150.000'), findsOneWidget);

    // Sprint 3: el onboarding no cambió saldos. Confirmar la vivienda (vence
    // hoy) crea el gasto y descuenta de la cuenta elegida.
    await tapKey('nav-movements');
    await tapKey('tab-payments');
    expect(text('estimate-income'), r'$1.000.000');
    expect(text('estimate-commitments'), r'$300.000');
    await tester.tap(find.text('Vivienda').first);
    await tester.pumpAndSettle();
    await pick('field-account', 'Cuenta corriente');
    await tapKey('confirm-payment');
    await tapKey('nav-accounts');
    expect(total(tester), r'$1.800.000');
    expect(find.text(r'$1.650.000'), findsOneWidget);

    // Sprint 4: Inicio. Saldo $1.800.000 + sueldo por llegar $1.000.000; el
    // la vivienda ya está pagado. Resumen: $800.000 − $300.000 (fijo).
    await tapKey('nav-home');
    expect(keyText('available-total'), r'$2.800.000');
    expect(keyText('summary-income'), r'$800.000');
    expect(keyText('summary-expense'), r'$300.000');
    expect(keyText('summary-fixed'), r'$300.000');
    expect(keyText('summary-balance'), r'$500.000');

    // Sprint 9: presupuestos y metas están bajo «Ver más».
    Future<void> tapOnHome(String key) async {
      if (find.byKey(Key(key)).evaluate().isEmpty &&
          find.text('Ver más').evaluate().isNotEmpty) {
        await tapKey('dashboard-more');
      }
      final finder = find.byKey(Key(key)).hitTestable();
      if (finder.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          finder,
          300,
          scrollable: find.descendant(
            of: find.byKey(const Key('dashboard-list')),
            matching: find.byType(Scrollable),
          ),
        );
      }
      await tapKey(key);
    }

    // Presupuesto de Alimentación: el gasto se eliminó, queda todo.
    await tapOnHome('open-budgets');
    await tapKey('add-budget');
    await pick('field-category', 'Alimentación');
    await tester.enterText(find.byKey(const Key('field-limit')), '100.000');
    await tapKey('save-budget');
    expect(find.textContaining(r'$0 de $100.000 · 0 %'), findsOneWidget);
    expect(find.text(r'Te quedan $100.000'), findsOneWidget);
    // Botón Atrás del sistema, como en el teléfono.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    // Meta guardada en Efectivo; el aporte mueve $100.000 desde la cuenta
    // corriente como transferencia, no como gasto.
    await tapOnHome('open-goals');
    await tapKey('add-goal');
    await tester.enterText(find.byKey(const Key('field-name')), 'Viaje');
    await tester.enterText(find.byKey(const Key('field-target')), '500.000');
    await pick('field-account', 'Efectivo');
    await tapKey('save-goal');
    await tapText('Viaje');
    await tapKey('goal-contribute');
    await tester.enterText(find.byKey(const Key('field-amount')), '100000');
    await tapKey('field-move');
    await pick('field-from', 'Cuenta corriente');
    await tapKey('save-contribution');
    expect(text('goal-saved'), r'$100.000');
    expect(text('goal-remaining'), r'Falta $400.000');

    await tapKey('nav-accounts');
    expect(total(tester), r'$1.800.000');
    expect(find.text(r'$1.550.000'), findsOneWidget);
    expect(find.text(r'$250.000'), findsOneWidget);

    // La pestaña Inicio conserva su historial: Atrás solo mientras haya una
    // pantalla encima de Inicio, para no cerrar la app.
    await tapKey('nav-home');
    final dashboard = find.byKey(const Key('dashboard-list'));
    for (var i = 0; i < 3 && dashboard.hitTestable().evaluate().isEmpty; i++) {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }
    expect(dashboard.hitTestable(), findsOneWidget);
    // La lista quedó abajo, en las tarjetas; se sube hasta el disponible.
    await tester.scrollUntilVisible(
      find.byKey(const Key('available-total')).hitTestable(),
      -300,
      scrollable: find.descendant(
        of: dashboard,
        matching: find.byType(Scrollable),
      ),
    );
    expect(keyText('available-total'), r'$2.800.000');
    expect(keyText('summary-expense'), r'$300.000');
    expect(
      keyText('available-reserved'),
      r'De tus cuentas, $100.000 está apartado para metas.',
    );

    // Sprints 10 y 11: dinoanálisis y dinolujos. $2.800.000 disponible −
    // $100.000 en la meta − $100.000 por gastar en Alimentación.
    await tapOnHome('open-analysis');
    expect(find.byKey(const Key('analysis-top')), findsOneWidget);
    await tapKey('treat-how');
    expect(keyText('treat-total'), r'$2.600.000');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    // Sprint 6: Ajustes, exportar y borrar todo.
    await tapKey('open-settings');
    await tapKey('settings-export');
    await tapKey('confirm-export');
    expect(tempExists, isTrue);
    expect(exportedFiles, ['ecosaurio.json', 'movimientos.csv', 'LEEME.txt']);
    final tables = exportedJson!['tables'] as Map<String, dynamic>;
    expect((tables['accounts'] as List).length, 2);
    expect((tables['goals'] as List).length, 1);
    final temp = await getTemporaryDirectory();
    expect(temp.listSync().where((f) => f.path.endsWith('.zip')), isEmpty);

    final oldKey = await const FlutterSecureStorage().read(
      key: DatabaseKeyStore.keyName,
      aOptions: DatabaseKeyStore.storageOptions.aOptions,
      iOptions: DatabaseKeyStore.storageOptions.iOptions,
    );
    await tapKey('settings-erase');
    await tapKey('erase-continue');
    await tester.enterText(
      find.byKey(const Key('erase-confirm-field')),
      'BORRAR',
    );
    await tapKey('erase-confirm');
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('Bienvenido a Ecosaurio'), findsOneWidget);
    final newKey = await const FlutterSecureStorage().read(
      key: DatabaseKeyStore.keyName,
      aOptions: DatabaseKeyStore.storageOptions.aOptions,
      iOptions: DatabaseKeyStore.storageOptions.iOptions,
    );
    expect(newKey, isNotNull);
    expect(newKey, isNot(oldKey));

    await reset();
  });
}
