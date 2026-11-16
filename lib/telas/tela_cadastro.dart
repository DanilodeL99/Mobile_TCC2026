import 'package:flutter/material.dart';
import '../autenticacao.dart';
import '../cores.dart';
import '../validadores.dart';
import '../widgets/campo_texto.dart';
import '../widgets/logo_legitimo.dart';

class TelaCadastro extends StatefulWidget {
  const TelaCadastro({super.key});

  @override
  State<TelaCadastro> createState() => _TelaCadastroState();
}

class _TelaCadastroState extends State<TelaCadastro> {
  final _formKey = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _confirmar = TextEditingController();

  bool _carregando = false;
  String? _erro;

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    _senha.dispose();
    _confirmar.dispose();
    super.dispose();
  }

  Future<void> _cadastrar() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _erro = null;
    });

    // 1) confere os campos
    if (!_formKey.currentState!.validate()) return;

    // 2) cria a conta no Firebase
    setState(() {
      _carregando = true;
    });
    final erro = await cadastrar(
      _nome.text.trim(),
      _email.text.trim().toLowerCase(),
      _senha.text,
    );
    if (!mounted) return;
    setState(() {
      _carregando = false;
    });

    // 3) deu erro
    if (erro != null) {
      setState(() {
        _erro = erro;
      });
      return;
    }

    // 4) deu certo: a pessoa já está logada, então volta avisando "true"
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Conta criada com sucesso! Você já está conectado.')),
    );
    Navigator.pop(context, true);
  }

  String? _validarConfirmacao(String? valor) {
    if (valor == null || valor.isEmpty) return 'Confirme sua senha.';
    if (valor != _senha.text) return 'As senhas não são iguais.';
    return null;
  }

  Widget _caixaErro(String texto) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEC),
        border: Border.all(color: Cores.legitimo),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: Cores.legitimo, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(texto, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: temaLivraria(),
      child: Scaffold(
        backgroundColor: const Color(0xFFEAEDED),
        appBar: AppBar(
          backgroundColor: Cores.legitimo,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          title: const LogoLegitimo(),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Criar conta',
                          style: TextStyle(
                              fontSize: 26, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 4),
                      const Text(
                        'Preencha os dados abaixo para começar a comprar.',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 20),
                      if (_erro != null) _caixaErro(_erro!),
                      CampoTexto(
                        rotulo: 'Nome completo',
                        icone: Icons.person_outline,
                        controller: _nome,
                        validador: validarNome,
                        capitalizacao: TextCapitalization.words,
                      ),
                      const SizedBox(height: 16),
                      CampoTexto(
                        rotulo: 'E-mail',
                        icone: Icons.email_outlined,
                        controller: _email,
                        validador: validarEmail,
                        teclado: TextInputType.emailAddress,
                        tamanhoMaximo: 150,
                      ),
                      const SizedBox(height: 16),
                      CampoTexto(
                        rotulo: 'Senha',
                        icone: Icons.lock_outline,
                        controller: _senha,
                        validador: validarSenha,
                        senha: true,
                        tamanhoMaximo: 50,
                      ),
                      const Padding(
                        padding: EdgeInsets.only(left: 12, top: 4),
                        child: Text(
                          'Use 8 ou mais caracteres, com letras e números.',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 16),
                      CampoTexto(
                        rotulo: 'Confirmar senha',
                        icone: Icons.lock_outline,
                        controller: _confirmar,
                        validador: _validarConfirmacao,
                        senha: true,
                        acao: TextInputAction.done,
                        aoEnviar: (_) => _cadastrar(),
                        tamanhoMaximo: 50,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _carregando ? null : _cadastrar,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Cores.legitimo,
                            foregroundColor: Colors.white,
                            shape: const StadiumBorder(),
                          ),
                          child: _carregando
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Criar conta'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}