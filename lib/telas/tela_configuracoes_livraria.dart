import 'package:flutter/material.dart';
import '../cores.dart';

class TelaConfiguracoesLivraria extends StatelessWidget {
  const TelaConfiguracoesLivraria({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: modoEscuroLivraria,
      builder: (context, escuro, _) {
        return Theme(
          data: temaLivraria(
            escuro: escuro,
          ),
          child: Builder(
            builder: (context) {
              final esquema = Theme.of(context).colorScheme;

              return Scaffold(
                appBar: AppBar(
                  title: const Text(
                    'Configurações da loja',
                  ),
                ),
                body: ListView(
                  children: [
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        16,
                        16,
                        8,
                      ),
                      child: Text(
                        'APARÊNCIA',
                        style: TextStyle(
                          color: esquema.onSurfaceVariant,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      child: SwitchListTile(
                        secondary: Icon(
                          escuro ? Icons.dark_mode : Icons.light_mode_outlined,
                          color: Cores.legitimo,
                        ),
                        title: const Text(
                          'Modo escuro',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          escuro
                              ? 'A paleta escura está ativada.'
                              : 'Usar a paleta clara da loja.',
                          style: TextStyle(
                            color: esquema.onSurfaceVariant,
                          ),
                        ),
                        value: escuro,
                        activeThumbColor: Cores.legitimo,
                        onChanged: (valor) {
                          modoEscuroLivraria.value = valor;
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      child: Text(
                        'Alterne entre a paleta clara e escura '
                        'da loja.',
                        style: TextStyle(
                          color: esquema.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
