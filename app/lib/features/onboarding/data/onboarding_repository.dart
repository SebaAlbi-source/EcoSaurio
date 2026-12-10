import '../../../core/persistence/app_database.dart';

/// Recuerda si el usuario ya respondió su ingreso mensual (RN-002b), aunque
/// haya sido 0. Se guarda en los metadatos de la base local cifrada.
class OnboardingRepository {
  OnboardingRepository(this._db);

  static const incomeAnsweredKey = 'monthly_income_answered';

  final AppDatabase _db;

  Future<bool> incomeAnswered() async =>
      await _db.readMetadata(incomeAnsweredKey) == 'true';

  Future<void> markIncomeAnswered() =>
      _db.putMetadata(incomeAnsweredKey, 'true');
}
