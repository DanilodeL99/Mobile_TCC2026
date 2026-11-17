import 'package:flutter/material.dart';
import '../cores.dart';
import '../livros_servico.dart';
import '../modelos/livro.dart';
import '../widgets/capa_livro.dart';

// Tela de cadastro e edição de livro.
// Sem parâmetro = novo livro. Com "livro" = edita aquele livro.
// Fecha devolvendo true quando salvou.
class TelaFormularioLivro extends StatefulWidget {
  final Livro? livro;
  const TelaFormularioLivro({super.key, this.livro});

  @override
  State<TelaFormularioLivro> createState() => _TelaFormularioLivroState();
}

class _TelaFormularioLivroState extends State<TelaFormularioLivro> {
  final _form = GlobalKey<FormState>();

  final _titulo = TextEditingController();
  final _autor = TextEditingController();
  final _preco = TextEditingController();
  final _editora = TextEditingController();
  final _paginas = TextEditingController();
  final _capa = TextEditingController();
  final _descricao = TextEditingController();

  String _categoria = categoriasLivro.last;
  String _tipo = tiposLivro.first;
  bool _salvando = false;

  bool get _editando => widget.livro != null;

  @override
  void initState() {
    super.initState();

    // Se for edição, preenche os campos com o que já existe
    final l = widget.livro;
    if (l != null) {
      _titulo.text = l.titulo;
      _autor.text = l.autor;
      _preco.text = l.preco.toStringAsFixed(2).replaceAll('.', ',');
      _editora.text = l.editora;
      _paginas.text = l.paginas > 0 ? '${l.paginas}' : '';
      _capa.text = l.capa;
      _descricao.text = l.descricao;
      _tipo = tiposLivro.contains(l.tipo) ? l.tipo : tiposLivro.first;
      _categoria =
          categoriasLivro.contains(l.categoria) ? l.categoria : categoriasLivro.last;
    }

    // Atualiza a prévia da capa enquanto a pessoa digita o link
    _capa.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _titulo.dispose();
    _autor.dispose();
    _preco.dispose();
    _editora.dispose();
    _paginas.dispose();
    _capa.dispose();
    _descricao.dispose();
    super.dispose();
  }

  // "49,90", "49.90" e "R$ 1.049,90" viram número
  double? _lerPreco(String texto) {
    var t = texto.replaceAll('R\$', '').replaceAll(' ', '');
    if (t.contains(',')) {
      t = t.replaceAll('.', '').replaceAll(',', '.');
    }
    return double.tryParse(t);
  }

  // ---------- VALIDAÇÕES ----------
  String? _validarTitulo(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Informe o título.';
    if (t.length > 150) return 'O título está muito longo (máx. 150).';
    return null;
  }

  String? _validarAutor(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Informe o autor.';
    if (t.length > 100) return 'O nome está muito longo (máx. 100).';
    return null;
  }

  String? _validarPreco(String? v) {
    final preco = _lerPreco((v ?? '').trim());
    if (preco == null) return 'Informe um preço válido. Ex.: 49,90';
    if (preco <= 0) return 'O preço precisa ser maior que zero.';
    if (preco > 100000) return 'Preço alto demais.';
    return null;
  }

  String? _validarPaginas(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return null; // opcional
    final n = int.tryParse(t);
    if (n == null || n <= 0) return 'Digite só números, maior que zero.';
    if (n > 20000) return 'Número de páginas alto demais.';
    return null;
  }

  String? _validarCapa(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return null; // opcional
    final uri = Uri.tryParse(t);
    final ok = uri != null &&
        uri.hasAuthority &&
        (uri.scheme == 'http' || uri.scheme == 'https');
    if (!ok) return 'Use um link completo, começando com https://';
    return null;
  }

  // ---------- SALVAR ----------
  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _salvando = true);

    final livro = Livro(
      id: widget.livro?.id ?? '',
      titulo: _titulo.text.trim(),
      autor: _autor.text.trim(),
      preco: _lerPreco(_preco.text.trim())!,
      categoria: _categoria,
      tipo: _tipo,
      capa: _capa.text.trim(),
      descricao: _descricao.text.trim(),
      editora: _editora.text.trim(),
      paginas: int.tryParse(_paginas.text.trim()) ?? 0,
    );

    final erro = await LivrosServico.salvar(livro);
    if (!mounted) return;
    setState(() => _salvando = false);

    if (erro != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(erro), backgroundColor: Colors.red.shade800),
      );
      return;
    }

    Navigator.pop(context, true);
  }

  InputDecoration _decoracao(String rotulo, {String? dica}) {
    return InputDecoration(
      labelText: rotulo,
      hintText: dica,
      border: const OutlineInputBorder(),
    );
  }

  Widget _subtitulo(String texto) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Text(texto, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: temaLivraria(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Cores.legitimo,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          title: Text(_editando ? 'Editar livro' : 'Novo livro',
              style: const TextStyle(fontSize: 18)),
        ),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _titulo,
                decoration: _decoracao('Título *'),
                textCapitalization: TextCapitalization.sentences,
                validator: _validarTitulo,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _autor,
                decoration: _decoracao('Autor *'),
                textCapitalization: TextCapitalization.words,
                validator: _validarAutor,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _preco,
                decoration: _decoracao('Preço (R\$) *', dica: 'Ex.: 49,90'),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: _validarPreco,
              ),

              _subtitulo('Tipo'),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<String>(
                  segments: [
                    for (final t in tiposLivro)
                      ButtonSegment<String>(value: t, label: Text(t)),
                  ],
                  selected: {_tipo},
                  onSelectionChanged: (escolha) =>
                      setState(() => _tipo = escolha.first),
                ),
              ),

              _subtitulo('Categoria'),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final c in categoriasLivro)
                    ChoiceChip(
                      label: Text(c),
                      selected: _categoria == c,
                      onSelected: (_) => setState(() => _categoria = c),
                    ),
                ],
              ),

              const SizedBox(height: 18),
              TextFormField(
                controller: _editora,
                decoration: _decoracao('Editora (opcional)'),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _paginas,
                decoration: _decoracao('Número de páginas (opcional)'),
                keyboardType: TextInputType.number,
                validator: _validarPaginas,
              ),
              const SizedBox(height: 14),

              // CAPA: cole o link (URL) de uma imagem da internet
              TextFormField(
                controller: _capa,
                decoration: _decoracao('Link da capa (opcional)',
                    dica: 'https://...'),
                keyboardType: TextInputType.url,
                validator: _validarCapa,
              ),
              if (_capa.text.trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                Center(
                  child: CapaLivro(
                    url: _capa.text,
                    altura: 180,
                    largura: 120,
                  ),
                ),
              ],

              const SizedBox(height: 14),
              TextFormField(
                controller: _descricao,
                decoration: _decoracao('Descrição (opcional)'),
                maxLines: 5,
                maxLength: 2000,
                textCapitalization: TextCapitalization.sentences,
              ),

              const SizedBox(height: 12),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _salvando ? null : _salvar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Cores.legitimo,
                    foregroundColor: Colors.white,
                  ),
                  child: _salvando
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(_editando ? 'Salvar alterações' : 'Cadastrar livro'),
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