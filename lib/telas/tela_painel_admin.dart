import 'package:flutter/material.dart';
import '../acesso.dart';
import '../cores.dart';
import '../sessao.dart';
import 'tela_dashboard_admin.dart';
import 'tela_gerenciar_livros.dart';
import 'tela_gerenciar_usuarios.dart';
import 'tela_meus_pedidos.dart';

// Abre o painel do administrador (clientes não passam daqui)
void abrirPainelAdmin(BuildContext context) {
  if (!exigirAdmin(context)) return;

  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const TelaPainelAdmin()),
  );
}

class TelaPainelAdmin extends StatelessWidget {
  const TelaPainelAdmin({super.key});

  Widget _opcao(BuildContext context,
      {required IconData icone,
      required String titulo,
      required String texto,
      required Widget destino}) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: Cores.legitimo,
          child: Icon(icone, color: Colors.white),
        ),
        title: Text(titulo,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Text(texto),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => destino));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: temaLivraria(),
      child: Scaffold(
        backgroundColor: const Color(0xFFEAEDED),
        appBar: AppBar(
          backgroundColor: Cores.legitimo,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          title: const Text('Painel do administrador',
              style: TextStyle(fontSize: 18)),
        ),
        // se o acesso de administrador for removido com a tela aberta, mostra o aviso
        body: ValueListenableBuilder<Usuario?>(
          valueListenable: usuarioLogado,
          builder: (context, usuario, _) {
            if (usuario == null || !usuario.ehAdmin) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    'Acesso restrito a administradores.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ),
              );
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Olá, ${usuario.nome.split(' ').first}!',
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text('O que você quer administrar?',
                    style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 16),
                _opcao(
                  context,
                  icone: Icons.dashboard_outlined,
                  titulo: 'Dashboard',
                  texto: 'Vendas, pedidos, livros e usuários em um só lugar.',
                  destino: const TelaDashboardAdmin(),
                ),
                _opcao(
                  context,
                  icone: Icons.menu_book_outlined,
                  titulo: 'Livros, e-books e audiolivros',
                  texto: 'Cadastrar, editar e excluir os produtos da livraria.',
                  destino: const TelaGerenciarLivros(),
                ),
                _opcao(
                  context,
                  icone: Icons.receipt_long_outlined,
                  titulo: 'Pedidos da loja',
                  texto: 'Ver os pedidos dos clientes e mudar a situação.',
                  destino: const TelaMeusPedidos(todos: true),
                ),
                _opcao(
                  context,
                  icone: Icons.group_outlined,
                  titulo: 'Usuários',
                  texto: 'Criar contas e promover clientes a administradores.',
                  destino: const TelaGerenciarUsuarios(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}