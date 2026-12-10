import 'package:material_ui/material_ui.dart';

import '../widgets/sprite_animation.dart';
import 'character_pose.dart';
import 'speech_bubble.dart';

/// Un personaje con su globo de diálogo, para el encabezado de una pantalla.
///
/// Con [compact] (por ejemplo, con el teclado abierto) el personaje se achica
/// y la frase usa una letra más chica, para no tapar los campos. Con
/// "reducir movimiento" el personaje queda quieto y la frase aparece sin
/// transición.
class CompanionHeader extends StatelessWidget {
  const CompanionHeader({
    super.key,
    required this.pose,
    required this.text,
    this.compact = false,
  });

  final CharacterPose pose;

  /// Frase del personaje; nula mientras se elige.
  final String? text;
  final bool compact;

  static const fullHeight = 88.0;
  static const compactHeight = 44.0;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final textTheme = Theme.of(context).textTheme;
    const duration = Duration(milliseconds: 200);
    final bubble = text == null
        ? const SizedBox.shrink()
        : SpeechBubble(
            key: ValueKey(text),
            child: Semantics(
              label: '${pose.character.displayName} dice',
              child: Text(
                text!,
                key: const Key('companion-line'),
                maxLines: compact ? 2 : 4,
                overflow: TextOverflow.ellipsis,
                style: compact ? textTheme.bodyMedium : textTheme.bodyLarge,
              ),
            ),
          );
    final content = Padding(
      padding: EdgeInsets.fromLTRB(12, compact ? 4 : 12, 16, compact ? 4 : 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ExcludeSemantics(
            child: SpriteAnimation.pose(
              pose,
              height: compact ? compactHeight : fullHeight,
              animate: !reduceMotion,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            // Con "reducir movimiento", la frase aparece sin transición.
            child: reduceMotion
                ? bubble
                : AnimatedSwitcher(duration: duration, child: bubble),
          ),
        ],
      ),
    );
    if (reduceMotion) return content;
    return AnimatedSize(
      duration: duration,
      alignment: Alignment.topCenter,
      child: content,
    );
  }
}

/// Eco y Saurio juntos (bienvenida, logros, fin del onboarding), cada uno con
/// su pose y como máximo una frase cada uno.
class CompanionScene extends StatelessWidget {
  const CompanionScene({
    super.key,
    required this.ecoPose,
    required this.saurioPose,
    this.ecoText,
    this.saurioText,
    this.height = 120,
  });

  final CharacterPose ecoPose;
  final CharacterPose saurioPose;
  final String? ecoText;
  final String? saurioText;
  final double height;

  @override
  Widget build(BuildContext context) {
    final animate = !MediaQuery.of(context).disableAnimations;
    final style = Theme.of(context).textTheme.bodyLarge;
    Widget side(CharacterPose pose, String? text) => Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SpriteAnimation.pose(pose, height: height, animate: animate),
          if (text != null) ...[
            const SizedBox(height: 8),
            SpeechBubble(
              tailOnLeft: false,
              child: Text(text, style: style, textAlign: TextAlign.center),
            ),
          ],
        ],
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [side(ecoPose, ecoText), side(saurioPose, saurioText)],
    );
  }
}
