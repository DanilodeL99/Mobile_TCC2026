import 'package:flutter/material.dart';
import '../cores.dart';
import '../sessao.dart';
import '../telas/tela_login.dart';
import '../telas/tela_cadastro.dart';

// Menu que aparece ao clicar na foto de perfil
void abrirMenuPerfil(BuildContext context) {
  showModalBottomSheet(
    context: context,
    builder: (sheetContext) {
      final usuario = usuarioLogado.value;

      // ----- NINGUÉM LOGADO -----
      if (usuario == null) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.login),
              title: const Text('Entrar'),
              onTap: () {
                Navigator.pop(sheetContext);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TelaLogin()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.person_add_alt),
              title: const Text('Criar conta'),
              onTap: () {
                Navigator.pop(sheetContext);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TelaCadastro()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Configurações do app'),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('Ajuda'),
              onTap: () {},
            ),
          ],
        );
      }

      // ----- USUÁRIO LOGADO -----
      final inicial =
          usuario.nome.isNotEmpty ? usuario.nome[0].toUpperCase() : '?';

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: Cores.legitimo,
              child: Text(inicial,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            title: Text(usuario.nome,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(usuario.email),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: const Text('Meus pedidos'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Configurações do app'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Ajuda'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sair'),
            onTap: () {
              sair();
              Navigator.pop(sheetContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Você saiu da conta.')),
              );
            },
          ),
        ],
      );
    },
  );
}