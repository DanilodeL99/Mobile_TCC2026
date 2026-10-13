import 'package:flutter/material.dart';
import '../cores.dart';

class FundoListras extends StatelessWidget {
  const FundoListras({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _ListrasPainter());
  }
}

class _ListrasPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // barra inclinada saindo do topo
    void barraTopo(double x1, double x2, double altura, Color cor) {
      final d = altura * 0.35;
      final caminho = Path()
        ..addPolygon([
          Offset(x1, 0),
          Offset(x2, 0),
          Offset(x2 - d, altura),
          Offset(x1 - d, altura),
        ], true);
      canvas.drawPath(caminho, Paint()..color = cor);
    }

    // barra inclinada saindo da base
    void barraBase(double x1, double x2, double altura, Color cor) {
      final d = altura * 0.35;
      final caminho = Path()
        ..addPolygon([
          Offset(x1, h),
          Offset(x2, h),
          Offset(x2 + d, h - altura),
          Offset(x1 + d, h - altura),
        ], true);
      canvas.drawPath(caminho, Paint()..color = cor);
    }

    // canto superior direito
    barraTopo(w * 0.58, w * 0.70, h * 0.22, Cores.ardosia);
    barraTopo(w * 0.72, w * 0.92, h * 0.34, Cores.acento);
    barraTopo(w * 0.93, w * 1.06, h * 0.20, Cores.roxo);
    barraTopo(w * 0.50, w * 0.53, h * 0.22, Cores.tinta);

    // canto inferior esquerdo
    barraBase(w * -0.06, w * 0.08, h * 0.20, Cores.roxo);
    barraBase(w * 0.10, w * 0.30, h * 0.34, Cores.acento);
    barraBase(w * 0.32, w * 0.44, h * 0.22, Cores.ardosia);
    barraBase(w * 0.46, w * 0.49, h * 0.22, Cores.tinta);

    // pontinhos (meio-tom)
    final pontinho = Paint()..color = const Color(0x55000000);
    for (int i = 0; i < 6; i++) {
      for (int j = 0; j < 8; j++) {
        canvas.drawCircle(Offset(16 + j * 10, 16 + i * 10), 1.6, pontinho);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}