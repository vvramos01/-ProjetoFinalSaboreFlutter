import 'package:flutter/material.dart';

import 'explorar_screen.dart';
import 'favoritos_screen.dart';

// controla a barra de baixo (Explorar e Favoritos)
class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _indice = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack pra não perder a rolagem de cada aba
      body: SafeArea(
        child: IndexedStack(
          index: _indice,
          children: [
            const ExplorarScreen(),
            FavoritosScreen(onExplorar: () => setState(() => _indice = 0)),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: (i) => setState(() => _indice = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.explore), label: 'Explorar'),
          NavigationDestination(icon: Icon(Icons.favorite), label: 'Favoritos'),
        ],
      ),
    );
  }
}
