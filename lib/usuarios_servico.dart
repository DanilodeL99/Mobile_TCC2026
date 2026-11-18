import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'autenticacao.dart';
import 'livros_servico.dart';
import 'modelos/perfil.dart';

const Duration _limite = Duration(seconds: 15);

// Funções do administrador para cuidar dos usuários
class UsuariosServico {
  static final CollectionReference<Map<String, dynamic>> _usuarios =
      FirebaseFirestore.instance.collection('usuarios');

  // Lista de todos os usuários (só o administrador consegue ler)
  static Stream<List<Perfil>> ouvir() {
    return _usuarios.snapshots().map((consulta) {
      final lista = consulta.docs.map(Perfil.doFirestore).toList();
      lista.sort((a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()));
      return lista;
    });
  }

  // Promove um cliente a administrador (ou o contrário)
  static Future<String?> alterarPapel(String id, String papel) async {
    try {
      await _usuarios.doc(id).update({'papel': papel}).timeout(_limite);
      return null;
    } catch (erro) {
      return traduzirErroFirestore(erro);
    }
  }

  // Segundo "app" do Firebase, usado só para criar contas
  static Future<FirebaseApp> _obterAppExtra() async {
    try {
      return Firebase.app('criador');
    } catch (_) {
      return Firebase.initializeApp(
        name: 'criador',
        options: Firebase.app().options,
      );
    }
  }

  // Cria a conta de outra pessoa SEM tirar o administrador do login.
  // Truque: o cadastro roda em um segundo "app" do Firebase, que é descartado no final.
  static Future<String?> criar({
    required String nome,
    required String email,
    required String senha,
    required String papel,
  }) async {
    FirebaseApp? appExtra;

    try {
      appExtra = await _obterAppExtra();

      final auth = FirebaseAuth.instanceFor(app: appExtra);
      final credencial = await auth
          .createUserWithEmailAndPassword(email: email, password: senha)
          .timeout(_limite);

      final novo = credencial.user;
      if (novo == null) return 'Não foi possível criar a conta.';

      try {
        await novo.updateDisplayName(nome);
      } catch (_) {
        // o nome também fica no perfil do Firestore
      }

      // quem grava o perfil é o administrador (instância principal, logada)
      await _usuarios.doc(novo.uid).set({
        'nome': nome,
        'email': email,
        'papel': papel,
        'criadoEm': FieldValue.serverTimestamp(),
      }).timeout(_limite);

      await auth.signOut();
      return null;
    } catch (erro) {
      if (erro is FirebaseException && erro.plugin == 'cloud_firestore') {
        return traduzirErroFirestore(erro);
      }
      return traduzirErroAuth(erro);
    } finally {
      try {
        await appExtra?.delete();
      } catch (_) {
        // sem problema se não conseguir apagar
      }
    }
  }
}
