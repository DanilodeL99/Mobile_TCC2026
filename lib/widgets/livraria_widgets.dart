import 'package:flutter/material.dart';
import '../modelos/livro.dart';
import '../telas/tela_compra.dart';
import 'capa_livro.dart';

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

// Abre a tela de compra de um livro
void abrirCompra(BuildContext context, Livro livro) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => TelaCompra(livro: livro)),
  );
}

// Card de um livro: ao tocar abre a tela de compra
class CardLivro extends StatelessWidget {
  final Livro livro;
  final double largura;

  const CardLivro({
    super.key,
    required this.livro,
    this.largura = double.infinity,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => abrirCompra(context, livro),
      child: SizedBox(
        width: largura,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CapaLivro(url: livro.capa, altura: 170, largura: double.infinity),
            const SizedBox(height: 6),
            Text(
              livro.titulo,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            Text(
              livro.autor,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 2),
            Text(
              livro.precoTexto,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

class ListaHorizontalLivros extends StatelessWidget {
  final List<Livro> livros;
  const ListaHorizontalLivros({super.key, required this.livros});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      height: 285,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(12),
        children: [
          for (final l in livros) ...[
            CardLivro(livro: l, largura: 130),
            const SizedBox(width: 12),
          ],
        ],
      ),
    );
  }
}

// Linha de um livro na lista de resultados da pesquisa
class ItemResultadoBusca extends StatelessWidget {
  final Livro livro;
  const ItemResultadoBusca({super.key, required this.livro});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => abrirCompra(context, livro),
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CapaLivro(url: livro.capa, altura: 96, largura: 68),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    livro.titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'de ${livro.autor}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${livro.tipo} · ${livro.categoria}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    livro.precoTexto,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 17),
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