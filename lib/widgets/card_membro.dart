import 'package:flutter/material.dart';
import '../cores.dart';

class CardMembro extends StatelessWidget {
  final String nome;
  final String cargo;
  final String? caminhoFoto;

  const CardMembro({
    super.key,
    required this.nome,
    required this.cargo,
    this.caminhoFoto,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 190,
      margin: const EdgeInsets.only(right: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFE9EAF0),
        border: Border.all(color: Cores.tinta, width: 2),
      ),
      child: Stack(
        children: [
          // FOTO DO INTEGRANTE
          Positioned.fill(
            child: caminhoFoto != null
                ? Image.asset(caminhoFoto!, fit: BoxFit.cover)
                : const Center(
                    child: Icon(Icons.person,
                        size: 72, color: Cores.linhaForte),
                  ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(12),
              color: Cores.tinta,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    nome,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Fontes.titulo(18, cor: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    cargo.toUpperCase(),
                    style: Fontes.tecnico(11, cor: Cores.acento),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}