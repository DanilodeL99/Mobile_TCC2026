import 'package:flutter/material.dart';
import '../cores.dart';

class FormaDiagonalPainter extends CustomPainter {
  const FormaDiagonalPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final grande = Path()
      ..moveTo(w * 0.38, 0)
      ..lineTo(w * 0.80, 0)
      ..lineTo(w * 0.56, h * 0.78)
      ..lineTo(w * 0.14, h * 0.78)
      ..close();
    canvas.drawPath(grande, Paint()..color = Cores.acento);

    final fina = Path()
      ..moveTo(w * 0.82, 0)
      ..lineTo(w * 0.90, 0)
      ..lineTo(w * 0.66, h * 0.78)
      ..lineTo(w * 0.58, h * 0.78)
      ..close();
    canvas.drawPath(fina, Paint()..color = Cores.roxo);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}