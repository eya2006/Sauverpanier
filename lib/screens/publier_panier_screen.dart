import 'package:flutter/material.dart';
import '../models/panier.dart';

// [EXIGENCE Formulaire] TextField, ChoiceChip, Radio, Checkbox, boutons.
class PublierPanierScreen extends StatefulWidget {
  final String commerce;
  final String adresse;
  final String telephone;

  const PublierPanierScreen({
    super.key,
    required this.commerce,
    required this.adresse,
    required this.telephone,
  });

  @override
  State<PublierPanierScreen> createState() => _PublierPanierScreenState();
}

class _PublierPanierScreenState extends State<PublierPanierScreen> {
  final _titreCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _valeurCtrl = TextEditingController();
  final _prixCtrl = TextEditingController();
  final _quantiteCtrl = TextEditingController(text: '1');

  TypePrix _type = TypePrix.payant;
  Categorie _categorie = Categorie.platsPrepares;
  bool _vegetarien = false;
  int _dureeHeures = 2;
  String? _erreur;

  @override
  // Les TextEditingController sont libérés pour éviter les fuites mémoire.
  void dispose() {
    _titreCtrl.dispose();
    _descCtrl.dispose();
    _valeurCtrl.dispose();
    _prixCtrl.dispose();
    _quantiteCtrl.dispose();
    super.dispose();
  }

  double? _nombre(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '.'));

  // Validation des champs : si une erreur est trouvée, elle s'affiche et on s'arrête.
  // Sinon, le nouveau Panier est renvoyé à l'espace association avec Navigator.pop.
  void _publier() {
    final valeur = _nombre(_valeurCtrl);
    final prix = _type == TypePrix.gratuit ? 0.0 : _nombre(_prixCtrl);
    final quantite = int.tryParse(_quantiteCtrl.text.trim());

    String? erreur;
    if (_titreCtrl.text.trim().isEmpty) {
      erreur = 'Le titre est obligatoire';
    } else if (valeur == null || valeur <= 0) {
      erreur = 'Indique la valeur du panier en dinars';
    } else if (prix == null || prix < 0 || prix >= valeur) {
      erreur = 'Le prix réduit doit être inférieur à la valeur';
    } else if (quantite == null || quantite <= 0) {
      erreur = 'La quantité doit être au moins 1';
    }
    if (erreur != null) {
      setState(() => _erreur = erreur);
      return;
    }

    final maintenant = DateTime.now();
    Navigator.pop(
      context,
      Panier(
        id: 'p${maintenant.millisecondsSinceEpoch}',
        titre: _titreCtrl.text.trim(),
        commerce: widget.commerce,
        categorie: _categorie,
        description: _descCtrl.text.trim().isEmpty
            ? 'Panier surprise du jour.'
            : _descCtrl.text.trim(),
        prixInitial: valeur!,
        prixReduit: prix!,
        typePrix: _type,
        quantite: quantite!,
        debutRetrait: maintenant,
        finRetrait: maintenant.add(Duration(hours: _dureeHeures)),
        adresse: widget.adresse,
        telephone: widget.telephone,
        vegetarien: _vegetarien,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Publier un panier')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextField(
                controller: _titreCtrl,
                decoration: const InputDecoration(
                  labelText: 'Titre du panier',
                  hintText: 'Panier de légumes',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() => _erreur = null),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Description (optionnel)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Text('Catégorie', style: text.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in Categorie.values)
                    ChoiceChip(
                      avatar: Icon(c.icon, size: 18),
                      label: Text(c.label),
                      selected: _categorie == c,
                      onSelected: (_) => setState(() => _categorie = c),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Type de panier', style: text.titleSmall),
              // [EXIGENCE RadioButton] RadioGroup : un seul choix possible, Payant ou Don gratuit.
              RadioGroup<TypePrix>(
                groupValue: _type,
                onChanged: (v) {
                  if (v != null) setState(() => _type = v);
                },
                child: const Column(
                  children: [
                    RadioListTile<TypePrix>(
                      value: TypePrix.payant,
                      title: Text('Payant (prix réduit en dinars)'),
                    ),
                    RadioListTile<TypePrix>(
                      value: TypePrix.gratuit,
                      title: Text('Don gratuit'),
                      subtitle: Text('Offert aux personnes dans le besoin'),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _valeurCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Valeur (DT)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  if (_type == TypePrix.payant) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _prixCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Prix réduit (DT)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _quantiteCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Nombre de paniers',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Text('Retrait possible pendant', style: text.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final h in [1, 2, 3])
                    ChoiceChip(
                      label: Text('$h h'),
                      selected: _dureeHeures == h,
                      onSelected: (_) => setState(() => _dureeHeures = h),
                    ),
                ],
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _vegetarien,
                onChanged: (v) => setState(() => _vegetarien = v ?? false),
                title: const Text('Produits végétariens'),
              ),
              if (_erreur != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(_erreur!, style: TextStyle(color: colors.error)),
                ),
              ElevatedButton.icon(
                onPressed: _publier,
                icon: const Icon(Icons.publish),
                label: const Text('Publier'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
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
