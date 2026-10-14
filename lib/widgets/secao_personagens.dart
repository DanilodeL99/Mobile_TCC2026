import 'package:flutter/material.dart';
import '../cores.dart';
import 'forma_diagonal.dart';
import 'moldura_hud.dart';

const double _alturaPalco = 540;
const double _alturaArte = 444;
const int _porPagina = 8; // miniaturas por página
const Color _cinzaEscuro = Color(0xFF2E3036);

// Filtro que deixa a imagem em preto e branco
const ColorFilter _pretoBranco = ColorFilter.matrix(<double>[
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0, 0, 0, 1, 0,
]);

class SecaoPersonagens extends StatefulWidget {
  final List personagens;
  const SecaoPersonagens({super.key, required this.personagens});

  @override
  State<SecaoPersonagens> createState() => _SecaoPersonagensState();
}

class _SecaoPersonagensState extends State<SecaoPersonagens> {
  int _selecionado = 0; // personagem que aparece no palco
  int _pagina = 0; // página da grade de miniaturas

  int get _totalPaginas => (widget.personagens.length / _porPagina).ceil();

  void _paginaAnterior() {
    setState(() {
      _pagina--;
    });
  }

  void _proximaPagina() {
    setState(() {
      _pagina++;
    });
  }

  // Tracinhos decorativos na lateral
  Widget _tique(double topo) {
    return Positioned(
      left: 8,
      top: topo,
      child: Column(
        children: [
          Container(width: 12, height: 2, color: Cores.ardosia),
          const SizedBox(height: 3),
          Container(width: 8, height: 2, color: Cores.ardosia),
        ],
      ),
    );
  }

  // Arte grande do personagem (a key faz o fade ao trocar)
  Widget _arte(dynamic p) {
    return Align(
      key: ValueKey(_selecionado),
      alignment: const Alignment(0.45, 0),
      child: p['imagem'] != null
          ? Image.asset(p['imagem'], height: _alturaArte, fit: BoxFit.contain)
          : const SizedBox(
              height: _alturaArte,
              child: Icon(Icons.person_outline,
                  size: 200, color: Cores.linhaForte),
            ),
    );
  }

