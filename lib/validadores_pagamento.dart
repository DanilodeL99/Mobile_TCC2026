// Validações do pagamento simulado. Cada função devolve null se está certo,
// ou o texto do erro.

String? validarObrigatorio(String? valor, String mensagem) {
  if ((valor ?? '').trim().isEmpty) return mensagem;
  return null;
}

// Algoritmo de Luhn: confere se o número do cartão é válido
bool _passaNoLuhn(String numero) {
  var soma = 0;
  var dobrar = false;
  for (var i = numero.length - 1; i >= 0; i--) {
    var digito = int.parse(numero[i]);
    if (dobrar) {
      digito *= 2;
      if (digito > 9) digito -= 9;
    }
    soma += digito;
    dobrar = !dobrar;
  }
  return soma % 10 == 0;
}

String? validarNumeroCartao(String? valor) {
  final numero = (valor ?? '').replaceAll(' ', '');
  if (numero.isEmpty) return 'Digite o número do cartão.';
  if (!RegExp(r'^\d{13,19}$').hasMatch(numero)) return 'Número de cartão inválido.';
  if (!_passaNoLuhn(numero)) return 'Número de cartão inválido.';
  return null;
}

// Descobre a bandeira pelos primeiros dígitos
String bandeiraDoCartao(String numero) {
  final n = numero.replaceAll(' ', '');
  if (n.isEmpty) return 'Cartão';
  if (n.startsWith('4')) return 'Visa';
  if (n.length >= 2) {
    final doisPrimeiros = int.tryParse(n.substring(0, 2)) ?? 0;
    if (doisPrimeiros >= 51 && doisPrimeiros <= 55) return 'Mastercard';
    if (doisPrimeiros >= 22 && doisPrimeiros <= 27) return 'Mastercard';
    if (doisPrimeiros == 34 || doisPrimeiros == 37) return 'Amex';
  }
  return 'Cartão';
}

String? validarNomeCartao(String? valor) {
  final nome = (valor ?? '').trim();
  if (nome.length < 3) return 'Digite o nome como está no cartão.';
  if (!RegExp(r'[A-Za-zÀ-ÿ]').hasMatch(nome)) return 'Digite o nome como está no cartão.';
  return null;
}

// Formato MM/AA e não pode estar vencido
String? validarValidade(String? valor) {
  final texto = (valor ?? '').trim();
  final partes = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(texto);
  if (partes == null) return 'Use o formato MM/AA.';

  final mes = int.parse(partes.group(1)!);
  final ano = 2000 + int.parse(partes.group(2)!);
  if (mes < 1 || mes > 12) return 'Mês inválido.';

  // o cartão vale até o último dia do mês
  final primeiroDiaDoMesSeguinte = DateTime(ano, mes + 1, 1);
  if (!primeiroDiaDoMesSeguinte.isAfter(DateTime.now())) return 'Cartão vencido.';
  return null;
}

String? validarCvv(String? valor) {
  if (!RegExp(r'^\d{3,4}$').hasMatch((valor ?? '').trim())) {
    return 'CVV inválido.';
  }
  return null;
}

String? validarCep(String? valor) {
  final digitos = (valor ?? '').replaceAll(RegExp(r'\D'), '');
  if (digitos.length != 8) return 'Digite um CEP com 8 números.';
  return null;
}

String? validarUf(String? valor) {
  if (!RegExp(r'^[A-Za-z]{2}$').hasMatch((valor ?? '').trim())) {
    return 'Use a sigla do estado (ex.: SP).';
  }
  return null;
}
