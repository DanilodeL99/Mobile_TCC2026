import 'package:cloud_firestore/cloud_firestore.dart';
import 'livro.dart';

// Um livro dentro do carrinho (ou dentro de um pedido).
// Guarda uma cópia do título, preço e capa do momento em que foi adicionado.
class ItemCarrinho {
  final String id; // mesmo id do livro
  final String titulo;
  final String autor;
  final String capa;
  final String tipo;
  final double preco;
  final int quantidade;

  const ItemCarrinho({
    required this.id,
    required this.titulo,
    required this.autor,
    required this.capa,
    required this.tipo,
    required this.preco,
    required this.quantidade,
  });

  bool get ehDigital => tipoEhDigital(tipo); 
  double get subtotal => preco * quantidade;

  factory ItemCarrinho.deLivro(Livro livro, {int quantidade = 1}) {
    return ItemCarrinho(
      id: livro.id,
      titulo: livro.titulo,
      autor: livro.autor,
      capa: livro.capa,
      tipo: livro.tipo,
      preco: livro.preco,
      quantidade: quantidade,
    );
  }

  // Lê tanto o documento do carrinho quanto um item dentro de um pedido
  factory ItemCarrinho.deMapa(String id, Map<String, dynamic> d) {
    return ItemCarrinho(
      id: id,
      titulo: (d['titulo'] ?? '').toString(),
      autor: (d['autor'] ?? '').toString(),
      capa: (d['capa'] ?? '').toString(),
      tipo: (d['tipo'] ?? 'Livro').toString(),
      preco: (d['preco'] as num?)?.toDouble() ?? 0,
      quantidade: (d['quantidade'] as num?)?.toInt() ?? 1,
    );
  }

  factory ItemCarrinho.doFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    return ItemCarrinho.deMapa(doc.id, doc.data() ?? {});
  }

  Map<String, dynamic> paraMapa() {
    return {
      'livroId': id,
      'titulo': titulo,
      'autor': autor,
      'capa': capa,
      'tipo': tipo,
      'preco': preco,
      'quantidade': quantidade,
    };
  }
}
