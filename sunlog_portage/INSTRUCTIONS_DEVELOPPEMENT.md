# Instructions de Développement - Sunlog Portage

## 📋 Prérequis

Avant de commencer, assurez-vous d'avoir installé :

- **Flutter SDK** : Version 3.9.2 ou supérieure
  - Téléchargement : https://flutter.dev/docs/get-started/install
- **Dart SDK** : Inclus avec Flutter
- **Android Studio** (pour le développement Android)
  - Téléchargement : https://developer.android.com/studio
- **Git** : Pour la gestion de version
- **Un éditeur de code** : VS Code ou Android Studio recommandés

### Vérifier l'installation Flutter

```bash
flutter doctor
```

Cette commande affiche l'état de votre installation Flutter. Résolvez tous les problèmes signalés avant de continuer.

---

## 🚀 Installation du Projet

### 1. Cloner le projet depuis GitLab

```bash
git clone https://gitlab.sunlog.net/aymane.benzattat/sunlog-portage.git
cd sunlog-portage
```

### 2. Installer les dépendances Flutter

```bash
flutter pub get
```

Cette commande télécharge toutes les dépendances définies dans `pubspec.yaml`.

### 3. Configuration Firebase

Le projet utilise Firebase pour l'authentification, la base de données et le stockage.

#### Fichiers de configuration déjà présents

- **Android** : `android/app/google-services.json`
- **iOS** : `ios/Runner/GoogleService-Info.plist` (si applicable)
- **Configuration Dart** : `lib/firebase_options.dart`

#### Accéder à la Console Firebase

1. **URL** : https://console.firebase.google.com
2. **Projet** : Sunlog Portage
3. **Demander les accès** à votre responsable si vous n'y avez pas encore accès

#### Services Firebase utilisés

- **Authentication** : Gestion des utilisateurs (email/password)
- **Realtime Database** : Base de données en temps réel pour les données utilisateurs
- **Cloud Firestore** : Base de données pour les documents et métadonnées
- **Storage** : Stockage des fichiers PDF et documents
- **Cloud Functions** : (À venir) Pour les notifications et tâches automatisées

#### Règles de sécurité Firebase

Les règles de sécurité sont définies dans :
- `database.rules.json` - Realtime Database
- `firestore.rules` - Cloud Firestore  
- `storage.rules` - Firebase Storage

**Déployer les règles** (après modification) :
```bash
firebase deploy --only database
firebase deploy --only firestore
firebase deploy --only storage
```

⚠️ **Important** : Ne committez jamais les fichiers de configuration Firebase en production sur un dépôt public.

---

## 🏃 Lancer le Projet

### Lancer sur un émulateur Android

1. **Démarrer un émulateur Android** :
   ```bash
   flutter emulators
   flutter emulators --launch <emulator_id>
   ```

2. **Lancer l'application** :
   ```bash
   flutter run
   ```

### Lancer sur un appareil physique

1. **Activer le mode développeur** sur votre appareil Android
2. **Activer le débogage USB**
3. **Connecter l'appareil** via USB
4. **Vérifier la connexion** :
   ```bash
   flutter devices
   ```
5. **Lancer l'application** :
   ```bash
   flutter run
   ```

### Lancer sur un appareil iOS (macOS uniquement)

```bash
flutter run -d ios
```

### Lancer en mode debug avec hot reload

```bash
flutter run
```

Pendant l'exécution :
- Appuyez sur `r` pour recharger l'application (hot reload)
- Appuyez sur `R` pour redémarrer complètement (hot restart)
- Appuyez sur `q` pour quitter

---

## 🧪 Tester le Projet

### Lancer tous les tests

```bash
flutter test
```

### Lancer un test spécifique

```bash
flutter test test/nom_du_fichier_test.dart
```

### Tests avec couverture de code

```bash
flutter test --coverage
```

Les résultats seront dans le dossier `coverage/`.

---

## 🔧 Commandes Utiles

### Nettoyer le projet

Si vous rencontrez des problèmes de build :

```bash
flutter clean
flutter pub get
```

### Analyser le code

Vérifier les problèmes de qualité de code :

```bash
flutter analyze
```

### Formater le code

Formater automatiquement tous les fichiers Dart :

```bash
dart format .
```

### Vérifier les dépendances obsolètes

```bash
flutter pub outdated
```

### Mettre à jour les dépendances

```bash
flutter pub upgrade
```

---

## 📱 Build pour Production

### Build Android (APK)

```bash
flutter build apk --release
```

L'APK sera généré dans : `build/app/outputs/flutter-apk/app-release.apk`

### Build Android (App Bundle pour Play Store)

```bash
flutter build appbundle --release
```

L'App Bundle sera dans : `build/app/outputs/bundle/release/app-release.aab`

### Build iOS (macOS uniquement)

```bash
flutter build ios --release
```

---
## 🐘 Configuration du serveur d'emails

### Commande de démarrage :
```bash
php email_worker.php
```
### Configuration du serveur

- Intervalle de vérification : 5 sec
- Tentative max d'envoi : 3
- Endpoint d'envoi : https://sunlog-portage.fr/send_mail.php

⚠️ Le serveur doit rester actif en continu.

📖 **Guide de déploiement complet** : Voir `DEPLOIEMENT_EMAILS_README.md` à la racine du projet


---

## 🔥 Configuration Firebase CLI (Optionnel)

