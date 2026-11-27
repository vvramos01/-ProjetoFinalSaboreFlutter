import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/receita.dart';

// erro com a mensagem que vai aparecer na tela
class ReceitaException implements Exception {
  final String mensagem;
  ReceitaException(this.mensagem);

  @override
  String toString() => mensagem;
}

class ReceitaService {
  static const _host = 'dummyjson.com';

  final http.Client _client;

  ReceitaService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Receita>> listar() {
    return _buscar(Uri.https(_host, '/recipes', {'limit': '30'}));
  }

  // o Uri.https já converte os espaços e acentos sozinho
  Future<List<Receita>> pesquisar(String termo) {
    return _buscar(Uri.https(_host, '/recipes/search', {'q': termo}));
  }

  Future<List<Receita>> _buscar(Uri uri) async {
    final http.Response resposta;
    try {
      resposta = await _client.get(uri).timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw ReceitaException('A conexão demorou demais. Tente novamente.');
    } catch (_) {
      throw ReceitaException('Verifique sua conexão e tente novamente.');
    }

    if (resposta.statusCode != 200) {
      throw ReceitaException(
          'O servidor não respondeu como esperado (erro ${resposta.statusCode}).');
    }

    try {
      final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
      if (corpo is! Map<String, dynamic> || corpo['recipes'] is! List) {
        throw const FormatException('formato inesperado');
      }
      final lista = corpo['recipes'] as List;
      return lista
          .map((e) => Receita.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      throw ReceitaException(
          'Recebemos uma resposta inválida do servidor. Tente novamente.');
    }
  }
}
