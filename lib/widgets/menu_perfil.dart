import 'package:flutter/material.dart';
import '../cores.dart';
import '../sessao.dart';
import '../telas/tela_cadastro.dart';
import '../telas/tela_carrinho.dart';
import '../telas/tela_login.dart';
import '../telas/tela_meus_pedidos.dart';
import '../telas/tela_painel_admin.dart';
import '../telas/tela_configuracoes_livraria.dart';

// Menu que aparece ao clicar na foto de perfil
void abrirMenuPerfil(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      final usuario = usuarioLogado.value;

      // ----- NINGUÉM LOGADO -----
      if (usuario == null) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.login,
                  ),
                  title: const Text(
                    'Entrar',
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const TelaLogin(),
                      ),
                    );
                  },
                ),

                ListTile(
                  leading: const Icon(
                    Icons.person_add_alt,
                  ),
                  title: const Text(
                    'Criar conta',
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const TelaCadastro(),
                      ),
                    );
                  },
                ),

                ListTile(
                  leading: const Icon(
                    Icons.settings_outlined,
                  ),
                  title: const Text(
                    'Configurações da loja',
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const TelaConfiguracoesLivraria(),
                      ),
                    );
                  },
                ),

                ListTile(
                  leading: const Icon(
                    Icons.help_outline,
                  ),
                  title: const Text(
                    'Ajuda',
                  ),
                  onTap: () {},
                ),
              ],
            ),
          ),
        );
      }

      // ----- USUÁRIO LOGADO -----
      final inicial = usuario.nome.isNotEmpty
          ? usuario.nome[0].toUpperCase()
          : '?';

      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      Cores.legitimo,
                  child: Text(
                    inicial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                title: Text(
                  usuario.nome,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                subtitle: Text(
                  usuario.ehAdmin
                      ? '${usuario.email}\nAdministrador'
                      : usuario.email,
                ),

                isThreeLine: usuario.ehAdmin,
              ),

              const Divider(
                height: 1,
              ),

              // Painel do administrador
              if (usuario.ehAdmin)
                ListTile(
                  leading: const Icon(
                    Icons.admin_panel_settings_outlined,
                    color: Cores.legitimo,
                  ),
                  title: const Text(
                    'Painel do administrador',
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    abrirPainelAdmin(context);
                  },
                ),

              ListTile(
                leading: const Icon(
                  Icons.shopping_cart_outlined,
                ),
                title: const Text(
                  'Meu carrinho',
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  abrirCarrinho(context);
                },
              ),

              ListTile(
                leading: const Icon(
                  Icons.receipt_long_outlined,
                ),
                title: const Text(
                  'Meus pedidos',
                ),
                onTap: () {
                  Navigator.pop(sheetContext);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const TelaMeusPedidos(),
                    ),
                  );
                },
              ),

              ListTile(
                leading: const Icon(
                  Icons.settings_outlined,
                ),
                title: const Text(
                  'Configurações da loja',
                ),
                onTap: () {
                  Navigator.pop(sheetContext);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const TelaConfiguracoesLivraria(),
                    ),
                  );
                },
              ),

              ListTile(
                leading: const Icon(
                  Icons.help_outline,
                ),
                title: const Text(
                  'Ajuda',
                ),
                onTap: () {},
              ),

              ListTile(
                leading: const Icon(
                  Icons.logout,
                ),
                title: const Text(
                  'Sair',
                ),
                onTap: () {
                  sair();

                  Navigator.pop(sheetContext);

                  ScaffoldMessenger.of(context)
                      .showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Você saiu da conta.',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      );
    },
  );
} 