import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// Datos técnicos de la app (versión del esquema, banderas internas).
///
/// Es la única tabla del esqueleto. Las tablas del producto (cuentas,
/// movimientos, compromisos) se agregan en sus sprints, con migraciones.
class AppMetadata extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(tables: [AppMetadata])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;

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
