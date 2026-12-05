import 'package:flutter/material.dart';
import '../acesso.dart';
import '../carrinho_servico.dart';
import '../cores.dart';
import '../livros_servico.dart';
import '../modelos/item_carrinho.dart';
import '../modelos/livro.dart';
import '../modelos/pedido.dart';
import '../widgets/capa_livro.dart';
import 'tela_finalizar_compra.dart';

// Abre o carrinho. Quem não estiver logado vai para o login.
void abrirCarrinho(BuildContext context) {
  if (!exigirLogin(context, 'Entre na sua conta para ver o carrinho.')) return;

  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const TelaCarrinho()),
  );
}

class TelaCarrinho extends StatefulWidget {
  const TelaCarrinho({super.key});

  @override
  State<TelaCarrinho> createState() => _TelaCarrinhoState();
}

class _TelaCarrinhoState extends State<TelaCarrinho> {
  // criada uma vez só: o carrinho atualiza sozinho quando muda no Firestore
  final Stream<List<ItemCarrinho>> _itens = CarrinhoServico.ouvir();

  Future<void> _executar(Future<String?> acao) async {
    final erro = await acao;
    if (!mounted) return;
    if (erro != null) avisar(context, erro);
  }

  Widget _aviso(IconData icone, String texto, {Widget? botao}) {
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
            if (botao != null) ...[const SizedBox(height: 16), botao],
          ],
        ),
      ),
    );
  }

  // Linha do resumo (Subtotal, Frete, Total)
  Widget _linha(String rotulo, String valor,
      {bool destaque = false, Color? cor}) {
    final estilo = TextStyle(
      fontSize: destaque ? 18 : 14,
      fontWeight: destaque ? FontWeight.bold : FontWeight.normal,
      color: cor,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(rotulo, style: estilo),
          const Spacer(),
          Text(valor, style: estilo),
        ],
      ),
    );
  }

  Widget _resumo(List<ItemCarrinho> itens) {
    final subtotal = calcularSubtotal(itens);
    final frete = calcularFrete(itens);
    final falta = faltaParaFreteGratis(itens);
    final total = arredondar(subtotal + frete);

    String textoFrete;
    if (!temLivroFisico(itens)) {
      textoFrete = 'Entrega digital';
    } else if (frete == 0) {
      textoFrete = 'Grátis';
    } else {
      textoFrete = formatarPreco(frete);
    }

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _linha('Subtotal', formatarPreco(subtotal)),
            _linha('Frete', textoFrete,
                cor: frete == 0 && temLivroFisico(itens)
                    ? const Color(0xFF007600)
                    : null),
            if (falta > 0)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Falta ${formatarPreco(falta)} para o frete grátis.',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
            const Divider(height: 16),
            _linha('Total', formatarPreco(total), destaque: true),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          TelaFinalizarCompra(itens: itens, deCarrinho: true),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Cores.legitimo,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                ),
                child: const Text('Finalizar compra'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cartao(ItemCarrinho item) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CapaLivro(url: item.capa, altura: 96, largura: 66),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    item.autor,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatarPreco(item.preco),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  if (item.ehDigital)
                    Text('${item.tipo} · 1 licença por conta',
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 12))
                  else
                    Row(
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Diminuir',
                          onPressed: item.quantidade > 1
                              ? () => _executar(
                                  CarrinhoServico.alterarQuantidade(
                                      item.id, item.quantidade - 1))
                              : null,
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text('${item.quantidade}',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600)),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Aumentar',
                          onPressed: item.quantidade < maxUnidades
                              ? () => _executar(
                                  CarrinhoServico.alterarQuantidade(
                                      item.id, item.quantidade + 1))
                              : null,
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Remover',
              onPressed: () => _executar(CarrinhoServico.remover(item.id)),
              icon: const Icon(Icons.delete_outline, color: Cores.legitimo),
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
      child: StreamBuilder<List<ItemCarrinho>>(
        stream: _itens,
        builder: (context, snapshot) {
          final itens = snapshot.data ?? <ItemCarrinho>[];

          Widget corpo;
          if (snapshot.hasError) {
            corpo = _aviso(
                Icons.error_outline, traduzirErroFirestore(snapshot.error!));
          } else if (!snapshot.hasData) {
            corpo = const Center(
              child: CircularProgressIndicator(color: Cores.legitimo),
            );
          } else if (itens.isEmpty) {
            corpo = _aviso(
              Icons.shopping_cart_outlined,
              'Seu carrinho está vazio.',
              botao: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Cores.legitimo,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Ver livros'),
              ),
            );
          } else {
            corpo = ListView(
              padding: const EdgeInsets.all(12),
              children: [for (final item in itens) _cartao(item)],
            );
          }

          return Scaffold(
            backgroundColor: const Color(0xFFEAEDED),
            appBar: AppBar(
              backgroundColor: Cores.legitimo,
              foregroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              title: const Text('Meu carrinho', style: TextStyle(fontSize: 18)),
            ),
            body: corpo,
            bottomNavigationBar: itens.isEmpty ? null : _resumo(itens),
          );
        },
      ),
    );
  }
}
