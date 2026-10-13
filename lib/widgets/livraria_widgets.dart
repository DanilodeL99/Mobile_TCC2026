import 'package:flutter/material.dart';
import '../cores.dart';
import '../telas/tela_compra.dart';

class TituloLivraria extends StatelessWidget {
  final String texto;
  const TituloLivraria({super.key, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
      child: Text(
        texto,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );
  }
}

// Card de um livro: ao tocar abre a tela de compra
class CardLivro extends StatelessWidget {
  final dynamic livro; // um item do JSON
  final double largura;

  const CardLivro({
    super.key,
    required this.livro,
    this.largura = double.infinity,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => TelaCompra(livro: livro)),
        );
      },
      child: SizedBox(
        width: largura,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 170,
              width: double.infinity,
              color: Colors.grey.shade300,
              child: livro['capa'] != null
                  ? Image.asset(livro['capa'], fit: BoxFit.cover)
                  : const Icon(Icons.menu_book, size: 48, color: Colors.grey),
            ),
            const SizedBox(height: 6),
            Text(
              livro['titulo'],
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            Text(
              livro['autor'],
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            Row(
              children: [
                const Icon(Icons.star, size: 14, color: Cores.estrela),
                Text(' ${livro['nota']}', style: const TextStyle(fontSize: 12)),
              ],
            ),
            Text(
              livro['preco'],
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

class ListaHorizontalLivros extends StatelessWidget {
  final List livros;
  const ListaHorizontalLivros({super.key, required this.livros});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      height: 300,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(12),
        children: [
          for (var l in livros) ...[
            CardLivro(livro: l, largura: 130),
            const SizedBox(width: 12),
          ],
        ],
      ),
    );
  }
}