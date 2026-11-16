String? validarNome(String? valor) {
  final nome = (valor ?? '').trim();
  if (nome.isEmpty) return 'Digite seu nome.';
  if (nome.length < 3) return 'O nome precisa ter pelo menos 3 letras.';
  if (nome.length > 100) return 'O nome é muito longo.';
  if (!RegExp(r"^[A-Za-zÀ-ÖØ-öø-ÿ'\- ]+$").hasMatch(nome)) {
    return 'Use apenas letras no nome.';
  }
  return null;
}

String? validarEmail(String? valor) {
  final email = (valor ?? '').trim();
  if (email.isEmpty) return 'Digite seu e-mail.';
  if (email.length > 150) return 'O e-mail é muito longo.';
  if (!RegExp(r'^[\w.+\-]+@[\w\-]+(\.[\w\-]+)+$').hasMatch(email)) {
    return 'Digite um e-mail válido (ex: nome@email.com).';
  }
  return null;
}


String? validarSenha(String? valor) {
  final senha = valor ?? '';
  if (senha.isEmpty) return 'Digite sua senha.';
  if (senha.length < 8) return 'A senha precisa ter pelo menos 8 caracteres.';
  if (senha.length > 50) return 'A senha é muito longa (máximo 50).';
  if (senha.contains(' ')) return 'A senha não pode ter espaços.';
  if (!RegExp(r'[A-Za-z]').hasMatch(senha)) {
    return 'A senha precisa ter pelo menos uma letra.';
  }
  if (!RegExp(r'[0-9]').hasMatch(senha)) {
    return 'A senha precisa ter pelo menos um número.';
  }
  return null;
}


String? validarSenhaLogin(String? valor) {
  if (valor == null || valor.isEmpty) return 'Digite sua senha.';
  return null;
}