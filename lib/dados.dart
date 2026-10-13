import 'dart:convert';
import 'package:flutter/services.dart';

late Map<String, dynamic> dados;

Future<void> carregarDados() async {
  final texto = await rootBundle.loadString('assets/dados/dados.json');
  dados = jsonDecode(texto);
}