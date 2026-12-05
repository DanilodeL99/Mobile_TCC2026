import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../cores.dart';
import '../acesso.dart';
import '../biblioteca_servico.dart';
import '../carrinho_servico.dart';
import '../dados.dart';
import '../modelos/item_carrinho.dart';
import '../modelos/livro.dart';
import '../modelos/pedido.dart';
import '../sessao.dart';
import '../widgets/capa_livro.dart';
import '../widgets/livraria_widgets.dart';
import 'tela_carrinho.dart';
import 'tela_conteudo_digital.dart';
import 'tela_finalizar_compra.dart';

// Tela de detalhes e compra. Livro físico e produto digital (e-book / audiolivro)
// usam a mesma tela, mas com diferenças: o digital não tem frete, estoque nem
// quantidade (é 1 licença por conta) e, depois de comprado, vira "Abrir".
// O livro físico tem seletor de quantidade (sem limite) já aqui na tela.
class TelaCompra extends StatelessWidget {
  final Livro livro; // o livro que foi tocado
  const TelaCompra({super.key, required this.livro});

  // Ficha técnica montada com os dados do livro (só o que foi preenchido)
  List<List<String>> _ficha() {
    return [
      ['Tipo', livro.tipo],
      [livro.tags.length > 1 ? 'Tags' : 'Tag', livro.tagsTexto],
      ['Autor', livro.autor],
      if (livro.ehAudiolivro && livro.narrador.isNotEmpty)
        ['Narrador', livro.narrador],
      if (livro.editora.isNotEmpty) ['Editora', livro.editora],
      if (livro.ehDigital && livro.formato.isNotEmpty)
        ['Formato', livro.formato],
      if (livro.ehDigital && livro.tamanhoMb > 0)
        ['Tamanho do arquivo', livro.tamanhoTexto],
      if (livro.ehAudiolivro && livro.duracaoMin > 0)
        ['Duração', livro.duracaoTexto],
      if (!livro.ehAudiolivro && livro.paginas > 0)
        ['Páginas', '${livro.paginas}'],
      if (livro.ehDigital) ['Idioma', livro.idioma],
      if (livro.ehDigital) ['Entrega', 'Imediata, na sua biblioteca'],
      if (livro.ehDigital) ['Licença', '1 por conta (uso pessoal)'],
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

  // Caixinha cinza (quantidade / licença)
  Widget _caixa(Widget filho) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F2F2),
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(8),
      ),
      child: filho,
    );
  }

  @override
  Widget build(BuildContext context) {
    final compra = dados['livraria']['compra'];
    final tipoMinusculo = livro.tipo.toLowerCase();

    return Theme(
      data: temaLivraria(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Cores.legitimo,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          title: Text('Detalhes do $tipoMinusculo',
              style: const TextStyle(fontSize: 16)),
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
            // ----- título, autor e etiqueta -----
            if (livro.ehDigital)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: EtiquetaTipo(tipo: livro.tipo),
                ),
              ),
            Text('de ${livro.autor}',
                style: const TextStyle(color: Cores.legitimo)),
            const SizedBox(height: 4),
            Text(
              livro.titulo,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
            if (livro.vendidos > 0) ...[
              const SizedBox(height: 4),
              Text('${livro.vendidos} vendidos',
                  style: const TextStyle(color: Colors.grey)),
            ],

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
            if (livro.ehDigital) ...[
              const Text(
                'Entrega imediata · Sem frete',
                style: TextStyle(
                  color: Color(0xFF007600),
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(livro.ehAudiolivro
                  ? 'Disponível para ouvir na sua biblioteca logo após o pagamento.'
                  : 'Disponível para leitura na sua biblioteca logo após o pagamento.'),
              const SizedBox(height: 12),
              const Text(
                'Disponível',
                style: TextStyle(color: Color(0xFF007600), fontSize: 18),
              ),
            ] else ...[
              Text(
                'Frete ${formatarPreco(valorFrete)} · grátis acima de ${formatarPreco(freteGratisAcima)}',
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
            ],
            const SizedBox(height: 12),

            // ----- digital: licença + botões | físico: quantidade + botões -----
            if (livro.ehDigital) ...[
              _caixa(const Row(
                children: [
                  Icon(Icons.verified_user_outlined, size: 20),
                  SizedBox(width: 8),
                  Expanded(child: Text('Licença: 1 por conta')),
                ],
              )),
              const SizedBox(height: 16),
              _AcoesDigital(livro: livro),
            ] else
              _CompraFisica(livro: livro),

            // ----- segurança / vendedor -----
            const SizedBox(height: 20),
            _info(Icons.lock_outline, 'Pagamento seguro'),
            if (livro.ehDigital) ...[
              _info(Icons.verified_user_outlined,
                  'Licença de uso pessoal e intransferível'),
              _info(Icons.cloud_done_outlined,
                  'Acesso pelo app, sem esperar entrega'),
            ] else
              _info(Icons.replay, compra['devolucao']),
            _info(Icons.storefront_outlined, 'Vendido por ${compra['vendedor']}'),

            // ----- descrição -----
            const Divider(height: 40),
            Text('Sobre este $tipoMinusculo',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              livro.descricao.isNotEmpty
                  ? livro.descricao
                  : 'Este item ainda não tem descrição.',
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
                      width: 130,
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

// Botão "Adicionar ao carrinho" (igual para físico e digital)
class _BotaoCarrinho extends StatelessWidget {
  final Livro livro;
  final int quantidade; // só vale para livro físico (digital é sempre 1)
  const _BotaoCarrinho({required this.livro, this.quantidade = 1});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () async {
          if (!exigirLogin(
              context, 'Entre na sua conta para adicionar ao carrinho.')) {
            return;
          }

          final erro = await CarrinhoServico.adicionar(livro, quantidade: quantidade);
          if (!context.mounted) return;

          if (erro != null) {
            avisar(context, erro);
            return;
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(livro.ehDigital
                  ? 'Item adicionado ao carrinho.'
                  : (quantidade > 1
                      ? '$quantidade unidades adicionadas ao carrinho.'
                      : 'Livro adicionado ao carrinho.')),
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
    );
  }
}

// Parte de baixo do livro FÍSICO: seletor de quantidade (sem limite) e os botões.
// A quantidade escolhida vale tanto para "Comprar agora" quanto para o carrinho.
class _CompraFisica extends StatefulWidget {
  final Livro livro;
  const _CompraFisica({required this.livro});

  @override
  State<_CompraFisica> createState() => _CompraFisicaState();
}

class _CompraFisicaState extends State<_CompraFisica> {
  final _campo = TextEditingController(text: '1');

  @override
  void dispose() {
    _campo.dispose();
    super.dispose();
  }

  // O que está digitado. Vazio ou zero conta como 1.
  int get _quantidade {
    final n = int.tryParse(_campo.text) ?? 1;
    return n < 1 ? 1 : n;
  }

  void _definir(int n) {
    final valor = n < 1 ? 1 : n;
    setState(() {
      _campo.text = '$valor';
      _campo.selection = TextSelection.collapsed(offset: _campo.text.length);
    });
  }

  // Ao sair do campo, troca "" ou "0" por 1 e fecha o teclado
  void _normalizar() {
    FocusScope.of(context).unfocus();
    _definir(_quantidade);
  }

  void _comprarAgora() {
    if (!exigirLogin(context, 'Entre na sua conta para continuar a compra.')) {
      return;
    }
    _normalizar();
    // compra direta: só este livro, na quantidade escolhida, sem passar pelo carrinho
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TelaFinalizarCompra(
          itens: [ItemCarrinho.deLivro(widget.livro, quantidade: _quantidade)],
          deCarrinho: false,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final subtotal = widget.livro.preco * _quantidade;

    return Column(
      children: [
        // ----- seletor de quantidade -----
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFF0F2F2),
            border: Border.all(color: Colors.grey.shade400),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Text('Quantidade:'),
              const Spacer(),
              IconButton(
                tooltip: 'Diminuir',
                onPressed: _quantidade > 1 ? () => _definir(_quantidade - 1) : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              SizedBox(
                width: 64,
                child: TextField(
                  controller: _campo,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(5),
                  ],
                  decoration: const InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  ),
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600),
                  onChanged: (_) => setState(() {}),
                  onEditingComplete: _normalizar,
                  onTapOutside: (_) => _normalizar(),
                ),
              ),
              IconButton(
                tooltip: 'Aumentar',
                onPressed: _quantidade < 99999 ? () => _definir(_quantidade + 1) : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            _quantidade == 1
                ? 'Subtotal: ${formatarPreco(subtotal)}'
                : 'Subtotal (${_quantidade}×): ${formatarPreco(subtotal)}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),

        // ----- botões -----
        const SizedBox(height: 16),
        SizedBox(
          height: 48,
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _comprarAgora,
            style: ElevatedButton.styleFrom(
              backgroundColor: Cores.legitimo,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
            ),
            child: const Text('Comprar agora'),
          ),
        ),
        const SizedBox(height: 10),
        _BotaoCarrinho(livro: widget.livro, quantidade: _quantidade),
      ],
    );
  }
}

// Botões do produto DIGITAL. Se a pessoa já comprou, mostra "Abrir" no lugar
// de "Comprar" (limite de 1 por conta). Fica "ouvindo" a biblioteca, então
// o botão muda sozinho logo depois da compra.
class _AcoesDigital extends StatefulWidget {
  final Livro livro;
  const _AcoesDigital({required this.livro});

  @override
  State<_AcoesDigital> createState() => _AcoesDigitalState();
}

class _AcoesDigitalState extends State<_AcoesDigital> {
  late Stream<bool> _possui;

  @override
  void initState() {
    super.initState();
    _possui = BibliotecaServico.possui(widget.livro.id);
    usuarioLogado.addListener(_trocouUsuario);
  }

  @override
  void dispose() {
    usuarioLogado.removeListener(_trocouUsuario);
    super.dispose();
  }

  // entrou ou saiu alguém: confere a biblioteca da pessoa certa
  void _trocouUsuario() {
    if (!mounted) return;
    setState(() => _possui = BibliotecaServico.possui(widget.livro.id));
  }

  @override
  Widget build(BuildContext context) {
    final livro = widget.livro;

    return StreamBuilder<bool>(
      stream: _possui,
      builder: (context, snapshot) {
        final jaTem = snapshot.data ?? false;

        if (jaTem) {
          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle, color: Color(0xFF007600)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text('Este item já está na sua biblioteca.'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 48,
                width: double.infinity,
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
                    shape: const StadiumBorder(),
                  ),
                  icon: Icon(livro.ehAudiolivro
                      ? Icons.play_arrow
                      : Icons.chrome_reader_mode_outlined),
                  label: Text(livro.ehAudiolivro ? 'Ouvir agora' : 'Ler agora'),
                ),
              ),
            ],
          );
        }

        return Column(
          children: [
            SizedBox(
              height: 48,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (!exigirLogin(context,
                      'Entre na sua conta para continuar a compra.')) {
                    return;
                  }
                  // compra direta de 1 licença, sem frete e sem endereço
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
            _BotaoCarrinho(livro: livro),
          ],
        );
      },
    );
  }
}