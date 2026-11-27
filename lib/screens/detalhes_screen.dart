import 'package:flutter/material.dart';

import '../cores.dart';
import 'package:provider/provider.dart';

import '../models/receita.dart';
import '../providers/favoritos_provider.dart';
import '../widgets/imagem_receita.dart';

// detalhes da receita
// usei o objeto que já veio da lista, ele já tem ingredientes e instruções
// então não precisei chamar /recipes/{id}
class DetalhesScreen extends StatelessWidget {
  final Receita receita;

  const DetalhesScreen({super.key, required this.receita});

  Widget _info(IconData icone, String valor, String rotulo) {
    return Expanded(
      child: Column(
        children: [
          Icon(icone, color: corPrincipal),
          const SizedBox(height: 4),
          Text(valor,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(rotulo, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final favoritos = context.watch<FavoritosProvider>();
    final favorita = favoritos.ehFavorita(receita.id);

    final subtitulo = [
      if (receita.culinaria != null) receita.culinaria!,
      receita.dificuldadeTexto,
      receita.avaliacaoTexto,
    ].join(' • ');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Receita'),
        actions: [
          IconButton(
            tooltip: favorita ? 'Remover dos favoritos' : 'Salvar nos favoritos',
            icon: Icon(
              favorita ? Icons.favorite : Icons.favorite_border,
              color: corPrincipal,
            ),
            onPressed: () => favoritos.alternar(receita),
          ),
        ],
      ),
      body: ListView(
        children: [
          ImagemReceita(url: receita.imagem, altura: 220, largura: double.infinity),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  receita.nome,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(subtitulo),
                if (receita.tiposRefeicao.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: receita.tiposRefeicao
                        .map((t) => Chip(label: Text(t)))
                        .toList(),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    _info(Icons.timer, receita.tempoTexto, 'tempo total'),
                    if (receita.temPorcoes)
                      _info(Icons.people, '${receita.porcoes!.round()}', 'porções'),
                    _info(
                      favorita ? Icons.favorite : Icons.favorite_border,
                      favorita ? 'Salva' : 'Não salva',
                      'nos favoritos',
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('Ingredientes',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (receita.ingredientes.isEmpty)
                  const Text('Ingredientes não informados.')
                else
                  ...receita.ingredientes.map(
                    (ing) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('•  '),
                          Expanded(child: Text(ing)),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                const Text('Modo de preparo',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (receita.instrucoes.isEmpty)
                  const Text('Modo de preparo não informado.')
                else
                  for (int i = 0; i < receita.instrucoes.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 12,
                            backgroundColor: corPrincipal,
                            child: Text('${i + 1}',
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 12)),
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(receita.instrucoes[i])),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
