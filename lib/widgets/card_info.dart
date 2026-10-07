import 'package:flutter/material.dart';
import '../cores.dart';

// Card com ícone + título + texto (objetivos, projetos, fases e features)
class CardInfo extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String texto;

  const CardInfo({
    super.key,
    required this.icone,
    required this.titulo,
    required this.texto,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Cores.superficie,
        border: Border(
          left: BorderSide(color: Cores.acento, width: 3),
          top: BorderSide(color: Cores.linha),
          right: BorderSide(color: Cores.linha),
          bottom: BorderSide(color: Cores.linha),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, color: Cores.acento, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  texto,
                  style: const TextStyle(
                    color: Cores.textoSuave,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}