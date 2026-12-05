import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../acesso.dart';
import '../cores.dart';
import '../livros_servico.dart';
import '../modelos/livro.dart';
import '../widgets/capa_livro.dart';
import '../widgets/livraria_widgets.dart';

// Tela de uso do produto digital que a pessoa já comprou:
//  - e-book: leitor de demonstração (tamanho da letra e página);
//  - audiolivro: player de demonstração (play, pausa, ±10 s, velocidade).
// O leitor e o player são SIMULADOS (a livraria é de demonstração). O arquivo
// de verdade (PDF, EPUB, MP3...) é o link que aparece no final da tela.
class TelaConteudoDigital extends StatefulWidget {
  final Livro livro;
  const TelaConteudoDigital({super.key, required this.livro});

  @override
  State<TelaConteudoDigital> createState() => _TelaConteudoDigitalState();
}

class _TelaConteudoDigitalState extends State<TelaConteudoDigital> {
  Livro get _livro => widget.livro;

  // ----- arquivo -----
  String? _link; // null = ainda não carregou ou deu erro
  bool _carregandoLink = true;

  // ----- leitor (e-book) -----
  double _fonte = 16;
  late final int _totalPaginas = _livro.paginas > 1 ? _livro.paginas : 120;
  int _pagina = 1;

  // ----- player (audiolivro) -----
  Timer? _relogio;
  bool _tocando = false;
  double _posicao = 0; // em segundos
  double _velocidade = 1;
  late final double _duracao =
      (_livro.duracaoMin > 0 ? _livro.duracaoMin : 30) * 60.0;

  @override
  void initState() {
    super.initState();
    _carregarLink();
  }

  @override
  void dispose() {
    _relogio?.cancel();
    super.dispose();
  }

  Future<void> _carregarLink() async {
    final link = await LivrosServico.lerArquivo(_livro.id);
    if (!mounted) return;
    setState(() {
      _link = link;
      _carregandoLink = false;
    });
  }

