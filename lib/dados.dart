import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Guarda tudo que está no dados.json
late Map<String, dynamic> dados;

Future<void> carregarDados() async {
  final texto = await rootBundle.loadString('assets/dados/dados.json');
  dados = jsonDecode(texto);
}

// Converte o nome do ícone (escrito no JSON) em um ícone de verdade
IconData iconeDoNome(String nome) {
  switch (nome) {
    case 'flag':
      return Icons.flag_outlined;
    case 'visao':
      return Icons.visibility_outlined;
    case 'valores':
      return Icons.favorite_border;
    case 'loja':
      return Icons.storefront_outlined;
    case 'jogo':
      return Icons.sports_esports_outlined;
    case 'livro':
      return Icons.auto_stories;
    case 'trofeu':
      return Icons.emoji_events_outlined;
    case 'grupo':
      return Icons.groups_outlined;
    default:
      return Icons.star_outline;
  }
}