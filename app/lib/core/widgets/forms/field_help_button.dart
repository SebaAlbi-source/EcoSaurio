import 'package:material_ui/material_ui.dart';

import '../../companions/character_pose.dart';
import '../sprite_animation.dart';

/// Ícono «?» junto a un campo: muestra una ayuda corta de Eco (Sprint 8,
/// T16, D5).
class FieldHelpButton extends StatelessWidget {
  const FieldHelpButton({
    super.key,
    required this.text,
    this.pose = CharacterPose.ecoPoint,
  });

  final String text;
  final CharacterPose pose;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Ayuda',
      visualDensity: VisualDensity.compact,
      icon: const Icon(Icons.help_outline),
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (sheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: SpriteAnimation.pose(
                    pose,
                    height: 72,
                    animate: !MediaQuery.of(sheet).disableAnimations,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    key: const Key('field-help-text'),
                    style: Theme.of(sheet).textTheme.bodyLarge,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
