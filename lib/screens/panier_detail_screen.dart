import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/donnees_demo.dart';
import '../models/panier.dart';
import '../models/reservation.dart';
import '../widgets/countdown_badge.dart';
import 'reservation_screen.dart';

// [EXIGENCE Navigation + données] Reçoit un objet Panier complet par son constructeur.
class PanierDetailScreen extends StatefulWidget {
  final Panier panier;
  const PanierDetailScreen({super.key, required this.panier});

  @override
  State<PanierDetailScreen> createState() => _PanierDetailScreenState();
}

class _PanierDetailScreenState extends State<PanierDetailScreen> {
  Panier get p => widget.panier;

  void _message(String texte) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(texte)));
  }

  // [EXIGENCE API de l'appareil] url_launcher ouvre une autre application
  // (Google Maps pour l'itinéraire, le téléphone pour l'appel).
  Future<void> _ouvrir(Uri uri, String erreur) async {
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        if (mounted) _message(erreur);
      }
    } catch (_) {
      if (mounted) _message(erreur);
    }
  }

  void _itineraire() => _ouvrir(
        Uri.parse('https://www.google.com/maps/search/?api=1&query='
            '${Uri.encodeComponent(p.adresse)}'),
        'Impossible d\'ouvrir la carte',
      );

  void _appeler() =>
      _ouvrir(Uri.parse('tel:${p.telephone}'), 'Impossible de lancer l\'appel');

  // [EXIGENCE Partage] share_plus ouvre le menu de partage du téléphone (WhatsApp, SMS...).
  Future<void> _partager() async {
    final prix = p.gratuit ? 'offert gratuitement' : '${p.prixReduit.toStringAsFixed(0)} DT au lieu de ${p.prixInitial.toStringAsFixed(0)} DT';
    try {
      await SharePlus.instance.share(ShareParams(
        text: '${p.titre} chez ${p.commerce} : $prix. '
            'Retrait ${p.creneau}, ${p.adresse}. Sauve ce panier avec SauvePanier !',
        subject: p.titre,
      ));
    } catch (_) {
      if (mounted) _message('Le partage n\'est pas disponible ici');
    }
  }

  // [EXIGENCE Navigation avec retour de données] await Navigator.push attend
  // que l'écran Réservation se ferme et récupère la Reservation renvoyée par pop.
  Future<void> _reserver() async {
    final reservation = await Navigator.push<Reservation>(
      context,
      MaterialPageRoute(builder: (_) => ReservationScreen(panier: p)),
    );
    if (reservation == null) return;
    setState(() {
      p.quantite -= reservation.quantite;
      DonneesDemo.reservations.add(reservation);
    });
    if (mounted) {
      _message('Panier réservé ! Retrait ${p.creneau}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final c = p.categorie.color;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panier surprise'),
        actions: [
          IconButton(
            icon: Icon(p.favori ? Icons.favorite : Icons.favorite_border,
                color: p.favori ? Colors.pink : null),
            tooltip: 'Favori',
            onPressed: () => setState(() => p.favori = !p.favori),
          ),
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Partager',
            onPressed: _partager,
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Image du panier + badge prix
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    Container(
                      height: 180,
                      width: double.infinity,
                      color: c.withValues(alpha: 0.15),
                      child: p.image.isEmpty
                          ? Icon(p.categorie.icon, size: 80, color: c)
                          : Image.asset(p.image, fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Icon(p.categorie.icon, size: 80, color: c)),
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Chip(
                        avatar: Icon(p.categorie.icon, size: 18, color: c),
                        label: Text(p.categorie.label),
                      ),
                    ),
                    if (p.gratuit)
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('Don gratuit',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(p.commerce,
                  style: text.titleMedium?.copyWith(color: colors.primary)),
              Text(p.titre,
                  style: text.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(p.description, style: text.bodyLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                      avatar: const Icon(Icons.access_time, size: 18),
                      label: Text('Retrait ${p.creneau}')),
                  Chip(
                      avatar: const Icon(Icons.place, size: 18),
                      label: Text(p.adresse)),
                  if (p.vegetarien)
                    const Chip(
                        avatar: Icon(Icons.eco, size: 18, color: Colors.green),
                        label: Text('Végétarien')),
                ],
              ),
              const SizedBox(height: 12),
              // Compte à rebours (widget réutilisable dans widgets/countdown_badge.dart).
              CountdownBadge(debut: p.debutRetrait, fin: p.finRetrait),
              const SizedBox(height: 16),
              // Prix
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (p.gratuit)
                    Text('Gratuit',
                        style: text.headlineMedium?.copyWith(
                            color: Colors.green, fontWeight: FontWeight.bold))
                  else ...[
                    Text('${p.prixInitial.toStringAsFixed(0)} DT',
                        style: text.titleMedium?.copyWith(
                            decoration: TextDecoration.lineThrough,
                            color: colors.onSurfaceVariant)),
                    const SizedBox(width: 8),
                    Text('${p.prixReduit.toStringAsFixed(0)} DT',
                        style: text.headlineMedium?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.bold)),
                  ],
                  const Spacer(),
                  Text(
                    p.quantite > 0
                        ? '${p.quantite} panier(s) restant(s)'
                        : 'Épuisé',
                    style: TextStyle(
                        color: p.quantite > 0 ? colors.onSurfaceVariant : Colors.red),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // [EXIGENCE Boutons] ElevatedButton + onPressed ; null désactive le bouton
              // quand le panier n'est plus disponible.
              ElevatedButton.icon(
                onPressed: p.disponible ? _reserver : null,
                icon: const Icon(Icons.shopping_bag),
                label: Text(p.disponible ? 'Réserver' : 'Plus disponible'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _itineraire,
                      icon: const Icon(Icons.directions),
                      label: const Text('Itinéraire'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _appeler,
                      icon: const Icon(Icons.call),
                      label: const Text('Appeler'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
