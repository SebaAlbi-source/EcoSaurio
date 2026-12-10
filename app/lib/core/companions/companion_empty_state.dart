import 'package:material_ui/material_ui.dart';

import '../widgets/sprite_animation.dart';
import 'character_pose.dart';

/// Pantalla vacía con un personaje y una frase (Sprint 9, CA9.12).
class CompanionEmptyState extends StatelessWidget {
  const CompanionEmptyState({
    super.key,
    required this.pose,
    required this.text,
  });

  final CharacterPose pose;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      children: [
        ExcludeSemantics(
          child: SpriteAnimation.pose(
            pose,
            height: 96,
            animate: !MediaQuery.of(context).disableAnimations,
          ),
        ),
        const SizedBox(height: 12),
        Text(text, textAlign: TextAlign.center),
      ],
    ),
  );
}
