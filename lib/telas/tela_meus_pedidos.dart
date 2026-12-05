import 'package:flutter/material.dart';
import '../acesso.dart';
import '../cores.dart';
import '../livros_servico.dart';
import '../modelos/livro.dart';
import '../modelos/pedido.dart';
import '../pedidos_servico.dart';
import '../sessao.dart';
import '../widgets/capa_livro.dart';

// Lista de pedidos.
// todos = false: os pedidos de quem está logado.
// todos = true: todos os pedidos da loja (só administrador, que também muda a situação).
class TelaMeusPedidos extends StatefulWidget {
  final bool todos;
  const TelaMeusPedidos({super.key, this.todos = false});

  @override
  State<TelaMeusPedidos> createState() => _TelaMeusPedidosState();
}

class _TelaMeusPedidosState extends State<TelaMeusPedidos> {
  Stream<List<Pedido>>? _pedidos;

  @override
  void initState() {
    super.initState();
    final usuario = usuarioLogado.value;

    if (usuario != null) {
      if (widget.todos) {
        if (usuario.ehAdmin) _pedidos = PedidosServico.ouvirTodos();
      } else {
        _pedidos = PedidosServico.ouvirDoUsuario(usuario.id);
      }
    }
  }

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

  Color _corStatus(String status) {
    switch (status) {
      case 'Cancelado':
        return Colors.red.shade700;
      case 'Entregue':
        return const Color(0xFF007600);
      default:
        return Colors.orange.shade800;
    }
  }

  Future<void> _mudarStatus(Pedido pedido, String novo) async {
    final erro = await PedidosServico.alterarStatus(pedido.id, novo);
    if (!mounted) return;
    avisar(context, erro ?? 'Pedido #${pedido.numero}: $novo.');
  }

  Widget _cartaoPedido(Pedido pedido) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        title: Text('Pedido #${pedido.numero} · ${pedido.totalTexto}',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Row(
          children: [
            Text(pedido.status,
                style: TextStyle(
                    color: _corStatus(pedido.status),
                    fontWeight: FontWeight.w600)),
            Text('  ·  ${pedido.dataTexto}',
                style: const TextStyle(fontSize: 12)),
          ],
        ),
        children: [
          if (widget.todos) ...[
            Text('Cliente: ${pedido.usuarioNome} (${pedido.usuarioEmail})'),
            const SizedBox(height: 8),
          ],
          for (final item in pedido.itens)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  CapaLivro(url: item.capa, altura: 54, largura: 38),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('${item.quantidade}× ${item.titulo}',
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                  ),
                  const SizedBox(width: 8),
                  Text(formatarPreco(item.subtotal)),
                ],
              ),
            ),
          const Divider(),
          Text('Subtotal: ${formatarPreco(pedido.subtotal)}'),
          Text('Frete: ${pedido.frete == 0 ? 'Grátis' : formatarPreco(pedido.frete)}'),
          Text('Pagamento: ${pedido.pagamentoTexto}'),
          const SizedBox(height: 4),
          Text('Entrega: ${pedido.enderecoTexto}'),

          // só o administrador muda a situação do pedido
          if (widget.todos) ...[
            const SizedBox(height: 12),
            const Text('Situação do pedido:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final s in pedido.statusDisponiveis)
                  ChoiceChip(
                    label: Text(s),
                    selected: pedido.status == s,
                    onSelected: (_) => _mudarStatus(pedido, s),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pedidos = _pedidos;

    Widget corpo;
    if (pedidos == null) {
      corpo = _aviso(
        Icons.lock_outline,
        widget.todos
            ? 'Apenas administradores podem ver os pedidos da loja.'
            : 'Entre na sua conta para ver seus pedidos.',
      );
    } else {
      corpo = StreamBuilder<List<Pedido>>(
        stream: pedidos,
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

          final lista = snapshot.data!;
          if (lista.isEmpty) {
            return _aviso(
              Icons.receipt_long_outlined,
              widget.todos
                  ? 'Nenhum pedido foi feito ainda.'
                  : 'Você ainda não fez nenhum pedido.',
            );
          }

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [for (final p in lista) _cartaoPedido(p)],
          );
        },
      );
    }

    return Theme(
      data: temaLivraria(),
      child: Scaffold(
        backgroundColor: const Color(0xFFEAEDED),
        appBar: AppBar(
          backgroundColor: Cores.legitimo,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          title: Text(widget.todos ? 'Pedidos da loja' : 'Meus pedidos',
              style: const TextStyle(fontSize: 18)),
        ),
        body: corpo,
      ),
    );
  }
}
