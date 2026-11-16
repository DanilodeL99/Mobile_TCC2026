import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class Usuario {
  final String id;
  final String nome;
  final String email;
  const Usuario({required this.id, required this.nome, required this.email});
}

// null = ninguém logado. As telas "escutam" este valor.
final ValueNotifier<Usuario?> usuarioLogado = ValueNotifier<Usuario?>(null);

StreamSubscription<User?>? _ouvinte;

// Converte o usuário do Firebase no nosso Usuario
void atualizarSessao(User? user) {
  if (user == null) {
    usuarioLogado.value = null;
    return;
  }

  // se não tiver nome, usa o começo do e-mail
  final nomeFirebase = (user.displayName ?? '').trim();
  final email = user.email ?? '';
  usuarioLogado.value = Usuario(
    id: user.uid,
    nome: nomeFirebase.isNotEmpty ? nomeFirebase : email.split('@').first,
    email: email,
  );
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