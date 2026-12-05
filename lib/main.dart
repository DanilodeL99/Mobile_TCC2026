import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'cores.dart';
import 'dados.dart';
import 'firebase_options.dart'; // criado pelo "flutterfire configure"
import 'sessao.dart';
import 'telas/hub_principal.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try { 
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );  
    iniciarSessao(); // fica escutando quem entra e sai
  } catch (erro) {
    debugPrint('O Firebase não iniciou: $erro');
  }

  await carregarDados();
  runApp(const MeuApp());
}

class MeuApp extends StatelessWidget {
  const MeuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Iperene',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: Cores.fundo,
        colorSchemeSeed: Cores.acento,
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: Cores.acento.withValues(alpha: 0.15),
          indicatorShape: const RoundedRectangleBorder(),
          iconTheme: WidgetStateProperty.resolveWith((estados) {
            if (estados.contains(WidgetState.selected)) {
              return const IconThemeData(color: Cores.acento);
            }
            return const IconThemeData(color: Cores.textoSuave);
          }),
          labelTextStyle: WidgetStatePropertyAll(Fontes.tecnico(11)),
        ),
      ),
      home: const HubPrincipal(),
    );
  }
}