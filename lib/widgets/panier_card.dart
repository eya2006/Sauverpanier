import 'package:flutter/material.dart';
import '../models/panier.dart';

// [EXIGENCE StatelessWidget] La carte affiche seulement les données reçues ;
// les actions sont des fonctions passées par l'écran parent (callbacks).
class PanierCard extends StatelessWidget {
  final Panier panier;
  final VoidCallback onTap;
  final VoidCallback onDoubleTap;
  final VoidCallback onLongPress;

  const PanierCard({
    super.key,
    required this.panier,
    required this.onTap,
    required this.onDoubleTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final p = panier;
    final c = p.categorie.color;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.outlineVariant),
      ),
      // [EXIGENCE Gestes] InkWell gère onTap, onDoubleTap et onLongPress
      // avec un effet visuel (ondulation) au toucher.
      child: InkWell(
        onTap: onTap,
        onDoubleTap: onDoubleTap,
        onLongPress: onLongPress,
        child: Row(
          children: [
            // Image + badge (Stack)
            // [EXIGENCE Stack] L'image et le badge (« Gratuit », « Plus que 2 ») sont superposés.
            Stack(
              children: [
                Container(
                  width: 96,
                  height: 104,
                  color: c.withValues(alpha: 0.15),
                 child: p.image.isEmpty
                    ? Icon(p.categorie.icon, size: 40, color: c)
                    // [EXIGENCE Image.asset] Photo locale du panier, déclarée dans pubspec.yaml.
                    : Image.asset(
                        p.image,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Icon(p.categorie.icon, size: 40, color: c),
                      ),
                ),
                if (p.gratuit)
                  Positioned(
                    left: 6,
                    top: 6,
                    child: _badge('Gratuit', Colors.green),
                  )
                else if (p.quantite > 0 && p.quantite <= 2)
                  Positioned(
                    left: 6,
                    top: 6,
                    child: _badge('Plus que ${p.quantite}', Colors.red),
                  ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(p.commerce,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        if (p.favori)
                          const Icon(Icons.favorite, color: Colors.pink, size: 18),
                      ],
                    ),
                    Text(p.titre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: colors.onSurfaceVariant)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.access_time, size: 14, color: colors.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Text(p.creneau,
                            style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (p.gratuit)
                          const Text('Don gratuit',
                              style: TextStyle(
                                  color: Colors.green, fontWeight: FontWeight.bold))
                        else ...[
                          Text('${p.prixInitial.toStringAsFixed(0)} DT',
                              style: TextStyle(
                                  fontSize: 12,
                                  decoration: TextDecoration.lineThrough,
                                  color: colors.onSurfaceVariant)),
                          const SizedBox(width: 6),
                          Text('${p.prixReduit.toStringAsFixed(0)} DT',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: colors.primary)),
                        ],
                        const Spacer(),
                        Text(p.quantite > 0 ? '${p.quantite} dispo' : 'Épuisé',
                            style: TextStyle(
                                fontSize: 12,
                                color: p.quantite > 0 ? colors.onSurfaceVariant : Colors.red)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(String texte, Color couleur) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: couleur,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(texte,
          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}
