// receita que vem da API
// o que não vier (ou vier com tipo errado) fica null
class Receita {
  final int id;
  final String nome;
  final List<String> ingredientes;
  final List<String> instrucoes;
  final String? imagem;
  final num? tempoPreparo;
  final num? tempoCozimento;
  final num? porcoes;
  final num? avaliacao;
  final List<String> tiposRefeicao;
  final String? culinaria;
  final String? dificuldade;

  Receita({
    required this.id,
    required this.nome,
    required this.ingredientes,
    required this.instrucoes,
    this.imagem,
    this.tempoPreparo,
    this.tempoCozimento,
    this.porcoes,
    this.avaliacao,
    this.tiposRefeicao = const [],
    this.culinaria,
    this.dificuldade,
  });

  factory Receita.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! int) {
      throw const FormatException('Receita sem id válido');
    }

    final nome = json['name'];
    final imagem = json['image'];
    final culinaria = json['cuisine'];
    final dificuldade = json['difficulty'];

    return Receita(
      id: id,
      nome: (nome is String && nome.trim().isNotEmpty)
          ? nome.trim()
          : 'Receita sem nome',
      ingredientes: _paraLista(json['ingredients']),
      instrucoes: _paraLista(json['instructions']),
      imagem: (imagem is String && imagem.isNotEmpty) ? imagem : null,
      tempoPreparo: _paraNum(json['prepTimeMinutes']),
      tempoCozimento: _paraNum(json['cookTimeMinutes']),
      porcoes: _paraNum(json['servings']),
      avaliacao: _paraNum(json['rating']),
      tiposRefeicao: _paraLista(json['mealType']),
      culinaria: culinaria is String && culinaria.isNotEmpty ? culinaria : null,
      dificuldade:
          dificuldade is String && dificuldade.isNotEmpty ? dificuldade : null,
    );
  }

  // mealType é lista, mas deixei aceitar String também
  static List<String> _paraLista(dynamic valor) {
    if (valor is List) {
      return valor.map((e) => e.toString()).toList();
    }
    if (valor is String && valor.isNotEmpty) return [valor];
    return [];
  }

  static num? _paraNum(dynamic valor) => valor is num ? valor : null;

  // soma os dois tempos, se faltar um aparece (parcial) pra não fingir que é 0
  String get tempoTexto {
    if (tempoPreparo == null && tempoCozimento == null) {
      return 'Não informado';
    }
    final total = (tempoPreparo ?? 0) + (tempoCozimento ?? 0);
    final parcial = tempoPreparo == null || tempoCozimento == null;
    return '${total.round()} min${parcial ? ' (parcial)' : ''}';
  }

  String get dificuldadeTexto {
    switch (dificuldade) {
      case 'Easy':
        return 'Fácil';
      case 'Medium':
        return 'Médio';
      case 'Difficult':
        return 'Difícil';
      case null:
        return 'Dificuldade n/d';
      default:
        return dificuldade!;
    }
  }

  String get avaliacaoTexto {
    if (avaliacao == null) return 'Sem avaliação';
    return '${avaliacao!.toStringAsFixed(1).replaceAll('.', ',')} / 5';
  }

  bool get temPorcoes => porcoes != null && porcoes! > 0;
}
