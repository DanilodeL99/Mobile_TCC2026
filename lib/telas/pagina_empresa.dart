import 'package:flutter/material.dart';
import '../cores.dart';
import '../dados.dart';
import '../widgets/fundo_grade.dart';
import '../widgets/fundo_listras.dart';
import '../widgets/moldura_hud.dart';
import '../widgets/titulo_secao.dart';
import '../widgets/card_mascote.dart';
import '../widgets/card_projeto.dart';
import '../widgets/card_membro.dart';

class PaginaEmpresa extends StatelessWidget {
  // função que troca a aba do app (vem do HubPrincipal)
  final void Function(int) irParaAba;
  const PaginaEmpresa({super.key, required this.irParaAba});

  // Logo da Iperene (se a imagem não for encontrada, mostra o nome)
  Widget _logo(dynamic empresa) {
    final nome = Text(empresa['nome'], style: Fontes.titulo(48));
    if (empresa['logo'] == null) return nome;
    return Image.asset(
      empresa['logo'],
      height: 160,
      fit: BoxFit.contain,
      errorBuilder: (context, erro, pilha) => nome,
    );
  }

  @override
  Widget build(BuildContext context) {
    final empresa = dados['empresa'];
    final mascote = empresa['mascote'];
    final projetos = empresa['projetos'];

    return FundoGrade(
      child: SafeArea(
        bottom: false,
        child: ListView(
          children: [
            // ----- TOPO: listras + painel com a logo -----
            SizedBox(
              height: 360,
              child: Stack(
                children: [
                  const Positioned.fill(child: FundoListras()),
                  Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 36),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Cores.tinta, width: 3),
                        boxShadow: const [
                          BoxShadow(color: Cores.tinta, offset: Offset(8, 8)),
                        ],
                      ),
                      child: _logo(empresa),
                    ),
                  ),
                ],
              ),
            ),
            // faixa preta com o slogan
            Container(
              width: double.infinity,
              color: Cores.tinta,
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Text(
                  empresa['slogan'].toUpperCase(),
                  style: Fontes.tecnico(13, cor: Colors.white),
                ),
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
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
              child: MolduraHud(
                espaco: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('“',
                        style: Fontes.titulo(70, cor: Cores.acento)
                            .copyWith(height: 0.6)),
                    const SizedBox(height: 4),
                    Text(empresa['citacao'],
                        style: Fontes.titulo(24).copyWith(height: 1.2)),
                  ],
                ),
              ),
            ),

            // ----- 02 MASCOTE -----
            const TituloSecao(numero: '02', titulo: 'Mascote'),
            CardMascote(
              nome: mascote['nome'],
              funcao: mascote['funcao'],
              descricao: mascote['descricao'],
              imagem: mascote['imagem'],
            ),

            // ----- 03 PROJETOS -----
            const TituloSecao(numero: '03', titulo: 'Projetos'),
            for (var i = 0; i < projetos.length; i++)
              CardProjeto(
                numero: (i + 1).toString().padLeft(2, '0'),
                titulo: projetos[i]['titulo'],
                texto: projetos[i]['texto'],
                imagem: projetos[i]['imagem'],
                textoBotao: projetos[i]['botao'],
                onTap: () => irParaAba(projetos[i]['aba']),
              ),

            // ----- 04 EQUIPE -----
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
            Center(child: Text(empresa['rodape'], style: Fontes.tecnico(12))),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}