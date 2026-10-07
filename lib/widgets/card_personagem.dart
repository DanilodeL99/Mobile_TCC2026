import 'package:flutter/material.dart';
import '../cores.dart';

class CardPersonagem extends StatelessWidget {
  final String numero;
  final String grupo;
  final String nome;
  final String? caminhoImagem;

  const CardPersonagem({
    super.key,
    required this.numero,
    required this.grupo,
    required this.nome,
    this.caminhoImagem,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 210,
      margin: const EdgeInsets.only(right: 14),
      child: ClipPath(
        clipper: _CorteDiagonal(),
        child: Container(
          color: Cores.superficie,
          child: Stack(
            children: [
              // ARTE DO PERSONAGEM
              Positioned.fill(
                child: caminhoImagem != null
                    ? Image.asset(caminhoImagem!,
                        fit: BoxFit.cover, alignment: Alignment.topCenter)
                    : const Center(
                        child: Icon(Icons.person_outline,
                            size: 90, color: Cores.linhaForte),
                      ),
              ),
              // escurece embaixo para o texto aparecer
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xDD000000)],
                      stops: [0.5, 1],
                    ),
                  ),
                ),
              ),
              // nome grande na vertical
              Positioned(
                left: 12,
                top: 16,
                bottom: 52,
                child: RotatedBox(
                  quarterTurns: 3,
                  child: Text(
                    nome.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Fontes.titulo(38),
                  ),
                ),
              ),
              Positioned(
                right: 16,
                top: 16,
                child: Text(numero, style: Fontes.tecnico(14, cor: Cores.acento)),
              ),
              Positioned(
                left: 16,
                bottom: 16,
                child: Text(
                  grupo.toUpperCase(),
                  style: Fontes.tecnico(12, cor: Cores.destaque),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Corta o canto de cima-direita e o de baixo-esquerda
class _CorteDiagonal extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const c = 28.0;
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width - c, 0)
      ..lineTo(size.width, c)
      ..lineTo(size.width, size.height)
      ..lineTo(c, size.height)
      ..lineTo(0, size.height - c)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}