import 'package:flutter/material.dart';
import '../cores.dart';

// Mostra a imagem se tiver caminho, senão mostra uma caixa com texto
class CaixaImagem extends StatelessWidget {
  final double altura;
  final String texto;
  final String? caminho;

  const CaixaImagem({
    super.key,
    required this.altura,
    required this.texto,
    this.caminho,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: altura,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF1E2230),
        border: Border.all(color: Cores.linha),
      ),
      child: caminho != null
          ? Image.asset(caminho!, fit: BoxFit.cover)
          : Center(
              child: Text(
                texto,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Cores.textoSuave),
              ),
            ),
    );
  }
}