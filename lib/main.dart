import 'package:flutter/material.dart';
import 'screens/role_screen.dart';

void main() => runApp(const SauvePanierApp());

class SauvePanierApp extends StatefulWidget {
  const SauvePanierApp({super.key});

  // Permet à n'importe quel écran de changer le thème
  static void toggleTheme(BuildContext context) {
    context.findAncestorStateOfType<_SauvePanierAppState>()?._toggleTheme();
  }

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  @override
  State<SauvePanierApp> createState() => _SauvePanierAppState();
}

class _SauvePanierAppState extends State<SauvePanierApp> {
  ThemeMode _mode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _mode = _mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  static const _vert = Color(0xFF0F6E56);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SauvePanier',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _vert),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _vert,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: _mode,
      home: const RoleScreen(),
    );
  }
}

// Bouton de bascule clair / sombre, réutilisé dans les AppBar
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(SauvePanierApp.isDark(context)
          ? Icons.light_mode
          : Icons.dark_mode),
      tooltip: 'Changer de thème',
      onPressed: () => SauvePanierApp.toggleTheme(context),
    );
  }
}
