import 'package:flutter/material.dart';
import '../cores.dart';
import '../dados.dart';
import '../carrinho_servico.dart';
import '../livros_servico.dart';
import '../modelos/item_carrinho.dart';
import '../modelos/livro.dart';
import '../sessao.dart';
import '../widgets/livraria_widgets.dart';
import '../widgets/menu_lateral.dart';
import '../widgets/menu_perfil.dart';
import 'tela_carrinho.dart';
import 'tela_gerenciar_livros.dart';

class PaginaLivraria extends StatefulWidget {
  const PaginaLivraria({super.key});

  @override
  State<PaginaLivraria> createState() => _PaginaLivrariaState();
}

class _PaginaLivrariaState extends State<PaginaLivraria> {
  final _campoBusca = TextEditingController();
  String _busca = '';

  // criada uma vez só: a lista de livros atualiza sozinha quando muda no Firestore
  final Stream<List<Livro>> _livros = LivrosServico.ouvir();

  @override
  void dispose() {
    _campoBusca.dispose();
    super.dispose();
  }

  void _pesquisar(String texto) {
    setState(() => _busca = texto);
  }

  void _limparBusca() {
    _campoBusca.clear();
    _pesquisar('');
  }

  // Logo da Legítimo (se a imagem não for encontrada, mostra o nome)
  Widget _logo(dynamic livraria) {
    final nome = Text(
      livraria['nome'],
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
    if (livraria['logo'] == null) return nome;
    return Image.asset(
      livraria['logo'],
      height: 36,
      fit: BoxFit.contain,
      errorBuilder: (context, erro, pilha) => nome,
    );
  }

  // Ícone do carrinho: se a pessoa estiver logada, mostra o contador de itens
  Widget _iconeCarrinho() {
    const icone = Icon(Icons.shopping_cart_outlined);

    return ValueListenableBuilder<Usuario?>(
      valueListenable: usuarioLogado,
      builder: (context, usuario, _) {
        if (usuario == null) return icone;

        return StreamBuilder<List<ItemCarrinho>>(
          // o id na key faz o contador trocar de carrinho se mudar o usuário
          key: ValueKey(usuario.id),
          stream: CarrinhoServico.ouvir(),
          builder: (context, snapshot) {
            var quantidade = 0;
            for (final item in snapshot.data ?? <ItemCarrinho>[]) {
              quantidade += item.quantidade;
            }
            return Badge(
              isLabelVisible: quantidade > 0,
              backgroundColor: Colors.white,
              textColor: Cores.legitimo,
              label: Text('$quantidade'),
              child: icone,
            );
          },
        );
      },
    );
  }

  // Mensagem centralizada (erro, nada encontrado...)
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

  // ---------- RESULTADOS DA PESQUISA ----------
  Widget _resultados(List<Livro> livros) {
    final achados = livros.where((l) => l.combinaCom(_busca)).toList();

    if (achados.isEmpty) {
      return _aviso(Icons.search_off,
          'Nenhum livro encontrado para "${_busca.trim()}".');
    }

    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: Text(
            achados.length == 1
                ? '1 resultado'
                : '${achados.length} resultados',
            style: const TextStyle(color: Colors.grey),
          ),
        ),
        for (final livro in achados) ...[
          ItemResultadoBusca(livro: livro),
          const Divider(height: 1),
        ],
      ],
    );
  }

  // ---------- PÁGINA INICIAL ----------
  Widget _vitrine(List<Livro> livros, dynamic livraria) {
    final ebooks = livros.where((l) => l.tipo == 'E-book').toList();

    return ListView(
      children: [
        // Linha de entrega
        Container(
          color: Cores.legitimoEscuro,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const Icon(Icons.location_on_outlined,
                  color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(
                livraria['entrega'],
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ],
          ),
        ),

        // Categorias: tocar em uma faz a pesquisa por ela
        Container(
          color: Colors.white,
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            children: [
              for (final nome in categoriasLivro)
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  child: ActionChip(
                    label: Text(nome),
                    onPressed: () {
                      _campoBusca.text = nome;
                      _pesquisar(nome);
                    },
                  ),
                ),
            ],
          ),
        ),

        // Banner
        Container(
          height: 160,
          margin: const EdgeInsets.all(12),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Cores.legitimo,
            borderRadius: BorderRadius.circular(8),
          ),
          child: livraria['banner'] != null
              ? Image.asset(livraria['banner'], fit: BoxFit.cover)
              : Center(
                  child: Text(
                    livraria['slogan'],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
        ),

        // Ainda não tem nenhum livro cadastrado
        if (livros.isEmpty)
          Container(
            color: Colors.white,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(Icons.library_books_outlined,
                    size: 56, color: Colors.grey),
                const SizedBox(height: 12),
                const Text(
                  'Ainda não há livros na livraria.',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                ValueListenableBuilder<Usuario?>(
                  valueListenable: usuarioLogado,
                  builder: (context, usuario, _) {
                    // só o administrador cadastra livros
                    if (usuario != null && usuario.ehAdmin) {
                      return Column(
                        children: [
                          const Text(
                            'Cadastre o primeiro livro para ele aparecer aqui.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => abrirGerenciarLivros(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Cores.legitimo,
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.add),
                            label: const Text('Cadastrar livro'),
                          ),
                        ],
                      );
                    }
                    return const Text(
                      'Volte em breve: novos livros serão adicionados.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    );
                  },
                ),
              ],
            ),
          ),

        // Livros cadastrados
        if (livros.isNotEmpty) ...[
          const TituloLivraria(texto: 'Novidades'),
          ListaHorizontalLivros(livros: livros.take(10).toList()),
          if (ebooks.isNotEmpty) ...[
            const TituloLivraria(texto: 'E-books'),
            ListaHorizontalLivros(livros: ebooks),
          ],
          const TituloLivraria(texto: 'Todos os livros'),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.62,
            children: [
              for (final l in livros) CardLivro(livro: l),
            ],
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final livraria = dados['livraria'];

    return Theme(
      data: temaLivraria(),
      child: Scaffold(
        backgroundColor: const Color(0xFFEAEDED),
        drawer: const MenuLateral(),

        // ----- BARRA DE CIMA -----
        appBar: AppBar(
          backgroundColor: Cores.legitimo,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
          title: Align(
            alignment: Alignment.centerLeft,
            child: _logo(livraria),
          ),
          actions: [
            // CARRINHO: o número mostra quantos itens estão nele
            IconButton(
              onPressed: () => abrirCarrinho(context),
              icon: _iconeCarrinho(),
            ),
            GestureDetector(
              onTap: () => abrirMenuPerfil(context),
              child: Padding(
                padding: const EdgeInsets.only(left: 4, right: 12),
                // Mostra a inicial do nome quando a pessoa está logada
                child: ValueListenableBuilder<Usuario?>(
                  valueListenable: usuarioLogado,
                  builder: (context, usuario, _) {
                    return CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.white,
                      child: usuario == null
                          ? const Icon(Icons.person,
                              color: Cores.legitimo, size: 20)
                          : Text(
                              (usuario.nome.isNotEmpty ? usuario.nome[0] : '?')
                                  .toUpperCase(),
                              style: const TextStyle(
                                color: Cores.legitimo,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    );
                  },
                ),
              ),
            ),
          ],

          // ----- BARRA DE PESQUISA -----
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: TextField(
                controller: _campoBusca,
                onChanged: _pesquisar,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Pesquisar título, autor ou categoria...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _busca.isEmpty
                      ? null
                      : IconButton(
                          onPressed: _limparBusca,
                          icon: const Icon(Icons.close),
                        ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: EdgeInsets.zero,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
        ),

        // ----- CONTEÚDO -----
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
            if (_busca.trim().isNotEmpty) return _resultados(livros);
            return _vitrine(livros, livraria);
          },
        ),
      ),
    );
  }
}
