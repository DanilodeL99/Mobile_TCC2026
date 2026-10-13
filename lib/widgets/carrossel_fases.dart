import 'package:flutter/material.dart';
import '../cores.dart';
import 'bolinhas.dart';

class CarrosselFases extends StatefulWidget {
  final List fases;
  const CarrosselFases({super.key, required this.fases});

  @override
  State<CarrosselFases> createState() => _CarrosselFasesState();
}

class _CarrosselFasesState extends State<CarrosselFases> {
  int _atual = 0;

  @override
  Widget build(BuildContext context) {
    final total = widget.fases.length;

    return Column(
      children: [
        SizedBox(
          height: 340,
          child: PageView.builder(
            itemCount: total,
            onPageChanged: (i) {
              setState(() {
                _atual = i;
              });
            },
            itemBuilder: (context, i) {
              final fase = widget.fases[i];

              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 26, 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Cores.tinta, width: 2),
                    boxShadow: const [
                      BoxShadow(color: Cores.tinta, offset: Offset(6, 6)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // IMAGEM DA FASE
                      Expanded(
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: Container(
                                color: const Color(0xFFE9EAF0),
                                child: fase['imagem'] != null
                                    ? Image.asset(fase['imagem'],
                                        fit: BoxFit.cover)
                                    : const Center(
                                        child: Icon(Icons.image_outlined,
                                            size: 56,
                                            color: Cores.linhaForte),
                                      ),
                              ),
                            ),
                            Positioned(
                              top: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                color: Cores.tinta,
                                child: Text(
                                  '${(i + 1).toString().padLeft(2, '0')}/${total.toString().padLeft(2, '0')}',
                                  style: Fontes.tecnico(12, cor: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // TEXTO EMBAIXO DA IMAGEM
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(fase['titulo'].toUpperCase(),
                                style: Fontes.titulo(22)),
                            const SizedBox(height: 6),
                            Text(
                              fase['texto'],
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Cores.textoSuave,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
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