Pour déployer les règles Firebase ou gérer le projet depuis la ligne de commande :

### 1. Installer Firebase CLI

```bash
npm install -g firebase-tools
```

### 2. Se connecter à Firebase

```bash
firebase login
```

### 3. Initialiser Firebase dans le projet (déjà fait)

Le projet est déjà configuré avec `firebase.json` et `.firebaserc`.

### 4. Commandes Firebase utiles

**Voir les projets disponibles** :
```bash
firebase projects:list
```

**Sélectionner le projet** :
```bash
firebase use default
```

**Déployer toutes les règles** :
```bash
firebase deploy
```

**Déployer seulement les règles Firestore** :
```bash
firebase deploy --only firestore:rules
```

**Déployer seulement les règles Storage** :
```bash
firebase deploy --only storage
```

**Ouvrir la console Firebase** :
```bash
firebase open
```

**Voir les logs Cloud Functions** :
```bash
firebase functions:log
```

### 5. Tester les règles en local (Firestore Emulator)

```bash
firebase emulators:start
```

Cela lance :
- Firestore Emulator : http://localhost:8080
- Realtime Database Emulator : http://localhost:9000
- Storage Emulator : http://localhost:9199

---

## 📂 Structure du Projet

```
lib/
├── main.dart                 # Point d'entrée de l'application
├── firebase_options.dart     # Configuration Firebase générée
├── screens/                  # Écrans de l'application
│   ├── admin/               # Écrans administrateur (gestion globale)
│   ├── consultant/          # Écrans consultant (documents personnels)
│   └── rh/                  # Écrans RH (gestion consultants)
├── services/                # Services métier
│   ├── auth_service.dart           # Authentification Firebase
│   ├── simple_document_service.dart # Gestion documents Firestore
│   ├── shared_document_service.dart # Partage de documents
│   ├── notification_service.dart    # Notifications push
│   └── file_save_helper.dart       # Téléchargement fichiers
├── widgets/                 # Widgets réutilisables
│   ├── notification_icon_widget.dart
│   └── ...
└── utils/                   # Utilitaires et constantes
    └── constants.dart       # Couleurs, dimensions, styles

Racine du projet :
├── firebase.json            # Configuration Firebase CLI
├── firestore.rules          # Règles de sécurité Firestore
├── storage.rules            # Règles de sécurité Storage
├── database.rules.json      # Règles de sécurité Realtime Database
├── android/
│   └── app/
│       ├── google-services.json    # Config Firebase Android
│       └── build.gradle.kts        # Configuration Gradle
└── ios/
    └── Runner/
        └── GoogleService-Info.plist # Config Firebase iOS
```

---

## 🐛 Debugging

### Logs en temps réel

```bash
flutter logs
```

### Inspecter l'application avec DevTools

```bash
flutter pub global activate devtools
flutter pub global run devtools
```

Puis lancez votre app avec `flutter run` et ouvrez l'URL affichée dans DevTools.

---

## 🔑 Comptes de Test

Pour tester l'application, utilisez ces comptes :

### Administrateur
- **Email** : admin@sunlog-portage.com
- **Mot de passe** : (demander au responsable)

### RH
- **Email** : rhtest@gmail.com
- **Mot de passe** : (demander au responsable)

### Consultant
- **Email** : test@gmail.com
- **Mot de passe** : (demander au responsable)

⚠️ Ces comptes sont à usage de développement uniquement.

---

## 🔒 Configuration Git

### Configuration initiale

```bash
git config --global user.name "Votre Nom"
git config --global user.email "votre.email@sunlog.fr"
```

### Workflow Git recommandé

1. **Créer une branche pour chaque fonctionnalité** :
   ```bash
   git checkout -b feature/nom-de-la-fonctionnalite
   ```

2. **Faire vos modifications et commits** :
   ```bash
   git add .
   git commit -m "Description claire des modifications"
   ```

3. **Pousser la branche** :
   ```bash
   git push origin feature/nom-de-la-fonctionnalite
   ```

4. **Créer une Merge Request** sur GitLab pour validation

---

## ❓ Problèmes Courants

### Erreur : "Gradle build failed"

```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### Erreur : "Firebase not configured"

Vérifiez que les fichiers `google-services.json` (Android) et `GoogleService-Info.plist` (iOS) sont présents.

### Erreur : "Pod install failed" (iOS)

```bash
cd ios
pod deintegrate
pod install
cd ..
flutter run
```

### L'application ne démarre pas

1. Vérifiez que l'émulateur/appareil est connecté : `flutter devices`
2. Nettoyez le projet : `flutter clean && flutter pub get`
3. Redémarrez l'IDE/éditeur
4. Relancez : `flutter run`

---

## 📞 Support

Pour toute question ou problème :
- **GitLab** : https://gitlab.sunlog.net/aymane.benzattat/sunlog-portage
- **Créatrice** : Rim Belabadia
- **Email** : rim.belabadia@sunlog.fr

---

## 📝 Notes Importantes

- **Ne jamais committer** les fichiers `google-services.json` ou clés API en production
- **Toujours tester** sur émulateur ET appareil physique avant de pousser
- **Respecter** la structure de code et les conventions de nommage
- **Documenter** les nouvelles fonctionnalités dans ce fichier
- **Créer des Merge Requests** pour toute modification importante

---

**Dernière mise à jour** : 17 novembre 2025
