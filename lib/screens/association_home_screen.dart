import 'package:flutter/material.dart';
import '../main.dart';
import '../models/donnees_demo.dart';
import '../models/panier.dart';
import '../models/reservation.dart';
import 'publier_panier_screen.dart';

// [EXIGENCE StatefulWidget] Le tableau de bord change quand on publie,
// coche une réservation ou retire un panier.
class AssociationHomeScreen extends StatefulWidget {
  const AssociationHomeScreen({super.key});

  @override
  State<AssociationHomeScreen> createState() => _AssociationHomeScreenState();
}

class _AssociationHomeScreenState extends State<AssociationHomeScreen> {
  final String _nom = DonneesDemo.association;

  List<Panier> get _mesPaniers =>
      DonneesDemo.paniers.where((p) => p.commerce == _nom).toList();

  List<Reservation> get _mesReservations => DonneesDemo.reservations
      .where((r) => r.panier.commerce == _nom)
      .toList();

  // [EXIGENCE Navigation avec retour de données] Récupère le Panier créé
  // par le formulaire (Navigator.pop) et l'ajoute à la liste.
  Future<void> _publier() async {
    final panier = await Navigator.push<Panier>(
      context,
      MaterialPageRoute(
        builder: (_) => PublierPanierScreen(
          commerce: _nom,
          adresse: DonneesDemo.adresseAssociation,
          telephone: '+21671000003',
        ),
      ),
    );
    if (panier == null) return;
    setState(() => DonneesDemo.paniers.insert(0, panier));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('« ${panier.titre} » est publié')),
      );
    }
  }

  void _basculerRetrait(Reservation r) {
    setState(() {
      r.statut = r.statut == StatutReservation.retire
          ? StatutReservation.enAttente
          : StatutReservation.retire;
    });
  }

  void _retirerPanier(Panier p) {
    setState(() => DonneesDemo.paniers.remove(p));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('« ${p.titre} » retiré'),
        action: SnackBarAction(
          label: 'Annuler',
          onPressed: () => setState(() => DonneesDemo.paniers.insert(0, p)),
        ),
      ),
    );
  }

  Widget _compteur(String valeur, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(valeur,
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold, color: color)),
            Text(label, style: TextStyle(color: color)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final paniers = _mesPaniers;
    final reservations = _mesReservations;
    final retires =
        reservations.where((r) => r.statut == StatutReservation.retire).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Espace association'),
        actions: const [ThemeToggleButton()],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              Text('Bonjour, $_nom',
                  style: text.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              Text('Voici l\'activité de vos paniers aujourd\'hui.',
                  style: TextStyle(color: colors.onSurfaceVariant)),
              const SizedBox(height: 16),
              Row(
                children: [
                  _compteur('${paniers.length}', 'publiés', Colors.teal),
                  const SizedBox(width: 8),
                  _compteur('${reservations.length}', 'réservés', Colors.orange),
                  const SizedBox(width: 8),
                  _compteur('$retires', 'retirés', Colors.indigo),
                ],
              ),
              const SizedBox(height: 24),
              Text('Réservations', style: text.titleMedium),
              Text('Coche ou double-appuie quand le panier est retiré.',
                  style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
              const SizedBox(height: 8),
              if (reservations.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Aucune réservation pour le moment.'),
                ),
              for (final r in reservations)
                Card(
                  // [EXIGENCE Geste : double appui] Double appui sur une réservation = « retiré ».
                  child: InkWell(
                    onDoubleTap: () => _basculerRetrait(r),
                    child: CheckboxListTile(
                      value: r.statut == StatutReservation.retire,
                      onChanged: (_) => _basculerRetrait(r),
                      secondary: CircleAvatar(child: Text(r.client[0])),
                      title: Text('${r.client} · ${r.quantite} panier(s)'),
                      subtitle: Text(r.panier.titre),
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              Text('Mes paniers publiés', style: text.titleMedium),
              Text('Balaye un panier vers la gauche pour le retirer.',
                  style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
              const SizedBox(height: 8),
              for (final p in paniers)
                // [EXIGENCE Geste : balayage] Balayer un panier publié le retire,
                // avec un bouton Annuler dans le SnackBar.
                Dismissible(
                  key: ObjectKey(p),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) => _retirerPanier(p),
                  child: Card(
                    child: ListTile(
                      leading: Icon(p.categorie.icon, color: p.categorie.color),
                      title: Text(p.titre),
                      subtitle: Text('Retrait ${p.creneau} · ${p.quantite} restant(s)'),
                      trailing: Text(
                        p.gratuit ? 'Don' : '${p.prixReduit.toStringAsFixed(0)} DT',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: p.gratuit ? Colors.green : colors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _publier,
        icon: const Icon(Icons.add),
        label: const Text('Publier un panier'),
      ),
    );
  }
}
