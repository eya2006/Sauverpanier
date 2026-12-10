import 'package:flutter/material.dart';
import 'package:sauvepanier/main.dart';
import 'package:sauvepanier/models/donnees_demo.dart';
import 'package:sauvepanier/models/panier.dart';
import 'package:sauvepanier/widgets/panier_card.dart';
import 'package:sauvepanier/screens/categories_screen.dart';
import 'package:sauvepanier/screens/impact_screen.dart';
import 'package:sauvepanier/screens/panier_detail_screen.dart';

// [EXIGENCE StatefulWidget] L'accueil garde la recherche, les filtres et les paniers masqués.
class ClientHomeScreen extends StatefulWidget {
  const ClientHomeScreen({super.key});

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  String _recherche = '';
  Categorie? _categorie; // null = toutes
  bool _gratuitsSeulement = false;
  bool _favorisSeulement = false;
  final Set<Panier> _masques = {};

  // Getter : recalcule la liste filtrée (texte + catégorie + gratuits + favoris)
  // à chaque reconstruction de l'écran.
  List<Panier> get _paniersVisibles {
    final q = _recherche.toLowerCase();
    return DonneesDemo.paniers.where((p) {
      final texte = p.titre.toLowerCase().contains(q) ||
          p.commerce.toLowerCase().contains(q);
      final cat = _categorie == null || p.categorie == _categorie;
      final gratuit = !_gratuitsSeulement || p.gratuit;
      final favori = !_favorisSeulement || p.favori;
      return texte && cat && gratuit && favori && !_masques.contains(p);
    }).toList();
  }

  // [EXIGENCE Navigation + données] Le Panier est passé au détail par son constructeur.
  // Au retour, setState met à jour l'écran (stock, favoris).
  Future<void> _ouvrirDetail(Panier p) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PanierDetailScreen(panier: p)),
    );
    setState(() {}); // met à jour quantités et favoris au retour
  }

  void _basculerFavori(Panier p) {
    setState(() => p.favori = !p.favori);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(p.favori ? 'Ajouté aux favoris' : 'Retiré des favoris'),
      duration: const Duration(seconds: 1),
    ));
  }

  // Aperçu rapide (appui long) : showModalBottomSheet affiche une feuille en bas de l'écran.
  void _apercu(Panier p) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(p.categorie.icon, color: p.categorie.color, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(p.titre,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(p.description),
            const SizedBox(height: 8),
            Text('${p.commerce} · Retrait ${p.creneau}'),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _ouvrirDetail(p);
                },
                child: const Text('Voir le panier'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _masquer(Panier p) {
    setState(() => _masques.add(p));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('« ${p.titre} » masqué'),
      action: SnackBarAction(
        label: 'Annuler',
        onPressed: () => setState(() => _masques.remove(p)),
      ),
    ));
  }

  // [EXIGENCE Navigation] Navigator.push<Categorie> : l'écran Catégories renvoie
  // la catégorie choisie avec Navigator.pop(context, c).
  Future<void> _ouvrirCategories() async {
    final c = await Navigator.push<Categorie>(
      context,
      MaterialPageRoute(builder: (_) => const CategoriesScreen()),
    );
    if (c != null) setState(() => _categorie = c);
  }

  void _ouvrirImpact() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ImpactScreen(reservations: DonneesDemo.mesReservations),
      ),
    );
  }

  Widget _filtre(String label, Categorie? valeur) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _categorie == valeur,
        onSelected: (_) => setState(() => _categorie = valeur),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final visibles = _paniersVisibles;
    final mesReservations = DonneesDemo.mesReservations;
    final repas = mesReservations.fold<int>(0, (s, r) => s + r.quantite);
    final economie = mesReservations.fold<double>(0, (s, r) => s + r.economie);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SauvePanier',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.grid_view),
            tooltip: 'Catégories',
            onPressed: _ouvrirCategories,
          ),
          IconButton(
            icon: const Icon(Icons.eco),
            tooltip: 'Mon impact',
            onPressed: _ouvrirImpact,
          ),
          const ThemeToggleButton(),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            children: [
              // Bandeau d'impact
              InkWell(
                onTap: _ouvrirImpact,
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.eco, color: colors.onPrimaryContainer, size: 32),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('$repas ${repas == 1 ? 'repas sauvé' : 'repas sauvés'}',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: colors.onPrimaryContainer)),
                            Text('${economie.toStringAsFixed(0)} DT économisés',
                                style: TextStyle(color: colors.onPrimaryContainer)),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: colors.onPrimaryContainer),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Rechercher un commerce ou un panier…',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: colors.surfaceContainerHighest,
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  // [EXIGENCE TextField + onChanged] Chaque lettre tapée met à jour la recherche.
                  onChanged: (v) => setState(() => _recherche = v),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        avatar: const Icon(Icons.volunteer_activism, size: 18),
                        label: const Text('Gratuits'),
                        selected: _gratuitsSeulement,
                        onSelected: (v) => setState(() => _gratuitsSeulement = v),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        avatar: const Icon(Icons.favorite, size: 18),
                        label: const Text('Favoris'),
                        selected: _favorisSeulement,
                        onSelected: (v) => setState(() => _favorisSeulement = v),
                      ),
                    ),
                    _filtre('Tous', null),
                    for (final c in Categorie.values) _filtre(c.label, c),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  'Appui : détail · Double appui : favori · Appui long : aperçu · Balayage : masquer',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
                ),
              ),
              Expanded(
                child: visibles.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.search_off, size: 64, color: colors.outline),
                            const SizedBox(height: 12),
                            const Text('Aucun panier trouvé'),
                            const SizedBox(height: 4),
                            Text('Essaie un autre filtre.',
                                style: TextStyle(color: colors.onSurfaceVariant)),
                          ],
                        ),
                      )
                    // [EXIGENCE ListView] ListView.builder construit seulement les cartes visibles
                    // à l'écran : performant même avec beaucoup de paniers.
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 24),
                        itemCount: visibles.length,
                        itemBuilder: (context, i) {
                          final p = visibles[i];
                          // [EXIGENCE Geste : balayage] Dismissible : balayer la carte vers la gauche la masque.
                          return Dismissible(
                            key: ObjectKey(p),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(
                                color: Colors.grey,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(Icons.visibility_off, color: Colors.white),
                            ),
                            onDismissed: (_) => _masquer(p),
                            // [EXIGENCE Gestes] Appui simple → détail, double appui → favori,
                            // appui long → aperçu rapide (voir InkWell dans PanierCard).
                            child: PanierCard(
                              panier: p,
                              onTap: () => _ouvrirDetail(p),
                              onDoubleTap: () => _basculerFavori(p),
                              onLongPress: () => _apercu(p),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


