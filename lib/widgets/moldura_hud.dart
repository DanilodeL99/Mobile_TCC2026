import 'package:flutter/material.dart';
import '../cores.dart';

// Moldura que desenha só os 4 cantos, como um HUD
class MolduraHud extends StatelessWidget {
  final Widget child;
  final double espaco;
  final Color cor;

  const MolduraHud({
    super.key,
    required this.child,
    this.espaco = 14,
    this.cor = Cores.acento,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _CantosPainter(cor),
      child: Padding(padding: EdgeInsets.all(espaco), child: child),
    );
  }
}

class _CantosPainter extends CustomPainter {
  final Color cor;
  _CantosPainter(this.cor);

  @override
  void paint(Canvas canvas, Size size) {
    final caneta = Paint()
      ..color = cor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    const t = 14.0;
    final w = size.width;
    final h = size.height;

    canvas.drawPath(
        Path()..moveTo(0, t)..lineTo(0, 0)..lineTo(t, 0), caneta);
    canvas.drawPath(
        Path()..moveTo(w - t, 0)..lineTo(w, 0)..lineTo(w, t), caneta);
    canvas.drawPath(
        Path()..moveTo(0, h - t)..lineTo(0, h)..lineTo(t, h), caneta);
    canvas.drawPath(
        Path()..moveTo(w - t, h)..lineTo(w, h)..lineTo(w, h - t), caneta);
  }

  @override
  bool shouldRepaint(covariant _CantosPainter oldDelegate) =>
      oldDelegate.cor != cor;
}