import 'package:flutter/material.dart';
import '../cores.dart';
import '../dados.dart';
import '../widgets/fundo_grade.dart';
import '../widgets/moldura_hud.dart';
import '../widgets/caixa_imagem.dart';
import '../widgets/titulo_secao.dart';
import '../widgets/card_personagem.dart';
import '../widgets/item_fase.dart';

class PaginaSkimming extends StatelessWidget {
  const PaginaSkimming({super.key});

  @override
  Widget build(BuildContext context) {
    final skimming = dados['skimming'];
    final personagens = skimming['personagens'];
    final fases = skimming['fases'];

    return FundoGrade(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // ----- TOPO COM ARTE DE FUNDO -----
          SizedBox(
            height: 520,
            child: Stack(
              children: [
                // ARTE PRINCIPAL DO JOGO (campo "capa" no JSON)
                Positioned.fill(
                  child: skimming['capa'] != null
                      ? Image.asset(skimming['capa'], fit: BoxFit.cover)
                      : Container(color: Cores.superficie),
                ),
                // escurece embaixo
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x66000000), Cores.fundo],
                        stops: [0.3, 1],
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
                      Text(skimming['genero'],
                          style: Fontes.tecnico(13, cor: Cores.destaque)),
                      const SizedBox(height: 10),
                      Text(
                        skimming['titulo'],
                        style: Fontes.titulo(72).copyWith(
                          letterSpacing: 6,
                          shadows: const [
                            Shadow(color: Cores.acento, offset: Offset(4, 4)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('TRAILER'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Cores.acento,
                              foregroundColor: Colors.white,
                              shape: const RoundedRectangleBorder(),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 14),
                            ),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Cores.linhaForte),
                              shape: const RoundedRectangleBorder(),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 14),
                            ),
                            child: const Text('LORE'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ----- 01 TRAILER -----
          const TituloSecao(numero: '01', titulo: 'Trailer'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: MolduraHud(
              espaco: 8,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // CAPA/THUMBNAIL DO TRAILER
                  CaixaImagem(
                    altura: 200,
                    texto: 'Thumbnail do trailer',
                    caminho: skimming['trailerCapa'],
                  ),
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: const Color(0x99000000),
                      shape: BoxShape.circle,
                      border: Border.all(color: Cores.acento, width: 2),
                    ),
                    child: const Icon(Icons.play_arrow,
                        size: 36, color: Colors.white),
                  ),
                ],
              ),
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

          // ----- 03 PERSONAGENS -----
          const TituloSecao(numero: '03', titulo: 'Personagens'),
          SizedBox(
            height: 340,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(left: 20),
              children: [
                for (var i = 0; i < personagens.length; i++)
                  CardPersonagem(
                    numero: (i + 1).toString().padLeft(2, '0'),
                    grupo: personagens[i]['grupo'],
                    nome: personagens[i]['nome'],
                    caminhoImagem: personagens[i]['imagem'],
                  ),
              ],
            ),
          ),

          // ----- 04 FASES (linha do tempo) -----
          const TituloSecao(numero: '04', titulo: 'Fases'),
          for (var i = 0; i < fases.length; i++)
            ItemFase(
              titulo: fases[i]['titulo'],
              texto: fases[i]['texto'],
              ultimo: i == fases.length - 1,
            ),

          // ----- 05 FEATURES -----
          const TituloSecao(numero: '05', titulo: 'Features'),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.85,
            children: [
              for (var f in skimming['features'])
                MolduraHud(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(iconeDoNome(f['icone']),
                          size: 30, color: Cores.acento),
                      const SizedBox(height: 10),
                      Text(f['titulo'].toUpperCase(),
                          style: Fontes.titulo(18)),
                      const SizedBox(height: 6),
                      Text(
                        f['texto'],
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Cores.textoSuave,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }
}