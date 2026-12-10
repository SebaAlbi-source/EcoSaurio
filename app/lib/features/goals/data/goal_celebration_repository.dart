import '../../../core/persistence/app_database.dart';

/// Recuerda qué metas ya se celebraron, para mostrar la celebración una sola
/// vez por meta (Sprint 9, D6). Se guarda en los metadatos de la base local
/// cifrada.
class GoalCelebrationRepository {
  GoalCelebrationRepository(this._db);

  static String keyFor(String goalId) => 'goal_celebrated_$goalId';

  final AppDatabase _db;

  Future<bool> celebrated(String goalId) async =>
      await _db.readMetadata(keyFor(goalId)) == 'true';

  Future<void> markCelebrated(String goalId) =>
      _db.putMetadata(keyFor(goalId), 'true');
}
