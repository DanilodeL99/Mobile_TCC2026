import 'package:flutter/material.dart';
import '../cores.dart';
import '../acesso.dart';
import '../carrinho_servico.dart';
import '../dados.dart';
import '../modelos/item_carrinho.dart';
import '../modelos/livro.dart';
import '../modelos/pedido.dart';
import '../widgets/capa_livro.dart';
import 'tela_carrinho.dart';
import 'tela_finalizar_compra.dart';

class TelaCompra extends StatelessWidget {
  final Livro livro; // o livro que foi tocado
  const TelaCompra({super.key, required this.livro});

  // Ficha técnica montada com os dados do livro (só o que foi preenchido)
  List<List<String>> _ficha() {
    return [
      ['Tipo', livro.tipo],
      ['Categoria', livro.categoria],
      ['Autor', livro.autor],
      if (livro.editora.isNotEmpty) ['Editora', livro.editora],
      if (livro.paginas > 0) ['Páginas', '${livro.paginas}'],
    ];
  }

  // Linha com ícone + texto (segurança, devolução, vendedor)
  Widget _info(IconData icone, String texto) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icone, size: 20, color: Colors.grey.shade700),
          const SizedBox(width: 10),
          Expanded(child: Text(texto)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final compra = dados['livraria']['compra'];

    return Theme(
      data: temaLivraria(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Cores.legitimo,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          title: const Text('Detalhes do livro',
              style: TextStyle(fontSize: 16)),
          actions: [
            IconButton(
              onPressed: () => abrirCarrinho(context),
              icon: const Icon(Icons.shopping_cart_outlined),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ----- título, autor e nota -----
            Text('de ${livro.autor}',
                style: const TextStyle(color: Cores.legitimo)),
            const SizedBox(height: 4),
            Text(
              livro.titulo,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),

            // ----- capa -----
            const SizedBox(height: 16),
            Container(
              height: 320,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(16),
              color: const Color(0xFFF3F3F3),
              child: CapaLivro(
                url: livro.capa,
                altura: double.infinity,
                largura: double.infinity,
                ajuste: BoxFit.contain,
              ),
            ),

            // ----- preço e entrega -----
            const Divider(height: 32),
            Text(
              livro.precoTexto,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w400),
            ),
            Text(livro.parcelaTexto,
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 12),
            if (livro.tipo == 'E-book') ...[
              const Text(
                'Entrega imediata',
                style: TextStyle(
                  color: Color(0xFF007600),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text('Disponível para leitura logo após o pagamento.'),
            ] else ...[
              Text(
                'Frete ${formatarPreco(valorFrete)} · grátis acima de ${formatarPreco(freteGratisAcima)}',
                style: const TextStyle(
                  color: Color(0xFF007600),
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(compra['prazo']),
            ],
            const SizedBox(height: 12),
            const Text(
              'Em estoque',
              style: TextStyle(color: Color(0xFF007600), fontSize: 18),
            ),
            const SizedBox(height: 12),

            // ----- quantidade (só visual) -----
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F2F2),
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Text('Quantidade: 1'),
                  Spacer(),
                  Icon(Icons.arrow_drop_down),
                ],
              ),
            ),

            // ----- botões -----
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  if (!exigirLogin(
                      context, 'Entre na sua conta para continuar a compra.')) {
                    return;
                  }
                  // compra direta: só este livro, sem passar pelo carrinho
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TelaFinalizarCompra(
                        itens: [ItemCarrinho.deLivro(livro)],
                        deCarrinho: false,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Cores.legitimo,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                ),
                child: const Text('Comprar agora'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 48,
              child: OutlinedButton(
                onPressed: () async {
                  if (!exigirLogin(context,
                      'Entre na sua conta para adicionar ao carrinho.')) {
                    return;
                  }

                  final erro = await CarrinhoServico.adicionar(livro);
                  if (!context.mounted) return;

                  if (erro != null) {
                    avisar(context, erro);
                    return;
                  }
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Livro adicionado ao carrinho.'),
                      action: SnackBarAction(
                        label: 'VER CARRINHO',
                        onPressed: () => abrirCarrinho(context),
                      ),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Cores.legitimo,
                  side: const BorderSide(color: Cores.legitimo),
                  shape: const StadiumBorder(),
                ),
                child: const Text('Adicionar ao carrinho'),
              ),
            ),

            // ----- segurança / vendedor -----
            const SizedBox(height: 20),
            _info(Icons.lock_outline, 'Pagamento seguro'),
            _info(Icons.replay, compra['devolucao']),
            _info(Icons.storefront_outlined, 'Vendido por ${compra['vendedor']}'),

            // ----- descrição -----
            const Divider(height: 40),
            const Text('Sobre este livro',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              livro.descricao.isNotEmpty
                  ? livro.descricao
                  : 'Este livro ainda não tem descrição.',
              style: const TextStyle(height: 1.5),
            ),

            // ----- ficha técnica -----
            const Divider(height: 40),
            const Text('Ficha técnica',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            for (final item in _ficha())
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 120,
                      child: Text(item[0],
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    Expanded(child: Text(item[1])),
                  ],
                ),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
