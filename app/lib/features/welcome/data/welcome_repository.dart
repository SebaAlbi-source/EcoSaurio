import '../../../core/persistence/app_database.dart';

/// Guarda si la bienvenida ya se mostró, en la base local cifrada.
/// No depende de cuenta registrada ni de internet.
class WelcomeRepository {
  WelcomeRepository(this._db);

  static const seenKey = 'welcome_seen';

  final AppDatabase _db;

  Future<bool> isSeen() async => await _db.readMetadata(seenKey) == 'true';

  Future<void> markSeen() => _db.putMetadata(seenKey, 'true');
}
