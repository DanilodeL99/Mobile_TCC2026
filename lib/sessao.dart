import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

// Os dois tipos de usuário do aplicativo
const String papelAdmin = 'admin';
const String papelCliente = 'cliente';

class Usuario {
  final String id;
  final String nome;
  final String email;
  final String papel; // 'admin' ou 'cliente'

  const Usuario({
    required this.id,
    required this.nome,
    required this.email,
    this.papel = papelCliente,
  });

  bool get ehAdmin => papel == papelAdmin;
}

// null = ninguém logado. As telas "escutam" este valor.
final ValueNotifier<Usuario?> usuarioLogado = ValueNotifier<Usuario?>(null);

StreamSubscription<User?>? _ouvinte;
StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _ouvintePerfil;

// Converte o usuário do Firebase no nosso Usuario.
// O papel (admin ou cliente) fica no Firestore, em usuarios/{id}.
void atualizarSessao(User? user) {
  _ouvintePerfil?.cancel();
  _ouvintePerfil = null;

  if (user == null) {
    usuarioLogado.value = null;
    return;
  }

  final email = user.email ?? '';
  final nomeFirebase = (user.displayName ?? '').trim();
  final nomeInicial = nomeFirebase.isNotEmpty ? nomeFirebase : email.split('@').first;

  // enquanto o perfil não chega, mantém o papel que já era conhecido
  final atual = usuarioLogado.value;
  final papelConhecido =
      (atual != null && atual.id == user.uid) ? atual.papel : papelCliente;

  usuarioLogado.value = Usuario(
    id: user.uid,
    nome: nomeInicial,
    email: email,
    papel: papelConhecido,
  );

  // fica ouvindo o perfil: se o admin promover esta conta, atualiza na hora
  _ouvintePerfil = FirebaseFirestore.instance
      .collection('usuarios')
      .doc(user.uid)
      .snapshots()
      .listen(
    (doc) {
      if (!doc.exists) {
        // só cria o perfil se a resposta veio do servidor (e não do cache),
        // para nunca sobrescrever o papel de um admin por engano
        if (!doc.metadata.isFromCache) {
          _criarPerfil(user.uid, nomeInicial, email);
        }
        return;
      }

      final dados = doc.data() ?? {};
      final nomePerfil = (dados['nome'] ?? '').toString().trim();
      final papel = (dados['papel'] ?? papelCliente).toString();

      usuarioLogado.value = Usuario(
        id: user.uid,
        nome: nomeFirebase.isNotEmpty
            ? nomeFirebase
            : (nomePerfil.isNotEmpty ? nomePerfil : nomeInicial),
        email: email,
        papel: papel,
      );
    },
    onError: (erro) => debugPrint('Erro ao ler o perfil: $erro'),
  );
}

// Contas antigas (criadas antes dos papéis) ainda não têm perfil: cria como cliente
Future<void> _criarPerfil(String id, String nome, String email) async {
  try {
    await FirebaseFirestore.instance.collection('usuarios').doc(id).set({
      'nome': nome,
      'email': email,
      'papel': papelCliente,
      'criadoEm': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  } catch (erro) {
    debugPrint('Não foi possível criar o perfil: $erro');
  }
}

// Chamada uma vez no main(): o Firebase avisa sempre que alguém entra ou sai
// (inclusive quando o app abre e a pessoa já estava logada)
void iniciarSessao() {
  _ouvinte?.cancel();
  _ouvinte = FirebaseAuth.instance.userChanges().listen(atualizarSessao);
}

Future<void> sair() async {
  try {
    await FirebaseAuth.instance.signOut();
  } catch (erro) {
    debugPrint('Erro ao sair: $erro');
  }
}