  // ---------- player ----------
  void _alternarPlay() {
    if (_tocando) {
      _relogio?.cancel();
      setState(() => _tocando = false);
      return;
    }

    if (_posicao >= _duracao) _posicao = 0;
    setState(() => _tocando = true);
    _relogio = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _posicao += _velocidade;
        if (_posicao >= _duracao) {
          _posicao = _duracao;
          _tocando = false;
          timer.cancel();
        }
      });
    });
  }

  void _pular(double segundos) {
    setState(() {
      _posicao = (_posicao + segundos).clamp(0.0, _duracao).toDouble();
    });
  }

  String _tempo(double segundos) {
    final total = segundos.round();
    final h = total ~/ 3600;
    final m = (total % 3600) ~/ 60;
    final s = total % 60;
    String dois(int n) => n.toString().padLeft(2, '0');
    return h > 0 ? '$h:${dois(m)}:${dois(s)}' : '${dois(m)}:${dois(s)}';
  }

  // ---------- peças ----------
  Widget _cabecalho() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CapaLivro(url: _livro.capa, altura: 120, largura: 84),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EtiquetaTipo(tipo: _livro.tipo),
              const SizedBox(height: 6),
              Text(
                _livro.titulo,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              Text('de ${_livro.autor}',
                  style: const TextStyle(color: Colors.grey)),
              if (_livro.ehAudiolivro && _livro.narrador.isNotEmpty)
                Text('Narrado por ${_livro.narrador}',
                    style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _moldura({required Widget filho}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: filho,
    );
  }

  Widget _leitor() {
    return _moldura(
      filho: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Leitor',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Spacer(),
              IconButton(
                tooltip: 'Diminuir letra',
                onPressed:
                    _fonte > 12 ? () => setState(() => _fonte -= 2) : null,
                icon: const Icon(Icons.text_decrease),
              ),
              IconButton(
                tooltip: 'Aumentar letra',
                onPressed:
                    _fonte < 28 ? () => setState(() => _fonte += 2) : null,
                icon: const Icon(Icons.text_increase),
              ),
            ],
          ),
          const Divider(),
          Text('Página $_pagina',
              style: const TextStyle(
                  color: Colors.grey, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(
            _livro.descricao.isNotEmpty
                ? _livro.descricao
                : 'Este e-book ainda não tem um trecho de demonstração.',
            style: TextStyle(fontSize: _fonte, height: 1.6),
          ),
          const SizedBox(height: 12),
          Slider(
            value: _pagina.toDouble(),
            min: 1,
            max: _totalPaginas.toDouble(),
            activeColor: Cores.legitimo,
            onChanged: (v) => setState(() => _pagina = v.round()),
          ),
          Center(
            child: Text('Página $_pagina de $_totalPaginas',
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _player() {
    return _moldura(
      filho: Column(
        children: [
          const Icon(Icons.headphones, size: 56, color: Cores.legitimo),
          const SizedBox(height: 8),
          Slider(
            value: _posicao.clamp(0.0, _duracao).toDouble(),
            min: 0,
            max: _duracao,
            activeColor: Cores.legitimo,
            onChanged: (v) => setState(() => _posicao = v),
          ),
          Row(
            children: [
              Text(_tempo(_posicao),
                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
              const Spacer(),
              Text(_tempo(_duracao),
                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                iconSize: 34,
                tooltip: 'Voltar 10 segundos',
                onPressed: () => _pular(-10),
                icon: const Icon(Icons.replay_10),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                iconSize: 38,
                style: IconButton.styleFrom(
                  backgroundColor: Cores.legitimo,
                  foregroundColor: Colors.white,
                ),
                tooltip: _tocando ? 'Pausar' : 'Reproduzir',
                onPressed: _alternarPlay,
                icon: Icon(_tocando ? Icons.pause : Icons.play_arrow),
              ),
              const SizedBox(width: 8),
              IconButton(
                iconSize: 34,
                tooltip: 'Avançar 10 segundos',
                onPressed: () => _pular(10),
                icon: const Icon(Icons.forward_10),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            children: [
              for (final v in const [1.0, 1.25, 1.5, 2.0])
                ChoiceChip(
                  label: Text('${v}x'),
                  selected: _velocidade == v,
                  onSelected: (_) => setState(() => _velocidade = v),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _blocoArquivo() {
    final formato = _livro.formato.isNotEmpty
        ? _livro.formato
        : (_livro.ehAudiolivro ? 'áudio' : 'e-book');

    String texto;
    bool temLink = false;
    if (_carregandoLink) {
      texto = 'Carregando o arquivo...';
    } else if (_link == null) {
      texto = 'Não foi possível acessar o arquivo agora. Tente de novo em instantes.';
    } else if (_link!.isEmpty) {
      texto = 'A livraria ainda não enviou o arquivo deste item.';
    } else {
      texto = 'Seu arquivo ($formato) está pronto. Copie o link e abra no navegador.';
      temLink = true;
    }

    return _moldura(
      filho: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Arquivo para baixar',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(texto),
          if (temLink) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: _link!));
                if (!mounted) return;
                avisar(context, 'Link do arquivo copiado.');
              },
              style: OutlinedButton.styleFrom(foregroundColor: Cores.legitimo),
              icon: const Icon(Icons.copy),
              label: const Text('Copiar link do arquivo'),
            ),
            const SizedBox(height: 6),
            const Text(
              'Licença de uso pessoal e intransferível: não compartilhe este link.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ],
      ),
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
          title: Text(_livro.ehAudiolivro ? 'Ouvir' : 'Ler',
              style: const TextStyle(fontSize: 18)),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _cabecalho(),
            const SizedBox(height: 16),
            if (_livro.ehAudiolivro) _player() else _leitor(),
            const SizedBox(height: 6),
            const Text(
              'Leitor e player de demonstração.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 16),
            _blocoArquivo(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}