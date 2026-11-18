import 'package:flutter/material.dart';
import '../cores.dart';
import '../sessao.dart';
import '../usuarios_servico.dart';
import '../validadores.dart';
import '../acesso.dart';

// Só o administrador: cria a conta de outra pessoa (cliente ou administrador)
class TelaNovoUsuario extends StatefulWidget {
  const TelaNovoUsuario({super.key});

  @override
  State<TelaNovoUsuario> createState() => _TelaNovoUsuarioState();
}

class _TelaNovoUsuarioState extends State<TelaNovoUsuario> {
  final _form = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();

  String _papel = papelCliente;
  bool _verSenha = false;
  bool _salvando = false;

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _criar() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _salvando = true);

    final erro = await UsuariosServico.criar(
      nome: _nome.text.trim(),
      email: _email.text.trim(),
      senha: _senha.text,
      papel: _papel,
    );
    if (!mounted) return;
    setState(() => _salvando = false);

    if (erro != null) {
      avisar(context, erro);
      return;
    }
    Navigator.pop(context, true);
  }

  InputDecoration _decoracao(String rotulo, {Widget? sufixo}) {
    return InputDecoration(
      labelText: rotulo,
      border: const OutlineInputBorder(),
      suffixIcon: sufixo,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: temaLivraria(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Cores.legitimo,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          title: const Text('Novo usuário', style: TextStyle(fontSize: 18)),
        ),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _nome,
                decoration: _decoracao('Nome'),
                textCapitalization: TextCapitalization.words,
                validator: validarNome,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _email,
                decoration: _decoracao('E-mail'),
                keyboardType: TextInputType.emailAddress,
                validator: validarEmail,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _senha,
                obscureText: !_verSenha,
                decoration: _decoracao(
                  'Senha inicial',
                  sufixo: IconButton(
                    onPressed: () => setState(() => _verSenha = !_verSenha),
                    icon: Icon(_verSenha ? Icons.visibility_off : Icons.visibility),
                  ),
                ),
                validator: validarSenha,
              ),
              const SizedBox(height: 6),
              const Text(
                'Mínimo de 8 caracteres, com letra e número. A pessoa pode trocar a senha '
                'depois, em "Esqueci minha senha".',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 18),
              const Text('Tipo de conta',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment<String>(
                      value: papelCliente,
                      icon: Icon(Icons.person_outline),
                      label: Text('Cliente'),
                    ),
                    ButtonSegment<String>(
                      value: papelAdmin,
                      icon: Icon(Icons.admin_panel_settings_outlined),
                      label: Text('Administrador'),
                    ),
                  ],
                  selected: {_papel},
                  onSelectionChanged: (escolha) =>
                      setState(() => _papel = escolha.first),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _salvando ? null : _criar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Cores.legitimo,
                    foregroundColor: Colors.white,
                  ),
                  child: _salvando
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white),
                        )
                      : const Text('Criar usuário'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
