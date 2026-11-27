import 'package:flutter/material.dart';

import '../cores.dart';
import 'package:provider/provider.dart';

import '../providers/receitas_provider.dart';
import '../widgets/cartao_receita.dart';
import '../widgets/mensagem_estado.dart';
import 'detalhes_screen.dart';
import 'pesquisa_screen.dart';

// tela principal
class ExplorarScreen extends StatefulWidget {
  const ExplorarScreen({super.key});

  @override
  State<ExplorarScreen> createState() => _ExplorarScreenState();
}

class _ExplorarScreenState extends State<ExplorarScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _abrirPesquisa() {
    final termo = _controller.text.trim();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PesquisaScreen(termoInicial: termo)),
    );
  }

  Widget _corpoLista(ReceitasProvider prov) {
    switch (prov.estado) {
      case EstadoLista.carregando:
        return const Center(child: CircularProgressIndicator());
      case EstadoLista.erro:
        return MensagemEstado(
          icone: Icons.error_outline,
          titulo: 'Não foi possível carregar as receitas.',
          texto: prov.mensagemErro,
          botoes: [
            FilledButton(
              onPressed: prov.carregar,
              child: const Text('Tentar novamente'),
            ),
          ],
        );
      case EstadoLista.sucesso:
        if (prov.receitas.isEmpty) {
          return const MensagemEstado(
            icone: Icons.restaurant_menu,
            titulo: 'Nenhuma receita disponível',
            texto: 'A API não retornou receitas agora.',
          );
        }
        return ListView.builder(
          itemCount: prov.receitas.length,
          itemBuilder: (context, i) {
            final r = prov.receitas[i];
            return CartaoReceita(
              receita: r,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DetalhesScreen(receita: r)),
              ),
            );
          },
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ReceitasProvider>();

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
          const Text('Receitas', style: TextStyle(fontSize: 18)),
          const SizedBox(height: 8),
          const Text('Pesquise uma receita pelo nome.'),
          const SizedBox(height: 8),
          TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _abrirPesquisa(),
            decoration: const InputDecoration(
              hintText: 'Buscar pelo nome',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _abrirPesquisa,
              child: const Text('Buscar receitas'),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Receitas disponíveis',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const Text('Selecione uma receita para ver o preparo.'),
          const SizedBox(height: 8),
          Expanded(child: _corpoLista(prov)),
        ],
      ),
    );
  }
}
