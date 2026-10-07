import 'package:flutter/material.dart';
import '../cores.dart';
import '../dados.dart';
import '../widgets/fundo_grade.dart';
import '../widgets/moldura_hud.dart';
import '../widgets/titulo_secao.dart';
import '../widgets/item_numerado.dart';
import '../widgets/card_membro.dart';

class PaginaEmpresa extends StatelessWidget {
  const PaginaEmpresa({super.key});

  @override
  Widget build(BuildContext context) {
    final empresa = dados['empresa'];
    final objetivos = empresa['objetivos'];

    return FundoGrade(
      child: SafeArea(
        bottom: false,
        child: ListView(
          children: [
            // ----- TOPO (alinhado à esquerda, título grande) -----
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // LOGO DA EMPRESA
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          border: Border.all(color: Cores.acento, width: 2),
                        ),
                        child: empresa['logo'] != null
                            ? Image.asset(empresa['logo'])
                            : const Icon(Icons.menu_book,
                                color: Cores.acento),
                      ),
                      const SizedBox(width: 14),
                      Text(empresa['meta'], style: Fontes.tecnico(13)),
                    ],
                  ),
                  const SizedBox(height: 40),
                  Text(
                    empresa['nome'],
                    style: Fontes.titulo(56).copyWith(
                      height: 0.95,
                      shadows: const [
                        Shadow(color: Cores.acento, offset: Offset(3, 3)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    empresa['slogan'].toUpperCase(),
                    style: Fontes.tecnico(13, cor: Cores.destaque),
                  ),
                ],
              ),
            ),

            // ----- 01 QUEM SOMOS -----
            const TituloSecao(numero: '01', titulo: 'Quem somos'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                empresa['quemSomos'],
                style: const TextStyle(
                  color: Cores.textoSuave,
                  height: 1.7,
                  fontSize: 15,
                ),
              ),
            ),
            // Frase de impacto
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('“',
                      style: Fontes.titulo(80, cor: Cores.acento)
                          .copyWith(height: 0.6)),
                  Text(empresa['citacao'], style: Fontes.titulo(26)),
                ],
              ),
            ),

            // ----- 02 OBJETIVOS -----
            const TituloSecao(numero: '02', titulo: 'Objetivos'),
            for (var i = 0; i < objetivos.length; i++)
              ItemNumerado(
                numero: i + 1,
                titulo: objetivos[i]['titulo'],
                texto: objetivos[i]['texto'],
              ),

            // ----- 03 PROJETOS -----
            const TituloSecao(numero: '03', titulo: 'Projetos'),
            for (var p in empresa['projetos'])
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: MolduraHud(
                  child: Row(
                    children: [
                      Icon(iconeDoNome(p['icone']),
                          size: 40, color: Cores.acento),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p['titulo'].toUpperCase(),
                                style: Fontes.titulo(22)),
                            const SizedBox(height: 6),
                            Text(
                              p['texto'],
                              style: const TextStyle(
                                  color: Cores.textoSuave, height: 1.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // ----- 04 EQUIPE (rola para o lado) -----
            const TituloSecao(numero: '04', titulo: 'Equipe'),
            SizedBox(
              height: 280,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(left: 20),
                children: [
                  for (var m in empresa['equipe'])
                    CardMembro(
                      nome: m['nome'],
                      cargo: m['cargo'],
                      caminhoFoto: m['foto'],
                    ),
                ],
              ),
            ),

            // ----- RODAPÉ -----
            const SizedBox(height: 48),
            Center(
              child: Text(empresa['rodape'], style: Fontes.tecnico(12)),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}