import 'package:cloud_firestore/cloud_firestore.dart';
import 'livros_servico.dart';
import 'modelos/pedido.dart';

const Duration _limite = Duration(seconds: 15);

// Pedidos ficam na coleção "pedidos" do Firestore
class PedidosServico {
  static final CollectionReference<Map<String, dynamic>> _pedidos =
      FirebaseFirestore.instance.collection('pedidos');

  // Gera o id antes de salvar (assim, tentar de novo nunca duplica o pedido)
  static String novoId() => _pedidos.doc().id;

  static List<Pedido> _ordenar(QuerySnapshot<Map<String, dynamic>> consulta) {
    final lista = consulta.docs.map(Pedido.doFirestore).toList();
    lista.sort((a, b) {
      final dataA = a.criadoEm ?? DateTime.now();
      final dataB = b.criadoEm ?? DateTime.now();
      return dataB.compareTo(dataA);
    });
    return lista;
  }

  // Pedidos de uma pessoa
  static Stream<List<Pedido>> ouvirDoUsuario(String usuarioId) {
    return _pedidos
        .where('usuarioId', isEqualTo: usuarioId)
        .snapshots()
        .map(_ordenar);
  }

  // Todos os pedidos da loja (só o administrador consegue ler)
  static Stream<List<Pedido>> ouvirTodos() {
    return _pedidos.snapshots().map(_ordenar);
  }

  static Future<String?> salvar(Pedido pedido) async {
    try {
      await _pedidos.doc(pedido.id).set(pedido.paraMapa()).timeout(_limite);
      return null;
    } catch (erro) {
      return traduzirErroFirestore(erro);
    }
  }

  // Só o administrador pode mudar a situação do pedido
  static Future<String?> alterarStatus(String id, String status) async {
    try {
      await _pedidos.doc(id).update({'status': status}).timeout(_limite);
      return null;
    } catch (erro) {
      return traduzirErroFirestore(erro);
    }
  }
}
