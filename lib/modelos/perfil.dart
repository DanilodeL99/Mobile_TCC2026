import 'package:cloud_firestore/cloud_firestore.dart';
import '../sessao.dart';

// Dados de um usuário guardados no Firestore (coleção "usuarios").
// A senha NÃO fica aqui: ela é do Firebase Authentication.
class Perfil {
  final String id;
  final String nome;
  final String email;
  final String papel; // 'admin' ou 'cliente'

  const Perfil({
    required this.id,
    required this.nome,
    required this.email,
    required this.papel,
  });

  bool get ehAdmin => papel == papelAdmin;
  String get papelTexto => ehAdmin ? 'Administrador' : 'Cliente';

  factory Perfil.doFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Perfil(
      id: doc.id,
      nome: (d['nome'] ?? '').toString(),
      email: (d['email'] ?? '').toString(),
      papel: (d['papel'] ?? papelCliente).toString(),
    );
  }
}
