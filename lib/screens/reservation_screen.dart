import 'package:flutter/material.dart';
import '../models/donnees_demo.dart';
import '../models/panier.dart';
import '../models/reservation.dart';

// [EXIGENCE Formulaire] Choix de la quantité, Checkbox et TextField ;
// l'état (quantité, sac) change avec setState.
class ReservationScreen extends StatefulWidget {
  final Panier panier;
  const ReservationScreen({super.key, required this.panier});

  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  int _quantite = 1;
  bool _sac = true;
  final _noteCtrl = TextEditingController();

  int get _max => widget.panier.quantite < 3 ? widget.panier.quantite : 3;

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  // [EXIGENCE Navigation] Navigator.pop renvoie un objet Reservation à l'écran précédent.
  void _confirmer() {
    Navigator.pop(
      context,
      Reservation(
        panier: widget.panier,
        client: DonneesDemo.moi,
        quantite: _quantite,
        sacReutilisable: _sac,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.panier;
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final total = p.prixReduit * _quantite;

    return Scaffold(
      appBar: AppBar(title: const Text('Réservation')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: p.categorie.color.withValues(alpha: 0.15),
                  child: Icon(p.categorie.icon, color: p.categorie.color),
                ),
                title: Text(p.titre, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${p.commerce}\nRetrait ${p.creneau}'),
                isThreeLine: true,
              ),
              const Divider(),
              const SizedBox(height: 8),
              Text('Nombre de paniers', style: text.titleMedium),
              Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: _quantite > 1 ? () => setState(() => _quantite--) : null,
                    icon: const Icon(Icons.remove),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text('$_quantite', style: text.headlineSmall),
                  ),
                  IconButton.filledTonal(
                    onPressed: _quantite < _max ? () => setState(() => _quantite++) : null,
                    icon: const Icon(Icons.add),
                  ),
                  const SizedBox(width: 12),
                  Text('(max $_max)', style: TextStyle(color: colors.onSurfaceVariant)),
                ],
              ),
              const SizedBox(height: 8),
              // [EXIGENCE Checkbox] onChanged met à jour _sac avec setState.
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _sac,
                onChanged: (v) => setState(() => _sac = v ?? false),
                title: const Text('J\'apporte mon sac réutilisable'),
                secondary: const Icon(Icons.shopping_bag_outlined),
              ),
              TextField(
                controller: _noteCtrl,
                decoration: const InputDecoration(
                  labelText: 'Message pour le commerce (optionnel)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Text('Total', style: text.titleMedium),
                  const Spacer(),
                  Text(p.gratuit ? 'Gratuit' : '${total.toStringAsFixed(0)} DT',
                      style: text.headlineSmall?.copyWith(
                          color: p.gratuit ? Colors.green : colors.primary,
                          fontWeight: FontWeight.bold)),
                ],
              ),
              if (!p.gratuit)
                Text('À payer sur place au moment du retrait.',
                    style: TextStyle(color: colors.onSurfaceVariant)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _max > 0 ? _confirmer : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Confirmer la réservation'),
              ),
              // [EXIGENCE TextButton] Annuler : Navigator.pop sans donnée.
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Annuler'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
