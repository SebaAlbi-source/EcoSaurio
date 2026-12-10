import 'dart:io';
import 'dart:typed_data';

import 'package:ecosaurio/app/ecosaurio_app.dart';
import 'package:ecosaurio/core/app_info.dart';
import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/core/persistence/clock.dart';
import 'package:ecosaurio/core/persistence/database_key_store.dart';
import 'package:ecosaurio/core/persistence/database_provider.dart';
import 'package:ecosaurio/features/accounts/data/drift_account_repository.dart';
import 'package:ecosaurio/features/settings/application/privacy_policy.dart';
import 'package:ecosaurio/features/settings/application/privacy_providers.dart';
import 'package:ecosaurio/features/welcome/data/welcome_repository.dart';
import 'package:finance_core/finance_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show FilledButton;

import '../../helpers/test_app.dart';

/// No toca archivos: cuenta los borrados.
class _FakeFiles implements DatabaseFiles {
  var deletes = 0;

  @override
  Future<File> main() async => File('no-se-usa.db');

  @override
  Future<void> deleteAll() async => deletes++;
}

/// Ajustes, exportar, borrar todo, clave faltante y política (Sprint 6).
void main() {
  late AppDatabase db;
  late _FakeFiles files;
  final now = DateTime(2026, 12, 9, 12).toUtc().millisecondsSinceEpoch;
  const key =
      'abcdefabcdefabcdefabcdefabcdefabcdefabcdefabcdefabcdefabcdefabcd';

  setUp(() async {
    db = memoryDatabase();
    files = _FakeFiles();
    FlutterSecureStorage.setMockInitialValues({DatabaseKeyStore.keyName: key});
    await WelcomeRepository(db).markSeen();
    await DriftAccountRepository(db, clock: () => 1).save(
      const Account(
        id: 'A',
        name: 'Banco',
        type: AccountType.checking,
        initialBalance: Money.clp(500000),
        status: AccountStatus.active,
      ),
    );
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle(tester);
  }

  // Borrar muestra la carga mientras cierra y vuelve a abrir la base; se
  // espera hasta la bienvenida.
  Future<void> eraseAndWait(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('erase-confirm')));
    final welcome = find.text('Bienvenido a Ecosaurio');
    for (var i = 0; i < 300 && welcome.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
    await settle(tester);
  }

  Future<void> openSettings(WidgetTester tester) =>
      tap(tester, find.byKey(const Key('open-settings')));

  testWidgets('Ajustes muestra la versión y la política (CA28.1)', (
    tester,
  ) async {
    await pumpEcosaurio(tester, db);
    await openSettings(tester);
    expect(find.text('Tus datos'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('settings-version'))).data,
      appVersion,
    );
    await tap(tester, find.byKey(const Key('settings-privacy')));
    expect(find.text(PrivacyPolicy.title), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('privacy-version'))).data,
      'Versión del ${PrivacyPolicy.version}',
    );
    expect(find.text('Qué datos guarda'), findsOneWidget);
    await disposeEcosaurio(tester, db);
  });

  testWidgets('exportar avisa que el archivo no está protegido', (
    tester,
  ) async {
    String? sharedName;
    Uint8List? shared;
    await pumpEcosaurio(
      tester,
      db,
      overrides: [
        clockProvider.overrideWithValue(() => now),
        exportSharerProvider.overrideWithValue((bytes, name) async {
          shared = bytes;
          sharedName = name;
        }),
      ],
    );
    await openSettings(tester);
    await tap(tester, find.byKey(const Key('settings-export')));
    expect(find.textContaining('no está protegido'), findsOneWidget);
    await tap(tester, find.byKey(const Key('confirm-export')));
    expect(sharedName, 'ecosaurio-datos-2026-12-09.zip');
    expect(shared, isNotEmpty);
    expect(find.text('Tus datos están listos para guardar.'), findsOneWidget);
    await disposeEcosaurio(tester, db);
  });

  testWidgets('cancelar el aviso no exporta', (tester) async {
    var calls = 0;
    await pumpEcosaurio(
      tester,
      db,
      overrides: [
        exportSharerProvider.overrideWithValue((_, _) async => calls++),
      ],
    );
    await openSettings(tester);
    await tap(tester, find.byKey(const Key('settings-export')));
    await tap(tester, find.text('Cancelar'));
    expect(calls, 0);
    await disposeEcosaurio(tester, db);
  });

  testWidgets('si exportar falla, lo dice sin perder nada', (tester) async {
    await pumpEcosaurio(
      tester,
      db,
      overrides: [
        exportSharerProvider.overrideWithValue(
          (_, _) async => throw StateError('sin espacio'),
        ),
      ],
    );
    await openSettings(tester);
    await tap(tester, find.byKey(const Key('settings-export')));
    await tap(tester, find.byKey(const Key('confirm-export')));
    expect(
      find.text('No se pudo exportar. Tus datos siguen intactos.'),
      findsOneWidget,
    );
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA26.1, CA26.2: borrar todo con confirmación doble', (
    tester,
  ) async {
    final fresh = memoryDatabase();
    await pumpEcosaurio(
      tester,
      db,
      reopen: () => fresh,
      overrides: [databaseFilesProvider.overrideWithValue(files)],
    );
    await openSettings(tester);
    await tap(tester, find.byKey(const Key('settings-erase')));
    // Primer paso: explica qué se borra. Cancelar no borra.
    expect(find.text('¿Borrar todos tus datos?'), findsOneWidget);
    await tap(tester, find.text('Cancelar'));
    expect(files.deletes, 0);

    await tap(tester, find.byKey(const Key('settings-erase')));
    await tap(tester, find.byKey(const Key('erase-continue')));
    expect(find.byKey(const Key('erase-export-first')), findsOneWidget);

    // Segundo paso: el botón se habilita solo al escribir BORRAR.
    FilledButton button() =>
        tester.widget<FilledButton>(find.byKey(const Key('erase-confirm')));
    expect(button().onPressed, isNull);
    await tester.enterText(
      find.byKey(const Key('erase-confirm-field')),
      'borra',
    );
    await settle(tester);
    expect(button().onPressed, isNull);
    await tester.enterText(
      find.byKey(const Key('erase-confirm-field')),
      'borrar',
    );
    await settle(tester);
    expect(button().onPressed, isNotNull);

    await eraseAndWait(tester);
    expect(files.deletes, 1);
    expect(
      await onDb(tester, DatabaseKeyStore(const FlutterSecureStorage()).read),
      isNull,
    );
    // La app vuelve a la bienvenida, con una base vacía.
    expect(find.text('Bienvenido a Ecosaurio'), findsOneWidget);
    expect(
      await onDb(tester, DriftAccountRepository(fresh, clock: () => 0).getAll),
      isEmpty,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await onDb(tester, fresh.close);
  });

  group('clave faltante (US-27)', () {
    Future<void> pumpMissing(
      WidgetTester tester, {
      required List<AppDatabase Function()> opens,
    }) async {
      tester.view.physicalSize = const Size(1236, 2745);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      var i = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseFilesProvider.overrideWithValue(files),
            noExportLeftovers,
            appDatabaseProvider.overrideWith((ref) async {
              final open = opens[i < opens.length ? i : opens.length - 1];
              i++;
              return open();
            }),
          ],
          child: const EcosaurioApp(),
        ),
      );
      await settle(tester);
    }

    AppDatabase missing() => throw DatabaseKeyMissingError();

    testWidgets('CA27.1, CA27.2: avisa sin borrar y reintentar abre', (
      tester,
    ) async {
      await pumpMissing(tester, opens: [missing, () => db]);
      expect(find.byKey(const Key('key-missing-title')), findsOneWidget);
      expect(find.textContaining('No borramos nada'), findsOneWidget);
      expect(files.deletes, 0);

      await tap(tester, find.byKey(const Key('key-missing-retry')));
      expect(find.byKey(const Key('key-missing-title')), findsNothing);
      expect(find.byKey(const Key('open-settings')), findsOneWidget);
      expect(files.deletes, 0);
      await disposeEcosaurio(tester, db);
    });

    testWidgets('CA27.3: empezar de cero pide la confirmación doble', (
      tester,
    ) async {
      final fresh = memoryDatabase();
      await pumpMissing(tester, opens: [missing, () => fresh]);
      await tap(tester, find.byKey(const Key('key-missing-reset')));
      expect(find.text('¿Borrar todos tus datos?'), findsOneWidget);
      await tap(tester, find.byKey(const Key('erase-continue')));
      // Sin exportar: la base no se puede leer.
      expect(find.byKey(const Key('erase-export-first')), findsNothing);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('erase-confirm')))
            .onPressed,
        isNull,
      );
      expect(files.deletes, 0);

      await tester.enterText(
        find.byKey(const Key('erase-confirm-field')),
        'BORRAR',
      );
      await settle(tester);
      await eraseAndWait(tester);
      expect(files.deletes, 1);
      expect(find.text('Bienvenido a Ecosaurio'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await onDb(tester, fresh.close);
      await onDb(tester, db.close);
    });
  });
}
