import 'dart:convert';

import 'package:drift/drift.dart';

import 'app_database.dart';

/// Escribe una fila de `change_log` (trazabilidad de cambios).
Future<void> writeChangeLog(
  AppDatabase db, {
  required String entity,
  required String entityId,
  required String action,
  required Map<String, Object?>? before,
  required Map<String, Object?>? after,
  required int at,
}) => db
    .into(db.changeLog)
    .insert(
      ChangeLogCompanion.insert(
        entity: entity,
        entityId: entityId,
        action: action,
        before: Value(before == null ? null : jsonEncode(before)),
        after: Value(after == null ? null : jsonEncode(after)),
        at: at,
      ),
    );
