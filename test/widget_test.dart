import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pesquisa_receitas/models/receita.dart';
import 'package:pesquisa_receitas/providers/favoritos_provider.dart';
import 'package:pesquisa_receitas/screens/pesquisa_screen.dart';
import 'package:pesquisa_receitas/services/receita_service.dart';
import 'package:provider/provider.dart';

// serviço de mentira pra testar sem internet
class ServicoFalso extends ReceitaService {
  final List<String> termos = [];
  Future<List<Receita>> Function(String termo) resposta = (_) async => [];

  @override
  Future<List<Receita>> pesquisar(String termo) {
    termos.add(termo);
    return resposta(termo);
  }
}

Receita receitaTeste([int id = 1, String nome = 'Bolo de cenoura clássico']) {
  return Receita(
    id: id,
    nome: nome,
    ingredientes: ['Cenoura', 'Farinha'],
    instrucoes: ['Misture tudo', 'Asse'],
  );
}

Future<void> abrirPesquisa(WidgetTester tester, ServicoFalso servico) {
  return tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<ReceitaService>.value(value: servico),
        ChangeNotifierProvider<FavoritosProvider>(
            create: (_) => FavoritosProvider()),
      ],
      child: const MaterialApp(home: PesquisaScreen()),
    ),
  );
}

void main() {
  group('campo de pesquisa', () {
    testWidgets('recusa consulta vazia', (tester) async {
      final servico = ServicoFalso();
      await abrirPesquisa(tester, servico);
      await tester.tap(find.text('Pesquisar'));
      await tester.pump();

      expect(find.textContaining('O campo está vazio'), findsOneWidget);
      expect(find.textContaining('Pesquisando por'), findsNothing);
      expect(servico.termos, isEmpty);
    });

    testWidgets('recusa consulta só com espaços', (tester) async {
      final servico = ServicoFalso();
      await abrirPesquisa(tester, servico);
      await tester.enterText(find.byType(TextField), '    ');
      await tester.tap(find.text('Pesquisar'));
      await tester.pump();

      expect(find.textContaining('apenas espaços'), findsOneWidget);
      expect(servico.termos, isEmpty);
    });

    testWidgets('trata espaços, mostra feedback e depois os resultados',
        (tester) async {
      final servico = ServicoFalso();
      final completer = Completer<List<Receita>>();
      servico.resposta = (_) => completer.future;

      await abrirPesquisa(tester, servico);
      await tester.enterText(find.byType(TextField), '  bolo   de  cenoura ');
      await tester.tap(find.text('Pesquisar'));
      await tester.pump();

      // carregando
      expect(find.text('Pesquisando por: “bolo de cenoura”'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(servico.termos, ['bolo de cenoura']);

      completer.complete([receitaTeste()]);
      await tester.pumpAndSettle();

      expect(find.text('Resultados para “bolo de cenoura”'), findsOneWidget);
      expect(find.text('Bolo de cenoura clássico'), findsOneWidget);
    });

    testWidgets('permite corrigir e pesquisar de novo', (tester) async {
      final servico = ServicoFalso();
      servico.resposta = (_) async => [receitaTeste()];

      await abrirPesquisa(tester, servico);
      await tester.enterText(find.byType(TextField), 'bolo');
      await tester.tap(find.text('Pesquisar'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'pizza');
      await tester.tap(find.text('Pesquisar'));
      await tester.pumpAndSettle();

      expect(servico.termos, ['bolo', 'pizza']);
      expect(find.text('Resultados para “pizza”'), findsOneWidget);
    });

    testWidgets('mostra tela de sem resultados', (tester) async {
      final servico = ServicoFalso(); // já volta lista vazia
      await abrirPesquisa(tester, servico);
      await tester.enterText(find.byType(TextField), 'zzzz987');
      await tester.tap(find.text('Pesquisar'));
      await tester.pumpAndSettle();

      expect(find.text('Nenhum resultado'), findsOneWidget);
      expect(find.text('Alterar pesquisa'), findsOneWidget);
      expect(find.text('Ver todas as receitas'), findsOneWidget);
    });

    testWidgets('mostra erro com nova tentativa, diferente de sem resultados',
        (tester) async {
      final servico = ServicoFalso();
      servico.resposta = (_) => throw ReceitaException('Sem conexão.');

      await abrirPesquisa(tester, servico);
      await tester.enterText(find.byType(TextField), 'bolo');
      await tester.tap(find.text('Pesquisar'));
      await tester.pumpAndSettle();

      expect(find.text('Não foi possível pesquisar.'), findsOneWidget);
      expect(find.text('Tentar novamente'), findsOneWidget);
      expect(find.text('Nenhum resultado'), findsNothing);
    });

    testWidgets('botão Limpar volta ao estado inicial', (tester) async {
      final servico = ServicoFalso();
      servico.resposta = (_) async => [receitaTeste()];

      await abrirPesquisa(tester, servico);
      await tester.enterText(find.byType(TextField), 'bolo');
      await tester.tap(find.text('Pesquisar'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Limpar'));
      await tester.pump();

      expect(find.textContaining('Resultados para'), findsNothing);
      expect(
          find.text('Você pode buscar por parte do nome da receita.'),
          findsOneWidget);
    });
  });

  group('favoritos', () {
    test('não duplica e remove', () {
      final favoritos = FavoritosProvider();
      final r = receitaTeste(5);

      favoritos.alternar(r);
      expect(favoritos.itens.length, 1);
      expect(favoritos.ehFavorita(5), isTrue);

      favoritos.alternar(r);
      expect(favoritos.itens, isEmpty);
    });
  });

  group('modelo Receita', () {
    test('lê rating inteiro, mealType como String e tempos ausentes', () {
      final r = Receita.fromJson({
        'id': 1,
        'name': 'Teste',
        'rating': 5,
        'mealType': 'Dinner',
      });
      expect(r.avaliacao, 5);
      expect(r.tiposRefeicao, ['Dinner']);
      expect(r.ingredientes, isEmpty);
      expect(r.tempoTexto, 'Não informado');
    });

    test('tempo parcial não vira zero escondido', () {
      final r = Receita.fromJson({
        'id': 2,
        'name': 'Teste',
        'prepTimeMinutes': 15,
      });
      expect(r.tempoTexto, '15 min (parcial)');
    });

    test('soma tempos quando os dois existem', () {
      final r = Receita.fromJson({
        'id': 3,
        'name': 'Teste',
        'prepTimeMinutes': 15,
        'cookTimeMinutes': 20,
      });
      expect(r.tempoTexto, '35 min');
    });
  });
}
