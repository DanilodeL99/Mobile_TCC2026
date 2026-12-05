import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'modelos/livro.dart';

// Se o Firestore não responder em 15 segundos, desiste
const Duration _limite = Duration(seconds: 15);

// Converte os erros técnicos em frases que o usuário entende
String traduzirErroFirestore(Object erro) {
  debugPrint('Erro no Firestore: $erro');

  if (erro is TimeoutException) {
    return 'A conexão demorou demais. Verifique sua internet e tente de novo.';
  }

  if (erro is FirebaseException) {
    switch (erro.code) {
      case 'permission-denied':
        return 'Sem permissão para esta ação. Confira se você está logado e se as regras do Firestore foram publicadas.';
      case 'unavailable':
        return 'Sem conexão com o banco. Verifique sua internet.';
      case 'not-found':
        return 'Este livro não existe mais.';
      case 'failed-precondition':
        return 'O Firestore ainda não foi criado. Crie o banco no console do Firebase.';
    }
  }

  return 'Algo deu errado. Tente novamente em instantes.';
}

// Tudo que fala com a coleção "livros" fica aqui
class LivrosServico {
  static final CollectionReference<Map<String, dynamic>> _livros =
      FirebaseFirestore.instance.collection('livros');

  // ---------- LER ----------
  // Fica "ouvindo": quando alguém cadastra, edita ou exclui, a lista
  // atualiza sozinha. Vem do mais novo para o mais antigo.
  static Stream<List<Livro>> ouvir() {
    return _livros.snapshots().map((consulta) {
      final lista = consulta.docs.map(Livro.doFirestore).toList();
      lista.sort((a, b) {
        final dataA = a.criadoEm ?? DateTime.now();
        final dataB = b.criadoEm ?? DateTime.now();
        return dataB.compareTo(dataA);
      });
      return lista;
    });
  }

  // ---------- ARQUIVO DO PRODUTO DIGITAL ----------
  // O link do arquivo NÃO fica no documento do livro (que todo mundo lê).
  // Fica em livros/{id}/conteudo/arquivo: só o administrador e quem já comprou leem.
  // Devolve o link, '' se ainda não foi cadastrado, ou null se não conseguiu ler.
  static Future<String?> lerArquivo(String livroId) async {
    try {
      final doc = await _livros
          .doc(livroId)
          .collection('conteudo')
          .doc('arquivo')
          .get()
          .timeout(_limite);
      return (doc.data()?['url'] ?? '').toString();
    } catch (erro) {
      debugPrint('Não foi possível ler o arquivo: $erro');
      return null;
    }
  }

  // ---------- CRIAR e EDITAR ----------
  // Livro sem id = novo. Livro com id = atualiza o que já existe.
  // "arquivoUrl" só vale para e-book e audiolivro.
  // Devolve null se deu certo, ou o texto do erro.
  static Future<String?> salvar(Livro livro, {String arquivoUrl = ''}) async {
    try {
      final dados = livro.paraMapa();
      final novo = livro.id.isEmpty;
      final ref = novo ? _livros.doc() : _livros.doc(livro.id);
      final arquivo = ref.collection('conteudo').doc('arquivo');

      // livro e arquivo são gravados juntos: ou grava os dois, ou nenhum
      final lote = FirebaseFirestore.instance.batch();
      if (novo) {
        dados['criadoEm'] = FieldValue.serverTimestamp();
        dados['vendidos'] = 0;
        lote.set(ref, dados);
      } else {
        lote.update(ref, dados);
      }

      if (livro.ehDigital && arquivoUrl.isNotEmpty) {
        lote.set(arquivo, {'url': arquivoUrl});
      } else {
        lote.delete(arquivo); // sem arquivo (ou virou livro físico)
      }

      await lote.commit().timeout(_limite);
      return null;
    } catch (erro) {
      return traduzirErroFirestore(erro);
    }
  }

  // ---------- EXCLUIR ----------
  static Future<String?> excluir(String id) async {
    try {
      final lote = FirebaseFirestore.instance.batch();
      lote.delete(_livros.doc(id).collection('conteudo').doc('arquivo'));
      lote.delete(_livros.doc(id));
      await lote.commit().timeout(_limite);
      return null;
    } catch (erro) {
      return traduzirErroFirestore(erro);
    }
  }
}