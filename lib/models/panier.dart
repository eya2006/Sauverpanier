import 'package:flutter/material.dart';

// Enum : liste fermée de valeurs possibles.
enum Categorie { boulangerie, restaurant, epicerie, fruitsLegumes, patisserie, platsPrepares }

enum TypePrix { payant, gratuit }

extension CategorieInfo on Categorie {
  String get label => switch (this) {
        Categorie.boulangerie => 'Boulangerie',
        Categorie.restaurant => 'Restaurant',
        Categorie.epicerie => 'Épicerie',
        Categorie.fruitsLegumes => 'Fruits et légumes',
        Categorie.patisserie => 'Pâtisserie',
        Categorie.platsPrepares => 'Plats préparés',
      };

  IconData get icon => switch (this) {
        Categorie.boulangerie => Icons.bakery_dining,
        Categorie.restaurant => Icons.restaurant,
        Categorie.epicerie => Icons.local_grocery_store,
        Categorie.fruitsLegumes => Icons.eco,
        Categorie.patisserie => Icons.cake,
        Categorie.platsPrepares => Icons.takeout_dining,
      };

  Color get color => switch (this) {
        Categorie.boulangerie => Colors.brown,
        Categorie.restaurant => Colors.deepOrange,
        Categorie.epicerie => Colors.blue,
        Categorie.fruitsLegumes => Colors.green,
        Categorie.patisserie => Colors.pink,
        Categorie.platsPrepares => Colors.purple,
      };
}

// [EXIGENCE models/] Modèle de données : décrit un panier (prix, stock, créneau...).
// C'est cet objet qui circule entre les écrans.
class Panier {
  final String id;
  final String titre;
  final String commerce;
  final Categorie categorie;
  final String description;
  final double prixInitial; // valeur réelle du panier
  final double prixReduit; // prix payé (0 si don gratuit)
  final TypePrix typePrix;
  int quantite; // paniers encore disponibles
  final DateTime debutRetrait;
  final DateTime finRetrait;
  final String adresse;
  final String telephone;
  final String image; // chemin d'un asset, vide si aucune image
  final bool vegetarien;
  bool favori;

  Panier({
    required this.id,
    required this.titre,
    required this.commerce,
    required this.categorie,
    required this.description,
    required this.prixInitial,
    required this.prixReduit,
    required this.typePrix,
    required this.quantite,
    required this.debutRetrait,
    required this.finRetrait,
    required this.adresse,
    required this.telephone,
    this.image = '',
    this.vegetarien = false,
    this.favori = false,
  });

  bool get gratuit => typePrix == TypePrix.gratuit;
  bool get disponible => quantite > 0 && DateTime.now().isBefore(finRetrait);

  String get creneau => '${_heure(debutRetrait)} – ${_heure(finRetrait)}';

  static String _heure(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}h${d.minute.toString().padLeft(2, '0')}';
}
