import 'package:flutter/material.dart';
import '../cores.dart';
import '../dados.dart';
import '../sessao.dart';
import '../widgets/livraria_widgets.dart';
import '../widgets/menu_lateral.dart';
import '../widgets/menu_perfil.dart';

class PaginaLivraria extends StatelessWidget {
  const PaginaLivraria({super.key});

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
            IconButton(
              onPressed: () {},
              icon: const Badge(
                backgroundColor: Colors.white,
                textColor: Cores.legitimo,
                label: Text('2'),
                child: Icon(Icons.shopping_cart_outlined),
              ),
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
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Pesquisar livros, e-books...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: const Icon(Icons.camera_alt_outlined),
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
        body: ListView(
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

            // Categorias
            Container(
              color: Colors.white,
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: [
                  for (var nome in livraria['categorias'])
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 8),
                      child: Chip(label: Text(nome)),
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

            const TituloLivraria(texto: 'Mais vendidos'),
            ListaHorizontalLivros(livros: livraria['maisVendidos']),

            const TituloLivraria(texto: 'E-books para você'),
            ListaHorizontalLivros(livros: livraria['ebooks']),

            const TituloLivraria(texto: 'Recomendados'),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.58,
              children: [
                for (var l in livraria['recomendados']) CardLivro(livro: l),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}