import 'package:flutter/material.dart';

import '../cores.dart';

// usado nas telas de erro, sem resultado e sem favoritos
class MensagemEstado extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String texto;
  final List<Widget> botoes;

  const MensagemEstado({
    super.key,
    required this.icone,
    required this.titulo,
    required this.texto,
    this.botoes = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 56, color: corPrincipal),
            const SizedBox(height: 16),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(texto, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ...botoes.map((b) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: b,
                )),
          ],
        ),
      ),
    );
  }
}
