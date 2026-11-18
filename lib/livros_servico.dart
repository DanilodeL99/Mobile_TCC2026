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
        return 'Sem permissão. Só administradores podem fazer isso (confira também as regras do Firestore).';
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

  // ---------- CRIAR e EDITAR ----------
  // Livro sem id = novo. Livro com id = atualiza o que já existe.
  // Devolve null se deu certo, ou o texto do erro.
  static Future<String?> salvar(Livro livro) async {
    try {
      final dados = livro.paraMapa();

      if (livro.id.isEmpty) {
        dados['criadoEm'] = FieldValue.serverTimestamp();
        await _livros.add(dados).timeout(_limite);
      } else {
        await _livros.doc(livro.id).update(dados).timeout(_limite);
      }
      return null;
    } catch (erro) {
      return traduzirErroFirestore(erro);
    }
  }

  // ---------- EXCLUIR ----------
  static Future<String?> excluir(String id) async {
    try {
      await _livros.doc(id).delete().timeout(_limite);
      return null;
    } catch (erro) {
      return traduzirErroFirestore(erro);
    }
  }
}
