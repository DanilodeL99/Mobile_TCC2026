import 'package:flutter/material.dart';

// Desenho de QR Code só para a simulação do Pix (não lê em nenhum aplicativo)
class QrSimulado extends StatelessWidget {
  final String texto;
  final double tamanho;

  const QrSimulado({super.key, required this.texto, this.tamanho = 180});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      color: Colors.white,
      child: CustomPaint(
        size: Size(tamanho, tamanho),
        painter: _QrPainter(texto),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  final String texto;
  const _QrPainter(this.texto);

  @override
  void paint(Canvas canvas, Size size) {
    const n = 25; // 25 x 25 quadradinhos
    final lado = size.width / n;
    final preto = Paint()..color = const Color(0xFF111111);
    final branco = Paint()..color = Colors.white;

    // o desenho muda conforme o texto, mas é sempre o mesmo para o mesmo texto
    var semente = 7;
    for (final c in texto.codeUnits) {
      semente = (semente * 31 + c) & 0x7fffffff;
    }

    bool area(int x, int y) =>
        (x < 8 && y < 8) || (x >= n - 8 && y < 8) || (x < 8 && y >= n - 8);

    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (area(x, y)) continue;
        semente = (semente * 1103515245 + 12345) & 0x7fffffff;
        if (((semente >> 16) & 1) == 1) {
          canvas.drawRect(Rect.fromLTWH(x * lado, y * lado, lado, lado), preto);
        }
      }
    }

    // os três quadrados grandes dos cantos
    void canto(int cx, int cy) {
      canvas.drawRect(Rect.fromLTWH(cx * lado, cy * lado, 7 * lado, 7 * lado), preto);
      canvas.drawRect(
          Rect.fromLTWH((cx + 1) * lado, (cy + 1) * lado, 5 * lado, 5 * lado), branco);
      canvas.drawRect(
          Rect.fromLTWH((cx + 2) * lado, (cy + 2) * lado, 3 * lado, 3 * lado), preto);
    }

    canto(0, 0);
    canto(n - 7, 0);
    canto(0, n - 7);
  }

  @override
  bool shouldRepaint(covariant _QrPainter antigo) => antigo.texto != texto;
}
