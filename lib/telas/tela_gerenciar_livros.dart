import 'package:flutter/material.dart';
import '../cores.dart';
import '../livros_servico.dart';
import '../modelos/livro.dart';
import '../sessao.dart';
import '../widgets/capa_livro.dart';
import 'tela_formulario_livro.dart';
import 'tela_login.dart';

// Abre a tela de gerenciar livros. Quem não estiver logado vai para o login.
void abrirGerenciarLivros(BuildContext context) {
  if (usuarioLogado.value == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Entre na sua conta para gerenciar os livros.')),
    );
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TelaLogin()),
    );
    return;
  }

  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const TelaGerenciarLivros()),
  );
}

// Lista de todos os livros com as opções de cadastrar, editar e excluir
class TelaGerenciarLivros extends StatefulWidget {
  const TelaGerenciarLivros({super.key});

  @override
  State<TelaGerenciarLivros> createState() => _TelaGerenciarLivrosState();
}

class _TelaGerenciarLivrosState extends State<TelaGerenciarLivros> {
  // criada uma vez só, para não reconectar a cada rebuild
  final Stream<List<Livro>> _livros = LivrosServico.ouvir();

  void _mensagem(String texto, {bool erro = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        backgroundColor: erro ? Colors.red.shade800 : null,
      ),
    );
  }

  Future<void> _abrirFormulario([Livro? livro]) async {
    final salvou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => TelaFormularioLivro(livro: livro)),
    );

    if (!mounted) return;
    if (salvou == true) {
      _mensagem(livro == null ? 'Livro cadastrado!' : 'Livro atualizado!');
    }
  }

  Future<void> _excluir(Livro livro) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir livro?'),
        content: Text('"${livro.titulo}" será removido da livraria. '
            'Essa ação não pode ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmou != true) return;

    final erro = await LivrosServico.excluir(livro.id);
    if (!mounted) return;

    if (erro != null) {
      _mensagem(erro, erro: true);
    } else {
      _mensagem('Livro excluído.');
    }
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
    return Theme(
      data: temaLivraria(),
      child: Scaffold(
        backgroundColor: const Color(0xFFEAEDED),
        appBar: AppBar(
          backgroundColor: Cores.legitimo,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          title: const Text('Gerenciar livros', style: TextStyle(fontSize: 18)),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _abrirFormulario(),
          backgroundColor: Cores.legitimo,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add),
          label: const Text('Novo livro'),
        ),
        body: StreamBuilder<List<Livro>>(
          stream: _livros,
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

            final livros = snapshot.data!;
            if (livros.isEmpty) {
              return _aviso(Icons.library_books_outlined,
                  'Nenhum livro cadastrado ainda.\nToque em "Novo livro" para começar.');
            }

            return ListView.builder(
              // espaço embaixo para o botão não cobrir o último livro
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
              itemCount: livros.length,
              itemBuilder: (context, i) {
                final livro = livros[i];
                return Card(
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        CapaLivro(url: livro.capa, altura: 80, largura: 56),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                livro.titulo,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              Text(
                                livro.autor,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.grey),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${livro.tipo} · ${livro.categoria} · ${livro.precoTexto}',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Editar',
                          onPressed: () => _abrirFormulario(livro),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                        IconButton(
                          tooltip: 'Excluir',
                          onPressed: () => _excluir(livro),
                          icon: const Icon(Icons.delete_outline,
                              color: Cores.legitimo),
                        ),
                      ],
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