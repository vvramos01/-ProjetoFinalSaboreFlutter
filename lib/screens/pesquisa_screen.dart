import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/receita.dart';
import '../services/receita_service.dart';
import '../widgets/cartao_receita.dart';
import '../widgets/mensagem_estado.dart';
import 'detalhes_screen.dart';

enum _Fase { inicial, carregando, erro, vazio, resultados }

// tela de pesquisa
// a validação é a da atividade 02, só que agora pesquisa na API de verdade
class PesquisaScreen extends StatefulWidget {
  final String termoInicial;

  const PesquisaScreen({super.key, this.termoInicial = ''});

  @override
  State<PesquisaScreen> createState() => _PesquisaScreenState();
}

class _PesquisaScreenState extends State<PesquisaScreen> {
  static const String msgVazio =
      'O campo está vazio. Digite o nome da receita, por exemplo: bolo de cenoura.';
  static const String msgSoEspacos =
      'A pesquisa contém apenas espaços. Digite o nome da receita, por exemplo: bolo de cenoura.';

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();

  _Fase _fase = _Fase.inicial;
  String? _erro; // erro do campo (vazio etc)
  String? _termo; // termo que foi pesquisado
  String _mensagemErro = ''; // erro da API/rede
  List<Receita> _resultados = [];

  @override
  void initState() {
    super.initState();
    // se digitou na tela principal já pesquisa direto
    final inicial = _normalizar(widget.termoInicial);
    if (inicial.isNotEmpty) {
      _controller.text = inicial;
      WidgetsBinding.instance.addPostFrameCallback((_) => _pesquisar());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  // tira espaço das pontas e deixa só um espaço entre as palavras
  String _normalizar(String texto) =>
      texto.trim().replaceAll(RegExp(r'\s+'), ' ');

  Future<void> _pesquisar() async {
    // evita clicar duas vezes enquanto carrega
    if (_fase == _Fase.carregando) return;

    final bruto = _controller.text;
    final termo = _normalizar(bruto);

    // campo vazio ou só espaço: não pesquisa
    if (termo.isEmpty) {
      setState(() {
        _erro = bruto.isEmpty ? msgVazio : msgSoEspacos;
        _termo = null;
        _resultados = [];
        _fase = _Fase.inicial;
      });
      _focus.requestFocus();
      return;
    }

    final service = context.read<ReceitaService>();

    // termo ok: coloca o texto já tratado no campo e pesquisa
    _controller.value = TextEditingValue(
      text: termo,
      selection: TextSelection.collapsed(offset: termo.length),
    );
    setState(() {
      _erro = null;
      _termo = termo;
      _fase = _Fase.carregando;
    });

    try {
      final lista = await service.pesquisar(termo);
      if (!mounted) return;
      setState(() {
        _resultados = lista;
        _fase = lista.isEmpty ? _Fase.vazio : _Fase.resultados;
      });
    } on ReceitaException catch (e) {
      if (!mounted) return;
      setState(() {
        _mensagemErro = e.mensagem;
        _fase = _Fase.erro;
      });
    }
  }

  void _limpar() {
    if (_fase == _Fase.carregando) return;
    _controller.clear();
    setState(() {
      _erro = null;
      _termo = null;
      _resultados = [];
      _fase = _Fase.inicial;
    });
    _focus.requestFocus();
  }

  // volta pro campo sem apagar o texto, pra corrigir
  void _alterarPesquisa() {
    setState(() {
      _termo = null;
      _fase = _Fase.inicial;
    });
    _focus.requestFocus();
  }

  Widget _corpo() {
    switch (_fase) {
      case _Fase.inicial:
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Você pode buscar por parte do nome da receita.',
              textAlign: TextAlign.center,
            ),
          ),
        );
      case _Fase.carregando:
        return const Center(child: CircularProgressIndicator());
      case _Fase.erro:
        return MensagemEstado(
          icone: Icons.error_outline,
          titulo: 'Não foi possível pesquisar.',
          texto: _mensagemErro,
          botoes: [
            FilledButton(
              onPressed: _pesquisar,
              child: const Text('Tentar novamente'),
            ),
          ],
        );
      case _Fase.vazio:
        return MensagemEstado(
          icone: Icons.search_off,
          titulo: 'Nenhum resultado',
          texto:
              'Não encontramos receitas para “$_termo”.\nTente outro termo.',
          botoes: [
            FilledButton(
              onPressed: _alterarPesquisa,
              child: const Text('Alterar pesquisa'),
            ),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Ver todas as receitas'),
            ),
          ],
        );
      case _Fase.resultados:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Toque na receita para ver o preparo.'),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: _resultados.length,
                itemBuilder: (context, i) {
                  final r = _resultados[i];
                  return CartaoReceita(
                    receita: r,
                    // com push a pesquisa continua igual quando volta
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => DetalhesScreen(receita: r)),
                    ),
                  );
                },
              ),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final carregando = _fase == _Fase.carregando;
    final mostrarBanner = carregando || _fase == _Fase.resultados;

    return Scaffold(
      appBar: AppBar(title: const Text('Pesquisar receitas')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Qual receita você procura?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                focusNode: _focus,
                readOnly: carregando,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _pesquisar(),
                onChanged: (_) {
                  if (_erro != null) setState(() => _erro = null);
                },
                decoration: InputDecoration(
                  labelText: 'Nome da receita',
                  hintText: 'Ex.: bolo de cenoura',
                  helperText:
                      'Use ao menos uma letra ou número. Espaços extras são ignorados.',
                  errorText: _erro,
                  errorMaxLines: 3,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.restaurant_menu),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: carregando ? null : _pesquisar,
                      icon: const Icon(Icons.search),
                      label: const Text('Pesquisar'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: carregando ? null : _limpar,
                    child: const Text('Limpar'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (mostrarBanner)
                Semantics(
                  liveRegion: true,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cores.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      carregando
                          ? 'Pesquisando por: “$_termo”'
                          : 'Resultados para “$_termo”',
                      style: TextStyle(color: cores.onPrimaryContainer),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Expanded(child: _corpo()),
            ],
          ),
        ),
      ),
    );
  }
}
