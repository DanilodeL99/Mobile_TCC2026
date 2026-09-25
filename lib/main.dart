import 'package:flutter/material.dart';

void main() {
  runApp(const MeuApp());
}

class MeuApp extends StatelessWidget {
  const MeuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Hub App',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
      ),
      home: const HubPrincipal(),
    );
  }
}

class HubPrincipal extends StatefulWidget {
  const HubPrincipal({super.key});

  @override
  State<HubPrincipal> createState() => _HubPrincipalState();
}

class _HubPrincipalState extends State<HubPrincipal> {
 
  int _abaSelecionada = 0;

 
  final List<Widget> _paginas = [
    const Center(child: Text('Página Inicial', style: TextStyle(fontSize: 24))),
    const Center(child: Text('Página de teste', style: TextStyle(fontSize: 24))),
    const Center(child: Text('Página de teste', style: TextStyle(fontSize: 24))),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Breno Maligno'),
        centerTitle: true,
      ),
     
      body: _paginas[_abaSelecionada],
      
    
      bottomNavigationBar: NavigationBar(
        selectedIndex: _abaSelecionada,
        onDestinationSelected: (int index) {
          setState(() {
            _abaSelecionada = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'teste',
          ),
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'teste',
          ),
        ],
      ),
    );
  }
}