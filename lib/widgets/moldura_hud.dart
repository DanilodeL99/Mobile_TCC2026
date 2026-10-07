import 'package:flutter/material.dart';
import '../cores.dart';

// Moldura que desenha só os 4 cantos, como um HUD
class MolduraHud extends StatelessWidget {
  final Widget child;
  final double espaco;
  const MolduraHud({super.key, required this.child, this.espaco = 14});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _CantosPainter(),
      child: Padding(padding: EdgeInsets.all(espaco), child: child),
    );
  }
}

class _CantosPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final caneta = Paint()
      ..color = Cores.acento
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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}