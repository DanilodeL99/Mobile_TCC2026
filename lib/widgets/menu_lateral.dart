import 'package:flutter/material.dart';
import '../cores.dart';

// Menu hambúrguer da livraria (só visual)
class MenuLateral extends StatelessWidget {
  const MenuLateral({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Cores.legitimoEscuro),
            child: Text(
              'Olá, faça seu login',
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.menu_book_outlined),
            title: const Text('Livros'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.tablet_android),
            title: const Text('E-books'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.headphones_outlined),
            title: const Text('Audiolivros'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.local_fire_department_outlined),
            title: const Text('Mais vendidos'),
            onTap: () {},
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Configurações'),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}