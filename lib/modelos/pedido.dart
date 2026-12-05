import 'package:cloud_firestore/cloud_firestore.dart';
import 'item_carrinho.dart';
import 'livro.dart';

// ---------- regras de valores ----------
const double freteGratisAcima = 99.0; // compras de livros físicos a partir daqui
const double valorFrete = 14.90;
const int maxUnidades = 100000; // por livro no carrinho
const int maxParcelas = 10;

const List<String> statusPedido = [
  'Pago',
  'Em separação',
  'Enviado',
  'Entregue',
  'Cancelado',
];

// evita sobras do tipo 29.900000000000002
double arredondar(double valor) => (valor * 100).round() / 100;

double calcularSubtotal(List<ItemCarrinho> itens) {
  var soma = 0.0;
  for (final i in itens) {
    soma += i.subtotal;
  }
  return arredondar(soma);
}

// E-book não paga frete. Livro físico paga, a não ser que passe de R$ 99,00.
double calcularFrete(List<ItemCarrinho> itens) {
  var fisicos = 0.0;
  var temFisico = false;
  for (final i in itens) {
    if (!i.ehDigital) {
      temFisico = true;
      fisicos += i.subtotal;
    }
  }
  if (!temFisico) return 0;
  return fisicos >= freteGratisAcima ? 0 : valorFrete;
}

bool temLivroFisico(List<ItemCarrinho> itens) => itens.any((i) => !i.ehDigital);

// Quanto falta para o frete ficar grátis (0 se já é grátis ou não há livro físico)
double faltaParaFreteGratis(List<ItemCarrinho> itens) {
  if (!temLivroFisico(itens) || calcularFrete(itens) == 0) return 0;
  var fisicos = 0.0;
  for (final i in itens) {
    if (!i.ehDigital) fisicos += i.subtotal;
  }
  return arredondar(freteGratisAcima - fisicos);
}

class Pedido {
  final String id;
  final String usuarioId;
  final String usuarioNome;
  final String usuarioEmail;
  final List<ItemCarrinho> itens;
  final double subtotal;
  final double frete;
  final double total;
  final String metodo; // 'Cartão de crédito' ou 'Pix'
  final String bandeira; // só cartão
  final String finalCartao; // só os 4 últimos dígitos (nunca o número todo)
  final int parcelas;
  final Map<String, String> endereco; // vazio se for só e-book
  final String status;
  final DateTime? criadoEm;

  const Pedido({
    required this.id,
    required this.usuarioId,
    required this.usuarioNome,
    required this.usuarioEmail,
    required this.itens,
    required this.subtotal,
    required this.frete,
    required this.total,
    required this.metodo,
    this.bandeira = '',
    this.finalCartao = '',
    this.parcelas = 1,
    this.endereco = const {},
    this.status = 'Pago',
    this.criadoEm,
  });

    // true se o pedido só tem itens digitais (sem endereço, sem frete, sem envio)
  bool get soDigital => itens.isNotEmpty && itens.every((i) => i.ehDigital);

  // Situações que o administrador pode escolher para este pedido.
  // Pedido digital não tem "separação" nem "envio".
  List<String> get statusDisponiveis =>
      soDigital ? const ['Entregue', 'Cancelado'] : statusPedido;

  // Número curto para mostrar ao cliente
  String get numero {
    final base = id.length >= 6 ? id.substring(0, 6) : id;
    return base.toUpperCase();
  }

  String get totalTexto => formatarPreco(total);

  String get dataTexto {
    final d = criadoEm;
    if (d == null) return 'agora';
    String dois(int n) => n.toString().padLeft(2, '0');
    return '${dois(d.day)}/${dois(d.month)}/${d.year} ${dois(d.hour)}:${dois(d.minute)}';
  }

  String get pagamentoTexto {
    if (metodo == 'Pix') return 'Pix';
    final parte = parcelas > 1 ? ' em ${parcelas}x' : ' à vista';
    return '$bandeira final $finalCartao$parte';
  }

  String get enderecoTexto {
    if (endereco.isEmpty) return 'Entrega digital (liberado na biblioteca)';
    final comp = (endereco['complemento'] ?? '').isNotEmpty
        ? ' (${endereco['complemento']})'
        : '';
    return '${endereco['rua']}, ${endereco['numero']}$comp - ${endereco['bairro']}, '
        '${endereco['cidade']}/${endereco['uf']} - CEP ${endereco['cep']}';
  }

  factory Pedido.doFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final lista = (d['itens'] as List?) ?? [];
    final data = d['criadoEm'];
    final end = d['endereco'];

    return Pedido(
      id: doc.id,
      usuarioId: (d['usuarioId'] ?? '').toString(),
      usuarioNome: (d['usuarioNome'] ?? '').toString(),
      usuarioEmail: (d['usuarioEmail'] ?? '').toString(),
      itens: [
        for (final item in lista)
          if (item is Map)
            ItemCarrinho.deMapa(
              (item['livroId'] ?? '').toString(),
              Map<String, dynamic>.from(item),
            ),
      ],
      subtotal: (d['subtotal'] as num?)?.toDouble() ?? 0,
      frete: (d['frete'] as num?)?.toDouble() ?? 0,
      total: (d['total'] as num?)?.toDouble() ?? 0,
      metodo: (d['metodo'] ?? '').toString(),
      bandeira: (d['bandeira'] ?? '').toString(),
      finalCartao: (d['finalCartao'] ?? '').toString(),
      parcelas: (d['parcelas'] as num?)?.toInt() ?? 1,
      endereco: end is Map
          ? end.map((k, v) => MapEntry(k.toString(), v.toString()))
          : <String, String>{},
      status: (d['status'] ?? 'Pago').toString(),
      criadoEm: data is Timestamp ? data.toDate() : null,
    );
  }

  Map<String, dynamic> paraMapa() {
    return {
      'usuarioId': usuarioId,
      'usuarioNome': usuarioNome,
      'usuarioEmail': usuarioEmail,
      'itens': itens.map((i) => i.paraMapa()).toList(),
      'subtotal': subtotal,
      'frete': frete,
      'total': total,
      'metodo': metodo,
      'bandeira': bandeira,
      'finalCartao': finalCartao,
      'parcelas': parcelas,
      'endereco': endereco,
      'status': status,
      'criadoEm': FieldValue.serverTimestamp(),
    };
  }
}
