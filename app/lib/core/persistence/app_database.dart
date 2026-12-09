import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// Datos técnicos de la app (bandera de bienvenida, banderas internas).
/// No guarda datos financieros.
class AppMetadata extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Cuentas del usuario (schemaVersion 2). Ver docs/DATABASE_SCHEMA.md.
///
/// Guarda el saldo inicial; el saldo actual se calcula en `finance_core` y no
/// tiene columna. Las columnas `created_at` a `deleted_at` preparan la
/// sincronización del MVP 2 (ADR 0005).
@DataClassName('AccountRow')
class Accounts extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => text()();
  TextColumn get currency => text()();
  IntColumn get initialBalance => integer()();
  TextColumn get status => text()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [AppMetadata, Accounts])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Historial de versiones:
  /// 1. `app_metadata` (Sprint 0).
  /// 2. `accounts` (Sprint 1).
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(accounts);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> putMetadata(String key, String value) => into(
    appMetadata,
  ).insertOnConflictUpdate(AppMetadataCompanion.insert(key: key, value: value));

  Future<String?> readMetadata(String key) async {
    final row = await (select(
      appMetadata,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }
}
