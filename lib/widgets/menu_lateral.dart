import 'package:flutter/material.dart';
import '../cores.dart';
import '../sessao.dart';
import '../telas/pagina_catalogo_digital.dart';
import '../telas/tela_biblioteca.dart';
import '../telas/tela_carrinho.dart';
import '../telas/tela_mais_vendidos.dart';
import '../telas/tela_meus_pedidos.dart';
import '../telas/tela_painel_admin.dart';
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
            onTap: () => Navigator.pop(context), // já está na página dos livros
          ),
          ListTile(
            leading: const Icon(Icons.tablet_android),
            title: const Text('E-books'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PaginaCatalogoDigital(tipo: 'E-book'),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.headphones_outlined),
            title: const Text('Audiolivros'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const PaginaCatalogoDigital(tipo: 'Audiolivro'),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.local_fire_department_outlined),
            title: const Text('Mais vendidos'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TelaMaisVendidos()),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.shopping_cart_outlined),
            title: const Text('Meu carrinho'),
            onTap: () {
              Navigator.pop(context); // fecha o menu
              abrirCarrinho(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: const Text('Meus pedidos'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TelaMeusPedidos()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.collections_bookmark_outlined),
            title: const Text('Minha biblioteca'),
            onTap: () {
              Navigator.pop(context);
              abrirBiblioteca(context);
            },
          ),
          // só aparece para administradores
          ValueListenableBuilder<Usuario?>(
            valueListenable: usuarioLogado,
            builder: (context, usuario, _) {
              if (usuario == null || !usuario.ehAdmin) {
                return const SizedBox.shrink();
              }
              return ListTile(
                leading: const Icon(Icons.admin_panel_settings_outlined,
                    color: Cores.legitimo),
                title: const Text('Painel do administrador'),
                onTap: () {
                  Navigator.pop(context);
                  abrirPainelAdmin(context);
                },
              );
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