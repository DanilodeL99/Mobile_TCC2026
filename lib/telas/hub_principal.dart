import 'package:flutter/material.dart';
import 'pagina_empresa.dart';
import 'pagina_skimming.dart';
import 'pagina_livraria.dart';

class HubPrincipal extends StatefulWidget {
  const HubPrincipal({super.key});

  @override
  State<HubPrincipal> createState() => _HubPrincipalState();
}

class _HubPrincipalState extends State<HubPrincipal> {
  int _aba = 0;

  void _irParaAba(int indice) {
    setState(() {
      _aba = indice;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> paginas = [
      PaginaEmpresa(irParaAba: _irParaAba),
      const PaginaSkimming(),
      const PaginaLivraria(),
    ];

    return Scaffold(
      body: paginas[_aba],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _aba,
        onDestinationSelected: _irParaAba,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.business_outlined),
            selectedIcon: Icon(Icons.business),
            label: 'EMPRESA',
          ),
          NavigationDestination(
            icon: Icon(Icons.sports_esports_outlined),
            selectedIcon: Icon(Icons.sports_esports),
            label: 'SKIMMING',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'LIVRARIA',
          ),
        ],
      ),
    );
  }
}