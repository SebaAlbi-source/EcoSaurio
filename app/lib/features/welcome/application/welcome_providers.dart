import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/persistence/database_provider.dart';
import '../data/welcome_repository.dart';

final welcomeRepositoryProvider = Provider<WelcomeRepository>(
  (ref) => WelcomeRepository(ref.watch(appDatabaseProvider).requireValue),
);
