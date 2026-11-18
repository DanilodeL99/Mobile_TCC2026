import 'package:flutter/material.dart';
import 'sessao.dart';
import 'telas/tela_login.dart';

// Mostra um aviso rápido na parte de baixo da tela
void avisar(BuildContext context, String texto) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
}

// Devolve true se tem alguém logado. Se não tiver, avisa e abre o login.
bool exigirLogin(BuildContext context, String aviso) {
  if (usuarioLogado.value != null) return true;

  avisar(context, aviso);
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const TelaLogin()),
  );
  return false;
}

// Devolve true se quem está logado é administrador.
// Se não estiver logado, abre o login. Se for cliente, avisa.
bool exigirAdmin(BuildContext context) {
  if (!exigirLogin(context, 'Entre na sua conta de administrador.')) {
    return false;
  }
  if (!(usuarioLogado.value?.ehAdmin ?? false)) {
    avisar(context, 'Apenas administradores podem acessar esta área.');
    return false;
  }
  return true;
}
