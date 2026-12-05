import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Cores {
  // ----- Iperene -----
  static const fundo = Color(0xFFF4F5F8);
  static const tinta = Color(0xFF0E1116);
  static const ardosia = Color(0xFF3A3D52);
  static const acento = Color(0xFFC4177C);
  static const roxo = Color(0xFF5B2BB5);
  static const linha = Color(0xFFDADCE3);
  static const linhaForte = Color(0xFFB4B9C6);
  static const textoSuave = Color.fromARGB(255, 54, 58, 70);

  // ----- Legítimo / Livraria -----
  static const legitimo = Color(0xFFE30613);
  static const legitimoEscuro = Color(0xFFB30410);
  static const estrela = Color(0xFFFFA41C);
}

// Controla o modo visual da Livraria.
//
// false = modo claro
// true  = modo escuro
//
// O ValueNotifier permite que todas as telas que usam esse valor
// sejam atualizadas automaticamente quando o usuário trocar o modo.
final ValueNotifier<bool> modoEscuroLivraria = ValueNotifier<bool>(false);

class Fontes {
  static TextStyle titulo(
    double tamanho, {
    Color cor = Cores.tinta,
  }) {
    return GoogleFonts.rajdhani(
      fontSize: tamanho,
      fontWeight: FontWeight.w700,
      color: cor,
      letterSpacing: 1.5,
      height: 1,
    );
  }

  static TextStyle condensada(
    double tamanho, {
    Color cor = Cores.tinta,
  }) {
    return GoogleFonts.oswald(
      fontSize: tamanho,
      fontWeight: FontWeight.w700,
      color: cor,
      height: 1,
    );
  }

  static TextStyle tecnico(
    double tamanho, {
    Color cor = Cores.textoSuave,
  }) {
    return GoogleFonts.shareTechMono(
      fontSize: tamanho,
      color: cor,
      letterSpacing: 1,
    );
  }
}

// Tema utilizado pelas telas da Livraria.
ThemeData temaLivraria({bool? escuro}) {
  final modoEscuro = escuro ?? modoEscuroLivraria.value;

  final esquemaBase = ColorScheme.fromSeed(
    seedColor: Cores.legitimo,
    brightness: modoEscuro
        ? Brightness.dark
        : Brightness.light,
  );

  final esquema = esquemaBase.copyWith(
    primary: Cores.legitimo,
    onPrimary: Colors.white,

    secondary: Cores.legitimoEscuro,
    onSecondary: Colors.white,

    surface: modoEscuro
        ? const Color(0xFF181818)
        : Colors.white,

    onSurface: modoEscuro
        ? const Color(0xFFF2F2F2)
        : const Color(0xFF171717),

    surfaceContainerHighest: modoEscuro
        ? const Color(0xFF292929)
        : const Color(0xFFF1F1F1),

    onSurfaceVariant: modoEscuro
        ? const Color(0xFFD0D0D0)
        : const Color(0xFF555555),

    outline: modoEscuro
        ? const Color(0xFF555555)
        : const Color(0xFFBDBDBD),
  );

  return ThemeData(
    useMaterial3: true,

    brightness: modoEscuro
        ? Brightness.dark
        : Brightness.light,

    colorScheme: esquema,

    scaffoldBackgroundColor: modoEscuro
        ? const Color(0xFF101010)
        : const Color(0xFFEAEDED),

    cardColor: modoEscuro
        ? const Color(0xFF1B1B1B)
        : Colors.white,

    dividerColor: modoEscuro
        ? const Color(0xFF3A3A3A)
        : const Color(0xFFD6D6D6),

    appBarTheme: const AppBarTheme(
      backgroundColor: Cores.legitimo,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,

      fillColor: modoEscuro
          ? const Color(0xFF292929)
          : Colors.white,

      labelStyle: TextStyle(
        color: modoEscuro
            ? const Color(0xFFE0E0E0)
            : const Color(0xFF444444),
      ),

      hintStyle: TextStyle(
        color: modoEscuro
            ? const Color(0xFFAAAAAA)
            : const Color(0xFF777777),
      ),

      prefixIconColor: modoEscuro
          ? const Color(0xFFD0D0D0)
          : const Color(0xFF555555),

      suffixIconColor: modoEscuro
          ? const Color(0xFFD0D0D0)
          : const Color(0xFF555555),
    ),

    listTileTheme: ListTileThemeData(
      textColor: modoEscuro
          ? const Color(0xFFF2F2F2)
          : const Color(0xFF171717),

      iconColor: modoEscuro
          ? const Color(0xFFD0D0D0)
          : const Color(0xFF444444),
    ),

    textTheme: TextTheme(
      bodyLarge: TextStyle(
        color: modoEscuro
            ? const Color(0xFFF2F2F2)
            : const Color(0xFF171717),
      ),

      bodyMedium: TextStyle(
        color: modoEscuro
            ? const Color(0xFFE0E0E0)
            : const Color(0xFF333333),
      ),

      bodySmall: TextStyle(
        color: modoEscuro
            ? const Color(0xFFCCCCCC)
            : const Color(0xFF555555),
      ),

      titleLarge: TextStyle(
        color: modoEscuro
            ? Colors.white
            : const Color(0xFF171717),
      ),

      titleMedium: TextStyle(
        color: modoEscuro
            ? Colors.white
            : const Color(0xFF171717),
      ),
    ),
  );
}