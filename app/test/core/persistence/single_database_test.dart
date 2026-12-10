import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:ecosaurio/core/persistence/database_provider.dart';
import 'package:ecosaurio/features/settings/application/privacy_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

/// CA8.13: al borrar todo y abrir la base nueva, la anterior ya está cerrada;
/// Drift no avisa de dos instancias a la vez. Archivo propio: el conteo de
/// instancias de Drift es global en cada archivo de pruebas.
void main() {
  test('borrar todo no deja dos bases abiertas a la vez', () async {
    final dir = Directory.systemTemp.createTempSync('ecosaurio_single_');
    addTearDown(() => dir.deleteSync(recursive: true));
    FlutterSecureStorage.setMockInitialValues({});
    final warnings = <String>[];
    final original = driftRuntimeOptions.debugPrint;
    driftRuntimeOptions.debugPrint = warnings.add;
    addTearDown(() => driftRuntimeOptions.debugPrint = original);
    final container = ProviderContainer(
      overrides: [
        databaseFilesProvider.overrideWithValue(DatabaseFiles(() async => dir)),
        nextFrameProvider.overrideWithValue(() async {}),
        exportLeftoversProvider.overrideWithValue(
          ExportLeftovers(() async => dir),
        ),
      ],
    );

    final first = await container.read(appDatabaseProvider.future);
    await first.putMetadata('welcome_seen', 'true');
    await container.read(dataEraserProvider).eraseAll();
    final fresh = await container.read(appDatabaseProvider.future);
    expect(await fresh.readMetadata('welcome_seen'), isNull);

    expect(warnings.where((w) => w.contains('multiple times')), isEmpty);
    await fresh.close();
    container.dispose();
  });
}
