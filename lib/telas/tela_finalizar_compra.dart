import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../acesso.dart';
import '../biblioteca_servico.dart';
import '../carrinho_servico.dart';
import '../cores.dart';
import '../modelos/item_carrinho.dart';
import '../modelos/livro.dart';
import '../modelos/pedido.dart';
import '../pedidos_servico.dart';
import '../sessao.dart';
import '../validadores_pagamento.dart';
import '../widgets/formatadores.dart';
import '../widgets/qr_simulado.dart';
import 'tela_biblioteca.dart';
import 'tela_meus_pedidos.dart';

// Tela de finalizar a compra. O pagamento é SIMULADO: nada é cobrado e
// os dados do cartão não são guardados (só a bandeira e os 4 últimos dígitos).
class TelaFinalizarCompra extends StatefulWidget {
  final List<ItemCarrinho> itens;
  final bool deCarrinho; // true = depois de pagar, esvazia o carrinho

  const TelaFinalizarCompra({
    super.key,
    required this.itens,
    required this.deCarrinho,
  });

  @override
  State<TelaFinalizarCompra> createState() => _TelaFinalizarCompraState();
}

class _TelaFinalizarCompraState extends State<TelaFinalizarCompra> {
  final _form = GlobalKey<FormState>();

  // endereço
  final _cep = TextEditingController();
  final _rua = TextEditingController();
  final _numeroCasa = TextEditingController();
  final _complemento = TextEditingController();
  final _bairro = TextEditingController();
  final _cidade = TextEditingController();
  final _uf = TextEditingController();

  // cartão
  final _numeroCartao = TextEditingController();
  final _nomeCartao = TextEditingController();
  final _validade = TextEditingController();
  final _cvv = TextEditingController();

  String _metodo = 'cartao'; // 'cartao' ou 'pix'
  int _parcelas = 1;
  bool _processando = false;

  // o id do pedido é criado já na abertura da tela: se der erro e a pessoa
  // tentar de novo, o mesmo pedido é regravado (nunca duplica)
  final String _pedidoId = PedidosServico.novoId();

  late final double _subtotal = calcularSubtotal(widget.itens);
  late final double _frete = calcularFrete(widget.itens);
  late final double _total = arredondar(_subtotal + _frete);
  late final bool _precisaEndereco = temLivroFisico(widget.itens);

  // produtos digitais (e-book / audiolivro): sem frete, sem endereço, 1 por conta
  late final bool _temDigital = widget.itens.any((i) => i.ehDigital);
  late final bool _soDigital =
      widget.itens.isNotEmpty && widget.itens.every((i) => i.ehDigital);
  bool _aceitouTermos = false;
  bool _erroTermos = false;

  @override
  void dispose() {
    _cep.dispose();
    _rua.dispose();
    _numeroCasa.dispose();
    _complemento.dispose();
    _bairro.dispose();
    _cidade.dispose();
    _uf.dispose();
    _numeroCartao.dispose();
    _nomeCartao.dispose();
    _validade.dispose();
    _cvv.dispose();
    super.dispose();
  }

