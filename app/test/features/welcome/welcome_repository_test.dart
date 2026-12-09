import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/core/persistence/encrypted_executor.dart';
import 'package:ecosaurio/features/welcome/data/welcome_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/persistence/encryption_checks.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('la bandera de bienvenida persiste en la base cifrada', () async {
    final dir = Directory.systemTemp.createTempSync('ecosaurio_wel_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/test.db');
    AppDatabase open() => AppDatabase(
      openEncryptedExecutor(file, key: keyA, inBackground: false),
    );

    final db = open();
    expect(await WelcomeRepository(db).isSeen(), isFalse);
    await WelcomeRepository(db).markSeen();
    await db.close();

    final reopened = open();
    expect(await WelcomeRepository(reopened).isSeen(), isTrue);
    await reopened.close();
  });
}
