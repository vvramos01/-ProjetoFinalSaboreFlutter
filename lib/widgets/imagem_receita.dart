import 'package:flutter/material.dart';

import '../cores.dart';

class ImagemReceita extends StatelessWidget {
  final String? url;
  final double? largura;
  final double altura;

  const ImagemReceita({
    super.key,
    required this.url,
    required this.altura,
    this.largura,
  });

  // ícone que aparece se não tiver imagem ou der erro
  Widget _alternativa() {
    return Container(
      width: largura,
      height: altura,
      color: corFundoImagem,
      child: const Icon(Icons.restaurant, size: 36, color: corPrincipal),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (url == null) return _alternativa();
    return Image.network(
      url!,
      width: largura,
      height: altura,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _alternativa(),
      loadingBuilder: (context, child, progresso) {
        if (progresso == null) return child;
        return Container(
          width: largura,
          height: altura,
          color: corFundoImagem,
          child: const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      },
    );
  }
}
