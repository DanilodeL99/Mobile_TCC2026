import 'package:flutter/material.dart';
import 'cores.dart';
import 'dados.dart';
import 'telas/hub_principal.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await carregarDados();
  runApp(const MeuApp());
}

class MeuApp extends StatelessWidget {
  const MeuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Skimming',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Cores.fundo,
        colorSchemeSeed: Cores.acento,
        // Barra de baixo sem a "pílula" padrão do Material
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFF0B0D11),
          indicatorColor: Cores.acento.withValues(alpha: 0.18),
          indicatorShape: const RoundedRectangleBorder(),
          labelTextStyle: WidgetStatePropertyAll(Fontes.tecnico(11)),
        ),
      ),
      home: const HubPrincipal(),
    );
  }
}