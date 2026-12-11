import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/persistence/database_provider.dart';
import '../features/settings/application/privacy_providers.dart';
import '../features/welcome/application/welcome_providers.dart';

class StartupState {
  const StartupState({required this.welcomeSeen});
  final bool welcomeSeen;
}

/// Abre la base cifrada y lee lo necesario para decidir la primera pantalla.
final startupProvider = FutureProvider<StartupState>((ref) async {
  await ref.watch(appDatabaseProvider.future);
  // Copias de exportaciones anteriores (sin cifrar) que dejó la hoja de
  // compartir. Si fallara, la app abre igual.
  try {
    await ref.read(exportLeftoversProvider).clean();
  } on Object {
    // Sin efecto en los datos: se reintenta en la próxima apertura.
  }
  final seen = await ref.watch(welcomeRepositoryProvider).isSeen();
  return StartupState(welcomeSeen: seen);
});
