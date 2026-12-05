import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../cores.dart';
import '../modelos/livro.dart';

// Dashboard do administrador: mostra números e listas de toda a livraria.
// Lê direto as coleções "livros", "usuarios" e "pedidos" e atualiza sozinho.
// Só abra esta tela a partir do painel do administrador.

// Pega o primeiro campo que existir no mapa (assim aceita nomes diferentes)
dynamic _pegar(Map<String, dynamic> mapa, List<String> chaves) {
  for (final chave in chaves) {
    if (mapa[chave] != null) return mapa[chave];
  }
  return null;
}

double _numero(dynamic valor) {
  if (valor is num) return valor.toDouble();
  if (valor == null) return 0;
  return double.tryParse(valor.toString().replaceAll(',', '.')) ?? 0;
}

DateTime? _data(dynamic valor) {
  if (valor is Timestamp) return valor.toDate();
  return null;
}

String _doisDigitos(int n) => n.toString().padLeft(2, '0');

String _formatarData(DateTime? data) {
  if (data == null) return '--';
  return '${_doisDigitos(data.day)}/${_doisDigitos(data.month)}/${data.year} '
      '${_doisDigitos(data.hour)}:${_doisDigitos(data.minute)}';
}

bool _cancelado(Map<String, dynamic> pedido) {
  final status = (pedido['status'] ?? '').toString();
  return semAcento(status).contains('cancel');
}

class TelaDashboardAdmin extends StatefulWidget {
  const TelaDashboardAdmin({super.key});

  @override
  State<TelaDashboardAdmin> createState() => _TelaDashboardAdminState();
}

class _TelaDashboardAdminState extends State<TelaDashboardAdmin> {
  final List<StreamSubscription> _assinaturas = [];

  List<Map<String, dynamic>> _livros = [];
  List<Map<String, dynamic>> _usuarios = [];
  List<Map<String, dynamic>> _pedidos = [];

  bool _livrosOk = false;
  bool _usuariosOk = false;
  bool _pedidosOk = false;
  String? _erro;

  // 0 = tudo, 7 = últimos 7 dias, 30 = últimos 30 dias
  int _periodo = 0;

  @override
  void initState() {
    super.initState();
    _ouvir('livros', (lista) {
      _livros = lista;
      _livrosOk = true;
    });
    _ouvir('usuarios', (lista) {
      _usuarios = lista;
      _usuariosOk = true;
    });
    _ouvir('pedidos', (lista) {
      _pedidos = lista;
      _pedidosOk = true;
    });
  }

  // Fica "ouvindo" uma coleção: toda mudança no banco refaz o dashboard
  void _ouvir(String colecao, void Function(List<Map<String, dynamic>>) guardar) {
    final assinatura =
        FirebaseFirestore.instance.collection(colecao).snapshots().listen(
      (consulta) {
        if (!mounted) return;
        final lista = consulta.docs.map((doc) {
          final mapa = Map<String, dynamic>.from(doc.data());
          mapa['_id'] = doc.id;
          return mapa;
        }).toList();
        setState(() {
          guardar(lista);
          _erro = null;
        });
      },
      onError: (erro) {
        debugPrint('Erro no dashboard ($colecao): $erro');
        if (!mounted) return;
        setState(() {
          if (erro is FirebaseException && erro.code == 'permission-denied') {
            _erro = 'Sem permissão para ler "$colecao". '
                'Confira se sua conta é administradora e se as regras do Firestore foram publicadas.';
          } else {
            _erro = 'Não foi possível carregar "$colecao". Tente de novo.';
          }
        });
      },
    );
    _assinaturas.add(assinatura);
  }

  @override
  void dispose() {
    for (final a in _assinaturas) {
      a.cancel();
    }
    super.dispose();
  }

  // Pedidos dentro do período escolhido
  List<Map<String, dynamic>> get _pedidosDoPeriodo {
    if (_periodo == 0) return _pedidos;
    final limite = DateTime.now().subtract(Duration(days: _periodo));
    return _pedidos.where((p) {
      final data = _data(p['criadoEm']);
      return data != null && data.isAfter(limite);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final carregando = !(_livrosOk && _usuariosOk && _pedidosOk);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: Cores.legitimo,
        foregroundColor: Colors.white,
      ),
      body: _erro != null && carregando
          ? _MensagemErro(texto: _erro!)
          : carregando
              ? const Center(child: CircularProgressIndicator())
              : _conteudo(),
    );
  }

