import 'package:flutter/material.dart';
import 'screens/role_screen.dart';

void main() => runApp(const SauvePanierApp());

// Thème courant, partagé par toute l'application.
// ThemeMode.system : au démarrage, l'app suit le réglage du téléphone.
// [EXIGENCE Thèmes] ValueNotifier : variable observable. Quand sa valeur change,
// les widgets qui l'écoutent (ValueListenableBuilder) se reconstruisent.
final ValueNotifier<ThemeMode> modeTheme = ValueNotifier(ThemeMode.system);

// [EXIGENCE StatelessWidget] Le widget racine n'a pas d'état propre :
// le thème est stocké dans modeTheme, en dehors du widget.
class SauvePanierApp extends StatelessWidget {
  const SauvePanierApp({super.key});

  static const _vert = Color(0xFF0F6E56);

  // Bascule clair / sombre à partir de ce qui est affiché à l'écran
  static void toggleTheme(BuildContext context) {
    modeTheme.value = isDark(context) ? ThemeMode.light : ThemeMode.dark;
  }

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  // Un seul endroit pour définir le thème, clair ou sombre
  static ThemeData _theme(Brightness luminosite) => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _vert,
          brightness: luminosite,
        ),
        useMaterial3: true,
      );

  @override
  Widget build(BuildContext context) {
    // Seul MaterialApp est reconstruit quand le thème change
    // [EXIGENCE Thèmes] MaterialApp reçoit un thème clair (theme), un thème sombre
    // (darkTheme) et le mode actif (themeMode). home = premier écran affiché.
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: modeTheme,
      builder: (context, mode, _) => MaterialApp(
        title: 'SauvePanier',
        debugShowCheckedModeBanner: false,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        themeMode: mode,
        home: const RoleScreen(),
      ),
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
