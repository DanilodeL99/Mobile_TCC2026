import 'package:flutter/material.dart';
import '../acesso.dart';
import '../biblioteca_servico.dart';
import '../cores.dart';
import '../livros_servico.dart';
import '../modelos/item_biblioteca.dart';
import '../modelos/livro.dart';
import '../sessao.dart';
import '../widgets/capa_livro.dart';
import '../widgets/livraria_widgets.dart';
import 'tela_conteudo_digital.dart';

// Abre a biblioteca. Quem não estiver logado vai para o login.
void abrirBiblioteca(BuildContext context) {
  if (!exigirLogin(context, 'Entre na sua conta para ver sua biblioteca.')) {
    return;
  }
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const TelaBiblioteca()),
  );
}

// Os e-books e audiolivros que a pessoa já comprou
class TelaBiblioteca extends StatefulWidget {
  const TelaBiblioteca({super.key});

  @override
  State<TelaBiblioteca> createState() => _TelaBibliotecaState();
}

class _TelaBibliotecaState extends State<TelaBiblioteca> {
  final Stream<List<ItemBiblioteca>> _itens = BibliotecaServico.ouvir();
  final Stream<List<Livro>> _livros = LivrosServico.ouvir();

  static const List<String> _rotulos = ['Todos', 'E-books', 'Audiolivros'];
  static const List<String?> _tipos = [null, 'E-book', 'Audiolivro'];
  int _filtro = 0;

  Widget _aviso(IconData icone, String texto) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 64, color: Colors.grey),
            const SizedBox(height: 12),
            Text(texto,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Widget _cartao(ItemBiblioteca item, Livro? livro) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Stack(
              children: [
                CapaLivro(url: item.capa, altura: 96, largura: 68),
                Positioned(
                  left: 4,
                  top: 4,
                  child: EtiquetaTipo(tipo: item.tipo),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  Text(
                    'de ${item.autor}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Adquirido em ${item.dataTexto}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  if (livro == null)
                    const Text(
                      'Indisponível: este título saiu da loja.',
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    )
                  else
                    SizedBox(
                      height: 36,
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TelaConteudoDigital(livro: livro),
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Cores.legitimo,
                          foregroundColor: Colors.white,
                        ),
                        icon: Icon(
                            item.ehAudiolivro
                                ? Icons.play_arrow
                                : Icons.chrome_reader_mode_outlined,
                            size: 18),
                        label: Text(item.ehAudiolivro ? 'Ouvir' : 'Ler'),
                      ),
                    ),
                ],
              ),
            ),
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
          title: const Text('Minha biblioteca', style: TextStyle(fontSize: 18)),
        ),
        body: ValueListenableBuilder<Usuario?>(
          valueListenable: usuarioLogado,
          builder: (context, usuario, _) {
            if (usuario == null) {
              return _aviso(Icons.lock_outline,
                  'Entre na sua conta para ver os itens que você comprou.');
            }

            return Column(
              children: [
                Container(
                  color: Colors.white,
                  height: 52,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    children: [
                      for (var i = 0; i < _rotulos.length; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 8),
                          child: ChoiceChip(
                            label: Text(_rotulos[i]),
                            selected: _filtro == i,
                            onSelected: (_) => setState(() => _filtro = i),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: StreamBuilder<List<ItemBiblioteca>>(
                    stream: _itens,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return _aviso(Icons.error_outline,
                            traduzirErroFirestore(snapshot.error!));
                      }
                      if (!snapshot.hasData) {
                        return const Center(
                          child: CircularProgressIndicator(
                              color: Cores.legitimo),
                        );
                      }

                      final tipo = _tipos[_filtro];
                      final itens = snapshot.data!
                          .where((i) => tipo == null || i.tipo == tipo)
                          .toList();

                      if (itens.isEmpty) {
                        return _aviso(
                          Icons.collections_bookmark_outlined,
                          snapshot.data!.isEmpty
                              ? 'Sua biblioteca está vazia.\nCompre um e-book ou audiolivro e ele aparece aqui na hora.'
                              : 'Nenhum item neste filtro.',
                        );
                      }

                      // junta cada item com os dados atuais do livro na loja
                      return StreamBuilder<List<Livro>>(
                        stream: _livros,
                        builder: (context, snapLivros) {
                          final todos = snapLivros.data ?? <Livro>[];
                          return ListView(
                            padding: const EdgeInsets.all(12),
                            children: [
                              for (final item in itens)
                                _cartao(item, _acharLivro(todos, item.id)),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Livro? _acharLivro(List<Livro> livros, String id) {
    for (final l in livros) {
      if (l.id == id) return l;
    }
    return null;
  }
}