  // Miniatura da grade: cinza quando não selecionada, colorida quando selecionada
  Widget _miniatura(int i, double tamanho) {
    final item = widget.personagens[i];
    final selecionado = i == _selecionado;
    final caminho = item['miniatura'] ?? item['imagem'];

    Widget foto = caminho != null
        ? Image.asset(caminho, fit: BoxFit.cover, alignment: Alignment.topCenter)
        : const Icon(Icons.person, color: Cores.linhaForte);
    if (!selecionado) {
      foto = ColorFiltered(colorFilter: _pretoBranco, child: foto);
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          _selecionado = i;
        });
      },
      child: SizedBox(
        width: tamanho,
        height: tamanho,
        child: ClipPath(
          clipper: const _CorteCanto(inferiorDireito: 12),
          child: Container(
            color: selecionado ? Cores.acento : const Color(0xFF9AA1AF),
            padding: const EdgeInsets.all(2),
            child: ClipPath(
              clipper: const _CorteCanto(inferiorDireito: 10),
              child: Container(
                color: const Color(0xFFE9EAF0),
                alignment: Alignment.center,
                child: foto,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Seta « » da paginação (apagada quando não dá para avançar)
  Widget _seta(IconData icone, bool ativa, VoidCallback aoTocar) {
    return GestureDetector(
      onTap: ativa ? aoTocar : null,
      child: Icon(
        icone,
        size: 26,
        color: ativa ? Cores.ardosia : Cores.linhaForte,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.personagens[_selecionado];
    final total = widget.personagens.length;
    final inicio = _pagina * _porPagina;
    final fim = (inicio + _porPagina) > total ? total : inicio + _porPagina;

    return Column(
      children: [
        // ================= PALCO =================
        SizedBox(
          height: _alturaPalco,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              // arte de fundo, preto e branco e bem apagada
              if (p['imagem'] != null)
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.10,
                    child: ColorFiltered(
                      colorFilter: _pretoBranco,
                      child: Align(
                        alignment: const Alignment(-1.3, -0.2),
                        child: Image.asset(p['imagem'], height: _alturaPalco),
                      ),
                    ),
                  ),
                ),

              // faixa diagonal da marca
              const Positioned.fill(
                child: CustomPaint(painter: FormaDiagonalPainter()),
              ),

              // nome do GRUPO gigante (cortado pelo palco e pela arte)
                            Positioned(
                left: -4,
                top: 20,
                child: Text(
                  p['nome'].toString().toUpperCase(),
                  maxLines: 1,
                  softWrap: false,
                  style: Fontes.condensada(170, cor: _cinzaEscuro),
                ),
              ),

              _tique(140),
              _tique(260),
              _tique(380),

              // arte do personagem, por cima de tudo
              Positioned(
                left: 0,
                right: 0,
                top: 24,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _arte(p),
                ),
              ),

              // etiqueta + caixa do nome + botão de áudio
              Positioned(
                left: 20,
                bottom: 0,
                width: 210,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // etiqueta da classe
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          color: Cores.acento,
                          child: const Icon(Icons.my_location,
                              size: 14, color: Colors.white),
                        ),
                        Container(
                          height: 24,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          alignment: Alignment.center,
                          color: _cinzaEscuro,
                          child: Text(
                            p['classe'].toString().toUpperCase(),
                            style: Fontes.condensada(12, cor: Colors.white)
                                .copyWith(fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // caixa do nome
                    Stack(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              vertical: 14, horizontal: 12),
                          decoration: const BoxDecoration(
                            color: _cinzaEscuro,
                            border: Border(
                              bottom:
                                  BorderSide(color: Cores.acento, width: 3),
                            ),
                          ),
                          child: Text(
                            p['nome'],
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Fontes.condensada(30, cor: Colors.white)
                                .copyWith(fontWeight: FontWeight.w500),
                          ),
                        ),
                        const Positioned(
                          top: 0,
                          right: 0,
                          child: CustomPaint(
                            size: Size(14, 14),
                            painter: _TrianguloPainter(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // botão de áudio (só visual)
                    Container(
                      width: 44,
                      height: 34,
                      color: Cores.acento,
                      child: const Icon(Icons.graphic_eq,
                          color: Colors.white, size: 20),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ================= DESCRIÇÃO =================
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          padding: const EdgeInsets.all(14),
          decoration: const BoxDecoration(
            color: Color(0xCCFFFFFF),
            border: Border(
              right: BorderSide(color: Cores.acento, width: 4),
            ),
          ),
          child: Text(
            p['descricao'],
            style: Fontes.condensada(14, cor: Cores.textoSuave)
                .copyWith(fontWeight: FontWeight.w400, height: 1.5),
          ),
        ),

        // ================= PAINEL "CHARACTER" =================
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
          child: ClipPath(
            clipper: const _CorteCanto(superiorEsquerdo: 28, inferiorDireito: 28),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFE3E7EF), Color(0xFFBFC7D5)],
                ),
              ),
              child: Column(
                children: [
                  // título branco com brilho
                  SizedBox(
                    width: double.infinity,
                    child: MolduraHud(
                      cor: Colors.white,
                      espaco: 12,
                      child: Center(
                        child: Text(
                          'PERSONAGENS',
                          style: Fontes.condensada(40, cor: Colors.white)
                              .copyWith(
                            letterSpacing: 2,
                            shadows: const [
                              Shadow(color: Cores.acento, blurRadius: 10),
                              Shadow(color: Cores.acento, blurRadius: 4),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const _BarraSubtitulo(texto: 'CONHEÇA CADA UM'),
                  const SizedBox(height: 20),

                  // grade de miniaturas com setas de paginação
                  Row(
                    children: [
                      _seta(Icons.keyboard_double_arrow_left, _pagina > 0,
                          _paginaAnterior),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, c) {
                            double tamanho = (c.maxWidth - 3 * 8) / 4;
                            if (tamanho > 72) tamanho = 72;
                            return Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: [
                                for (var i = inicio; i < fim; i++)
                                  _miniatura(i, tamanho),
                              ],
                            );
                          },
                        ),
                      ),
                      _seta(Icons.keyboard_double_arrow_right,
                          _pagina < _totalPaginas - 1, _proximaPagina),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Barra ardósia com hachuras na direita
class _BarraSubtitulo extends StatelessWidget {
  final String texto;
  const _BarraSubtitulo({required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      color: Cores.ardosia,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              texto,
              style: Fontes.condensada(13, cor: Colors.white)
                  .copyWith(fontWeight: FontWeight.w500, letterSpacing: 1),
            ),
          ),
          const Expanded(child: CustomPaint(painter: _HachuraPainter())),
        ],
      ),
    );
  }
}

class _HachuraPainter extends CustomPainter {
  const _HachuraPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final caneta = Paint()
      ..color = const Color(0x99FFFFFF)
      ..strokeWidth = 2;
    for (double x = -size.height; x < size.width; x += 8) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        caneta,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Triângulo do canto da caixa do nome
class _TrianguloPainter extends CustomPainter {
  const _TrianguloPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final caminho = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(caminho, Paint()..color = Cores.acento);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Corta o canto de cima-esquerda e/ou o de baixo-direita
class _CorteCanto extends CustomClipper<Path> {
  final double superiorEsquerdo;
  final double inferiorDireito;

  const _CorteCanto({this.superiorEsquerdo = 0, this.inferiorDireito = 0});

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(superiorEsquerdo, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h - inferiorDireito)
      ..lineTo(w - inferiorDireito, h)
      ..lineTo(0, h)
      ..lineTo(0, superiorEsquerdo)
      ..close();
  }

  @override
  bool shouldReclip(covariant _CorteCanto oldClipper) =>
      oldClipper.superiorEsquerdo != superiorEsquerdo ||
      oldClipper.inferiorDireito != inferiorDireito;
}