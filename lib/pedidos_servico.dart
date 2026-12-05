import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'livros_servico.dart';
import 'modelos/pedido.dart';

const Duration _limite = Duration(seconds: 15);

// Pedidos ficam na coleção "pedidos" do Firestore
class PedidosServico {
  static final CollectionReference<Map<String, dynamic>> _pedidos =
      FirebaseFirestore.instance.collection('pedidos');

  // Gera o id antes de salvar (assim, tentar de novo nunca duplica o pedido)
  static String novoId() => _pedidos.doc().id;

  static List<Pedido> _ordenar(QuerySnapshot<Map<String, dynamic>> consulta) {
    final lista = consulta.docs.map(Pedido.doFirestore).toList();
    lista.sort((a, b) {
      final dataA = a.criadoEm ?? DateTime.now();
      final dataB = b.criadoEm ?? DateTime.now();
      return dataB.compareTo(dataA);
    });
    return lista;
  }

  // Pedidos de uma pessoa
  static Stream<List<Pedido>> ouvirDoUsuario(String usuarioId) {
    return _pedidos
        .where('usuarioId', isEqualTo: usuarioId)
        .snapshots()
        .map(_ordenar);
  }

  // Todos os pedidos da loja (só o administrador consegue ler)
  static Stream<List<Pedido>> ouvirTodos() {
    return _pedidos.snapshots().map(_ordenar);
  }

  // ---------- FINALIZAR A COMPRA ----------
  // Tudo é gravado de uma vez só (ou grava tudo, ou nada):
  //  1) o pedido;
  //  2) +1 (ou +quantidade) no contador "vendidos" de cada livro (Mais vendidos);
  //  3) para e-book e audiolivro: o item na biblioteca da pessoa.
  // Se a pessoa já tinha o item digital, o banco recusa e nada é gravado.
  static Future<String?> finalizar(Pedido pedido) async {
    try {
      final db = FirebaseFirestore.instance;
      final lote = db.batch();

      lote.set(_pedidos.doc(pedido.id), pedido.paraMapa());

      for (final item in pedido.itens) {
        lote.update(
          db.collection('livros').doc(item.id),
          {'vendidos': FieldValue.increment(item.quantidade)},
        );

        if (item.ehDigital) {
          lote.set(
            db
                .collection('usuarios')
                .doc(pedido.usuarioId)
                .collection('biblioteca')
                .doc(item.id),
            {
              'livroId': item.id,
              'titulo': item.titulo,
              'autor': item.autor,
              'capa': item.capa,
              'tipo': item.tipo,
              'pedidoId': pedido.id,
              'comprouEm': FieldValue.serverTimestamp(),
            },
          );
        }
      }

      await lote.commit().timeout(_limite);
      return null;
    } catch (erro) {
      debugPrint('Erro ao finalizar o pedido: $erro');
      if (erro is FirebaseException && erro.code == 'permission-denied') {
        return 'Não foi possível concluir a compra. Se o item digital já é seu '
            'ou o pedido já foi registrado, confira "Meus pedidos" e "Minha biblioteca".';
      }
      return traduzirErroFirestore(erro);
    }
  }

  // Salva só o pedido (sem biblioteca e sem contador). Mantido por compatibilidade.
  static Future<String?> salvar(Pedido pedido) async {
    try {
      await _pedidos.doc(pedido.id).set(pedido.paraMapa()).timeout(_limite);
      return null;
    } catch (erro) {
      return traduzirErroFirestore(erro);
    }
  }

  // Só o administrador muda a situação do pedido.
  // Ao CANCELAR: os itens digitais saem da biblioteca da pessoa e o contador
  // de vendidos diminui.
  static Future<String?> alterarStatus(String id, String status) async {
    try {
      final db = FirebaseFirestore.instance;
      final ref = _pedidos.doc(id);
      final atual = await ref.get().timeout(_limite);
      final pedido = Pedido.doFirestore(atual);

      final lote = db.batch();
      lote.update(ref, {'status': status});

      if (status == 'Cancelado' && pedido.status != 'Cancelado') {
        for (final item in pedido.itens) {
          final refLivro = db.collection('livros').doc(item.id);
          final livro = await refLivro.get().timeout(_limite);
          if (livro.exists) {
            lote.update(
                refLivro, {'vendidos': FieldValue.increment(-item.quantidade)});
          }

          if (item.ehDigital) {
            lote.delete(db
                .collection('usuarios')
                .doc(pedido.usuarioId)
                .collection('biblioteca')
                .doc(item.id));
          }
        }
      }

      await lote.commit().timeout(_limite);
      return null;
    } catch (erro) {
      return traduzirErroFirestore(erro);
    }
  }
}