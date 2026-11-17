import 'package:flutter/material.dart';
import '../cores.dart';
import '../sessao.dart';
import '../telas/tela_gerenciar_livros.dart';
import '../telas/tela_login.dart';

// Menu hambúrguer da livraria
class MenuLateral extends StatelessWidget {
  const MenuLateral({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // O cabeçalho muda sozinho quando a pessoa entra ou sai
          ValueListenableBuilder<Usuario?>(
            valueListenable: usuarioLogado,
            builder: (context, usuario, _) {
              return InkWell(
                onTap: usuario != null
                    ? null
                    : () {
                        Navigator.pop(context); // fecha o menu
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const TelaLogin()),
                        );
                      },
                child: Container(
                  height: 170,
                  padding: const EdgeInsets.fromLTRB(16, 48, 16, 16),
                  color: Cores.legitimoEscuro,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Icon(Icons.account_circle,
                          color: Colors.white, size: 40),
                      const SizedBox(height: 8),
                      Text(
                        usuario == null
                            ? 'Olá, faça seu login'
                            : 'Olá, ${usuario.nome.split(' ').first}',
                        style:
                            const TextStyle(color: Colors.white, fontSize: 20),
                      ),
                      if (usuario != null)
                        Text(
                          usuario.email,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12),
                        ),
                    ],
                  ),
                ),
              );
            },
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
          // CRUD dos livros (cadastrar, editar e excluir)
          ListTile(
            leading: const Icon(Icons.library_add_outlined),
            title: const Text('Gerenciar livros'),
            onTap: () {
              Navigator.pop(context); // fecha o menu
              abrirGerenciarLivros(context);
            },
          ),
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