import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Cores {
  // ----- Iperene (abas Empresa e Skimming) -----
  static const fundo = Color(0xFFF4F5F8);
  static const tinta = Color(0xFF0E1116); // preto dos traços e títulos
  static const ardosia = Color(0xFF3A3D52);
  static const acento = Color(0xFFC4177C); // magenta da logo
  static const roxo = Color(0xFF5B2BB5); // roxo da logo
  static const linha = Color(0xFFDADCE3);
  static const linhaForte = Color(0xFFB4B9C6);
  static const textoSuave = Color(0xFF555B6B);

  // ----- Legítimo (aba Livraria) -----
  static const legitimo = Color(0xFFE30613);
  static const legitimoEscuro = Color(0xFFB30410);
  static const estrela = Color(0xFFFFA41C);
}

class Fontes {
  static TextStyle titulo(double tamanho, {Color cor = Cores.tinta}) {
    return GoogleFonts.rajdhani(
      fontSize: tamanho,
      fontWeight: FontWeight.w700,
      color: cor,
      letterSpacing: 1.5,
      height: 1,
    );
  }

    // Fonte condensada (nome gigante e caixa de nome, como na Nikke)
  static TextStyle condensada(double tamanho, {Color cor = Cores.tinta}) {
    return GoogleFonts.oswald(
      fontSize: tamanho,
      fontWeight: FontWeight.w700,
      color: cor,
      height: 1,
    );
  }

  static TextStyle tecnico(double tamanho, {Color cor = Cores.textoSuave}) {
    return GoogleFonts.shareTechMono(
      fontSize: tamanho,
      color: cor,
      letterSpacing: 1,
    );
  }
}



// Tema da Livraria e da tela de compra (vermelho da Legítimo)
ThemeData temaLivraria() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorSchemeSeed: Cores.legitimo,
  );
}

