import 'package:flutter/material.dart';
import '../cores.dart';
import '../livros_servico.dart';
import '../modelos/livro.dart';
import '../widgets/livraria_widgets.dart';
import 'tela_biblioteca.dart';

// Página de produtos digitais: uma para E-books e outra para Audiolivros.
// O parâmetro "tipo" diz qual das duas é ('E-book' ou 'Audiolivro').
class PaginaCatalogoDigital extends StatefulWidget {
  final String tipo;
  const PaginaCatalogoDigital({super.key, required this.tipo});

  @override
  State<PaginaCatalogoDigital> createState() => _PaginaCatalogoDigitalState();
}

class _PaginaCatalogoDigitalState extends State<PaginaCatalogoDigital> {
  static const List<String> _ordens = [
    'Mais recentes',
    'Mais vendidos',
    'Menor preço',
    'Maior preço',
    'A a Z',
  ];

  // criada uma vez só: a lista atualiza sozinha quando muda no Firestore
  final Stream<List<Livro>> _livros = LivrosServico.ouvir();
  final _campoBusca = TextEditingController();

  String _termo = '';
  final Set<String> _tagsFiltro = {}; // o item precisa ter TODAS as tags marcadas
  String _ordem = _ordens.first;

  bool get _ehAudio => widget.tipo == 'Audiolivro';
  String get _titulo => _ehAudio ? 'Audiolivros' : 'E-books';

  @override
  void dispose() {
    _campoBusca.dispose();
    super.dispose();
  }

  // Aplica tipo, busca, tags e ordem
  List<Livro> _filtrar(List<Livro> todos) {
    final lista = todos
        .where((l) =>
            l.tipo == widget.tipo &&
            l.combinaCom(_termo) &&
            l.temTodasAsTags(_tagsFiltro))
        .toList();

    switch (_ordem) {
      case 'Mais vendidos':
        lista.sort((a, b) => b.vendidos.compareTo(a.vendidos));
        break;
      case 'Menor preço':
        lista.sort((a, b) => a.preco.compareTo(b.preco));
        break;
      case 'Maior preço':
        lista.sort((a, b) => b.preco.compareTo(a.preco));
        break;
      case 'A a Z':
        lista.sort((a, b) =>
            semAcento(a.titulo).compareTo(semAcento(b.titulo)));
        break;
    }
    return lista;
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

  // Faixa com as vantagens do produto digital
  Widget _vantagens() {
    final itens = [
      [Icons.bolt, 'Entrega imediata'],
      [Icons.local_shipping_outlined, 'Sem frete'],
      [_ehAudio ? Icons.headphones : Icons.tablet_android, _ehAudio ? 'Ouça no app' : 'Leia no app'],
      [Icons.verified_user_outlined, '1 licença por conta'],
    ];

    return Container(
      color: Cores.legitimoEscuro,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (final item in itens)
            Expanded(
              child: Column(
                children: [
                  Icon(item[0] as IconData, color: Colors.white, size: 22),
                  const SizedBox(height: 4),
                  Text(
                    item[1] as String,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _filtros(List<Livro> doTipo) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _campoBusca,
            onChanged: (texto) => setState(() => _termo = texto),
            decoration: InputDecoration(
              hintText: 'Pesquisar em $_titulo...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _termo.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _campoBusca.clear();
                        setState(() => _termo = '');
                      },
                    ),
              filled: true,
              fillColor: const Color(0xFFF3F3F3),
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                if (_tagsFiltro.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      avatar: const Icon(Icons.close, size: 16),
                      label: const Text('Limpar'),
                      onPressed: () => setState(_tagsFiltro.clear),
                    ),
                  ),
                for (final c in tagsDisponiveis(doTipo))
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(c),
                      selected: _tagsFiltro.contains(c),
                      onSelected: (marcou) => setState(() {
                        if (marcou) {
                          _tagsFiltro.add(c);
                        } else {
                          _tagsFiltro.remove(c);
                        }
                      }),
                    ),
                  ),
              ],
            ),
          ),
          Row(
            children: [
              const Text('Ordenar por:', style: TextStyle(color: Colors.grey)),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: _ordem,
                underline: const SizedBox.shrink(),
                items: [
                  for (final o in _ordens)
                    DropdownMenuItem<String>(value: o, child: Text(o)),
                ],
                onChanged: (valor) =>
                    setState(() => _ordem = valor ?? _ordens.first),
              ),
            ],
          ),
        ],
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
          title: Text(_titulo, style: const TextStyle(fontSize: 18)),
          actions: [
            IconButton(
              tooltip: 'Minha biblioteca',
              onPressed: () => abrirBiblioteca(context),
              icon: const Icon(Icons.collections_bookmark_outlined),
            ),
          ],
        ),
        body: StreamBuilder<List<Livro>>(
          stream: _livros,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _aviso(Icons.error_outline,
                  traduzirErroFirestore(snapshot.error!));
            }
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: Cores.legitimo),
              );
            }

            final achados = _filtrar(snapshot.data!);

            return ListView(
              children: [
                _vantagens(),
                _filtros(
                    snapshot.data!.where((l) => l.tipo == widget.tipo).toList()),
                if (achados.isEmpty)
                  _aviso(
                    _ehAudio ? Icons.headphones : Icons.tablet_android,
                    snapshot.data!.any((l) => l.tipo == widget.tipo)
                        ? 'Nenhum item encontrado com esses filtros.'
                        : 'Ainda não há ${_titulo.toLowerCase()} na livraria.',
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                    child: Text(
                      achados.length == 1
                          ? '1 item'
                          : '${achados.length} itens',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(12),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.62,
                    children: [
                      for (final l in achados) CardLivro(livro: l),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
              ],
            );
          },
        ),
      ),
    );
  }
}