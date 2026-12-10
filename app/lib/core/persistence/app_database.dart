import 'package:drift/drift.dart';
import 'package:finance_core/finance_core.dart' show BaseCategories;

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

/// Categorías de ingreso o gasto (schemaVersion 3). La lista base se inserta
/// al crear o migrar la base, con ids fijos.
@DataClassName('CategoryRow')
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get kind => text()();
  BoolColumn get isBase => boolean().withDefault(const Constant(false))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Une los dos lados de una transferencia propia (RN-007).
@DataClassName('TransferRow')
class Transfers extends Table {
  TextColumn get id => text()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Ingresos, gastos y lados de transferencias (schemaVersion 3).
///
/// `amount` siempre es positivo; `kind` da el signo. Eliminar es lógico
/// (`deleted_at`): la fila se conserva para el historial y la sincronización.
@DataClassName('MovementRow')
class Movements extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  IntColumn get amount =>
      integer().check(const CustomExpression<bool>('amount > 0'))();
  TextColumn get currency => text()();
  TextColumn get date => text()();
  TextColumn get accountId => text().references(Accounts, #id)();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();
  TextColumn get description => text().nullable()();
  TextColumn get transferId => text().nullable().references(Transfers, #id)();
  TextColumn get origin => text()();
  TextColumn get status => text()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Historial de cambios (trazabilidad). Cada alta, edición y eliminación de
/// un movimiento o transferencia deja una fila con los valores antes y
/// después, en JSON.
@DataClassName('ChangeLogRow')
class ChangeLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entity => text()();
  TextColumn get entityId => text()();
  TextColumn get action => text()();
  TextColumn get before => text().nullable()();
  TextColumn get after => text().nullable()();
  IntColumn get at => integer()();
}

/// Ingresos esperados y compromisos (schemaVersion 4). No afectan saldos.
@DataClassName('CommitmentRow')
class Commitments extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get name => text()();
  TextColumn get categoryId => text().references(Categories, #id)();
  IntColumn get estimatedAmount =>
      integer().check(const CustomExpression<bool>('estimated_amount > 0'))();
  TextColumn get currency => text()();
  TextColumn get frequency => text()();
  IntColumn get intervalCount => integer()();
  TextColumn get intervalUnit => text()();
  TextColumn get firstDue => text()();
  TextColumn get activeFrom => text()();
  TextColumn get accountId => text().nullable().references(Accounts, #id)();
  TextColumn get status => text()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Vencimientos resueltos: pagados (con su movimiento) u omitidos. Los
/// pendientes no se guardan; se calculan.
@DataClassName('ResolutionRow')
class CommitmentResolutions extends Table {
  TextColumn get id => text()();
  TextColumn get commitmentId => text().references(Commitments, #id)();
  TextColumn get dueDate => text()();
  TextColumn get status => text()();
  TextColumn get movementId =>
      text().nullable().unique().references(Movements, #id)();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {commitmentId, dueDate},
  ];
}

/// Presupuestos mensuales por categoría de gasto (schemaVersion 5).
@DataClassName('BudgetRow')
class Budgets extends Table {
  TextColumn get id => text()();
  TextColumn get categoryId => text().references(Categories, #id)();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Límite de un presupuesto vigente desde `from_month` (`YYYY-MM`).
@DataClassName('BudgetLimitRow')
class BudgetLimits extends Table {
  TextColumn get id => text()();
  TextColumn get budgetId => text().references(Budgets, #id)();
  TextColumn get fromMonth => text()();
  IntColumn get amount =>
      integer().check(const CustomExpression<bool>('amount > 0'))();
  TextColumn get currency => text()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {budgetId, fromMonth},
  ];
}

/// Metas de ahorro (schemaVersion 5).
@DataClassName('GoalRow')
class Goals extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get targetAmount =>
      integer().check(const CustomExpression<bool>('target_amount > 0'))();
  TextColumn get currency => text()();
  TextColumn get targetDate => text().nullable()();
  TextColumn get accountId => text().nullable().references(Accounts, #id)();
  TextColumn get status => text()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Aportes (positivos) y retiros (negativos) de una meta. No son gastos; si
/// se movió dinero, `transfer_id` apunta a la transferencia propia.
@DataClassName('GoalContributionRow')
class GoalContributions extends Table {
  TextColumn get id => text()();
  TextColumn get goalId => text().references(Goals, #id)();
  IntColumn get amount =>
      integer().check(const CustomExpression<bool>('amount <> 0'))();
  TextColumn get currency => text()();
  TextColumn get date => text()();
  TextColumn get note => text().nullable()();
  TextColumn get transferId => text().nullable().references(Transfers, #id)();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Frases de Eco ya mostradas, por situación (schemaVersion 6). Guarda la
/// bolsa de frases que quedan y la última, para no repetir. Solo ids de
/// frases, sin datos financieros.
@DataClassName('CompanionHistoryRow')
class CompanionHistory extends Table {
  TextColumn get situation => text()();

  /// Ids de las frases que quedan en la bolsa, separados por comas.
  TextColumn get remaining => text()();
  TextColumn get lastLine => text().nullable()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {situation};
}

@DriftDatabase(
  tables: [
    AppMetadata,
    Accounts,
    Categories,
    Transfers,
    Movements,
    ChangeLog,
    Commitments,
    CommitmentResolutions,
    Budgets,
    BudgetLimits,
    Goals,
    GoalContributions,
    CompanionHistory,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Historial de versiones:
  /// 1. `app_metadata` (Sprint 0).
  /// 2. `accounts` (Sprint 1).
  /// 3. `categories` con su lista base, `transfers`, `movements` y
  ///    `change_log` (Sprint 2).
  /// 4. `commitments` y `commitment_resolutions` (Sprint 3).
  /// 5. `budgets`, `budget_limits`, `goals` y `goal_contributions`
  ///    (Sprint 5).
  /// 6. `companion_history` (Sprint 7).
  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _insertBaseCategories();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(accounts);
      }
      if (from < 3) {
        await m.createTable(categories);
        await m.createTable(transfers);
        await m.createTable(movements);
        await m.createTable(changeLog);
        await _insertBaseCategories();
      }
      if (from < 4) {
        await m.createTable(commitments);
        await m.createTable(commitmentResolutions);
      }
      if (from < 5) {
        await m.createTable(budgets);
        await m.createTable(budgetLimits);
        await m.createTable(goals);
        await m.createTable(goalContributions);
      }
      if (from < 6) {
        await m.createTable(companionHistory);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _insertBaseCategories() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await batch((b) {
      b.insertAll(categories, [
        // createdAt correlativo: conserva el orden de la lista base.
        for (final (i, c) in BaseCategories.all.indexed)
          CategoriesCompanion.insert(
            id: c.id,
            name: c.name,
            kind: c.kind.name,
            isBase: const Value(true),
            createdAt: now + i,
            updatedAt: now + i,
          ),
      ], mode: InsertMode.insertOrIgnore);
    });
  }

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
