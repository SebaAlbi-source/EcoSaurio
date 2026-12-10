import 'package:drift/drift.dart';

import '../../../core/persistence/app_database.dart';
import '../application/dialogue_bag.dart';

/// Guarda la bolsa de frases de cada situación en la base local.
/// Solo ids de frases: nada de datos financieros.
class CompanionHistoryRepository {
  CompanionHistoryRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  Future<DialogueBag?> read(String situation) async {
    final row = await (_db.select(
      _db.companionHistory,
    )..where((t) => t.situation.equals(situation))).getSingleOrNull();
    if (row == null) return null;
    return DialogueBag(
      remaining: row.remaining.isEmpty ? const [] : row.remaining.split(','),
      last: row.lastLine,
    );
  }

  Future<void> write(String situation, DialogueBag bag) => _db
      .into(_db.companionHistory)
      .insertOnConflictUpdate(
        CompanionHistoryCompanion.insert(
          situation: situation,
          remaining: bag.remaining.join(','),
          lastLine: Value(bag.last),
          updatedAt: _clock().millisecondsSinceEpoch,
        ),
      );
}
