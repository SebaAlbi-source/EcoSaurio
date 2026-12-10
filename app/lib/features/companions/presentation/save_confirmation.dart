import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/companions/character_pose.dart';
import '../../../core/widgets/sprite_animation.dart';
import '../application/companion_providers.dart';
import '../application/dialogue_catalog.dart';

/// Confirmación breve después de guardar (Sprint 8, D2): un aviso abajo, de
/// 3 segundos, con Eco feliz y una frase dino. No bloquea nada.
///
/// Se llama justo antes de cerrar el formulario: el aviso aparece en la
/// pantalla de destino.
void announceSaved(BuildContext context, WidgetRef ref) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  ref.read(companionServiceProvider).nextLine(CompanionSituation.saved).then(
    (line) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            key: const Key('save-confirmation'),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
            content: _SavedContent(text: line.text),
          ),
        );
    },
    // Si la base falla, se guardó igual: solo no hay aviso.
    onError: (Object _) {},
  );
}

class _SavedContent extends StatelessWidget {
  const _SavedContent({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ExcludeSemantics(
          child: SpriteAnimation.pose(
            CharacterPose.ecoHappy,
            height: 40,
            animate: !MediaQuery.of(context).disableAnimations,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(text, key: const Key('save-confirmation-text'))),
      ],
    );
  }
}
