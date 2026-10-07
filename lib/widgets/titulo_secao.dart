import 'package:flutter/material.dart';
import '../cores.dart';

// Número grande só de contorno atrás + título na frente
class TituloSecao extends StatelessWidget {
  final String numero;
  final String titulo;
  const TituloSecao({super.key, required this.numero, required this.titulo});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 48, 20, 20),
      child: Stack(
        children: [
          Text(
            numero,
            style: TextStyle(
              fontSize: 96,
              fontWeight: FontWeight.w900,
              height: 1,
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.2
                ..color = Cores.linhaForte,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 46, left: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo.toUpperCase(), style: Fontes.titulo(32)),
                const SizedBox(height: 8),
                Container(width: 40, height: 3, color: Cores.acento),
              ],
            ),
          ),
        ],
      ),
    );
  }
}