import 'package:flutter/material.dart';
import '../acesso.dart';
import '../cores.dart';
import '../livros_servico.dart';
import '../modelos/perfil.dart';
import '../sessao.dart';
import '../usuarios_servico.dart';
import 'tela_novo_usuario.dart';

// Só o administrador: lista os usuários, promove ou rebaixa e cria novas contas
class TelaGerenciarUsuarios extends StatefulWidget {
  const TelaGerenciarUsuarios({super.key});

  @override
  State<TelaGerenciarUsuarios> createState() => _TelaGerenciarUsuariosState();
}

class _TelaGerenciarUsuariosState extends State<TelaGerenciarUsuarios> {
  final Stream<List<Perfil>> _usuarios = UsuariosServico.ouvir();

  Future<void> _mudarPapel(Perfil perfil, bool virarAdmin) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(virarAdmin ? 'Promover a administrador?' : 'Remover acesso de administrador?'),
        content: Text(virarAdmin
            ? '${perfil.nome} poderá gerenciar livros, pedidos e usuários da livraria.'
            : '${perfil.nome} voltará a ser cliente e perderá o acesso ao painel.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
    if (confirmou != true) return;

    final erro = await UsuariosServico.alterarPapel(
      perfil.id,
      virarAdmin ? papelAdmin : papelCliente,
    );
    if (!mounted) return;
    avisar(
      context,
      erro ??
          (virarAdmin
              ? '${perfil.nome} agora é administrador.'
              : '${perfil.nome} agora é cliente.'),
    );
  }

  Future<void> _novoUsuario() async {
    final criou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const TelaNovoUsuario()),
    );
    if (!mounted) return;
    if (criou == true) avisar(context, 'Usuário criado!');
  }

  Widget _aviso(IconData icone, String texto) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 56, color: Colors.grey),
            const SizedBox(height: 12),
            Text(texto,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, fontSize: 15)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final meuId = usuarioLogado.value?.id;

    return Theme(
      data: temaLivraria(),
      child: Scaffold(
        backgroundColor: const Color(0xFFEAEDED),
        appBar: AppBar(
          backgroundColor: Cores.legitimo,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          title: const Text('Usuários', style: TextStyle(fontSize: 18)),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _novoUsuario,
          backgroundColor: Cores.legitimo,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.person_add_alt),
          label: const Text('Novo usuário'),
        ),
        body: StreamBuilder<List<Perfil>>(
          stream: _usuarios,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _aviso(
                  Icons.error_outline, traduzirErroFirestore(snapshot.error!));
            }
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: Cores.legitimo),
              );
            }

            final lista = snapshot.data!;
            if (lista.isEmpty) {
              return _aviso(Icons.group_outlined, 'Nenhum usuário encontrado.');
            }

            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
              itemCount: lista.length,
              itemBuilder: (context, i) {
                final perfil = lista[i];
                final ehVoce = perfil.id == meuId;
                final inicial =
                    perfil.nome.isNotEmpty ? perfil.nome[0].toUpperCase() : '?';

                return Card(
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          perfil.ehAdmin ? Cores.legitimo : Colors.grey.shade400,
                      child: Text(inicial,
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                    title: Text(ehVoce ? '${perfil.nome} (você)' : perfil.nome,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${perfil.email}\n${perfil.papelTexto}'),
                    isThreeLine: true,
                    trailing: Switch(
                      value: perfil.ehAdmin,
                      // ninguém tira o próprio acesso (evita ficar sem administrador)
                      onChanged: ehVoce ? null : (v) => _mudarPapel(perfil, v),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
