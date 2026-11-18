import 'package:flutter/services.dart';

// Máscara simples para campos numéricos. No modelo, "#" é um dígito.
// Exemplos: '#### #### #### ####' (cartão), '##/##' (validade), '#####-###' (CEP)
class MascaraDigitos extends TextInputFormatter {
  final String mascara;
  const MascaraDigitos(this.mascara);

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue antigo, TextEditingValue novo) {
    final digitos = novo.text.replaceAll(RegExp(r'\D'), '');
    final resultado = StringBuffer();
    var posicao = 0;

    for (final caractere in mascara.split('')) {
      if (posicao >= digitos.length) break;
      if (caractere == '#') {
        resultado.write(digitos[posicao]);
        posicao++;
      } else {
        resultado.write(caractere);
      }
    }

    final texto = resultado.toString();
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}
