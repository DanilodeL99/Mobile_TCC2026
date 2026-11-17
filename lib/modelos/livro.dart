import 'package:cloud_firestore/cloud_firestore.dart';

// Categorias que aparecem no cadastro e nos chips da livraria.
// Para adicionar uma nova, é só incluir o nome na lista.
const List<String> categoriasLivro = [
  'Ficção',
  'Fantasia',
  'Romance',
  'Terror',
  'Ficção científica',
  'Biografia',
  'Autoajuda',
  'Negócios',
  'Tecnologia',
  'Infantil',
  'Quadrinhos',
  'Outros',
];

const List<String> tiposLivro = ['Livro', 'E-book'];

// Deixa o texto minúsculo e sem acento, para a busca achar "ficcao" em "Ficção"
String semAcento(String texto) {
  const com = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
  const sem = 'aaaaaeeeeiiiiooooouuuucn';
  var resultado = texto.toLowerCase();
  for (var i = 0; i < com.length; i++) {
    resultado = resultado.replaceAll(com[i], sem[i]);
  }
  return resultado;
}

// 49.9 vira "R$ 49,90"
String formatarPreco(double valor) {
  return 'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';
}

class Livro {
  final String id; // id do documento no Firestore ('' = livro ainda não salvo)
  final String titulo;
  final String autor;
  final double preco;
  final String categoria;
  final String tipo; // 'Livro' ou 'E-book'
  final String capa; // link (URL) da imagem da capa
  final String descricao;
  final String editora;
  final int paginas; // 0 = não informado
  final DateTime? criadoEm;

  const Livro({
    this.id = '',
    required this.titulo,
    required this.autor,
    required this.preco,
    this.categoria = 'Outros',
    this.tipo = 'Livro',
    this.capa = '',
    this.descricao = '',
    this.editora = '',
    this.paginas = 0,
    this.criadoEm,
  });

  // Converte um documento do Firestore em Livro
  factory Livro.doFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final data = d['criadoEm'];

    return Livro(
      id: doc.id,
      titulo: (d['titulo'] ?? '').toString(),
      autor: (d['autor'] ?? '').toString(),
      preco: (d['preco'] as num?)?.toDouble() ?? 0,
      categoria: (d['categoria'] ?? 'Outros').toString(),
      tipo: (d['tipo'] ?? 'Livro').toString(),
      capa: (d['capa'] ?? '').toString(),
      descricao: (d['descricao'] ?? '').toString(),
      editora: (d['editora'] ?? '').toString(),
      paginas: (d['paginas'] as num?)?.toInt() ?? 0,
      criadoEm: data is Timestamp ? data.toDate() : null,
    );
  }

  // Converte o Livro no formato que o Firestore guarda
  Map<String, dynamic> paraMapa() {
    return {
      'titulo': titulo,
      'autor': autor,
      'preco': preco,
      'categoria': categoria,
      'tipo': tipo,
      'capa': capa,
      'descricao': descricao,
      'editora': editora,
      'paginas': paginas,
    };
  }

  String get precoTexto => formatarPreco(preco);

  String get parcelaTexto {
    return 'em até 10x de ${formatarPreco(preco / 10)} sem juros';
  }

  // Usado pela barra de pesquisa: todas as palavras digitadas precisam
  // aparecer no título, autor, categoria, tipo ou editora
  bool combinaCom(String busca) {
    final palavras =
        semAcento(busca).split(' ').where((p) => p.isNotEmpty).toList();
    if (palavras.isEmpty) return true;

    final texto = semAcento('$titulo $autor $categoria $tipo $editora');
    for (final palavra in palavras) {
      if (!texto.contains(palavra)) return false;
    }
    return true;
  }
}