import 'package:material_ui/material_ui.dart';

import '../theme/eco_colors.dart';

/// Globo de diálogo con borde escalonado, al estilo pixel art.
///
/// Se dibuja en código (sin imágenes). La colita apunta hacia el personaje,
/// a la izquierda por defecto. El texto lo lee el lector de pantalla.
class SpeechBubble extends StatelessWidget {
  const SpeechBubble({
    super.key,
    required this.child,
    this.tailOnLeft = true,
    this.color = Colors.white,
  });

  final Widget child;
  final bool tailOnLeft;
  final Color color;

  /// Tamaño de un "píxel" del borde.
  static const step = 3.0;
  static const _tail = step * 3;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _BubblePainter(tailOnLeft: tailOnLeft, fill: color),
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        (tailOnLeft ? _tail : 0) + step * 4,
        step * 3,
        (tailOnLeft ? 0 : _tail) + step * 4,
        step * 3,
      ),
      child: child,
    ),
  );
}

class _BubblePainter extends CustomPainter {
  _BubblePainter({required this.tailOnLeft, required this.fill});

  final bool tailOnLeft;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    const s = SpeechBubble.step;
    const tail = SpeechBubble._tail;
    final left = tailOnLeft ? tail : 0.0;
    final right = size.width - (tailOnLeft ? 0 : tail);
    final top = 0.0;
    final bottom = size.height;
    // Rectángulo con esquinas recortadas en escalones de [s].
    final body = Path()
      ..moveTo(left + 2 * s, top)
      ..lineTo(right - 2 * s, top)
      ..lineTo(right - 2 * s, top + s)
      ..lineTo(right - s, top + s)
      ..lineTo(right - s, top + 2 * s)
      ..lineTo(right, top + 2 * s)
      ..lineTo(right, bottom - 2 * s)
      ..lineTo(right - s, bottom - 2 * s)
      ..lineTo(right - s, bottom - s)
      ..lineTo(right - 2 * s, bottom - s)
      ..lineTo(right - 2 * s, bottom)
      ..lineTo(left + 2 * s, bottom)
      ..lineTo(left + 2 * s, bottom - s)
      ..lineTo(left + s, bottom - s)
      ..lineTo(left + s, bottom - 2 * s)
      ..lineTo(left, bottom - 2 * s)
      ..lineTo(left, top + 2 * s)
      ..lineTo(left + s, top + 2 * s)
      ..lineTo(left + s, top + s)
      ..lineTo(left + 2 * s, top + s)
      ..close();
    // Colita escalonada a media altura.
    final mid = (size.height / 2).floorToDouble();
    final edge = tailOnLeft ? left : right;
    final dir = tailOnLeft ? -1.0 : 1.0;
    final tailPath = Path()
      ..moveTo(edge, mid - 2 * s)
      ..lineTo(edge + dir * s, mid - 2 * s)
      ..lineTo(edge + dir * s, mid - s)
      ..lineTo(edge + dir * 2 * s, mid - s)
      ..lineTo(edge + dir * 2 * s, mid)
      ..lineTo(edge + dir * 3 * s, mid)
      ..lineTo(edge + dir * 3 * s, mid + s)
      ..lineTo(edge, mid + s)
      ..close();
    final shape = Path.combine(PathOperation.union, body, tailPath);
    canvas.drawPath(shape, Paint()..color = fill);
    canvas.drawPath(
      shape,
      Paint()
        ..color = EcoColors.charcoal
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.8,
    );
  }

  @override
  bool shouldRepaint(_BubblePainter old) =>
      old.tailOnLeft != tailOnLeft || old.fill != fill;
}
