import 'package:flutter/foundation.dart';

import '../models/receita.dart';

// favoritos ficam só na memória
// usei Map com o id de chave pra não repetir receita
class FavoritosProvider extends ChangeNotifier {
  final Map<int, Receita> _itens = {};

  List<Receita> get itens => _itens.values.toList();

  bool ehFavorita(int id) => _itens.containsKey(id);

  void alternar(Receita receita) {
    if (_itens.containsKey(receita.id)) {
      _itens.remove(receita.id);
    } else {
      _itens[receita.id] = receita;
    }
    notifyListeners();
  }
}
