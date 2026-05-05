# 🍽️ Resto Premium

**Application Flutter premium de gestion de restaurant** — design sombre & doré, interface en français, fonctionnement 100 % hors-ligne.

## ✨ Fonctionnalités

- **Tableau de bord** — ventes du jour, commandes en cours, occupation des tables, alertes stock
- **Gestion du menu** — plats, catégories, prix, disponibilité, recherche, emojis
- **Plan de salle** — tables avec statuts (libre, occupée, réservée, à nettoyer)
- **Prise de commande** — sélection rapide des plats, gestion du panier, modifications
- **Caisse & paiements** — encaissement (espèces, carte, mobile money, virement), tickets
- **Stock & inventaire** — articles, seuils d'alerte, ajustements rapides ±
- **Statistiques** — ventes 7 jours (graphique), top plats du mois
- **Personnel** — fiches employés, rôles, pointage (clock-in)
- **Paramètres** — nom du restaurant, devise, persistance locale

## 🎨 Design

Charte premium « Sombre & Doré » :

- Fond `#0E0E10`, surfaces `#17171B` / `#222229`
- Or `#D4AF37` avec dégradé doré
- Typographie **Playfair Display** (titres) + **Inter** (corps)

## 🛠️ Stack technique

- Flutter 3.x / Dart 3.x
- `provider` pour la gestion d'état
- `shared_preferences` pour la persistance JSON locale
- `fl_chart` pour les graphiques
- `google_fonts`, `intl`, `uuid`

## 🚀 Démarrage

### 1. Pré-requis

- [Flutter SDK 3.10+](https://docs.flutter.dev/get-started/install)
- Android Studio (pour générer l'APK)
- Un téléphone Android ou un émulateur

### 2. Installation des dépendances

Depuis le dossier du projet :

```bash
# Génère les dossiers natifs (android/, ios/, etc.) au premier clone
flutter create --org com.restopremium --project-name resto_premium .

# Installe les paquets Dart
flutter pub get
```

> Si `flutter create` écrase quelques fichiers, gardez bien le contenu de `lib/`, `pubspec.yaml` et `assets/` du projet original.

### 3. Lancer en mode développement

```bash
flutter run
```

### 4. 📦 Générer l'APK (release)

```bash
flutter build apk --release
```

L'APK est généré ici :
`build/app/outputs/flutter-apk/app-release.apk`

Pour un APK séparé par ABI (plus léger) :

```bash
flutter build apk --release --split-per-abi
```

### 5. (Optionnel) AAB pour le Play Store

```bash
flutter build appbundle --release
```

## 📁 Structure

```
lib/
├── main.dart
├── theme/app_theme.dart          # Palette + composants Material 3
├── models/                       # Dish, Order, Table, Stock, Employee
├── providers/app_state.dart      # ChangeNotifier + persistance
├── utils/formatters.dart         # Argent, dates
├── widgets/premium_card.dart     # Cartes, boutons dorés, stat cards
└── screens/
    ├── splash_screen.dart
    ├── home_shell.dart           # Bottom navigation
    ├── dashboard_screen.dart
    ├── menu_screen.dart
    ├── tables_screen.dart
    ├── order_screen.dart
    ├── cash_screen.dart
    ├── stock_screen.dart
    ├── stats_screen.dart
    ├── staff_screen.dart
    ├── settings_screen.dart
    └── more_screen.dart
```

## 💡 Données de démo

Au premier lancement l'app crée :

- 14 plats répartis en 6 catégories
- 8 tables (4 et 6 couverts)
- 7 articles de stock
- 5 employés

Vous pouvez tout modifier / supprimer dans l'app.

## 🔒 Confidentialité

100 % des données restent sur l'appareil (SharedPreferences en JSON). Aucune connexion réseau n'est requise.

## 📝 Licence

Projet livré clé en main — adaptez-le librement à votre activité.
