import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Animación de un personaje a partir de cuadros recortados de su hoja
/// oficial (tool/sprites/extract_frames.py).
///
/// Usa `FilterQuality.none` (vecino más cercano) para no suavizar el pixel
/// art al escalar.
class SpriteAnimation extends StatefulWidget {
  const SpriteAnimation({
    super.key,
    required this.frames,
    required this.semanticLabel,
    this.height = 140,
    this.frameDuration = const Duration(milliseconds: 220),
    this.animate = true,
  });

  final List<String> frames;
  final String semanticLabel;
  final double height;
  final Duration frameDuration;

  /// Desactivable en pruebas y cuando el usuario reduce animaciones.
  final bool animate;

  @override
  State<SpriteAnimation> createState() => _SpriteAnimationState();
}

class _SpriteAnimationState extends State<SpriteAnimation> {
  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.animate && widget.frames.length > 1) {
      _timer = Timer.periodic(widget.frameDuration, (_) {
        setState(() => _index = (_index + 1) % widget.frames.length);
      });
    }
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

abstract final class MascotFrames {
  static const ecoCoins = [
    'assets/sprites/eco_coins_0.png',
    'assets/sprites/eco_coins_1.png',
    'assets/sprites/eco_coins_2.png',
    'assets/sprites/eco_coins_3.png',
  ];
  static const saurioCalculator = [
    'assets/sprites/saurio_calculator_0.png',
    'assets/sprites/saurio_calculator_1.png',
    'assets/sprites/saurio_calculator_2.png',
    'assets/sprites/saurio_calculator_3.png',
  ];
}
