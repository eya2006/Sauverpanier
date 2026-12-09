# SauvePanier

Application mobile Flutter anti-gaspillage alimentaire. Les commerces et les associations publient leurs invendus du jour sous forme de « paniers surprise », vendus à prix réduit en dinars ou offerts en don gratuit. Les clients les trouvent près de chez eux, les réservent et viennent les récupérer pendant le créneau de retrait.

## Fonctionnalités

**Espace client**
- Liste des paniers disponibles avec recherche, filtres par catégorie, gratuits et favoris
- Gestes : appui (détail), double appui (favori), appui long (aperçu), balayage (masquer)
- Grille des catégories (boulangerie, restaurant, épicerie, etc.)
- Détail du panier : compte à rebours du retrait, itinéraire, appel du commerce, partage
- Réservation : nombre de paniers, sac réutilisable
- Écran « Mon impact » : repas sauvés, dinars économisés, CO₂ évité, badges

**Espace association / commerce**
- Tableau de bord : paniers publiés, réservés et retirés
- Suivi des réservations (case à cocher ou double appui)
- Publication d'un panier : payant ou don gratuit, valeur, prix, quantité, créneau
- Retrait d'un panier par balayage

**Général** : choix du profil au démarrage, thème clair et sombre.

## Structure

```
lib/
├── main.dart
├── models/      Panier, Reservation, données de démonstration
├── screens/     les écrans de l'application
└── widgets/     PanierCard, StatCard, CountdownBadge
assets/images/   logo
```

## Lancer le projet

```
flutter pub get
flutter run -d chrome
```

Sur Android : démarrer un émulateur puis `flutter run`.

## Paquets utilisés

- `url_launcher` : itinéraire (cartes) et appel du commerce
- `share_plus` : partage d'un panier

## Équipe

- Eya Ellouze
- Baya Krichen
