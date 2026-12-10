import 'panier.dart';

enum StatutReservation { enAttente, retire }

// [EXIGENCE models/] Une réservation relie un Panier, un client et une quantité.
class Reservation {
  final Panier panier;
  final String client;
  final int quantite;
  final bool sacReutilisable;
  final DateTime date;
  StatutReservation statut;

  Reservation({
    required this.panier,
    required this.client,
    required this.quantite,
    this.sacReutilisable = false,
    DateTime? date,
    this.statut = StatutReservation.enAttente,
  }) : date = date ?? DateTime.now();

  double get total => panier.prixReduit * quantite;

  // Argent économisé par rapport au prix normal
  double get economie => (panier.prixInitial - panier.prixReduit) * quantite;

  // Estimation : 1 panier sauvé = 2,5 kg de CO2 évités
  double get co2Evite => 2.5 * quantite;
}
