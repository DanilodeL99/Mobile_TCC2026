import 'package:flutter/material.dart';
import '../cores.dart';
import 'bolinhas.dart';

class CarrosselFeatures extends StatefulWidget {
  final List features;
  const CarrosselFeatures({super.key, required this.features});

  @override
  State<CarrosselFeatures> createState() => _CarrosselFeaturesState();
}

class _CarrosselFeaturesState extends State<CarrosselFeatures> {
  // viewportFraction < 1 faz o próximo card aparecer ao lado
  final PageController _controller = PageController(viewportFraction: 0.78);
  int _atual = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _cardFeature(int i) {
    final f = widget.features[i];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: Cores.tinta,
          border: Border.all(color: Cores.tinta, width: 2),
        ),
        child: Stack(
          children: [
            // IMAGEM DA FEATURE
            Positioned.fill(
              child: f['imagem'] != null
                  ? Image.asset(f['imagem'], fit: BoxFit.cover)
                  : Container(
                      color: Cores.ardosia,
                      child: const Center(
                        child: Icon(Icons.image_outlined,
                            size: 56, color: Colors.white24),
                      ),
                    ),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xE6000000)],
                    stops: [0.4, 1],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                color: Cores.acento,
                child: Text(
                  'FEATURE ${(i + 1).toString().padLeft(2, '0')}',
                  style: Fontes.tecnico(11, cor: Colors.white),
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(f['titulo'].toUpperCase(),
                      style: Fontes.titulo(28, cor: Colors.white)),
                  const SizedBox(height: 8),
                  Text(
                    f['texto'],
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.features.length;

    return Column(
      children: [
        SizedBox(
          height: 400,
          child: PageView.builder(
            controller: _controller,
            itemCount: total,
            onPageChanged: (i) {
              setState(() {
                _atual = i;
              });
            },
            itemBuilder: (context, i) {
              return AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  // descobre o quão perto este card está de ser o principal
                  double pagina = _atual.toDouble();
                  if (_controller.hasClients &&
                      _controller.position.haveDimensions) {
                    pagina = _controller.page ?? pagina;
                  }
                  final perto =
                      (1 - (pagina - i).abs()).clamp(0.0, 1.0).toDouble();

                  return Opacity(
                    opacity: 0.5 + 0.5 * perto,
                    child: Transform.scale(
                      scale: 0.82 + 0.18 * perto,
                      child: child,
                    ),
                  );
                },
                child: _cardFeature(i),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Bolinhas(total: total, atual: _atual),
      ],
    );
  }
}