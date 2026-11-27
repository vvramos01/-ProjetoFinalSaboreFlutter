import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'cores.dart';
import 'providers/favoritos_provider.dart';
import 'providers/receitas_provider.dart';
import 'screens/shell_screen.dart';
import 'services/receita_service.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ReceitaService>(create: (_) => ReceitaService()),
        // já carrega as receitas quando o provider é criado
        ChangeNotifierProvider<ReceitasProvider>(
          create: (ctx) => ReceitasProvider(ctx.read<ReceitaService>()),
        ),
        ChangeNotifierProvider<FavoritosProvider>(
          create: (_) => FavoritosProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Saborê',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: corPrincipal),
          scaffoldBackgroundColor: corFundoTela,
          useMaterial3: true,
        ),
        home: const ShellScreen(),
      ),
    );
  }
}
