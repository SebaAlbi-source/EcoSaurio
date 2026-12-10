import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/core/persistence/clock.dart';
import 'package:ecosaurio/core/persistence/database_key_store.dart';
import 'package:ecosaurio/core/persistence/database_provider.dart';
import 'package:ecosaurio/features/accounts/data/drift_account_repository.dart';
import 'package:ecosaurio/features/budgets/data/drift_budget_repository.dart';
import 'package:ecosaurio/features/commitments/data/drift_commitment_repository.dart';
import 'package:ecosaurio/features/goals/data/drift_goal_repository.dart';
import 'package:ecosaurio/features/movements/data/drift_movement_repository.dart';
import 'package:ecosaurio/features/settings/application/data_export.dart';
import 'package:ecosaurio/features/settings/application/privacy_providers.dart';
import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

/// Exportación de datos (US-25).
void main() {
  late AppDatabase db;
  final now = DateTime(2026, 12, 9, 12);

  setUp(() => db = memoryDatabase());
  tearDown(() => db.close());

  Future<void> seed() async {
    final accounts = DriftAccountRepository(db, clock: () => 1);
    for (final (id, name) in [('A', 'Cuenta; corriente'), ('S', 'Ahorro')]) {
      await accounts.save(
        Account(
          id: id,
          name: name,
          type: AccountType.checking,
          initialBalance: const Money.clp(500000),
          status: AccountStatus.active,
        ),
      );
    }
    final movements = DriftMovementRepository(db, clock: () => 2);
    await movements.save(
      Movement(
        id: 'm1',
        kind: MovementKind.expense,
        amount: const Money.clp(15990),
        date: LocalDate(2026, 12, 2),
        accountId: 'A',
        categoryId: 'base-ex-food',
        description: 'Pan "amasado"',
      ),
    );
    await movements.save(
      Movement(
        id: 'm2',
        kind: MovementKind.income,
        amount: const Money.clp(800000),
        date: LocalDate(2026, 12, 1),
        accountId: 'A',
        categoryId: 'base-in-salary',
      ),
    );
    await movements.save(
      Movement(
        id: 'gone',
        kind: MovementKind.expense,
        amount: const Money.clp(1000),
        date: LocalDate(2026, 12, 3),
        accountId: 'A',
        categoryId: 'base-ex-food',
      ),
    );
    await movements.delete('gone');
    await movements.saveTransfer(
      Transfer.create(
        id: 't1',
        outId: 't1-out',
        inId: 't1-in',
        fromAccountId: 'A',
        toAccountId: 'S',
        amount: const Money.clp(100000),
        date: LocalDate(2026, 12, 4),
      ),
    );
    await DriftCommitmentRepository(db, clock: () => 3).save(
      Commitment(
        id: 'rent',
        kind: CommitmentKind.expense,
        name: 'Arriendo',
        estimatedAmount: const Money.clp(300000),
        categoryId: 'base-ex-housing',
        schedule: Schedule(LocalDate(2026, 12, 5), Frequency.monthly),
        status: CommitmentStatus.active,
        activeFrom: LocalDate(2026, 12, 1),
      ),
    );
    await DriftBudgetRepository(db, clock: () => 4).create(
      Budget(
        id: 'b1',
        categoryId: 'base-ex-food',
        limits: [
          BudgetLimit(
            id: 'l1',
            fromMonth: LocalDate(2026, 12, 1),
            amount: const Money.clp(200000),
          ),
        ],
      ),
    );
    final goals = DriftGoalRepository(db, clock: () => 5);
    await goals.save(
      const Goal(
        id: 'g1',
        name: 'Viaje',
        targetAmount: Money.clp(1000000),
        status: GoalStatus.active,
      ),
    );
    await goals.addContribution(
      GoalContribution(
        id: 'c1',
        goalId: 'g1',
        amount: const Money.clp(50000),
        date: LocalDate(2026, 12, 6),
      ),
    );
  }

  Future<ExportBundle> build() => DataExport(db, () => now).build();

  test('CA25.1, CA25.2: el JSON trae cada tabla con montos enteros', () async {
    await seed();
    final bundle = await build();
    final json = jsonDecode(bundle.json) as Map<String, dynamic>;
    expect(json['format'], 'ecosaurio-export');
    expect(json['schemaVersion'], 5);
    final tables = json['tables'] as Map<String, dynamic>;
    expect(tables.keys, DataExport.tables);
    int count(String t) => (tables[t] as List).length;
    expect(count('accounts'), 2);
    // m1, m2, el eliminado y los dos lados de la transferencia.
    expect(count('movements'), 5);
    expect(count('transfers'), 1);
    expect(count('commitments'), 1);
    expect(count('budgets'), 1);
    expect(count('budget_limits'), 1);
    expect(count('goals'), 1);
    expect(count('goal_contributions'), 1);
    expect(count('categories'), greaterThan(0));

    final m1 = (tables['movements'] as List)
        .cast<Map<String, dynamic>>()
        .firstWhere((m) => m['id'] == 'm1');
    expect(m1['amount'], 15990);
    expect(m1['amount'], isA<int>());
    final gone = (tables['movements'] as List)
        .cast<Map<String, dynamic>>()
        .firstWhere((m) => m['id'] == 'gone');
    expect(gone['deleted_at'], isNotNull);
    expect(tables.containsKey('change_log'), isFalse);
  });

  test('CA25.3: CSV para Excel, sin eliminados y con transferencias', () async {
    await seed();
    final csv = (await build()).csv;
    expect(csv.startsWith('﻿'), isTrue);
    final lines = csv.substring(1).trimRight().split('\r\n');
    expect(lines.first, 'Fecha;Tipo;Monto;Cuenta;Categoría;Descripción');
    expect(lines, hasLength(5)); // encabezado + m2, m1 y los dos lados.
    expect(lines[1], startsWith('2026-12-01;Ingreso;800000;'));
    expect(
      lines[2],
      '2026-12-02;Gasto;15990;"Cuenta; corriente";Alimentación;'
      '"Pan ""amasado"""',
    );
    expect(lines.where((l) => l.contains('Transferencia')), hasLength(2));
    expect(csv.contains('1000;'), isFalse);
  });

  test('CA25.5: sin datos propios también exporta y lo explica', () async {
    final bundle = await build();
    expect(bundle.readme, contains('Aún no tenías datos propios'));
    expect(bundle.csv.substring(1).trimRight().split('\r\n'), hasLength(1));
  });

  test('el zip trae los tres archivos', () async {
    await seed();
    final archive = ZipDecoder().decodeBytes((await build()).zip());
    expect(archive.files.map((f) => f.name), [
      ExportBundle.jsonName,
      ExportBundle.csvName,
      ExportBundle.readmeName,
    ]);
  });

  test('CA25.4: la clave de la base no aparece en lo exportado', () async {
    await seed();
    const key =
        '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';
    // La clave está en el almacén seguro, como en el teléfono.
    FlutterSecureStorage.setMockInitialValues({DatabaseKeyStore.keyName: key});
    Uint8List? shared;
    String? name;
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWith((ref) async => db),
        clockProvider.overrideWithValue(() => now.millisecondsSinceEpoch),
        noExportLeftovers,
        exportSharerProvider.overrideWithValue((bytes, fileName) async {
          shared = bytes;
          name = fileName;
        }),
      ],
    );
    addTearDown(container.dispose);
    await container.read(exportServiceProvider).exportAndShare();
    expect(name, 'ecosaurio-datos-2026-12-09.zip');
    for (final file in ZipDecoder().decodeBytes(shared!).files) {
      final content = utf8.decode(file.content as List<int>);
      expect(content.contains(key), isFalse);
      expect(content.contains('database_key'), isFalse);
    }
  });

  test('el zip temporal se borra después de compartir', () async {
    final dir = Directory.systemTemp.createTempSync('eco-export');
    addTearDown(() => dir.deleteSync(recursive: true));
    File? seen;
    await ZipSharer(() async => dir, (file) async {
      seen = file;
      expect(file.existsSync(), isTrue);
    })(Uint8List.fromList([1, 2, 3]), 'datos.zip');
    expect(seen!.path.endsWith('datos.zip'), isTrue);
    expect(seen!.existsSync(), isFalse);
  });

  test('si compartir falla, el zip temporal también se borra', () async {
    final dir = Directory.systemTemp.createTempSync('eco-export');
    addTearDown(() => dir.deleteSync(recursive: true));
    await expectLater(
      ZipSharer(() async => dir, (file) async => throw StateError('x'))(
        Uint8List.fromList([1]),
        'datos.zip',
      ),
      throwsStateError,
    );
    expect(dir.listSync(), isEmpty);
  });

  test(
    'borra las copias de exportaciones que dejó la hoja de compartir',
    () async {
      final dir = Directory.systemTemp.createTempSync('eco-export');
      addTearDown(() => dir.deleteSync(recursive: true));
      final shareDir = Directory('${dir.path}/share_plus')..createSync();
      final copy = File('${shareDir.path}/ecosaurio-datos-2026-12-10.zip')
        ..writeAsStringSync('x');
      final own = File('${dir.path}/ecosaurio-datos-2026-12-09.zip')
        ..writeAsStringSync('x');
      final other = File('${shareDir.path}/foto.jpg')..writeAsStringSync('x');
      expect(await ExportLeftovers(() async => dir).clean(), 2);
      expect(copy.existsSync(), isFalse);
      expect(own.existsSync(), isFalse);
      expect(other.existsSync(), isTrue);
      // Sin carpeta temporal, no falla.
      expect(
        await ExportLeftovers(() async => Directory('${dir.path}/nada'))
            .clean(),
        0,
      );
    },
  );
}
