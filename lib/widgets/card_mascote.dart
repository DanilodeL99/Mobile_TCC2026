import 'package:flutter/material.dart';
import '../cores.dart';
import 'forma_diagonal.dart';

class CardMascote extends StatelessWidget {
  final String nome;
  final String funcao;
  final String descricao;
  final String? imagem;

  const CardMascote({
    super.key,
    required this.nome,
    required this.funcao,
    required this.descricao,
    this.imagem,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 28, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // IMAGEM DO MASCOTE
          Container(
            height: 320,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Cores.tinta, width: 3),
              boxShadow: const [
                BoxShadow(color: Cores.tinta, offset: Offset(8, 8)),
              ],
            ),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: CustomPaint(painter: FormaDiagonalPainter()),
                ),
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: imagem != null
                        ? Image.asset(imagem!, fit: BoxFit.contain)
                        : const Center(
                            child: Icon(Icons.pets,
                                size: 120, color: Cores.linhaForte),
                          ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // QUEM É O MASCOTE
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            color: Cores.tinta,
            child: Text(
              funcao.toUpperCase(),
              style: Fontes.tecnico(11, cor: Colors.white),
            ),
          ),
          const SizedBox(height: 10),
          Text(nome, style: Fontes.titulo(44)),
          const SizedBox(height: 10),
          Text(
            descricao,
            style: const TextStyle(
              color: Cores.textoSuave,
              height: 1.7,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}