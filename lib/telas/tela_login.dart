import 'package:flutter/material.dart';
import '../autenticacao.dart';
import '../cores.dart';
import '../validadores.dart';
import '../widgets/campo_texto.dart';
import '../widgets/logo_legitimo.dart';
import 'tela_cadastro.dart';

class TelaLogin extends StatefulWidget {
  const TelaLogin({super.key});

  @override
  State<TelaLogin> createState() => _TelaLoginState();
}

class _TelaLoginState extends State<TelaLogin> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _emailRedefinir = TextEditingController(); // campo do "esqueci a senha"

  bool _carregando = false;
  bool _bloqueado = false;
  int _tentativas = 0;
  String? _erro;

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    _emailRedefinir.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    FocusScope.of(context).unfocus(); // fecha o teclado
    setState(() {
      _erro = null;
    });

    // 1) confere os campos antes de chamar o Firebase
    if (!_formKey.currentState!.validate()) return;

    // 2) tenta entrar
    setState(() {
      _carregando = true;
    });
    final erro = await entrar(_email.text.trim().toLowerCase(), _senha.text);
    if (!mounted) return; // a tela pode ter sido fechada enquanto esperava
    setState(() {
      _carregando = false;
    });

    // 3) deu certo
    if (erro == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login realizado com sucesso!')),
      );
      Navigator.pop(context);
      return;
    }

    // 4) deu erro
    setState(() {
      _erro = erro;
    });
    // só conta tentativa quando o erro é de e-mail/senha (não de conexão)
    if (erro == erroCredenciais) {
      _tentativas++;
      if (_tentativas >= 5) _bloquear();
    }
  }

  // Trava o botão por 30 segundos depois de 5 tentativas erradas
  void _bloquear() {
    setState(() {
      _bloqueado = true;
      _erro = 'Muitas tentativas incorretas. Aguarde 30 segundos.';
    });
    Future.delayed(const Duration(seconds: 30), () {
      if (!mounted) return;
      setState(() {
        _bloqueado = false;
        _tentativas = 0;
        _erro = null;
      });
    });
  }

  Future<void> _abrirCadastro() async {
    final criou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const TelaCadastro()),
    );
    // a conta nasce já logada: se criou, fecha a tela de login também
    if (criou == true && mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _esqueciSenha() async {
    _emailRedefinir.text = _email.text.trim();

    final enviar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Theme(
          data: temaLivraria(),
          child: AlertDialog(
            title: const Text('Redefinir senha'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Digite seu e-mail e enviaremos um link para você criar uma nova senha.',
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _emailRedefinir,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'E-mail',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Cores.legitimo,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Enviar link'),
              ),
            ],
          ),
        );
      },
    );

    if (enviar != true || !mounted) return;

    // confere o e-mail digitado no diálogo
    final email = _emailRedefinir.text.trim().toLowerCase();
    final erroEmail = validarEmail(email);
    if (erroEmail != null) {
      setState(() {
        _erro = erroEmail;
      });
      return;
    }

    setState(() {
      _carregando = true;
      _erro = null;
    });
    final erro = await redefinirSenha(email);
    if (!mounted) return;
    setState(() {
      _carregando = false;
    });

    if (erro != null) {
      setState(() {
        _erro = erro;
      });
      return;
    }

    // mensagem neutra: não revela se o e-mail existe ou não
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Se esse e-mail estiver cadastrado, enviamos um link para redefinir a senha. Confira também a caixa de spam.',
        ),
      ),
    );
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
                      const Text('Entrar',
                          style: TextStyle(
                              fontSize: 26, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 4),
                      const Text(
                        'Acesse sua conta para comprar e acompanhar seus pedidos.',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 20),
                      if (_erro != null) _caixaErro(_erro!),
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
                        validador: validarSenhaLogin,
                        senha: true,
                        acao: TextInputAction.done,
                        aoEnviar: (_) => _entrar(),
                        tamanhoMaximo: 50,
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _carregando ? null : _esqueciSenha,
                          child: const Text(
                            'Esqueci minha senha',
                            style: TextStyle(color: Cores.legitimo),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed:
                              (_carregando || _bloqueado) ? null : _entrar,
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
                              : const Text('Entrar'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: Divider(color: Colors.grey.shade400)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'Novo na Legítimo?',
                      style:
                          TextStyle(color: Colors.grey.shade700, fontSize: 13),
                    ),
                  ),
                  Expanded(child: Divider(color: Colors.grey.shade400)),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 48,
                child: OutlinedButton(
                  onPressed: _carregando ? null : _abrirCadastro,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Cores.legitimo,
                    side: const BorderSide(color: Cores.legitimo),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('Criar sua conta Legítimo'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}