  Widget _conteudo() {
    final pedidos = _pedidosDoPeriodo;
    final validos = pedidos.where((p) => !_cancelado(p)).toList();

    // ---------- números gerais ----------
    double receita = 0;
    for (final p in validos) {
      receita += _numero(p['total']);
    }
    final ticketMedio = validos.isEmpty ? 0.0 : receita / validos.length;

    int unidadesVendidas = 0;
    final vendasPorLivro = <String, int>{};
    final vendasPorTipo = <String, int>{}; // Livro, E-book, Audiolivro
    for (final p in validos) {
      final itens = _pegar(p, ['itens', 'items']);
      if (itens is! List) continue;
      for (final item in itens) {
        if (item is! Map) continue;
        final mapa = Map<String, dynamic>.from(item);
        final titulo =
            (_pegar(mapa, ['titulo', 'livroTitulo', 'nome']) ?? 'Sem título')
                .toString();
        final qtd = _numero(_pegar(mapa, ['quantidade', 'qtd', 'unidades']) ?? 1)
            .toInt();
        final tipoItem = (mapa['tipo'] ?? 'Livro').toString();
        vendasPorTipo[tipoItem] = (vendasPorTipo[tipoItem] ?? 0) + qtd;
        unidadesVendidas += qtd;
        vendasPorLivro[titulo] = (vendasPorLivro[titulo] ?? 0) + qtd;
      }
    }

    final maisVendidos = vendasPorLivro.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // ---------- pedidos por status ----------
    final porStatus = <String, int>{};
    for (final p in pedidos) {
      final status = (p['status'] ?? 'Sem status').toString();
      porStatus[status] = (porStatus[status] ?? 0) + 1;
    }

    // ---------- livros por categoria ----------
    final porCategoria = <String, int>{};
    int ebooks = 0;
    for (final l in _livros) {
      final tagsDoLivro = l['tags'] is List
          ? (l['tags'] as List).map((t) => t.toString()).toList()
          : [(l['categoria'] ?? 'Outros').toString()];
      for (final tag in tagsDoLivro) {
        porCategoria[tag] = (porCategoria[tag] ?? 0) + 1;
      }
      if (tipoEhDigital((l['tipo'] ?? '').toString())) ebooks++;
    }
    final categorias = porCategoria.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // ---------- usuários ----------
    final admins =
        _usuarios.where((u) => (u['papel'] ?? '') == 'admin').length;
    final clientes = _usuarios.length - admins;
    final usuariosRecentes = List<Map<String, dynamic>>.from(_usuarios)
      ..sort((a, b) {
        final da = _data(a['criadoEm']) ?? DateTime(2000);
        final db = _data(b['criadoEm']) ?? DateTime(2000);
        return db.compareTo(da);
      });

    // ---------- últimos pedidos ----------
    final ultimosPedidos = List<Map<String, dynamic>>.from(pedidos)
      ..sort((a, b) {
        final da = _data(a['criadoEm']) ?? DateTime(2000);
        final db = _data(b['criadoEm']) ?? DateTime(2000);
        return db.compareTo(da);
      });

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_erro != null) _MensagemErro(texto: _erro!),

        // filtro de período
        Wrap(
          spacing: 8,
          children: [
            _chipPeriodo('Tudo', 0),
            _chipPeriodo('7 dias', 7),
            _chipPeriodo('30 dias', 30),
          ],
        ),
        const SizedBox(height: 12),

