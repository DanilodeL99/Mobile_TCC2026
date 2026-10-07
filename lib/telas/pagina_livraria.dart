import 'package:flutter/material.dart';
import '../dados.dart';
import '../widgets/livraria_widgets.dart';
import '../widgets/menu_lateral.dart';
import '../widgets/menu_perfil.dart';

class PaginaLivraria extends StatelessWidget {
  const PaginaLivraria({super.key});

  @override
  Widget build(BuildContext context) {
    final livraria = dados['livraria'];

    // Theme claro só para esta tela (as outras são escuras)
    return Theme(
      data: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorSchemeSeed: Colors.orange,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFEAEDED),

        // Com o drawer, o botão hambúrguer aparece sozinho no AppBar
        drawer: const MenuLateral(),

        // ----- BARRA DE CIMA: menu, logo, carrinho, perfil + busca -----
        appBar: AppBar(
          backgroundColor: const Color(0xFF131A22),
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          title: Row(
            children: [
              livraria['logo'] != null
                  ? Image.asset(livraria['logo'], height: 28)
                  : const Icon(Icons.menu_book, color: Color(0xFFFF9900)),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  livraria['nome'],
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: () {},
              icon: const Badge(
                label: Text('2'),
                child: Icon(Icons.shopping_cart_outlined),
              ),
            ),
            GestureDetector(
              onTap: () => abrirMenuPerfil(context),
              child: const Padding(
                padding: EdgeInsets.only(left: 4, right: 12),
                // FOTO DE PERFIL: troque por
                // CircleAvatar(radius: 16, backgroundImage: AssetImage('assets/imagens/perfil.png'))
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: Color(0xFFFF9900),
                  child: Icon(Icons.person, color: Colors.white, size: 20),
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
              color: const Color(0xFF232F3E),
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
                color: const Color(0xFF232F3E),
                borderRadius: BorderRadius.circular(8),
              ),
              child: livraria['banner'] != null
                  ? Image.asset(livraria['banner'], fit: BoxFit.cover)
                  : const Center(
                      child: Text(
                        'BANNER PROMOCIONAL',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
            ),

            // Mais vendidos
            const TituloLivraria(texto: 'Mais vendidos'),
            ListaHorizontalLivros(livros: livraria['maisVendidos']),

            // E-books
            const TituloLivraria(texto: 'E-books para você'),
            ListaHorizontalLivros(livros: livraria['ebooks']),

            // Recomendados (grade)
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
                for (var l in livraria['recomendados'])
                  CardLivro(
                    titulo: l['titulo'],
                    autor: l['autor'],
                    preco: l['preco'],
                    nota: l['nota'],
                    caminhoCapa: l['capa'],
                  ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}