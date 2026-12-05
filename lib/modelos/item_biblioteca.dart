import 'package:cloud_firestore/cloud_firestore.dart';

// Um item digital (e-book ou audiolivro) que a pessoa já comprou.
// Fica em usuarios/{id}/biblioteca/{idDoLivro}. Como o id do documento é o id do
// livro, a mesma pessoa nunca consegue ter o mesmo item duas vezes.
class ItemBiblioteca {
  final String id; // mesmo id do livro
  final String titulo;
  final String autor;
  final String capa;
  final String tipo; // 'E-book' ou 'Audiolivro'
  final String pedidoId;
  final DateTime? comprouEm;

  const ItemBiblioteca({
    required this.id,
    required this.titulo,
    required this.autor,
    required this.capa,
    required this.tipo,
    required this.pedidoId,
    this.comprouEm,
  });

  bool get ehAudiolivro => tipo == 'Audiolivro';

  String get dataTexto {
    final d = comprouEm;
    if (d == null) return 'agora';
    String dois(int n) => n.toString().padLeft(2, '0');
    return '${dois(d.day)}/${dois(d.month)}/${d.year}';
  }

  factory ItemBiblioteca.doFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final data = d['comprouEm'];

    return ItemBiblioteca(
      id: doc.id,
      titulo: (d['titulo'] ?? '').toString(),
      autor: (d['autor'] ?? '').toString(),
      capa: (d['capa'] ?? '').toString(),
      tipo: (d['tipo'] ?? 'E-book').toString(),
      pedidoId: (d['pedidoId'] ?? '').toString(),
      comprouEm: data is Timestamp ? data.toDate() : null,
    );
  }
}