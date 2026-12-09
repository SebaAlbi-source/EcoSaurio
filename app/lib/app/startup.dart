import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/persistence/database_provider.dart';
import '../features/welcome/application/welcome_providers.dart';

class StartupState {
  const StartupState({required this.welcomeSeen});
  final bool welcomeSeen;
}

/// Abre la base cifrada y lee lo necesario para decidir la primera pantalla.
final startupProvider = FutureProvider<StartupState>((ref) async {
  await ref.watch(appDatabaseProvider.future);
  final seen = await ref.watch(welcomeRepositoryProvider).isSeen();
  return StartupState(welcomeSeen: seen);
});