        // cartões de números
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.5,
          children: [
            _CartaoNumero(
                icone: Icons.payments_outlined,
                titulo: 'Receita',
                valor: formatarPreco(receita)),
            _CartaoNumero(
                icone: Icons.receipt_long_outlined,
                titulo: 'Pedidos',
                valor: '${pedidos.length}'),
            _CartaoNumero(
                icone: Icons.menu_book_outlined,
                titulo: 'Livros vendidos',
                valor: '$unidadesVendidas'),
            _CartaoNumero(
                icone: Icons.shopping_bag_outlined,
                titulo: 'Ticket médio',
                valor: formatarPreco(ticketMedio)),
            _CartaoNumero(
                icone: Icons.library_books_outlined,
                titulo: 'Livros no catálogo',
                valor: '${_livros.length}',
                detalhe: '$ebooks digital(is)'),
            _CartaoNumero(
                icone: Icons.people_outline,
                titulo: 'Usuários',
                valor: '${_usuarios.length}',
                detalhe: '$admins admin(s) · $clientes cliente(s)'),
          ],
        ),
        const SizedBox(height: 20),

        _Secao(
          titulo: 'Livros mais vendidos',
          vazio: 'Nenhuma venda no período.',
          filhos: [
            for (final e in maisVendidos.take(5))
              _BarraHorizontal(
                rotulo: e.key,
                valor: e.value.toDouble(),
                maximo: maisVendidos.first.value.toDouble(),
                texto: '${e.value} un.',
              ),
          ],
        ),

        _Secao(
          titulo: 'Vendas por tipo (físico x digital)',
          vazio: 'Nenhuma venda no período.',
          filhos: [
            for (final e in vendasPorTipo.entries)
              _BarraHorizontal(
                rotulo: e.key,
                valor: e.value.toDouble(),
                maximo: unidadesVendidas.toDouble(),
                texto: '${e.value} un.',
              ),
          ],
        ),

        _Secao(
          titulo: 'Pedidos por status',
          vazio: 'Nenhum pedido no período.',
          filhos: [
            for (final e in porStatus.entries)
              _BarraHorizontal(
                rotulo: e.key,
                valor: e.value.toDouble(),
                maximo: pedidos.length.toDouble(),
                texto: '${e.value}',
              ),
          ],
        ),

        _Secao(
          titulo: 'Livros por tag',
          vazio: 'Nenhum livro cadastrado.',
          filhos: [
            for (final e in categorias)
              _BarraHorizontal(
                rotulo: e.key,
                valor: e.value.toDouble(),
                maximo: categorias.first.value.toDouble(),
                texto: '${e.value}',
              ),
          ],
        ),

        _Secao(
          titulo: 'Últimos pedidos',
          vazio: 'Nenhum pedido no período.',
          filhos: [
            for (final p in ultimosPedidos.take(8))
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  _cancelado(p)
                      ? Icons.cancel_outlined
                      : Icons.check_circle_outline,
                  color: _cancelado(p) ? Colors.grey : Cores.legitimo,
                ),
                title: Text(
                  (_pegar(p, ['usuarioNome', 'nome', 'usuarioEmail', 'email']) ??
                          'Cliente')
                      .toString(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                    '${_formatarData(_data(p['criadoEm']))} · ${p['status'] ?? 'Sem status'}'),
                trailing: Text(
                  formatarPreco(_numero(p['total'])),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),

        _Secao(
          titulo: 'Usuários recentes',
          vazio: 'Nenhum usuário.',
          filhos: [
            for (final u in usuariosRecentes.take(8))
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.person_outline),
                title: Text(
                  (u['nome'] ?? 'Sem nome').toString(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${u['email'] ?? ''} · ${_formatarData(_data(u['criadoEm']))}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Text(
                  (u['papel'] ?? 'cliente') == 'admin' ? 'Admin' : 'Cliente',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: (u['papel'] ?? 'cliente') == 'admin'
                        ? Cores.legitimo
                        : Colors.grey,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _chipPeriodo(String texto, int dias) {
    return ChoiceChip(
      label: Text(texto),
      selected: _periodo == dias,
      onSelected: (_) => setState(() => _periodo = dias),
    );
  }
}

// ---------- peças da tela ----------

class _CartaoNumero extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String valor;
  final String? detalhe;

  const _CartaoNumero({
    required this.icone,
    required this.titulo,
    required this.valor,
    this.detalhe,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icone, size: 18, color: Cores.legitimo),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  titulo,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              valor,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          if (detalhe != null)
            Text(
              detalhe!,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }
}

class _Secao extends StatelessWidget {
  final String titulo;
  final String vazio;
  final List<Widget> filhos;

  const _Secao({
    required this.titulo,
    required this.vazio,
    required this.filhos,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (filhos.isEmpty)
            Text(vazio, style: const TextStyle(color: Colors.grey))
          else
            ...filhos,
        ],
      ),
    );
  }
}

// Barra horizontal simples: o tamanho é proporcional ao maior valor
class _BarraHorizontal extends StatelessWidget {
  final String rotulo;
  final double valor;
  final double maximo;
  final String texto;

  const _BarraHorizontal({
    required this.rotulo,
    required this.valor,
    required this.maximo,
    required this.texto,
  });

  @override
  Widget build(BuildContext context) {
    final proporcao = maximo <= 0 ? 0.0 : (valor / maximo).clamp(0.0, 1.0).toDouble();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  rotulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(texto, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: proporcao,
              minHeight: 8,
              backgroundColor: Colors.black12,
              valueColor: AlwaysStoppedAnimation<Color>(Cores.legitimo),
            ),
          ),
        ],
      ),
    );
  }
}

class _MensagemErro extends StatelessWidget {
  final String texto;

  const _MensagemErro({required this.texto});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Center(
        child: Text(
          texto,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.red),
        ),
      ),
    );
  }
}