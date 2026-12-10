import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/companions/character_pose.dart';
import '../../../core/widgets/sprite_animation.dart';
import '../application/welcome_providers.dart';

/// Bienvenida (US-01). Se muestra solo la primera vez.
class WelcomePage extends ConsumerWidget {
  const WelcomePage({super.key});

  static const ecoIntro =
      'Soy Eco. Te ayudo a registrar y organizar tus ingresos y gastos.';
  static const saurioIntro =
      'Soy Saurio. Analizo tus gastos y encuentro oportunidades de ahorro.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final animate = !MediaQuery.of(context).disableAnimations;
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
                  SpriteAnimation(
                    frames: CharacterPose.ecoCoins.frames,
                    semanticLabel: 'Eco',
                    animate: animate,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ecoIntro,
                    style: textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  SpriteAnimation(
                    frames: CharacterPose.saurioCalculator.frames,
                    semanticLabel: 'Saurio',
                    animate: animate,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    saurioIntro,
                    style: textTheme.titleMedium,
                    textAlign: TextAlign.center,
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
