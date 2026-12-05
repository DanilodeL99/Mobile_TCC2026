import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'modelos/item_biblioteca.dart';

const Duration _limite = Duration(seconds: 15);

// A biblioteca de cada pessoa (e-books e audiolivros comprados) fica em
// usuarios/{id}/biblioteca no Firestore.
class BibliotecaServico {
  static CollectionReference<Map<String, dynamic>>? _colecao() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance
        .collection('usuarios')
        .doc(uid)
        .collection('biblioteca');
  }

  // Lista da biblioteca, sempre atualizada (mais recentes primeiro)
  static Stream<List<ItemBiblioteca>> ouvir() {
    final colecao = _colecao();
    if (colecao == null) return Stream.value(<ItemBiblioteca>[]);

    return colecao.snapshots().map((consulta) {
      final lista = consulta.docs.map(ItemBiblioteca.doFirestore).toList();
      lista.sort((a, b) {
        final dataA = a.comprouEm ?? DateTime.now();
        final dataB = b.comprouEm ?? DateTime.now();
        return dataB.compareTo(dataA);
      });
      return lista;
    });
  }

  // true quando a pessoa já comprou este item (muda sozinho depois da compra)
  static Stream<bool> possui(String livroId) {
    final colecao = _colecao();
    if (colecao == null) return Stream.value(false);
    return colecao.doc(livroId).snapshots().map((doc) => doc.exists);
  }

  // Mesma pergunta, mas uma vez só (usada antes de pagar)
  static Future<bool> jaPossui(String livroId) async {
    final colecao = _colecao();
    if (colecao == null) return false;

    try {
      final doc = await colecao.doc(livroId).get().timeout(_limite);
      return doc.exists;
    } catch (_) {
      return false; // se não deu para conferir, as regras do banco barram a duplicata
    }
  }
}