import 'package:flutter/material.dart';
import '../cores.dart';

class CampoTexto extends StatefulWidget {
  final String rotulo;
  final IconData icone;
  final TextEditingController controller;
  final String? Function(String?) validador;
  final TextInputType teclado;
  final bool senha;
  final TextInputAction acao;
  final TextCapitalization capitalizacao;
  final void Function(String)? aoEnviar;
  final int tamanhoMaximo;

  const CampoTexto({
    super.key,
    required this.rotulo,
    required this.icone,
    required this.controller,
    required this.validador,
    this.teclado = TextInputType.text,
    this.senha = false,
    this.acao = TextInputAction.next,
    this.capitalizacao = TextCapitalization.none,
    this.aoEnviar,
    this.tamanhoMaximo = 100,
  });

  @override
  State<CampoTexto> createState() => _CampoTextoState();
}

class _CampoTextoState extends State<CampoTexto> {
  bool _esconder = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      validator: widget.validador,
      keyboardType: widget.teclado,
      textInputAction: widget.acao,
      textCapitalization: widget.capitalizacao,
      onFieldSubmitted: widget.aoEnviar,
      obscureText: widget.senha && _esconder,
      autocorrect: false,
      enableSuggestions: false,
      maxLength: widget.tamanhoMaximo,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        labelText: widget.rotulo,
        counterText: '', // esconde o contador de letras
        prefixIcon: Icon(widget.icone),
        suffixIcon: widget.senha
            ? IconButton(
                icon: Icon(_esconder
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined),
                onPressed: () {
                  setState(() {
                    _esconder = !_esconder;
                  });
                },
              )
            : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Cores.legitimo, width: 2),
        ),
      ),
    );
  }
}