import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/companions/character_pose.dart';
import '../../../core/companions/companion_header.dart';
import '../application/welcome_providers.dart';

/// Bienvenida (US-01). Se muestra solo la primera vez. Eco y Saurio se
/// presentan juntos con los textos nuevos (D4 del Sprint 7, Sprint 9).
class WelcomePage extends ConsumerWidget {
  const WelcomePage({super.key});

  static const ecoIntro =
      '¡Hola! Soy Eco. Voy a ayudarte a ordenar tus lucas y llevar tus '
      'cuentas al día.';
  static const saurioIntro =
      '¡Y yo soy Saurio! Me encargaré de analizar tus gastos y buscar '
      'oportunidades para ahorrar. ¡Activando el dinoanálisis!';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  Text(
                    'Bienvenido a Ecosaurio',
                    style: textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  const CompanionScene(
                    key: Key('welcome-scene'),
                    ecoPose: CharacterPose.ecoWave,
                    saurioPose: CharacterPose.saurioCalculator,
                    ecoText: ecoIntro,
                    saurioText: saurioIntro,
                  ),
                  const SizedBox(height: 40),
                  FilledButton(
                    onPressed: () async {
                      await ref.read(welcomeRepositoryProvider).markSeen();
                      if (context.mounted) context.go('/onboarding');
                    },
                    child: const Text('Comenzar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
