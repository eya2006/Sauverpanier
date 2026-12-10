import 'panier.dart';
import 'reservation.dart';

// Données partagées par toute l'application (pas de serveur pour la démo)
// Données de démonstration partagées par l'espace client et l'espace association
// (listes statiques en mémoire : pas de serveur dans cette version).
class DonneesDemo {
  static const String moi = 'Moi';
  static const String association = 'Association Ness El Khir';
  static const String adresseAssociation = '12 rue de Marseille, Tunis';

  static DateTime _dans(int minutes) =>
      DateTime.now().add(Duration(minutes: minutes));

  static final List<Panier> paniers = [
    Panier(
      id: 'p1',
      titre: 'Panier pain et viennoiseries',
      commerce: 'Boulangerie El Amal',
      categorie: Categorie.boulangerie,
      description: 'Baguettes, croissants et pains au chocolat du jour.',
      prixInitial: 15,
      prixReduit: 5,
      typePrix: TypePrix.payant,
      quantite: 2,
      debutRetrait: _dans(-30),
      finRetrait: _dans(90),
      adresse: 'Avenue Habib Bourguiba, Tunis',
      telephone: '+21671000001',
      image: 'assets/images/pain.jpg',
      vegetarien: true,
    ),
    Panier(
      id: 'p2',
      titre: 'Plats du soir',
      commerce: 'Resto Le Jasmin',
      categorie: Categorie.restaurant,
      description: 'Deux plats chauds et une salade, préparés le jour même.',
      prixInitial: 25,
      prixReduit: 8,
      typePrix: TypePrix.payant,
      quantite: 5,
      debutRetrait: _dans(60),
      finRetrait: _dans(150),
      adresse: 'Rue de Rome, Tunis',
      telephone: '+21671000002',
      image: 'assets/images/plats.jpg',
    ),
    Panier(
      id: 'p3',
      titre: 'Repas solidaire',
      commerce: association,
      categorie: Categorie.platsPrepares,
      description: 'Couscous et pain, offerts aux personnes dans le besoin.',
      prixInitial: 12,
      prixReduit: 0,
      typePrix: TypePrix.gratuit,
      quantite: 6,
      debutRetrait: _dans(-10),
      finRetrait: _dans(120),
      adresse: adresseAssociation,
      telephone: '+21671000003',
      image: 'assets/images/repas_solidaire.jpg',
    ),
    Panier(
      id: 'p4',
      titre: 'Panier fruits et légumes',
      commerce: 'Marché Bio Lafayette',
      categorie: Categorie.fruitsLegumes,
      description: 'Fruits et légumes de saison un peu abîmés mais délicieux.',
      prixInitial: 18,
      prixReduit: 6,
      typePrix: TypePrix.payant,
      quantite: 3,
      debutRetrait: _dans(-60),
      finRetrait: _dans(45),
      adresse: 'Rue de Palestine, Lafayette, Tunis',
      telephone: '+21671000004',
      image: 'assets/images/fruits_legumes.jpg',
      vegetarien: true,
    ),
    Panier(
      id: 'p5',
      titre: 'Gâteaux du jour',
      commerce: 'Pâtisserie Masmoudi',
      categorie: Categorie.patisserie,
      description: 'Assortiment de gâteaux et douceurs tunisiennes.',
      prixInitial: 30,
      prixReduit: 10,
      typePrix: TypePrix.payant,
      quantite: 1,
      debutRetrait: _dans(30),
      finRetrait: _dans(120),
      adresse: 'Avenue de la Liberté, Tunis',
      telephone: '+21671000005',
      image: 'assets/images/gateaux.jpg',
      vegetarien: true,
    ),
    Panier(
      id: 'p6',
      titre: 'Colis épicerie',
      commerce: association,
      categorie: Categorie.epicerie,
      description: 'Pâtes, riz, conserves et lait proches de la date limite.',
      prixInitial: 20,
      prixReduit: 0,
      typePrix: TypePrix.gratuit,
      quantite: 4,
      debutRetrait: _dans(0),
      finRetrait: _dans(180),
      adresse: adresseAssociation,
      telephone: '+21671000003',
      image: 'assets/images/colis_epicerie.jpg',
    ),
  ];

  static final List<Reservation> reservations = [
    Reservation(panier: paniers[2], client: 'Sarra', quantite: 1,
        statut: StatutReservation.retire),
    Reservation(panier: paniers[5], client: 'Youssef', quantite: 2),
    Reservation(panier: paniers[0], client: moi, quantite: 1,
        statut: StatutReservation.retire),
  ];

  static List<Reservation> get mesReservations =>
      reservations.where((r) => r.client == moi).toList();
}
