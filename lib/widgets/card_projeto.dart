import 'package:flutter/material.dart';
import '../cores.dart';

class CardProjeto extends StatelessWidget {
  final String numero;
  final String titulo;
  final String texto;
  final String textoBotao;
  final String? imagem;
  final VoidCallback onTap;

  const CardProjeto({
    super.key,
    required this.numero,
    required this.titulo,
    required this.texto,
    required this.textoBotao,
    required this.onTap,
    this.imagem,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 26, 30),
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
          // IMAGEM DO PROJETO
          Stack(
            children: [
              Container(
                height: 200,
                width: double.infinity,
                color: const Color(0xFFE9EAF0),
                child: imagem != null
                    ? Image.asset(imagem!, fit: BoxFit.cover)
                    : const Center(
                        child: Icon(Icons.image_outlined,
                            size: 56, color: Cores.linhaForte),
                      ),
              ),
              Positioned(
                top: 0,
                left: 0,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  color: Cores.tinta,
                  child: Text('PROJETO $numero',
                      style: Fontes.tecnico(12, cor: Colors.white)),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo.toUpperCase(), style: Fontes.titulo(28)),
                const SizedBox(height: 8),
                Text(
                  texto,
                  style: const TextStyle(color: Cores.textoSuave, height: 1.5),
                ),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: onTap,
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: Text(textoBotao.toUpperCase()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Cores.tinta,
                    foregroundColor: Colors.white,
                    shape: const RoundedRectangleBorder(),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}