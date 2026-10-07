import 'package:flutter/material.dart';

// Título de cada seção da livraria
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

// Card de um livro
class CardLivro extends StatelessWidget {
  final String titulo;
  final String autor;
  final String preco;
  final String nota;
  final String? caminhoCapa;
  final double largura;

  const CardLivro({
    super.key,
    required this.titulo,
    required this.autor,
    required this.preco,
    this.nota = '4,5',
    this.caminhoCapa,
    this.largura = double.infinity,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: largura,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 170,
            width: double.infinity,
            color: Colors.grey.shade300,
            child: caminhoCapa != null
                ? Image.asset(caminhoCapa!, fit: BoxFit.cover)
                : const Icon(Icons.menu_book, size: 48, color: Colors.grey),
          ),
          const SizedBox(height: 6),
          Text(
            titulo,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          Text(
            autor,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          Row(
            children: [
              const Icon(Icons.star, size: 14, color: Color(0xFFFF9900)),
              Text(' $nota', style: const TextStyle(fontSize: 12)),
            ],
          ),
          Text(
            preco,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

// Lista que rola para o lado com vários livros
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
            CardLivro(
              titulo: l['titulo'],
              autor: l['autor'],
              preco: l['preco'],
              nota: l['nota'],
              caminhoCapa: l['capa'],
              largura: 130,
            ),
            const SizedBox(width: 12),
          ],
        ],
      ),
    );
  }
}