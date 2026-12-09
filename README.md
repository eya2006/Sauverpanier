# 🥐 SauvePanier

**Sauve un repas, fais une bonne action.**

SauvePanier est une application mobile Flutter de lutte contre le gaspillage alimentaire. Chaque soir, les boulangeries, restaurants, épiceries et associations jettent des produits encore bons. SauvePanier leur permet de proposer ces invendus sous forme de **paniers surprise**, soit **à prix réduit en dinars**, soit **en don gratuit** pour les personnes dans le besoin. Les clients trouvent les paniers près de chez eux, les réservent et viennent les récupérer pendant le créneau indiqué.

## 🎯 Problématique

- Les commerces jettent chaque jour de la nourriture invendue, ce qui représente une perte d'argent et un impact sur l'environnement.
- De nombreuses personnes, étudiants ou familles, cherchent à manger bien pour moins cher.
- Les associations caritatives ont besoin d'un moyen simple de distribuer des repas gratuitement.

**Notre solution :** une seule application qui relie ces trois acteurs. L'invendu devient un repas sauvé, une économie pour le client et un geste solidaire.

## 👥 Deux espaces dans une seule application

Au démarrage, l'utilisateur choisit son profil.

### Espace client
| Écran | Ce qu'il permet |
|---|---|
| **Accueil** | Liste des paniers disponibles, recherche, filtres (catégorie, gratuits, favoris) |
| **Catégories** | Grille des types de commerces (boulangerie, restaurant, épicerie…) |
| **Détail du panier** | Prix barré et prix réduit (ou « Don gratuit »), **compte à rebours** avant la fin du retrait, itinéraire, appel du commerce, partage |
| **Réservation** | Nombre de paniers, sac réutilisable, total à payer |
| **Mon impact** | Repas sauvés, dinars économisés, CO₂ évité, badges à débloquer |

**Gestes sur la liste :** appui → détail · double appui → favori ❤️ · appui long → aperçu rapide · balayage → masquer le panier.

### Espace association / commerce
| Écran | Ce qu'il permet |
|---|---|
| **Tableau de bord** | Compteurs du jour : paniers publiés, réservés, retirés |
| **Réservations** | Marquer un panier comme retiré (case à cocher ou double appui) |
| **Publier un panier** | Titre, catégorie, **payant ou don gratuit**, valeur, prix, quantité, durée de retrait |
| **Mes paniers** | Retirer un panier par balayage, avec possibilité d'annuler |

Un panier publié côté association apparaît immédiatement côté client.

## 🛠️ Notions Flutter mises en œuvre

| Exigence | Où dans l'application |
|---|---|
| StatelessWidget / StatefulWidget | `PanierCard`, `CategoriesScreen` / `ClientHomeScreen`, `PublierPanierScreen`, `CountdownBadge` |
| Row, Column, Stack, Padding, Container | Cartes de paniers (image + badge en `Stack`), tableau de bord |
| TextField, Radio, Checkbox, boutons | Formulaire de publication (`RadioGroup` payant / gratuit), réservation |
| Gestes (InkWell, Dismissible) | Simple, double, long appui et balayage sur la liste |
| ListView / GridView | Liste des paniers (`ListView.builder`), catégories et statistiques (`GridView.count`) |
| Navigation avec données | `Panier` passé au détail par le constructeur, `Reservation` et `Panier` renvoyés par `Navigator.pop` |
| Image.asset, icônes, thème | Logo, icônes de catégories, thème vert Material 3, mode sombre |
| Services de l'appareil | `url_launcher` (cartes, appel), `share_plus` (partage) |
| Animations | Compteurs animés (`TweenAnimationBuilder`), compte à rebours (`Timer.periodic`) |

## 📁 Structure du projet

```
lib/
├── main.dart                         thème clair/sombre, point d'entrée
├── models/
│   ├── panier.dart                   Panier, Categorie, TypePrix
│   ├── reservation.dart              Reservation, StatutReservation
│   └── donnees_demo.dart             paniers et réservations de démonstration
├── screens/
│   ├── role_screen.dart              choix du profil
│   ├── client_home_screen.dart       accueil client
│   ├── categories_screen.dart        grille des catégories
│   ├── panier_detail_screen.dart     détail d'un panier
│   ├── reservation_screen.dart       réservation
│   ├── impact_screen.dart            statistiques et badges
│   ├── association_home_screen.dart  tableau de bord association
│   └── publier_panier_screen.dart    publication d'un panier
└── widgets/
    ├── panier_card.dart              carte d'un panier
    ├── stat_card.dart                carte de statistique animée
    └── countdown_badge.dart          compte à rebours du retrait
assets/images/                        logo et images
```

## ▶️ Lancer le projet

```
git clone https://github.com/eya2006/Sauverpanier.git
cd Sauverpanier
flutter pub get
flutter run -d chrome
```

Sur Android : démarrer un émulateur dans Android Studio, puis `flutter run`.

## 👩‍💻 Équipe

| Membre | Partie réalisée |
|---|---|
| **Eya Ellouze** | Choix du profil, thème, détail du panier, espace association, impact et badges, README |
| **Baya Krichen** | Modèles et données, accueil client et gestes, catégories, réservation, publication d'un panier |

Projet réalisé dans le cadre du module de développement mobile Flutter.
