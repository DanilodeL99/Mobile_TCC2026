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

  // só para e-book e audiolivro
  final _tamanho = TextEditingController();
  final _duracao = TextEditingController(); // em minutos (audiolivro)
  final _narrador = TextEditingController();
  final _arquivo = TextEditingController(); // link do arquivo (fica protegido no banco)

  // Tags do livro (a 1ª escolhida é a principal) e as que o admin criou à mão
  static const int _maxTags = 8;
  final Set<String> _tags = {};
  final List<String> _extras = [];
  final _novaTag = TextEditingController();
  String? _erroTags;

  String _tipo = tiposLivro.first;
  String _formato = '';
  String _idioma = idiomasLivro.first;
  bool _salvando = false;

  bool get _editando => widget.livro != null;
  bool get _ehDigital => tipoEhDigital(_tipo);
  bool get _ehAudio => _tipo == 'Audiolivro';

  // formatos possíveis para o tipo escolhido
  List<String> get _formatos =>
      _ehAudio ? formatosAudiolivro : formatosEbook;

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
      _tags.addAll(l.tags);
      _extras.addAll(l.tags.where((t) => !categoriasLivro.contains(t)));
      _tamanho.text =
          l.tamanhoMb > 0 ? l.tamanhoMb.toStringAsFixed(1).replaceAll('.', ',') : '';
      _duracao.text = l.duracaoMin > 0 ? '${l.duracaoMin}' : '';
      _narrador.text = l.narrador;
      _idioma = idiomasLivro.contains(l.idioma) ? l.idioma : idiomasLivro.first;
      _formato = l.formato;

      // o link do arquivo fica separado do livro: busca à parte
      if (l.ehDigital) _carregarArquivo(l.id);
    }
    if (!_formatos.contains(_formato)) _formato = _formatos.first;

    // Atualiza a prévia da capa enquanto a pessoa digita o link
    _capa.addListener(() => setState(() {}));
  }

  Future<void> _carregarArquivo(String id) async {
    final link = await LivrosServico.lerArquivo(id);
    if (!mounted || link == null) return;
    setState(() => _arquivo.text = link);
  }

  @override
  void dispose() {
    _novaTag.dispose();
    _tamanho.dispose();
    _duracao.dispose();
    _narrador.dispose();
    _arquivo.dispose();
    _titulo.dispose();
    _autor.dispose();
    _preco.dispose();
    _editora.dispose();
    _paginas.dispose();
    _capa.dispose();
    _descricao.dispose();
    super.dispose();
  }

  // ---------- TAGS ----------
  void _alternarTag(String tag, bool marcar) {
    setState(() {
      if (!marcar) {
        _tags.remove(tag);
        return;
      }
      if (_tags.length >= _maxTags) {
        _erroTags = 'Um livro pode ter até $_maxTags tags.';
        return;
      }
      _tags.add(tag);
      _erroTags = null;
    });
  }

  // Cria uma tag nova digitada pelo admin (e já marca no livro)
  void _adicionarTag() {
    final texto = _novaTag.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (texto.isEmpty) return;
    if (texto.length > 24) {
      setState(() => _erroTags = 'A tag pode ter até 24 caracteres.');
      return;
    }

    // se já existe uma igual (sem diferenciar maiúsculas e acento), usa a existente
    final existente = [...categoriasLivro, ..._extras]
        .where((t) => semAcento(t) == semAcento(texto))
        .toList();

    if (existente.isNotEmpty) {
      _alternarTag(existente.first, true);
    } else if (_tags.length >= _maxTags) {
      setState(() => _erroTags = 'Um livro pode ter até $_maxTags tags.');
      return;
    } else {
      final nova = texto[0].toUpperCase() + texto.substring(1);
      setState(() {
        _extras.add(nova);
        _tags.add(nova);
        _erroTags = null;
      });
    }
    _novaTag.clear();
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

  // tamanho do arquivo em MB (opcional)
  String? _validarTamanho(String? v) {
    final t = (v ?? '').trim().replaceAll(',', '.');
    if (t.isEmpty) return null;
    final n = double.tryParse(t);
    if (n == null || n <= 0) return 'Digite um número maior que zero. Ex.: 12,5';
    if (n > 5000) return 'Tamanho alto demais.';
    return null;
  }

  // duração do audiolivro em minutos (obrigatória para audiolivro)
  String? _validarDuracao(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Informe a duração em minutos.';
    final n = int.tryParse(t);
    if (n == null || n <= 0) return 'Digite só números, maior que zero.';
    if (n > 6000) return 'Duração alta demais (máx. 6000 min).';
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
    final tagsOk = _tags.isNotEmpty;
    setState(() => _erroTags = tagsOk ? null : 'Escolha pelo menos uma tag.');
    if (!_form.currentState!.validate() || !tagsOk) return;
    FocusScope.of(context).unfocus();
    setState(() => _salvando = true);

    final livro = Livro(
      id: widget.livro?.id ?? '',
      titulo: _titulo.text.trim(),
      autor: _autor.text.trim(),
      preco: _lerPreco(_preco.text.trim())!,
      tags: _tags.toList(),
      tipo: _tipo,
      capa: _capa.text.trim(),
      descricao: _descricao.text.trim(),
      editora: _editora.text.trim(),
      paginas: _ehAudio ? 0 : (int.tryParse(_paginas.text.trim()) ?? 0),
      formato: _ehDigital ? _formato : '',
      tamanhoMb: _ehDigital
          ? (double.tryParse(_tamanho.text.trim().replaceAll(',', '.')) ?? 0)
          : 0,
      duracaoMin: _ehAudio ? (int.tryParse(_duracao.text.trim()) ?? 0) : 0,
      narrador: _ehAudio ? _narrador.text.trim() : '',
      idioma: _ehDigital ? _idioma : 'Português',
    );

    final erro = await LivrosServico.salvar(
      livro,
      arquivoUrl: _ehDigital ? _arquivo.text.trim() : '',
    );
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
                  showSelectedIcon: false,
                  onSelectionChanged: (escolha) => setState(() {
                    _tipo = escolha.first;
                    if (_ehDigital && !_formatos.contains(_formato)) {
                      _formato = _formatos.first;
                    }
                  }),
                ),
              ),

              _subtitulo('Tags * (escolha uma ou mais)'),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final c in [...categoriasLivro, ..._extras])
                    FilterChip(
                      label: Text(c),
                      selected: _tags.contains(c),
                      onSelected: (marcou) => _alternarTag(c, marcou),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _novaTag,
                      decoration: _decoracao('Criar nova tag (opcional)'),
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _adicionarTag(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Adicionar tag',
                    onPressed: _adicionarTag,
                    style: IconButton.styleFrom(
                      backgroundColor: Cores.legitimo,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  _erroTags ??
                      (_tags.isEmpty
                          ? 'A primeira tag escolhida é a principal.'
                          : 'Principal: ${_tags.first} · ${_tags.length} de $_maxTags tags'),
                  style: TextStyle(
                    fontSize: 12,
                    color: _erroTags != null ? Colors.red : Colors.grey,
                  ),
                ),
              ),

              const SizedBox(height: 18),
              TextFormField(
                controller: _editora,
                decoration: _decoracao('Editora (opcional)'),
                textCapitalization: TextCapitalization.words,
              ),
              if (!_ehAudio) ...[
                const SizedBox(height: 14),
                TextFormField(
                  controller: _paginas,
                  decoration: _decoracao('Número de páginas (opcional)'),
                  keyboardType: TextInputType.number,
                  validator: _validarPaginas,
                ),
              ],

              // ----- campos que só o produto digital tem -----
              if (_ehDigital) ...[
                const SizedBox(height: 6),
                _subtitulo('Dados do produto digital'),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final f in _formatos)
                      ChoiceChip(
                        label: Text(f),
                        selected: _formato == f,
                        onSelected: (_) => setState(() => _formato = f),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                InputDecorator(
                  decoration: _decoracao('Idioma'),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _idioma,
                      isExpanded: true,
                      items: [
                        for (final i in idiomasLivro)
                          DropdownMenuItem<String>(value: i, child: Text(i)),
                      ],
                      onChanged: (valor) =>
                          setState(() => _idioma = valor ?? idiomasLivro.first),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _tamanho,
                  decoration: _decoracao('Tamanho do arquivo em MB (opcional)',
                      dica: 'Ex.: 12,5'),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: _validarTamanho,
                ),
                if (_ehAudio) ...[
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _narrador,
                    decoration: _decoracao('Narrador (opcional)'),
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _duracao,
                    decoration: _decoracao('Duração em minutos *',
                        dica: 'Ex.: 330 (5 h 30 min)'),
                    keyboardType: TextInputType.number,
                    validator: _validarDuracao,
                  ),
                ],
                const SizedBox(height: 14),
                TextFormField(
                  controller: _arquivo,
                  decoration: _decoracao('Link do arquivo (opcional)',
                      dica: 'https://...'),
                  keyboardType: TextInputType.url,
                  validator: _validarCapa,
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    'Só você e quem comprou conseguem ver este link.',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
              ],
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