import 'package:flutter/material.dart';
import '../cores.dart';
import 'forma_diagonal.dart';

class SecaoPersonagens extends StatefulWidget {
  final List personagens;
  const SecaoPersonagens({super.key, required this.personagens});

  @override
  State<SecaoPersonagens> createState() => _SecaoPersonagensState();
}

class _SecaoPersonagensState extends State<SecaoPersonagens> {
  int _selecionado = 0;

  // Arte grande do personagem (a key faz o fade ao trocar)
  Widget _arte(dynamic p) {
    if (p['imagem'] != null) {
      return Image.asset(
        p['imagem'],
        key: ValueKey(_selecionado),
        fit: BoxFit.contain,
        alignment: Alignment.bottomCenter,
      );
    }
    return Center(
      key: ValueKey(_selecionado),
      child: const Icon(Icons.person_outline,
          size: 180, color: Cores.linhaForte),
    );
  }

  // Miniatura clicável da grade
  Widget _miniatura(int i) {
    final item = widget.personagens[i];
    final selecionado = i == _selecionado;
    final caminho = item['miniatura'] ?? item['imagem'];

    return GestureDetector(
      onTap: () {
        setState(() {
          _selecionado = i;
        });
      },
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: const Color(0xFFE9EAF0),
          border: Border.all(
            color: selecionado ? Cores.acento : Cores.linhaForte,
            width: selecionado ? 3 : 1,
          ),
        ),
        child: caminho != null
            ? Image.asset(caminho,
                fit: BoxFit.cover, alignment: Alignment.topCenter)
            : const Icon(Icons.person, color: Cores.linhaForte),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.personagens[_selecionado];
    final nomeGigante = p['nome'].toString().toUpperCase();

    return Column(
      children: [
        // ----- PALCO: nome gigante + faixa + arte -----
        SizedBox(
          height: 440,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                left: -6,
                top: 30,
                child: Text(
                  nomeGigante,
                  maxLines: 1,
                  softWrap: false,
                  style: Fontes.titulo(150, cor: const Color(0x14000000))
                      .copyWith(letterSpacing: 0),
                ),
              ),
              const Positioned.fill(
                child: CustomPaint(painter: FormaDiagonalPainter()),
              ),
              Positioned.fill(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _arte(p),
                ),
              ),
            ],
          ),
        ),

        // ----- INFORMAÇÕES -----
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                color: Cores.tinta,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 8, height: 8, color: Cores.acento),
                    const SizedBox(width: 8),
                    Text(
                      p['grupo'].toString().toUpperCase(),
                      style: Fontes.tecnico(11, cor: Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(
                  color: Cores.tinta,
                  border: Border(
                    bottom: BorderSide(color: Cores.acento, width: 4),
                  ),
                ),
                child: Text(
                  p['nome'],
                  style: Fontes.titulo(32, cor: Colors.white),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    left: BorderSide(color: Cores.acento, width: 4),
                  ),
                ),
                child: Text(
                  p['descricao'],
                  style: const TextStyle(color: Cores.textoSuave, height: 1.5),
                ),
              ),
            ],
          ),
        ),

        // ----- PAINEL DE SELEÇÃO -----
        Container(
          margin: const EdgeInsets.fromLTRB(20, 28, 20, 0),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Cores.tinta, width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('PERSONAGENS', style: Fontes.titulo(30)),
              Container(
                margin: const EdgeInsets.only(top: 6, bottom: 16),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                color: Cores.ardosia,
                child: Text('CONHEÇA CADA UM',
                    style: Fontes.tecnico(11, cor: Colors.white)),
              ),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (var i = 0; i < widget.personagens.length; i++)
                    _miniatura(i),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}