import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../companions/character_pose.dart';

/// Animación de un personaje a partir de cuadros recortados de su hoja
/// oficial (tool/sprites/extract_frames.py).
///
/// Usa `FilterQuality.none` (vecino más cercano) para no suavizar el pixel
/// art al escalar. Con [animate] en falso muestra el primer cuadro quieto
/// (reducir movimiento, pruebas).
class SpriteAnimation extends StatefulWidget {
  const SpriteAnimation({
    super.key,
    required this.frames,
    required this.semanticLabel,
    this.height = 140,
    this.frameDuration = const Duration(milliseconds: 220),
    this.animate = true,
    this.loop = true,
    this.onComplete,
  });

  /// Animación de [pose], con el nombre del personaje como etiqueta.
  SpriteAnimation.pose(
    CharacterPose pose, {
    Key? key,
    double height = 140,
    Duration frameDuration = const Duration(milliseconds: 220),
    bool animate = true,
    bool loop = true,
    VoidCallback? onComplete,
  }) : this(
         key: key,
         frames: pose.frames,
         semanticLabel: pose.character.displayName,
         height: height,
         frameDuration: frameDuration,
         animate: animate,
         loop: loop,
         onComplete: onComplete,
       );

  final List<String> frames;
  final String semanticLabel;
  final double height;
  final Duration frameDuration;

  /// Desactivable en pruebas y cuando el usuario reduce animaciones.
  final bool animate;

  /// En falso, se reproduce una vez y queda en el último cuadro.
  final bool loop;

  /// Se llama al terminar una reproducción sin bucle.
  final VoidCallback? onComplete;

  @override
  State<SpriteAnimation> createState() => _SpriteAnimationState();
}

class _SpriteAnimationState extends State<SpriteAnimation> {
  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(SpriteAnimation old) {
    super.didUpdateWidget(old);
    if (old.frames != widget.frames ||
        old.animate != widget.animate ||
        old.loop != widget.loop ||
        old.frameDuration != widget.frameDuration) {
      _timer?.cancel();
      _index = 0;
      _start();
    }
  }

  void _start() {
    if (!widget.animate || widget.frames.length < 2) return;
    _timer = Timer.periodic(widget.frameDuration, (timer) {
      final next = _index + 1;
      if (next >= widget.frames.length && !widget.loop) {
        timer.cancel();
        widget.onComplete?.call();
        return;
      }
      setState(() => _index = next % widget.frames.length);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final frame in widget.frames) {
      precacheImage(AssetImage(frame), context);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      widget.frames[_index],
      height: widget.height,
      filterQuality: FilterQuality.none,
      gaplessPlayback: true,
      semanticLabel: widget.semanticLabel,
    );
  }
}
