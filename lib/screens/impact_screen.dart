import 'package:flutter/material.dart';
import '../models/panier.dart';
import '../models/reservation.dart';
import '../widgets/stat_card.dart';

// [EXIGENCE StatelessWidget] Reçoit la liste des réservations et calcule les totaux.
class ImpactScreen extends StatelessWidget {
  final List<Reservation> reservations;
  const ImpactScreen({super.key, required this.reservations});

  Widget _badge(BuildContext context, IconData icon, String titre, bool obtenu) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 140,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: obtenu ? Colors.amber.withValues(alpha: 0.15) : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(obtenu ? icon : Icons.lock_outline,
              size: 32, color: obtenu ? Colors.amber.shade800 : colors.outline),
          const SizedBox(height: 6),
          Text(titre,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: obtenu ? null : colors.outline)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final repas = reservations.fold<int>(0, (s, r) => s + r.quantite);
    final economie = reservations.fold<double>(0, (s, r) => s + r.economie);
    final co2 = reservations.fold<double>(0, (s, r) => s + r.co2Evite);
    final dons = reservations.where((r) => r.panier.gratuit).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Mon impact')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: colors.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Icon(Icons.eco, size: 48, color: colors.onPrimaryContainer),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          repas == 0
                              ? 'Réserve ton premier panier pour commencer à sauver des repas.'
                              : 'Bravo ! Tu as sauvé $repas repas du gaspillage.',
                          style: text.titleMedium
                              ?.copyWith(color: colors.onPrimaryContainer),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // [EXIGENCE GridView] Grille de 2 colonnes pour les 4 statistiques.
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.6,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  StatCard(icon: Icons.restaurant, value: repas.toDouble(), label: 'Repas sauvés', color: Colors.green),
                  StatCard(icon: Icons.savings, value: economie, unite: ' DT', label: 'Économisés', color: Colors.orange),
                  StatCard(icon: Icons.cloud_done, value: co2, unite: ' kg', decimales: 1, label: 'CO₂ évité', color: Colors.blue),
                  StatCard(icon: Icons.volunteer_activism, value: dons.toDouble(), label: 'Dons reçus', color: Colors.pink),
                ],
              ),
              const SizedBox(height: 24),
              Text('Mes badges', style: text.titleMedium),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _badge(context, Icons.emoji_events, 'Premier panier', repas >= 1),
                  _badge(context, Icons.local_fire_department, '5 repas sauvés', repas >= 5),
                  _badge(context, Icons.workspace_premium, '10 repas sauvés', repas >= 10),
                  _badge(context, Icons.public, '10 kg de CO₂ évités', co2 >= 10),
                ],
              ),
              const SizedBox(height: 24),
              Text('Historique', style: text.titleMedium),
              const SizedBox(height: 8),
              if (reservations.isEmpty)
                const Text('Aucune réservation pour le moment.'),
              for (final r in reservations.reversed)
                ListTile(
                  leading: Icon(r.panier.categorie.icon, color: r.panier.categorie.color),
                  title: Text(r.panier.titre),
                  subtitle: Text('${r.panier.commerce} · ${r.quantite} panier(s)'),
                  trailing: Text(r.panier.gratuit
                      ? 'Don'
                      : '${r.total.toStringAsFixed(0)} DT'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
