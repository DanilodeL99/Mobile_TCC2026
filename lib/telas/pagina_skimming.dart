import 'package:flutter/material.dart';
import '../cores.dart';
import '../dados.dart';
import '../widgets/fundo_grade.dart';
import '../widgets/fundo_listras.dart';
import '../widgets/titulo_secao.dart';
import '../widgets/player_trailer.dart';
import '../widgets/secao_personagens.dart';
import '../widgets/carrossel_fases.dart';
import '../widgets/carrossel_features.dart';

class PaginaSkimming extends StatelessWidget {
  const PaginaSkimming({super.key});

  @override
  Widget build(BuildContext context) {
    final skimming = dados['skimming'];

    return FundoGrade(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // ----- TOPO: arte do jogo (ou listras se não tiver capa) -----
          SizedBox(
            height: 480,
            child: Stack(
              children: [
                Positioned.fill(
                  child: skimming['capa'] != null
                      ? Image.asset(skimming['capa'], fit: BoxFit.cover)
                      : const FundoListras(),
                ),
                // esmaece embaixo para combinar com o fundo claro
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00F4F5F8), Cores.fundo],
                        stops: [0.5, 1],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 32,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        color: Cores.tinta,
                        child: Text(skimming['genero'],
                            style: Fontes.tecnico(12, cor: Colors.white)),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        skimming['titulo'],
                        style: Fontes.titulo(76).copyWith(
                          letterSpacing: 6,
                          shadows: const [
                            Shadow(color: Cores.acento, offset: Offset(4, 4)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ----- 01 TRAILER (vídeo de verdade) -----
          const TituloSecao(numero: '01', titulo: 'Trailer'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 28, 0),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Cores.tinta, width: 2),
                boxShadow: const [
                  BoxShadow(color: Cores.tinta, offset: Offset(8, 8)),
                ],
              ),
              child: PlayerTrailer(caminho: skimming['trailer']),
            ),
          ),

          // ----- 02 LORE -----
          const TituloSecao(numero: '02', titulo: 'Lore'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              skimming['lore'],
              style: const TextStyle(
                color: Cores.textoSuave,
                height: 1.7,
                fontSize: 15,
              ),
            ),
          ),

          // ----- 03 PERSONAGENS (estilo Nikke) -----
          const TituloSecao(numero: '03', titulo: 'Personagens'),
          SecaoPersonagens(personagens: skimming['personagens']),

          // ----- 04 FASES (carrossel) -----
          const TituloSecao(numero: '04', titulo: 'Fases'),
          CarrosselFases(fases: skimming['fases']),

          // ----- 05 FEATURES (carrossel com destaque no centro) -----
          const TituloSecao(numero: '05', titulo: 'Features'),
          CarrosselFeatures(features: skimming['features']),

          const SizedBox(height: 48),
        ],
      ),
    );
  }
}