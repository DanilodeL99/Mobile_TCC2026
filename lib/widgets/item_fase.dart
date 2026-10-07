import 'package:flutter/material.dart';
import '../cores.dart';

// Item de linha do tempo vertical (fases)
class ItemFase extends StatelessWidget {
  final String titulo;
  final String texto;
  final bool ultimo;

  const ItemFase({
    super.key,
    required this.titulo,
    required this.texto,
    this.ultimo = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              children: [
                const SizedBox(height: 4),
                Transform.rotate(
                  angle: 0.785398, // losango
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Cores.fundo,
                      border: Border.all(color: Cores.acento, width: 2),
                    ),
                  ),
                ),
                if (!ultimo)
                  Expanded(child: Container(width: 2, color: Cores.linha)),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo.toUpperCase(), style: Fontes.titulo(20)),
                    const SizedBox(height: 6),
                    Text(
                      texto,
                      style: const TextStyle(
                        color: Cores.textoSuave,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}