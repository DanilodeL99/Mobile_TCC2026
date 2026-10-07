import 'package:flutter/material.dart';

// Fundo com grade fina, fica parado enquanto a página rola
class FundoGrade extends StatelessWidget {
  final Widget child;
  const FundoGrade({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _GradePainter(), child: child);
  }
}

class _GradePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final caneta = Paint()
      ..color = const Color(0x0DFFFFFF)
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += 32) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), caneta);
    }
    for (double y = 0; y < size.height; y += 32) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), caneta);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}