import 'package:flutter/material.dart';
import '../cores.dart';

// Linha numerada (objetivos)
class ItemNumerado extends StatelessWidget {
  final int numero;
  final String titulo;
  final String texto;

  const ItemNumerado({
    super.key,
    required this.numero,
    required this.titulo,
    required this.texto,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Cores.linha)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 56,
              child: Text(
                numero.toString().padLeft(2, '0'),
                style: Fontes.tecnico(22, cor: Cores.acento),
              ),
            ),
            Expanded(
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
          ],
        ),
      ),
    );
  }
}