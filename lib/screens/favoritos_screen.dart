import 'package:flutter/material.dart';

import '../cores.dart';
import 'package:provider/provider.dart';

import '../providers/favoritos_provider.dart';
import '../widgets/cartao_receita.dart';
import '../widgets/mensagem_estado.dart';
import 'detalhes_screen.dart';

class FavoritosScreen extends StatelessWidget {
  final VoidCallback onExplorar;

  const FavoritosScreen({super.key, required this.onExplorar});

  @override
  Widget build(BuildContext context) {
    final favoritos = context.watch<FavoritosProvider>();
    final itens = favoritos.itens;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Saborê',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: corPrincipal,
            ),
          ),
          const Text('Favoritos', style: TextStyle(fontSize: 18)),
          const Text('Receitas salvas nesta sessão.'),
          const SizedBox(height: 8),
          Expanded(
            child: itens.isEmpty
                ? MensagemEstado(
                    icone: Icons.favorite_border,
                    titulo: 'Nenhum favorito',
                    texto: 'Marque uma receita como favorita para encontrá-la aqui.',
                    botoes: [
                      FilledButton(
                        onPressed: onExplorar,
                        child: const Text('Explorar receitas'),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Toque no coração para remover.'),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView.builder(
                          itemCount: itens.length,
                          itemBuilder: (context, i) {
                            final r = itens[i];
                            return CartaoReceita(
                              receita: r,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => DetalhesScreen(receita: r)),
                              ),
                              acao: IconButton(
                                tooltip: 'Remover dos favoritos',
                                icon: const Icon(Icons.favorite,
                                    color: corPrincipal),
                                onPressed: () => favoritos.alternar(r),
                              ),
                            );
                          },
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
