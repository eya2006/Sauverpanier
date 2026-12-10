import 'package:flutter/material.dart';
import '../main.dart';
import 'association_home_screen.dart';
import 'client_home_screen.dart';

enum Profil { client, association }

// [EXIGENCE StatefulWidget] L'écran garde en mémoire le profil choisi (_profil).
class RoleScreen extends StatefulWidget {
  const RoleScreen({super.key});

  @override
  State<RoleScreen> createState() => _RoleScreenState();
}

class _RoleScreenState extends State<RoleScreen> {
  Profil _profil = Profil.client;

  // [EXIGENCE Navigation] Navigator.push ouvre un nouvel écran par-dessus
  // le précédent ; le bouton retour (Navigator.pop) y revient.
  void _continuer() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _profil == Profil.client
            ? const ClientHomeScreen()
            : const AssociationHomeScreen(),
      ),
    );
  }

  Widget _choix({
    required Profil profil,
    required IconData icon,
    required String titre,
    required String sousTitre,
  }) {
    final colors = Theme.of(context).colorScheme;
    final selected = _profil == profil;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        // [EXIGENCE Événements] onTap + setState : le choix change et l'écran se redessine.
        onTap: () => setState(() => _profil = profil),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: selected ? colors.primaryContainer : null,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? colors.primary : colors.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 32, color: colors.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titre,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    Text(sousTitre,
                        style: TextStyle(color: colors.onSurfaceVariant)),
                  ],
                ),
              ),
              if (selected) Icon(Icons.check_circle, color: colors.primary),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(actions: const [ThemeToggleButton()]),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  clipBehavior: Clip.antiAlias,
                  // [EXIGENCE Image.asset] Image locale déclarée dans pubspec.yaml (assets/images/).
                  // errorBuilder affiche une icône si l'image est introuvable.
                  child: Image.asset(
                    'assets/images/logo.png',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.shopping_basket,
                        size: 48,
                        color: colors.onPrimary),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('SauvePanier',
                  textAlign: TextAlign.center,
                  style: text.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('Sauve un repas, fais une bonne action',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.onSurfaceVariant)),
              const SizedBox(height: 32),
              Text('Qui es-tu ?', style: text.titleMedium),
              const SizedBox(height: 12),
              _choix(
                profil: Profil.client,
                icon: Icons.person,
                titre: 'Je suis client',
                sousTitre: 'Je réserve des paniers près de chez moi',
              ),
              _choix(
                profil: Profil.association,
                icon: Icons.storefront,
                titre: 'Je suis une association ou un commerce',
                sousTitre: 'Je publie mes invendus, payants ou en don',
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _continuer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Continuer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
