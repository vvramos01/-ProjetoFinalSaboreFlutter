import 'package:flutter/material.dart';

import '../models/receita.dart';
import 'imagem_receita.dart';

class CartaoReceita extends StatelessWidget {
  final Receita receita;
  final VoidCallback onTap;
  final Widget? acao; // coração dos favoritos

  const CartaoReceita({
    super.key,
    required this.receita,
    required this.onTap,
    this.acao,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            ImagemReceita(url: receita.imagem, largura: 100, altura: 100),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      receita.nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text('${receita.tempoTexto} • ${receita.dificuldadeTexto}'),
                    const SizedBox(height: 2),
                    Text(receita.avaliacaoTexto),
                  ],
                ),
              ),
            ),
            if (acao != null) acao!,
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}
