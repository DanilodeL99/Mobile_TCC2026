import 'package:flutter/material.dart';

// Menu que aparece ao clicar na foto de perfil (só visual)
void abrirMenuPerfil(BuildContext context) {
  showModalBottomSheet(
    context: context,
    builder: (_) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.login),
            title: const Text('Entrar'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.person_add_alt),
            title: const Text('Criar conta'),
            onTap: () {},
          ),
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
        ],
      );
    },
  );
}