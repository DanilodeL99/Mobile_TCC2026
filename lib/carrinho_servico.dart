import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'livros_servico.dart';
import 'modelos/item_carrinho.dart';
import 'modelos/livro.dart';
import 'modelos/pedido.dart';
import 'biblioteca_servico.dart';

const Duration _limite = Duration(seconds: 15);
const String _semLogin = 'Entre na sua conta para usar o carrinho.';

// O carrinho de cada pessoa fica em usuarios/{id}/carrinho no Firestore.
// Assim ele continua o mesmo ao fechar o app ou trocar de aparelho.
class CarrinhoServico {
  static CollectionReference<Map<String, dynamic>>? _colecao() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance
        .collection('usuarios')
        .doc(uid)
        .collection('carrinho');
  }

  // Lista do carrinho, sempre atualizada
  static Stream<List<ItemCarrinho>> ouvir() {
    final colecao = _colecao();
    if (colecao == null) return Stream.value(<ItemCarrinho>[]);

    return colecao.snapshots().map((consulta) {
      final lista = consulta.docs.map(ItemCarrinho.doFirestore).toList();
      lista.sort(
          (a, b) => a.titulo.toLowerCase().compareTo(b.titulo.toLowerCase()));
      return lista;
    });
  }

  // Devolve null se deu certo, ou o texto do erro/aviso
  static Future<String?> adicionar(Livro livro, {int quantidade = 1}) async {
    final colecao = _colecao();
    if (colecao == null) return _semLogin;

    try {
      final ref = colecao.doc(livro.id);
      final atual = await ref.get().timeout(_limite);
      final qtdAtual = (atual.data()?['quantidade'] as num?)?.toInt() ?? 0;

      // item digital: só 1 por conta (e nunca de novo se já está na biblioteca)
      if (livro.ehDigital) {
        if (await BibliotecaServico.jaPossui(livro.id)) {
          return 'Você já possui este item na sua biblioteca.';
        }
        if (qtdAtual >= 1) {
          return 'Este item digital já está no seu carrinho.';
        }
      }

      // item digital é sempre 1 licença; livro físico soma a quantidade escolhida
      final soma = livro.ehDigital ? 1 : (quantidade < 1 ? 1 : quantidade);
      final dados =
          ItemCarrinho.deLivro(livro, quantidade: qtdAtual + soma).paraMapa();
      await ref.set(dados).timeout(_limite);
      return null;
    } catch (erro) {
      return traduzirErroFirestore(erro);
    }
  }

  static Future<String?> alterarQuantidade(String id, int quantidade) async {
    final colecao = _colecao();
    if (colecao == null) return _semLogin;

    final qtd = quantidade < 1
        ? 1
        : (quantidade > maxUnidades ? maxUnidades : quantidade);
    try {
      await colecao.doc(id).update({'quantidade': qtd}).timeout(_limite);
      return null;
    } catch (erro) {
      return traduzirErroFirestore(erro);
    }
  }

  static Future<String?> remover(String id) async {
    final colecao = _colecao();
    if (colecao == null) return _semLogin;

    try {
      await colecao.doc(id).delete().timeout(_limite);
      return null;
    } catch (erro) {
      return traduzirErroFirestore(erro);
    }
  }

  // Esvazia o carrinho (depois de finalizar a compra)
  static Future<String?> limpar() async {
    final colecao = _colecao();
    if (colecao == null) return _semLogin;

    try {
      final consulta = await colecao.get().timeout(_limite);
      final lote = FirebaseFirestore.instance.batch();
      for (final doc in consulta.docs) {
        lote.delete(doc.reference);
      }
      await lote.commit().timeout(_limite);
      return null;
    } catch (erro) {
      return traduzirErroFirestore(erro);
    }
  }
}
