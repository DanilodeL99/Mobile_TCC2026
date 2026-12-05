import 'package:flutter/material.dart';
import '../cores.dart';
import '../livros_servico.dart';
import '../modelos/livro.dart';
import '../widgets/capa_livro.dart';
import '../widgets/livraria_widgets.dart';

// Ranking dos produtos mais comprados. Usa o contador "vendidos" de cada livro,
// que aumenta sozinho a cada compra finalizada (e diminui se o pedido for cancelado).
class TelaMaisVendidos extends StatefulWidget {
  const TelaMaisVendidos({super.key});

  @override
  State<TelaMaisVendidos> createState() => _TelaMaisVendidosState();
}

class _TelaMaisVendidosState extends State<TelaMaisVendidos> {
  // o texto do botão e o tipo que ele filtra (null = todos)
  static const List<String> _rotulos = [
    'Todos',
    'Livros',
    'E-books',
    'Audiolivros',
  ];
  static const List<String?> _tipos = [null, 'Livro', 'E-book', 'Audiolivro'];

  final Stream<List<Livro>> _livros = LivrosServico.ouvir();
  int _filtro = 0;

  Color _corPosicao(int posicao) {
    if (posicao == 1) return const Color(0xFFFFC107); // ouro
    if (posicao == 2) return const Color(0xFFB0BEC5); // prata
    if (posicao == 3) return const Color(0xFFBF8970); // bronze
    return Colors.grey.shade300;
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

  Widget _linha(int posicao, Livro livro) {
    return InkWell(
      onTap: () => abrirCompra(context, livro),
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _corPosicao(posicao),
                shape: BoxShape.circle,
              ),
              child: Text(
                '$posicao',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 12),
            CapaLivro(url: livro.capa, altura: 84, largura: 60),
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
                        fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  Text(
                    'de ${livro.autor}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(iconeDoTipo(livro.tipo),
                          size: 14, color: Colors.grey.shade700),
                      const SizedBox(width: 4),
                      Text(livro.tipo,
                          style: TextStyle(
                              color: Colors.grey.shade700, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    livro.precoTexto,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                Text(
                  '${livro.vendidos}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Cores.legitimo,
                  ),
                ),
                const Text('vendidos',
                    style: TextStyle(color: Colors.grey, fontSize: 11)),
              ],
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
          title: const Text('Mais vendidos', style: TextStyle(fontSize: 18)),
        ),
        body: Column(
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
              child: StreamBuilder<List<Livro>>(
                stream: _livros,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return _aviso(Icons.error_outline,
                        traduzirErroFirestore(snapshot.error!));
                  }
                  if (!snapshot.hasData) {
                    return const Center(
                      child:
                          CircularProgressIndicator(color: Cores.legitimo),
                    );
                  }

                  final tipo = _tipos[_filtro];
                  final ranking = snapshot.data!
                      .where((l) =>
                          l.vendidos > 0 && (tipo == null || l.tipo == tipo))
                      .toList();

                  // mais vendido primeiro; no empate, ordem alfabética
                  ranking.sort((a, b) {
                    final porVendas = b.vendidos.compareTo(a.vendidos);
                    if (porVendas != 0) return porVendas;
                    return semAcento(a.titulo).compareTo(semAcento(b.titulo));
                  });

                  if (ranking.isEmpty) {
                    return _aviso(
                      Icons.local_fire_department_outlined,
                      'Ainda não há vendas nesta categoria.\n'
                      'Os mais vendidos aparecem aqui assim que as primeiras compras acontecerem.',
                    );
                  }

                  final top = ranking.take(50).toList();
                  return ListView.separated(
                    itemCount: top.length,
                    separatorBuilder: (context, indice) =>
                        const Divider(height: 1),
                    itemBuilder: (context, i) => _linha(i + 1, top[i]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}