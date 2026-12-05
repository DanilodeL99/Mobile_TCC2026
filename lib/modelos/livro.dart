import 'package:cloud_firestore/cloud_firestore.dart';

// Tags sugeridas no cadastro e nos filtros da livraria. Um livro pode ter várias.
// Para sugerir uma nova, é só incluir o nome na lista (o admin também pode
// criar tags livres no formulário do livro).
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

// Tipos de produto. "Livro" é físico (paga frete e vai para um endereço);
// "E-book" e "Audiolivro" são digitais (sem frete, entrega imediata na biblioteca).
const List<String> tiposLivro = ['Livro', 'E-book', 'Audiolivro'];
const List<String> formatosEbook = ['PDF', 'EPUB'];
const List<String> formatosAudiolivro = ['MP3', 'M4A'];
const List<String> idiomasLivro = ['Português', 'Inglês', 'Espanhol', 'Outro'];

bool tipoEhDigital(String tipo) => tipo == 'E-book' || tipo == 'Audiolivro';

// 90 vira "1 h 30 min"
String formatarDuracao(int minutos) {
  final horas = minutos ~/ 60;
  final resto = minutos % 60;
  if (horas == 0) return '$resto min';
  if (resto == 0) return '$horas h';
  return '$horas h $resto min';
}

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

// Todas as tags que existem nos livros dados, para montar os filtros:
// primeiro as sugeridas (na ordem da lista), depois as criadas à mão (A a Z).
List<String> tagsDisponiveis(Iterable<Livro> livros) {
  final existentes = <String>{};
  for (final l in livros) {
    existentes.addAll(l.tags);
  }
  final sugeridas = <String>[
    for (final t in categoriasLivro)
      if (existentes.contains(t)) t,
  ];
  final extras = existentes.where((t) => !categoriasLivro.contains(t)).toList()
    ..sort((a, b) => semAcento(a).compareTo(semAcento(b)));
  return [...sugeridas, ...extras];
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
  final List<String> tags; // uma ou mais; a primeira é a principal
  final String tipo; // 'Livro', 'E-book' ou 'Audiolivro'
  final String capa; // link (URL) da imagem da capa
  final String descricao;
  final String editora;
  final int paginas; // 0 = não informado
  final DateTime? criadoEm;

  // contador de vendas (usado em "Mais vendidos"); só muda quando alguém compra
  final int vendidos;

  // só para produtos digitais
  final String formato; // PDF, EPUB, MP3...
  final double tamanhoMb; // 0 = não informado
  final int duracaoMin; // só audiolivro, em minutos
  final String narrador; // só audiolivro
  final String idioma;

  const Livro({
    this.id = '',
    required this.titulo,
    required this.autor,
    required this.preco,
    this.tags = const ['Outros'],
    this.tipo = 'Livro',
    this.capa = '',
    this.descricao = '',
    this.editora = '',
    this.paginas = 0,
    this.criadoEm,
    this.vendidos = 0,
    this.formato = '',
    this.tamanhoMb = 0,
    this.duracaoMin = 0,
    this.narrador = '',
    this.idioma = 'Português',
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
      tags: _lerTags(d),
      tipo: (d['tipo'] ?? 'Livro').toString(),
      capa: (d['capa'] ?? '').toString(),
      descricao: (d['descricao'] ?? '').toString(),
      editora: (d['editora'] ?? '').toString(),
      paginas: (d['paginas'] as num?)?.toInt() ?? 0,
      criadoEm: data is Timestamp ? data.toDate() : null,
      vendidos: (d['vendidos'] as num?)?.toInt() ?? 0,
      formato: (d['formato'] ?? '').toString(),
      tamanhoMb: (d['tamanhoMb'] as num?)?.toDouble() ?? 0,
      duracaoMin: (d['duracaoMin'] as num?)?.toInt() ?? 0,
      narrador: (d['narrador'] ?? '').toString(),
      idioma: (d['idioma'] ?? 'Português').toString(),
    );
  }

  // Converte o Livro no formato que o Firestore guarda
  Map<String, dynamic> paraMapa() {
    return {
      'titulo': titulo,
      'autor': autor,
      'preco': preco,
      'tags': tags,
      // a 1ª tag também vai em "categoria": livros e telas antigas continuam funcionando
      'categoria': categoria,
      'tipo': tipo,
      'capa': capa,
      'descricao': descricao,
      'editora': editora,
      'paginas': paginas,
      'formato': formato,
      'tamanhoMb': tamanhoMb,
      'duracaoMin': duracaoMin,
      'narrador': narrador,
      'idioma': idioma,
      // "vendidos" fica de fora de propósito: só as compras mexem nele
    };
  }

  // Lê as tags do documento. Livros antigos só têm "categoria": viram uma tag.
  static List<String> _lerTags(Map<String, dynamic> d) {
    final bruto = d['tags'];
    if (bruto is List) {
      final lista = bruto
          .map((t) => t.toString().trim())
          .where((t) => t.isNotEmpty)
          .toList();
      if (lista.isNotEmpty) return lista;
    }
    final antiga = (d['categoria'] ?? 'Outros').toString().trim();
    return [antiga.isEmpty ? 'Outros' : antiga];
  }

  // A tag principal (a primeira). Mantém o nome antigo para o resto do app.
  String get categoria => tags.isEmpty ? 'Outros' : tags.first;
  String get tagsTexto => tags.join(' · ');

  // true se o livro tem TODAS as tags escolhidas no filtro (filtro vazio = qualquer livro)
  bool temTodasAsTags(Set<String> escolhidas) {
    for (final t in escolhidas) {
      if (!tags.contains(t)) return false;
    }
    return true;
  }

  bool get ehDigital => tipoEhDigital(tipo);
  bool get ehEbook => tipo == 'E-book';
  bool get ehAudiolivro => tipo == 'Audiolivro';

  String get duracaoTexto => formatarDuracao(duracaoMin);
  String get tamanhoTexto => '${tamanhoMb.toStringAsFixed(1).replaceAll('.', ',')} MB';

  String get precoTexto => formatarPreco(preco);

  String get parcelaTexto {
    return 'em até 10x de ${formatarPreco(preco / 10)} sem juros';
  }

  // Usado pela barra de pesquisa: todas as palavras digitadas precisam
  // aparecer no título, autor, tags, tipo ou editora
  bool combinaCom(String busca) {
    final palavras =
        semAcento(busca).split(' ').where((p) => p.isNotEmpty).toList();
    if (palavras.isEmpty) return true;

    final texto = semAcento('$titulo $autor ${tags.join(' ')} $tipo $editora $narrador');
    for (final palavra in palavras) {
      if (!texto.contains(palavra)) return false;
    }
    return true;
  }
}