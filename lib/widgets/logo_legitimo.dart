import 'package:flutter/material.dart';
import '../dados.dart';

class LogoLegitimo extends StatelessWidget {
  final double altura;
  const LogoLegitimo({super.key, this.altura = 36});

  @override
  Widget build(BuildContext context) {
    final livraria = dados['livraria'];
    final nome = Text(
      livraria['nome'],
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );

    if (livraria['logo'] == null) return nome;
    return Image.asset(
      livraria['logo'],
      height: altura,
      fit: BoxFit.contain,
      errorBuilder: (context, erro, pilha) => nome,
    );
  }
}