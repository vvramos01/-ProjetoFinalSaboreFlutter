import 'package:flutter/foundation.dart';

import '../models/receita.dart';
import '../services/receita_service.dart';

enum EstadoLista { carregando, sucesso, erro }

// lista de receitas da tela principal
class ReceitasProvider extends ChangeNotifier {
  final ReceitaService _service;

  List<Receita> _receitas = [];
  EstadoLista _estado = EstadoLista.carregando;
  String _mensagemErro = '';
  bool _buscando = false;

  ReceitasProvider(this._service) {
    carregar();
  }

  List<Receita> get receitas => _receitas;
  EstadoLista get estado => _estado;
  String get mensagemErro => _mensagemErro;

  Future<void> carregar() async {
    // se já tá buscando não deixa buscar de novo
    if (_buscando) return;
    _buscando = true;
    _estado = EstadoLista.carregando;
    notifyListeners();

    try {
      _receitas = await _service.listar();
      _estado = EstadoLista.sucesso;
    } on ReceitaException catch (e) {
      _mensagemErro = e.mensagem;
      _estado = EstadoLista.erro;
    } finally {
      _buscando = false;
      notifyListeners();
    }
  }
}