  // ---------- FINALIZAR ----------
  Future<void> _finalizar() async {
    if (!_form.currentState!.validate()) {
      avisar(context, 'Confira os campos destacados.');
      return;
    }

    final usuario = usuarioLogado.value;
    if (usuario == null) {
      avisar(context, 'Sua sessão terminou. Entre na conta novamente.');
      return;
    }

    // produto digital: precisa aceitar a licença e só pode ser comprado 1 vez por conta
    if (_temDigital && !_aceitouTermos) {
      setState(() => _erroTermos = true);
      avisar(context, 'Aceite os termos da licença digital para continuar.');
      return;
    }

    for (final item in widget.itens) {
      if (!item.ehDigital) continue;

      if (item.quantidade > 1) {
        avisar(context, '"${item.titulo}" é digital: o limite é 1 por conta.');
        return;
      }
      if (await BibliotecaServico.jaPossui(item.id)) {
        if (!mounted) return;
        avisar(context,
            'Você já possui "${item.titulo}". Cada item digital só pode ser comprado uma vez por conta.');
        return;
      }
    }
    if (!mounted) return;

    FocusScope.of(context).unfocus();
    setState(() => _processando = true);

    // "processando o pagamento..." (só para parecer real)
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final cartao = _metodo == 'cartao';
    final numero = _numeroCartao.text.replaceAll(' ', '');

    final pedido = Pedido(
      id: _pedidoId,
      usuarioId: usuario.id,
      usuarioNome: usuario.nome,
      usuarioEmail: usuario.email,
      itens: widget.itens,
      subtotal: _subtotal,
      frete: _frete,
      total: _total,
      metodo: cartao ? 'Cartão de crédito' : 'Pix',
      bandeira: cartao ? bandeiraDoCartao(numero) : '',
      finalCartao: cartao ? numero.substring(numero.length - 4) : '',
      parcelas: cartao ? _parcelas : 1,
      endereco: _precisaEndereco
          ? {
              'cep': _cep.text.trim(),
              'rua': _rua.text.trim(),
              'numero': _numeroCasa.text.trim(),
              'complemento': _complemento.text.trim(),
              'bairro': _bairro.text.trim(),
              'cidade': _cidade.text.trim(),
              'uf': _uf.text.trim().toUpperCase(),
            }
          : <String, String>{},
      // pedido só com itens digitais já nasce "Entregue" (liberado na biblioteca)
      status: _soDigital ? 'Entregue' : 'Pago',
      criadoEm: DateTime.now(), // só para exibir; o servidor grava a hora oficial
    );

    // grava o pedido, o contador de vendas e a biblioteca de uma vez só
    final erro = await PedidosServico.finalizar(pedido);
    if (!mounted) return;

    if (erro != null) {
      setState(() => _processando = false);
      avisar(context, erro);
      return;
    }

    if (widget.deCarrinho) {
      await CarrinhoServico.limpar();
      if (!mounted) return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => TelaPedidoConfirmado(pedido: pedido)),
    );
  }

  // ---------- PEÇAS DA TELA ----------
  InputDecoration _decoracao(String rotulo, {String? dica}) {
    return InputDecoration(
      labelText: rotulo,
      hintText: dica,
      border: const OutlineInputBorder(),
    );
  }

  Widget _secao(String titulo) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(titulo,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }

  Widget _linha(String rotulo, String valor, {bool destaque = false, Color? cor}) {
    final estilo = TextStyle(
      fontSize: destaque ? 18 : 14,
      fontWeight: destaque ? FontWeight.bold : FontWeight.normal,
      color: cor,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(children: [Text(rotulo, style: estilo), const Spacer(), Text(valor, style: estilo)]),
    );
  }

  Widget _resumo() {
    String textoFrete;
    if (!_precisaEndereco) {
      textoFrete = 'Sem frete (entrega digital)';
    } else if (_frete == 0) {
      textoFrete = 'Grátis';
    } else {
      textoFrete = formatarPreco(_frete);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          for (final item in widget.itens)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                        item.ehDigital
                            ? '${item.tipo} · ${item.titulo}'
                            : '${item.quantidade}× ${item.titulo}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                  ),
                  const SizedBox(width: 8),
                  Text(formatarPreco(item.subtotal)),
                ],
              ),
            ),
          const Divider(height: 16),
          _linha('Subtotal', formatarPreco(_subtotal)),
          _linha('Frete', textoFrete),
          const Divider(height: 16),
          _linha('Total', formatarPreco(_total), destaque: true),
        ],
      ),
    );
  }

  Widget _vantagemDigital(IconData icone, String texto) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 18, color: const Color(0xFF007600)),
          const SizedBox(width: 8),
          Expanded(child: Text(texto, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }

  // Entrega do produto digital: no lugar do endereço
  Widget _blocoEntregaDigital() {
    final email = usuarioLogado.value?.email ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _secao('Entrega digital'),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F5E9),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              _vantagemDigital(Icons.bolt,
                  'Liberação imediata na sua biblioteca, assim que o pagamento for aprovado.'),
              _vantagemDigital(Icons.local_shipping_outlined,
                  'Sem frete e sem endereço de entrega.'),
              _vantagemDigital(Icons.receipt_long_outlined,
                  'O comprovante fica em "Meus pedidos" (conta $email).'),
              _vantagemDigital(Icons.verified_user_outlined,
                  'Limite de 1 licença por conta: cada item digital só pode ser comprado uma vez.'),
            ],
          ),
        ),
      ],
    );
  }

  // Termos da licença (só aparece se tem item digital)
  Widget _blocoTermos() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CheckboxListTile(
          value: _aceitouTermos,
          onChanged: (valor) => setState(() {
            _aceitouTermos = valor ?? false;
            if (_aceitouTermos) _erroTermos = false;
          }),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          activeColor: Cores.legitimo,
          title: const Text(
            'Li e aceito: a licença é de uso pessoal e intransferível. '
            'Não posso copiar, revender nem compartilhar o arquivo.',
            style: TextStyle(fontSize: 13),
          ),
        ),
        if (_erroTermos)
          const Text('Aceite os termos para continuar.',
              style: TextStyle(color: Colors.red, fontSize: 12)),
      ],
    );
  }

  Widget _blocoEndereco() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _secao('Endereço de entrega'),
        TextFormField(
          controller: _cep,
          decoration: _decoracao('CEP', dica: '00000-000'),
          keyboardType: TextInputType.number,
          inputFormatters: const [MascaraDigitos('#####-###')],
          validator: validarCep,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _rua,
          decoration: _decoracao('Rua / Avenida'),
          textCapitalization: TextCapitalization.words,
          validator: (v) => validarObrigatorio(v, 'Informe a rua.'),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: TextFormField(
                controller: _numeroCasa,
                decoration: _decoracao('Número'),
                validator: (v) => validarObrigatorio(v, 'Informe o número.'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: TextFormField(
                controller: _complemento,
                decoration: _decoracao('Complemento (opcional)'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _bairro,
          decoration: _decoracao('Bairro'),
          textCapitalization: TextCapitalization.words,
          validator: (v) => validarObrigatorio(v, 'Informe o bairro.'),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: TextFormField(
                controller: _cidade,
                decoration: _decoracao('Cidade'),
                textCapitalization: TextCapitalization.words,
                validator: (v) => validarObrigatorio(v, 'Informe a cidade.'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: TextFormField(
                controller: _uf,
                decoration: _decoracao('UF', dica: 'SP'),
                textCapitalization: TextCapitalization.characters,
                maxLength: 2,
                validator: validarUf,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _blocoCartao() {
    return Column(
      children: [
        TextFormField(
          controller: _numeroCartao,
          decoration: _decoracao('Número do cartão', dica: '0000 0000 0000 0000'),
          keyboardType: TextInputType.number,
          inputFormatters: const [MascaraDigitos('#### #### #### ####')],
          validator: validarNumeroCartao,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _nomeCartao,
          decoration: _decoracao('Nome impresso no cartão'),
          textCapitalization: TextCapitalization.characters,
          validator: validarNomeCartao,
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: _validade,
                decoration: _decoracao('Validade', dica: 'MM/AA'),
                keyboardType: TextInputType.number,
                inputFormatters: const [MascaraDigitos('##/##')],
                validator: validarValidade,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _cvv,
                decoration: _decoracao('CVV', dica: '123'),
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 4,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: validarCvv,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        InputDecorator(
          decoration: _decoracao('Parcelamento'),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: _parcelas,
              isExpanded: true,
              items: [
                for (var n = 1; n <= maxParcelas; n++)
                  DropdownMenuItem<int>(
                    value: n,
                    child: Text(n == 1
                        ? 'À vista · ${formatarPreco(_total)}'
                        : '${n}x de ${formatarPreco(_total / n)} sem juros'),
                  ),
              ],
              onChanged: (valor) => setState(() => _parcelas = valor ?? 1),
            ),
          ),
        ),
      ],
    );
  }

  Widget _blocoPix() {
    final codigo = 'PIX-SIMULADO-${_pedidoId.toUpperCase()}-${_total.toStringAsFixed(2)}';

    return Column(
      children: [
        QrSimulado(texto: codigo),
        const SizedBox(height: 8),
        const Text('QR Code de demonstração',
            style: TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F7F7),
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(codigo, style: const TextStyle(fontSize: 12)),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: codigo));
            if (!mounted) return;
            avisar(context, 'Código copiado.');
          },
          style: OutlinedButton.styleFrom(foregroundColor: Cores.legitimo),
          icon: const Icon(Icons.copy),
          label: const Text('Copiar código Pix'),
        ),
        const SizedBox(height: 4),
        const Text(
          'Na simulação, toque no botão abaixo para dizer que já pagou.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey, fontSize: 12),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartao = _metodo == 'cartao';

    return Theme(
      data: temaLivraria(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Cores.legitimo,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          title: Text(_soDigital ? 'Comprar item digital' : 'Finalizar compra',
              style: const TextStyle(fontSize: 18)),
        ),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // aviso de que é simulação
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4D6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Compra de demonstração: nenhum valor é cobrado e os dados do '
                        'cartão não são guardados. Para testar, use o cartão '
                        '4111 1111 1111 1111, qualquer CVV e uma validade futura.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),

              _secao('Resumo do pedido'),
              _resumo(),

              if (_precisaEndereco) _blocoEndereco(),
              if (_temDigital) _blocoEntregaDigital(),

              _secao('Pagamento'),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment<String>(
                      value: 'cartao',
                      icon: Icon(Icons.credit_card),
                      label: Text('Cartão'),
                    ),
                    ButtonSegment<String>(
                      value: 'pix',
                      icon: Icon(Icons.qr_code_2),
                      label: Text('Pix'),
                    ),
                  ],
                  selected: {_metodo},
                  onSelectionChanged: (escolha) =>
                      setState(() => _metodo = escolha.first),
                ),
              ),
              const SizedBox(height: 16),
              if (cartao) _blocoCartao() else _blocoPix(),

              if (_temDigital) ...[
                const SizedBox(height: 12),
                _blocoTermos(),
              ],

              const SizedBox(height: 20),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _processando ? null : _finalizar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Cores.legitimo,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                  ),
                  child: _processando
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.5, color: Colors.white),
                            ),
                            SizedBox(width: 12),
                            Text('Processando pagamento...'),
                          ],
                        )
                      : Text(cartao
                          ? (_soDigital
                              ? 'Pagar ${formatarPreco(_total)} e liberar acesso'
                              : 'Pagar ${formatarPreco(_total)}')
                          : 'Já fiz o Pix (simular)'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// Tela mostrada depois que o pedido é salvo
class TelaPedidoConfirmado extends StatelessWidget {
  final Pedido pedido;
  const TelaPedidoConfirmado({super.key, required this.pedido});

  @override
  Widget build(BuildContext context) {
    final soDigital = pedido.soDigital;
    final temDigital = pedido.itens.any((i) => i.ehDigital);

    return Theme(
      data: temaLivraria(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Cores.legitimo,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          automaticallyImplyLeading: false,
          title: const Text('Pedido confirmado', style: TextStyle(fontSize: 18)),
        ),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 16),
            const Icon(Icons.check_circle, size: 88, color: Color(0xFF007600)),
            const SizedBox(height: 16),
            const Text(
              'Pagamento aprovado!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Pedido #${pedido.numero}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F7F7),
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total: ${pedido.totalTexto}',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text('Pagamento: ${pedido.pagamentoTexto}'),
                  const SizedBox(height: 6),
                  Text('Entrega: ${pedido.enderecoTexto}'),
                ],
              ),
            ),
            if (temDigital) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.collections_bookmark_outlined,
                        color: Color(0xFF007600)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(soDigital
                          ? 'Seu item já está liberado na biblioteca.'
                          : 'Os itens digitais deste pedido já estão liberados na biblioteca.'),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            const Text(
              'Compra simulada: nenhum valor foi cobrado.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  final navegador = Navigator.of(context);
                  navegador.popUntil((rota) => rota.isFirst);
                  navegador.push(MaterialPageRoute(
                      builder: (_) => soDigital
                          ? const TelaBiblioteca()
                          : const TelaMeusPedidos()));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Cores.legitimo,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                    soDigital ? 'Ir para minha biblioteca' : 'Ver meus pedidos'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 48,
              child: OutlinedButton(
                onPressed: () =>
                    Navigator.of(context).popUntil((rota) => rota.isFirst),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Cores.legitimo,
                  side: const BorderSide(color: Cores.legitimo),
                  shape: const StadiumBorder(),
                ),
                child: const Text('Voltar à livraria'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}