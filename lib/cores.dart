import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Cores {
  static const fundo = Color(0xFF08090C);
  static const superficie = Color(0xFF12141A);
  static const linha = Color(0xFF22262F);
  static const linhaForte = Color(0xFF343A47);
  static const acento = Color(0xFFFF3B4E);
  static const destaque = Color(0xFFFFC857);
  static const textoSuave = Color(0xFF8A92A3);
}

class Fontes {
  // Títulos: condensada e firme
  static TextStyle titulo(double tamanho, {Color cor = Colors.white}) {
    return GoogleFonts.rajdhani(
      fontSize: tamanho,
      fontWeight: FontWeight.w700,
      color: cor,
      letterSpacing: 1.5,
      height: 1,
    );
  }

  // Rótulos técnicos: monoespaçada
  static TextStyle tecnico(double tamanho, {Color cor = Cores.textoSuave}) {
    return GoogleFonts.shareTechMono(
      fontSize: tamanho,
      color: cor,
      letterSpacing: 1,
    );
  }
}