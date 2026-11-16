import 'package:flutter/material.dart';
import '../cores.dart';
import '../dados.dart';
import '../sessao.dart';
import 'tela_login.dart';

class TelaCompra extends StatelessWidget {
  final dynamic livro; // o livro que foi tocado
  const TelaCompra({super.key, required this.livro});

  // Só deixa comprar quem estiver logado
  bool _estaLogado(BuildContext context) {
    if (usuarioLogado.value != null) return true;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Entre na sua conta para continuar a compra.')),
    );
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TelaLogin()),
    );
    return false;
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
              onPressed: () {},
              icon: const Icon(Icons.shopping_cart_outlined),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ----- título, autor e nota -----
            Text('de ${livro['autor']}',
                style: const TextStyle(color: Cores.legitimo)),
            const SizedBox(height: 4),
            Text(
              livro['titulo'],
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(livro['nota'],
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 6),
                for (var i = 0; i < 5; i++)
                  const Icon(Icons.star, size: 18, color: Cores.estrela),
                const SizedBox(width: 6),
                Text('(${compra['avaliacoes']})',
                    style: const TextStyle(color: Cores.legitimo)),
              ],
            ),

            // ----- capa -----
            const SizedBox(height: 16),
            Container(
              height: 320,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(16),
              color: const Color(0xFFF3F3F3),
              child: livro['capa'] != null
                  ? Image.asset(livro['capa'], fit: BoxFit.contain)
                  : const Icon(Icons.menu_book, size: 96, color: Colors.grey),
            ),

            // ----- preço e entrega -----
            const Divider(height: 32),
            Text(
              livro['preco'],
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w400),
            ),
            Text(compra['parcelas'],
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 12),
            Text(
              compra['frete'],
              style: const TextStyle(
                color: Color(0xFF007600),
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(compra['prazo']),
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
                  if (!_estaLogado(context)) return;
                  // aqui entra a compra no futuro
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
                onPressed: () {
                  if (!_estaLogado(context)) return;
                  // aqui entra a compra no futuro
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
            // se o livro tiver "descricao" no JSON usa ela, senão usa a padrão
            Text(
              livro['descricao'] ?? compra['descricao'],
              style: const TextStyle(height: 1.5),
            ),

            // ----- ficha técnica -----
            const Divider(height: 40),
            const Text('Ficha técnica',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            for (var item in compra['ficha'])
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
                      child: Text(item['campo'],
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    Expanded(child: Text(item['valor'])),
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