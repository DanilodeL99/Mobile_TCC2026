import 'package:flutter/material.dart';

// Mostra a capa do livro a partir de um link (URL).
// Se o link estiver vazio ou der erro, mostra um ícone no lugar.
class CapaLivro extends StatelessWidget {
  final String url;
  final double? altura;
  final double? largura;
  final BoxFit ajuste;

  const CapaLivro({
    super.key,
    required this.url,
    this.altura,
    this.largura,
    this.ajuste = BoxFit.cover,
  });

  Widget _icone() {
    return const Center(
      child: Icon(Icons.menu_book, size: 40, color: Colors.grey),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: altura,
      width: largura,
      color: Colors.grey.shade300,
      child: url.trim().isEmpty
          ? _icone()
          : Image.network(
              url.trim(),
              fit: ajuste,
              errorBuilder: (context, erro, pilha) => _icone(),
              loadingBuilder: (context, filho, progresso) {
                if (progresso == null) return filho;
                return const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              },
            ),
    );
  }
}