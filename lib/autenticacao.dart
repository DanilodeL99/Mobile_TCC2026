import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'sessao.dart';

const String erroCredenciais = 'E-mail ou senha incorretos.';

// Se o Firebase não responder em 15 segundos, desiste (não trava o app)
const Duration _limite = Duration(seconds: 15);

// Converte os erros técnicos em frases que o usuário entende
String _traduzirErro(Object erro) {
  debugPrint('Erro no Firebase: $erro');

  if (erro is TimeoutException) {
    return 'A conexão demorou demais. Verifique sua internet e tente de novo.';
  }

  if (erro is FirebaseAuthException) {
    switch (erro.code) {
      case 'email-already-in-use':
        return 'Este e-mail já está cadastrado.';
      case 'invalid-email':
        return 'O e-mail informado não é válido.';
      case 'weak-password':
        return 'A senha é muito fraca. Escolha outra.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        // mesma mensagem para e-mail errado e senha errada
        return erroCredenciais;
      case 'user-disabled':
        return 'Esta conta foi desativada.';
      case 'too-many-requests':
        return 'Muitas tentativas seguidas. Aguarde alguns minutos e tente de novo.';
      case 'network-request-failed':
        return 'Sem conexão com a internet. Verifique sua rede.';
      case 'operation-not-allowed':
        return 'O login por e-mail e senha não está ativado no Firebase. Ative em Authentication > Sign-in method.';
    }
  }

  if (erro is FirebaseException && erro.code == 'no-app') {
    return 'O Firebase não foi configurado. Rode "flutterfire configure".';
  }

  return 'Algo deu errado. Tente novamente em instantes.';
}

// Usado por outras partes do app (ex.: o admin criando usuários)
String traduzirErroAuth(Object erro) => _traduzirErro(erro);

// ---------- CADASTRAR ----------
// Devolve null se deu certo, ou o texto do erro.
// Quando dá certo, a pessoa já fica logada.
Future<String?> cadastrar(String nome, String email, String senha) async {
  try {
    final credencial = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(email: email, password: senha)
        .timeout(_limite);

    // Guarda o nome no perfil. Se isso falhar, a conta já foi criada,
    // então não tratamos como erro de cadastro.
    try {
      await credencial.user?.updateDisplayName(nome);
      await credencial.user?.reload();
    } catch (erro) {
      debugPrint('Não foi possível salvar o nome: $erro');
    }

    // Todo cadastro feito pelo app nasce como CLIENTE.
    // Só um administrador consegue mudar isso depois.
    final usuario = credencial.user;
    if (usuario != null) {
      try {
        await FirebaseFirestore.instance
            .collection('usuarios')
            .doc(usuario.uid)
            .set({
          'nome': nome,
          'email': email,
          'papel': papelCliente,
          'criadoEm': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true)).timeout(_limite);
      } catch (erro) {
        debugPrint('Não foi possível salvar o perfil: $erro');
      }
    }

    atualizarSessao(FirebaseAuth.instance.currentUser);
    return null;
  } catch (erro) {
    return _traduzirErro(erro);
  }
}

// ---------- ENTRAR ----------
// Devolve null se deu certo, ou o texto do erro.
Future<String?> entrar(String email, String senha) async {
  try {
    final credencial = await FirebaseAuth.instance
        .signInWithEmailAndPassword(email: email, password: senha)
        .timeout(_limite);

    atualizarSessao(credencial.user);
    return null;
  } catch (erro) {
    return _traduzirErro(erro);
  }
}

// ---------- ESQUECI A SENHA ----------
// Manda um e-mail com um link para criar uma nova senha.
Future<String?> redefinirSenha(String email) async {
  try {
    await FirebaseAuth.instance
        .sendPasswordResetEmail(email: email)
        .timeout(_limite);
    return null;
  } catch (erro) {
    return _traduzirErro(erro);
  }
}
