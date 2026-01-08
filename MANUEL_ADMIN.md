# 📕 Manuel d'Utilisation - Administrateur Sunlog Portage

**Version 2.0 | Novembre 2025**

Guide complet pour les administrateurs systèmes gérant Sunlog Portage : utilisateurs, logs d'activité, types de documents et configuration système.

---

## 📑 Table des matières

1. [Connexion et tableau de bord](#1-connexion-et-tableau-de-bord)
2. [Gestion des utilisateurs](#2-gestion-des-utilisateurs)
3. [Logs et activité système](#3-logs-et-activité-système)
4. [Types de documents](#4-types-de-documents)
5. [Système d'emails backend](#5-système-demails-backend)
6. [Sécurité et permissions](#6-sécurité-et-permissions)
7. [Maintenance et monitoring](#7-maintenance-et-monitoring)
8. [Dépannage technique](#8-dépannage-technique)

---

## 1. Connexion et tableau de bord

### 🔐 Connexion administrateur

Compte administrateur avec **tous les privilèges** :
- ✅ Gestion complète des utilisateurs (création, modification, suppression)
- ✅ Accès aux logs et historique d'activité complet
- ✅ Configuration des types de documents
- ✅ Accès aux statistiques globales en temps réel


**Étapes de connexion :**
1. Ouvrez l'application Sunlog Portage
2. Saisissez votre **email administrateur** et **mot de passe**
3. Vous accédez automatiquement au **Dashboard Administrateur**

---

### 📊 Interface du Dashboard

Le dashboard administrateur est composé de 3 sections principales :

---

#### 1. 👤 Section Profil Administrateur

**Localisation** : En haut de l'écran

**Affichage** :
- **Avatar circulaire** avec icône 🛡️ admin (fond dégradé bleu)
- **Message de bienvenue** : "Bienvenue, [Votre Nom]"
- **Badge "Administrateur Système"** : Confirmation visuelle du rôle
- **Email** : Votre adresse email de connexion
- **Statut "En ligne"** : Indicateur vert de connexion active
- **Message informatif** : "Gérez efficacement votre plateforme avec des outils puissants et intuitifs"

**Actions disponibles (barre supérieure)** :
- 🔄 **Rafraîchir** : Actualiser toutes les statistiques (icône en haut à droite)
- 🚪 **Déconnexion** : Se déconnecter de la session (icône logout en haut à droite)

---

#### 2. 🎯 Actions Rapides

**Localisation** : Première section après le profil

**Description** : "Accédez rapidement aux fonctionnalités principales"

**3 cartes interactives** :

##### 🔵 Gestion Utilisateurs
- **Icône** : 👥 People
- **Titre** : "Gestion Utilisateurs"
- **Description** : "Gérer les comptes, rôles et permissions des utilisateurs"
- **Couleur** : Bleu
- **Navigation** : `/admin_users`

**Ce que vous pouvez faire** :
- ➕ Créer de nouveaux comptes (Consultant, RH, Admin)
- ✏️ Modifier les informations utilisateurs (nom, email, téléphone, rôle)
- 🟢 Activer/Désactiver les comptes
- 🗑️ Supprimer les utilisateurs
- 🔍 Rechercher et filtrer les utilisateurs

---

##### 🟠 Logs & Activité
- **Icône** : 📊 Analytics
- **Titre** : "Logs & Activité"
- **Description** : "Suivre l'activité et consulter l'historique complet"
- **Couleur** : Orange
- **Navigation** : `/admin_logs`

**Ce que vous pouvez consulter** :
- 🕐 Historique des connexions utilisateurs
- 📝 Actions effectuées (création, modification, suppression)
- ✅ Validations/rejets de documents
-   Publications de documents partagés
- ❌ Erreurs système et anomalies
- 🔎 Filtrage par date, utilisateur, type d'action

---

##### 🟢 Types Documents
- **Icône** : 📄 Document
- **Titre** : "Types Documents"
- **Description** : "Configurer les catégories de documents disponibles"
- **Couleur** : Verte
- **Navigation** : `/admin_document_types`

**Ce que vous pouvez configurer** :
- ➕ Créer de nouveaux types de documents personnalisés
- 🗑️ Supprimer les types obsolètes
- 📋 Rechercher un type de document

---

#### 3. 📈 Tableau de Bord Analytique

**Localisation** : Section principale en bas

**Description** : "Vue d'ensemble des performances de la plateforme"

---

##### 📊 Statistiques Utilisateurs (4 cartes colorées)

| Carte | Métrique | Description | Couleur | Icône |
|-------|----------|-------------|---------|-------|
| **Total Utilisateurs** | Nombre total | Tous les comptes (Consultants + RH + Admins) | 🔵 Bleu | 👥 |
| **Consultants** | Comptes consultants | Utilisateurs standards de la plateforme | 🟢 Vert | 👤 |
| **Admins** | Administrateurs | Nombre d'administrateurs système | 🟠 Orange | 🛡️ |
| **Nouveaux (30j)** | Utilisateurs récents | Comptes créés dans les 30 derniers jours | 🟣 Violet | ✨ |

**Chaque carte affiche** :
- **Icône** dans un badge rond coloré
- **Valeur numérique** en temps réel
- **Label** descriptif
- **Design** : Dégradé subtil avec ombre portée

---

##### 📊 Aperçu d'Activité (4 indicateurs)

**Localisation** : Section "Aperçu d'Activité" dans un conteneur avec fond dégradé

| Indicateur | Signification | Couleur | Icône |
|------------|---------------|---------|-------|
| **Utilisateurs Actifs** | Comptes avec `isActive: true` | 🟢 Vert | ✅ |
| **Utilisateurs Inactifs** | Comptes désactivés | 🔴 Rouge | ⏸️ |
| **Documents Partagés** | Total de documents publiés par les admins | 🔵 Bleu |   |
| **Téléchargements** | Documents partagés téléchargés par les consultants | 🟦 Teal | ⬇️ |

**Chaque indicateur affiche** :
- **Valeur numérique** en gros caractères
- **Label** descriptif en petit texte
- **Icône** colorée à gauche

---

### 🔄 Actualisation des données

**3 méthodes pour rafraîchir les statistiques** :

1. **Bouton Rafraîchir** :
   - Cliquer sur l'icône 🔄 en haut à droite
   - Toutes les données se rechargent
   - Animation fluide pendant le chargement


3. **Automatique** :
   - Les données sont recalculées à chaque ouverture
   - Connexion en temps réel avec Firebase Database

**Animations** :
- ✨ Apparition en fondu (fade-in)
- 📏 Effet de zoom léger (scale)
- ⏱️ Durée : 1,2 seconde
- 🎨 Courbe d'animation : ease-in-out

---

## 2. Gestion des utilisateurs

### Accéder à la gestion des utilisateurs

**Depuis le dashboard** :
1. Cliquer sur la carte **"Gestion Utilisateurs"** (bleue)
2. Vous êtes redirigé vers `/admin_users`

---

### Créer un nouvel utilisateur

**Procédure** :

1. **Accéder à l'écran Gestion des Utilisateurs**
2. Cliquer sur le bouton **"➕ Créer un utilisateur"**

3. **Remplir le formulaire de création** :

| Champ | Description | Exemple | Obligatoire |
|-------|-------------|---------|-------------|
| **Prénom** | Prénom de l'utilisateur | Jean | ✅ Oui |
| **Nom** | Nom de famille | Dupont | ✅ Oui |
| **Email** | Adresse email unique | jean.dupont@example.com | ✅ Oui |
| **Téléphone** | Numéro de téléphone | 0612345678 | ❌ Non |
| **Rôle** | Permissions de l'utilisateur | Consultant / RH / Admin | ✅ Oui |

4. **Sélectionner le rôle** :

| Rôle | Permissions | Utilisation |
|------|-------------|-------------|
| **Consultant** | - Téléverser ses documents<br>- Consulter documents partagés | Utilisateur standard |
| **RH** | - Toutes permissions Consultant<br>- Valider/Rejeter documents<br>- Publier documents partagés | Gestionnaire RH |
| **Admin** | - Toutes permissions RH<br>- Gérer les utilisateurs<br>- Accéder aux logs<br>- Configurer types documents | Administrateur système |

5. **Valider la création**

**Résultat automatique** :
- ✅ Compte créé dans **Firebase Authentication**
- ✅ Profil enregistré dans **Firebase Realtime Database**
- ✅ **Mot de passe temporaire** généré automatiquement
- 📧 **Email de bienvenue** envoyé automatiquement avec :
  - Identifiants de connexion
  - Mot de passe temporaire
  - Instructions de première connexion
- 🔔 L'utilisateur peut se connecter **immédiatement**

---

### Modifier un utilisateur existant

**Procédure** :

1. **Liste des utilisateurs** : Trouver l'utilisateur dans la liste
2. Cliquer sur l'utilisateur pour ouvrir ses détails
3. Cliquer sur **"✏️ Modifier"**

**Champs modifiables** :
- ✏️ Prénom
- ✏️ Nom
- ✏️ Email (⚠️ nécessite ré-authentification de l'utilisateur)
- ✏️ Téléphone
- 🔄 Rôle (Consultant ↔️ RH ↔️ Admin)
- 🟢/🔴 Statut (Actif / Inactif)

4. **Enregistrer les modifications**

⚠️ **Attention** :
- Modifier le **rôle** change **immédiatement** les permissions de l'utilisateur
- Modifier l'**email** nécessite que l'utilisateur se reconnecte
- Les modifications sont **instantanées** et enregistrées dans Firebase

---

### Désactiver / Réactiver un compte

#### Désactiver un compte

**Quand désactiver ?**
- Utilisateur absent temporairement
- Compte suspendu pour non-conformité
- Consultant ayant terminé sa mission (mais dont on veut garder l'historique)

**Procédure** :
1. Ouvrir la fiche utilisateur
2. Cliquer sur **"🔴 Désactiver le compte"**
3. Confirmer l'action

**Effet** :
- ❌ L'utilisateur **ne peut plus se connecter**
- ✅ Ses **données restent intactes** (documents, historique)
- ✅ **Réversible** à tout moment
- 📊 Apparaît dans les statistiques "Utilisateurs Inactifs"

---

#### Réactiver un compte

**Procédure** :
1. Filtrer par **"Utilisateurs inactifs"**
2. Ouvrir la fiche utilisateur désactivé
3. Cliquer sur **"🟢 Réactiver le compte"**
4. Confirmer

**Effet** :
- ✅ L'utilisateur peut **se reconnecter immédiatement**
- ✅ Toutes ses données sont restaurées
- 📊 Apparaît dans les statistiques "Utilisateurs Actifs"

---

### Réinitialiser le mot de passe

**Quand réinitialiser ?**
- Utilisateur a oublié son mot de passe
- Compte compromis (sécurité)
- Première connexion non effectuée

**Procédure** :
1. Ouvrir la fiche utilisateur
2. Cliquer sur **"🔑 Réinitialiser le mot de passe"**
3. Confirmer

**Résultat** :
- 🔐 **Nouveau mot de passe temporaire** généré automatiquement
- 📧 **Email automatique** envoyé à l'utilisateur avec :
  - Le nouveau mot de passe temporaire
  - Instructions pour se reconnecter
  - Rappel de changer le mot de passe
- ⏱️ L'utilisateur doit changer le mot de passe lors de la première connexion

---

### Supprimer définitivement un utilisateur

⚠️ **DANGER - Action IRRÉVERSIBLE !**

**Quand supprimer définitivement ?**
- Compte créé par erreur
- Utilisateur définitivement parti (après archivage des données)
- Demande de suppression RGPD
- Nettoyage annuel des comptes obsolètes

**⚠️ Recommandation** : Préférez **DÉSACTIVER** plutôt que supprimer !

**Procédure** :
1. Ouvrir la fiche utilisateur
2. Cliquer sur **"🗑️ Supprimer définitivement"**
3. **Double confirmation requise** :
   - Lire l'avertissement
   - Saisir **"SUPPRIMER"** pour confirmer
4. Valider

💡 **Alternative recommandée** : Désactiver le compte et archiver les documents manuellement avant suppression.

---

### Filtrer et rechercher des utilisateurs

**Barre de recherche** :
- 🔍 Tapez : Nom, prénom ou email
- ⚡ Résultats instantanés

**Filtres disponibles** :

| Filtre | Options | Utilité |
|--------|---------|---------|
| **Par rôle** | Consultant / RH / Admin | Voir uniquement un type d'utilisateur |
| **Par statut** | Actif / Inactif | Gérer les comptes désactivés |
| **Par date de création** | Plus récent / Plus ancien | Trouver les nouveaux utilisateurs |

**Tri** :
- Alphabétique (A→Z)
- Date de création (récent en premier)
- Rôle (Admin → RH → Consultant)

---

## 3. Logs et activité système

### Accéder aux logs

**Depuis le dashboard** :
1. Cliquer sur la carte **"Logs & Activité"** (orange)
2. Vous êtes redirigé vers `/admin_logs`

---

### Types de logs enregistrés

L'application enregistre **toutes les actions importantes** pour traçabilité et audit :

#### 🔐 Logs d'authentification

| Événement | Information enregistrée |
|-----------|------------------------|
| **Connexion réussie** | Utilisateur, Date/Heure, IP (si disponible) |
| **Connexion échouée** | Email tenté, Raison (mauvais mot de passe), Date/Heure |
| **Déconnexion** | Utilisateur, Date/Heure, Durée de session |
| **Mot de passe réinitialisé** | Utilisateur concerné, Administrateur ayant réinitialisé, Date/Heure |

---

#### 👥 Logs de gestion utilisateurs

| Événement | Information enregistrée |
|-----------|------------------------|
| **Utilisateur créé** | Nouvel utilisateur, Rôle, Créé par (admin), Date/Heure |
| **Utilisateur modifié** | Champs modifiés (avant/après), Modifié par, Date/Heure |
| **Utilisateur désactivé** | Utilisateur concerné, Désactivé par, Raison, Date/Heure |
| **Utilisateur réactivé** | Utilisateur concerné, Réactivé par, Date/Heure |
| **Utilisateur supprimé** | Utilisateur supprimé, Supprimé par, Date/Heure |

---

#### 📄 Logs de documents

| Événement | Information enregistrée |
|-----------|------------------------|
| **Document téléversé** | Consultant, Nom du document, Catégorie, Date/Heure, Taille |
| **Document validé** | Document, Validé par (RH/Admin), Commentaires, Date/Heure |
| **Document rejeté** | Document, Rejeté par, Raison du rejet, Date/Heure |
| **Révision demandée** | Document, Demandé par, Commentaires, Date/Heure |
| **Document supprimé** | Document, Supprimé par, Date/Heure |
| **Document restauré** | Document, Restauré par (admin uniquement), Date/Heure |

---

####   Logs de documents partagés

| Événement | Information enregistrée |
|-----------|------------------------|
| **Document publié** | Titre, Publié par (admin), Destinataires, Date/Heure |
| **Document téléchargé** | Document, Téléchargé par (consultant), Date/Heure |
| **Document modifié** | Document, Champs modifiés, Modifié par, Date/Heure |
| **Document supprimé** | Document, Supprimé par, Date/Heure |

---

#### ❌ Logs d'erreurs système

| Événement | Information enregistrée |
|-----------|------------------------|
| **Erreur Firebase** | Type d'erreur, Message, Utilisateur concerné, Date/Heure |
| **Échec téléversement** | Utilisateur, Raison (taille, format, réseau), Date/Heure |
| **Erreur email** | Email concerné, Raison de l'échec, Date/Heure |

---

### Consulter les logs

**Interface de consultation** :

**Vue liste** :
- Date/Heure (format : JJ/MM/AAAA HH:MM:SS)
- Type d'action (icône + label coloré)
- Utilisateur concerné
- Détails (cliquer pour développer)

**Filtres avancés** :

| Filtre | Options |
|--------|---------|
| **Par période** | Aujourd'hui / 7 derniers jours / 30 derniers jours / Personnalisé |
| **Par type d'action** | Authentification / Utilisateurs / Documents / Erreurs |
| **Par utilisateur** | Sélectionner un utilisateur spécifique |
| **Par résultat** | Succès / Échec / En cours |

**Recherche** :
- 🔍 Recherche textuelle dans tous les logs
- Recherche par email, nom de document, etc.

---

### Exporter les logs

**Pour audit ou archivage** :

1. Sélectionner la période souhaitée
2. Appliquer les filtres nécessaires
3. Cliquer sur **"📥 Exporter"**
4. Choisir le format :
   - **CSV** : Compatible Excel
   - **JSON** : Pour analyse programmatique
   - **PDF** : Rapport formaté

**Contenu de l'export** :
- Tous les logs visibles après filtrage
- Métadonnées : Date d'export, Exporté par, Filtres appliqués

---

### Cas d'usage des logs

#### 🔍 Enquête sur une connexion suspecte

1. Filtrer par **"Authentification"**
2. Rechercher l'email de l'utilisateur
3. Consulter l'historique des connexions
4. Vérifier les tentatives échouées
5. Si nécessaire : Réinitialiser le mot de passe

---

#### 📊 Audit mensuel d'activité

1. Filtrer par **"30 derniers jours"**
2. Exporter en **CSV**
3. Analyser dans Excel :
   - Nombre de connexions par utilisateur
   - Documents validés vs rejetés
   - Utilisateurs les plus actifs

---

#### ❌ Diagnostiquer un problème récurrent

1. Filtrer par **"Erreurs système"**
2. Grouper par type d'erreur
3. Identifier les patterns
4. Corriger la source du problème

---

## 4. Types de documents

### Accéder à la gestion des types

**Depuis le dashboard** :
1. Cliquer sur la carte **"Types Documents"** (verte)
2. Vous êtes redirigé vers `/admin_document_types`

---

### Qu'est-ce qu'un type de document ?

Les **types de documents** sont les **catégories** que les consultants utilisent pour classer leurs fichiers.

**Exemples de types par défaut** :
- 📄 Fiche de paie
- 📋 Justificatif
- 📝 Contrat
- 🏥 Document médical
- 🎓 Diplôme
- 🚗 Permis de conduire
- 📊 Autre

**Pourquoi personnaliser ?**
- Adapter aux besoins métier de votre entreprise
- Simplifier la navigation pour les consultants
- Améliorer la classification et l'archivage

---

### Créer un nouveau type de document

**Procédure** :

1. Cliquer sur **"➕ Créer un type"**

2. **Remplir le formulaire** :

| Champ | Description | Exemple | Obligatoire |
|-------|-------------|---------|-------------|
| **Nom** | Nom affiché aux utilisateurs | "Attestation Sécurité Sociale" | ✅ Oui |
| **Description** | Explication du type | "Documents liés à la sécurité sociale" | ❌ Non |
| **Icône** | Icône visuelle | 🏥 (sélecteur d'emoji) | ❌ Non |
| **Formats acceptés** | Extensions autorisées | PDF, JPG, PNG | ✅ Oui |
| **Taille max** | Limite en MB | 10 MB | ✅ Oui |
| **Obligatoire** | Document requis pour validation | Oui / Non | ❌ Non |

3. **Valider la création**

**Résultat** :
- ✅ Le nouveau type apparaît dans la liste déroulante des consultants
- ✅ Disponible immédiatement pour téléversement
- ✅ Visible dans les filtres de documents

---

### Modifier un type existant

**Procédure** :
1. Cliquer sur le type à modifier
2. Modifier les champs nécessaires
3. **Enregistrer**

⚠️ **Attention** :
- Les documents déjà classés dans ce type **conservent** leur classification
- Les modifications sont visibles **immédiatement** pour tous les utilisateurs

---

### Activer / Désactiver un type

**Désactiver un type** :
- Le type n'apparaît plus dans la liste de choix des consultants
- Les documents existants de ce type **restent visibles**
- Utilisé pour des types **temporaires** ou **obsolètes**

**Réactiver un type** :
- Le type redevient disponible pour les consultants

**Procédure** :
1. Cliquer sur le type
2. Toggle **"Actif / Inactif"**
3. Confirmer

---

### Supprimer un type de document

⚠️ **Attention** : Que se passe-t-il avec les documents existants ?

**Option 1 - Soft Delete (recommandé)** :
- Le type est marqué comme supprimé
- Les documents existants gardent leur type (lecture seule)
- Possibilité de restaurer le type

**Option 2 - Hard Delete** :
- Le type est définitivement supprimé
- Les documents existants passent en type **"Autre"**
- **Irréversible**

**Procédure** :
1. Cliquer sur **"🗑️ Supprimer"**
2. Choisir l'option (Soft / Hard)
3. Confirmer (double confirmation pour Hard Delete)

---

### Organiser les types

**Ordre d'affichage** :
- Drag & drop pour réorganiser
- Les types les plus utilisés en haut
- Ordre alphabétique automatique disponible

**Groupes de types** (fonctionnalité avancée) :
- Créer des **catégories parentes**
- Exemple : "Documents RH" > Fiche de paie, Contrat
- Simplifier la navigation

---

## 5. Système d'emails backend

### Architecture

```
Flutter App → Firebase Database (/email_queue) → email_worker.php → send_mail.php → 📧 Email
```

Tous les emails sont envoyés depuis le **backend** (email_worker.php) pour **sécuriser l'API key**.

---

### Configuration backend

**Fichier** : `c:\Users\Rim\Desktop\sunlog-facture\email_worker.php`

**Credentials configurés** (côté serveur uniquement) :
```php
define('FIREBASE_DATABASE_URL', 'https://sunlog-portage-default-rtdb.firebaseio.com/');
define('FIREBASE_PROJECT_ID', 'sunlog-portage');
define('FIREBASE_CLIENT_EMAIL', 'firebase-adminsdk-fbsvc@sunlog-portage.iam.gserviceaccount.com');
define('FIREBASE_PRIVATE_KEY', '...');  // Clé privée du service account
define('SEND_MAIL_ENDPOINT', 'https://sunlog-portage.fr/send_mail.php');
define('SEND_MAIL_API_KEY', 'P0rt@ge2025!');
```

⚠️ **Sécurité** : Ces informations sont **côté serveur uniquement**, jamais exposées aux clients Flutter.

---

### Installation du worker (première fois)

**Prérequis** : PHP 7.4+ avec Composer installé

**Étapes** :

1. **Installer Composer** (si non installé) :
   - Windows : https://getcomposer.org/download/
   - Linux : `sudo apt install composer`

2. **Installer les dépendances PHP** :
   ```bash
   cd c:\Users\Rim\Desktop\sunlog-facture
   composer install
   ```
   Cela installe la bibliothèque `firebase/php-jwt` nécessaire pour l'authentification OAuth2.

3. **Tester le worker localement** :
   ```bash
   php email_worker.php
   ```

**Sortie attendue** :
```
[2025-11-07 15:30:00] 🚀 Email Worker démarré
[2025-11-07 15:30:00] 📊 Configuration:
[2025-11-07 15:30:00]    - Firebase Database: https://sunlog-portage-default-rtdb.firebaseio.com/
[2025-11-07 15:30:00]    - Endpoint Email: https://sunlog-portage.fr/send_mail.php
[2025-11-07 15:30:00]    - Intervalle de vérification: 5 secondes
[2025-11-07 15:30:00]    - Tentatives max: 3
[2025-11-07 15:30:00]
[2025-11-07 15:30:00] 🔑 Nouveau token Firebase obtenu (expire dans 3600s)
[2025-11-07 15:30:00] 💤 Aucun email en attente
```

---

### Déploiement en production

Le worker doit tourner **en continu** pour traiter les emails.

#### Option A : Tâche planifiée Windows

1. Ouvrir **Planificateur de tâches**
2. **Créer une tâche de base** :
   - Nom : "Sunlog Email Worker"
   - Déclencheur : **Au démarrage du système**
   - Action : **Démarrer un programme**
   - Programme : `C:\php\php.exe` (chemin vers PHP)
   - Arguments : `C:\Users\Rim\Desktop\sunlog-facture\email_worker.php`
3. Cocher **"Exécuter avec les autorisations maximales"**
4. Valider

---

#### Option B : Cron job Linux

```bash
# Éditer le crontab
crontab -e

# Ajouter cette ligne pour exécuter toutes les minutes
* * * * * /usr/bin/php /var/www/html/email_worker.php >> /var/log/email_worker.log 2>&1
```

---

#### Option C : Supervisor (Linux - Recommandé)

**Créer le fichier** `/etc/supervisor/conf.d/email-worker.conf` :

```ini
[program:email-worker]
command=/usr/bin/php /var/www/html/email_worker.php
directory=/var/www/html
autostart=true
autorestart=true
user=www-data
redirect_stderr=true
stdout_logfile=/var/log/email_worker.log
```

**Activer le service** :
```bash
sudo supervisorctl reread
sudo supervisorctl update
sudo supervisorctl start email-worker
```

**Vérifier l'état** :
```bash
sudo supervisorctl status email-worker
```

---

### Monitoring des emails

#### Vérifier dans Firebase Database

**Console Firebase** : https://console.firebase.google.com/project/sunlog-portage/database

Naviguez vers `/email_queue/` :

```json
{
  "email_queue": {
    "-NxXxXxXxXxX": {
      "to": "consultant@example.com",
      "subject": "Document validé",
      "text": "Votre document Fiche de paie a été validé...",
      "html": "<p>Votre document <strong>Fiche de paie</strong>...</p>",
      "status": "sent",
      "createdAt": "2025-11-07T15:35:00.000Z",
      "processedAt": "2025-11-07T15:35:12.000Z",
      "attempts": 1
    }
  }
}
```

**Statuts possibles** :
- 🟡 `pending` : En attente de traitement par le worker
- ✅ `sent` : Envoyé avec succès
- ❌ `failed` : Échec après 3 tentatives

---

#### Logs du worker en temps réel

Le worker affiche des logs détaillés :

```
[2025-11-07 15:35:12] 📬 1 email(s) en attente
[2025-11-07 15:35:12] 📧 Traitement email ID: -NxXxXxXxXxX → Destinataire: consultant@example.com
[2025-11-07 15:35:13] ✅ Email envoyé avec succès à consultant@example.com
```

**Codes couleur** :
- 🚀 Démarrage
- 🔑 Token Firebase obtenu
- 📬 Emails en attente détectés
- 📧 Traitement d'un email
- ✅ Succès d'envoi
- ⚠️ Échec temporaire (réessai)
- ❌ Échec définitif (3 tentatives)

---

#### Emails en échec

**Si un email est en statut `failed`** :

1. **Consulter les logs du worker** pour voir l'erreur exacte
2. **Vérifier l'endpoint email** :
   ```bash
   curl -X POST https://sunlog-portage.fr/send_mail.php \
     -d "to=test@example.com" \
     -d "subject=Test" \
     -d "text=Message test" \
     -d "api_key=P0rt@ge2025!"
   ```
3. **Causes possibles** :
   - Email destinataire invalide
   - Endpoint email indisponible
   - API key incorrecte
   - Quota email dépassé
4. **Corriger le problème**
5. **Modifier manuellement le statut** dans Firebase : `failed` → `pending`
6. Le worker réessaiera automatiquement

---

### Tester l'endpoint email

**Script de test** : `test_email_endpoint.php`

1. **Modifier l'email destinataire** :
   ```php
   $data = [
       'to' => 'VOTRE-EMAIL@example.com',  // ⬅️ CHANGEZ ICI
       'subject' => 'Test Email Worker',
       // ...
   ];
   ```

2. **Exécuter** :
   ```bash
   php test_email_endpoint.php
   ```

3. **Résultat attendu** :
   ```
   🧪 Test de l'endpoint email...
   📧 Envoi vers : VOTRE-EMAIL@example.com
   📝 Sujet : Test Email Worker
   
   🔍 Résultat :
      HTTP Code : 200
      Réponse : Email sent successfully
   
   ✅ SUCCESS ! Email envoyé avec succès.
   📬 Vérifiez votre boîte de réception (et spam).
   ```

---

## 6. Sécurité et permissions

### Firebase Security Rules

**Fichier** : `database.rules.json` (dans votre projet Firebase)

**Règles actuelles** :

```json
{
  "rules": {
    ".read": false,
    ".write": false,
    
    "email_queue": {
      ".read": false,
      ".write": "auth != null"
    },
    
    "users": {
      ".read": "auth != null",
      ".write": "auth != null"
    },
    
    "documents": {
      "$userId": {
        ".read": "auth != null && (auth.uid === $userId || root.child('users').child(auth.uid).child('role').val() === 'admin' || root.child('users').child(auth.uid).child('role').val() === 'rh')",
        ".write": "auth != null && auth.uid === $userId"
      }
    },
    
    "shared_documents": {
      ".read": "auth != null",
      ".write": "auth != null && (root.child('users').child(auth.uid).child('role').val() === 'admin' || root.child('users').child(auth.uid).child('role').val() === 'rh')"
    }
  }
}
```

**Publier les règles** :
```bash
firebase deploy --only database
```

---

### Matrice des permissions par rôle

| Fonctionnalité | Consultant | RH | Admin |
|----------------|------------|----|----- |
| **Téléverser documents personnels** | ✅ | ✅ | ✅ |
| **Voir ses propres documents** | ✅ | ✅ | ✅ |
| **Voir documents autres consultants** | ❌ | ✅ | ✅ |
| **Valider/Rejeter documents** | ❌ | ✅ | ✅ |
| **Publier documents partagés** | ❌ | ✅ | ✅ |
| **Télécharger documents partagés** | ✅ | ✅ | ✅ |
| **Créer/Modifier utilisateurs** | ❌ | ❌ | ✅ |
| **Supprimer utilisateurs** | ❌ | ❌ | ✅ |
| **Accéder aux logs système** | ❌ | ❌ | ✅ |
| **Configurer types de documents** | ❌ | ❌ | ✅ |
| **Restaurer documents supprimés** | ❌ | ❌ | ✅ |
| **Exporter les statistiques** | ❌ | ⚠️ (limité) | ✅ |

---

### Bonnes pratiques de sécurité

#### 🔐 Mots de passe

**Politique recommandée** :
- Minimum **8 caractères**
- Au moins **1 majuscule, 1 minuscule, 1 chiffre**
- Changement tous les **3 mois** pour les admins
- Jamais partagés entre utilisateurs

**Stockage** :
- Hachés avec Firebase Authentication (bcrypt)
- Jamais stockés en clair dans la base de données

---

#### 🔑 Clés API et Secrets

**⚠️ RÈGLES D'OR** :

1. **Stockage côté serveur uniquement** :
   - `email_worker.php` : ✅ Sécurisé
   - Code Flutter : ❌ Jamais !

2. **Fichiers sensibles dans `.gitignore`** :
   ```
   email_worker.php
   *.json  # Service account Firebase
   *.key
   *.pem
   ```

3. **Rotation régulière** :
   - API key email : Tous les 6 mois
   - Service account Firebase : Tous les 12 mois

4. **Accès restreint** :
   - Seuls les admins ont accès au fichier `email_worker.php`
   - Permissions fichier : `chmod 600` (Linux)

---

#### 🛡️ Firebase Service Account

**Bonnes pratiques** :

1. **Permissions minimales** :
   - Donner uniquement les permissions nécessaires
   - Éviter les rôles "Owner" ou "Editor" si possible

2. **Surveillance des accès** :
   - Firebase Console → IAM → Consulter les logs d'accès
   - Alertes sur accès inhabituels

3. **Fichier JSON sécurisé** :
   - Jamais committé dans Git
   - Stocké dans un coffre-fort de secrets (ex: Azure Key Vault)
   - Backup chiffré

---

#### 🔍 Audit de sécurité

**Checklist mensuelle** :

- [ ] Vérifier les **comptes administrateurs** (qui a accès ?)
- [ ] Consulter les **logs d'authentification** (connexions suspectes ?)
- [ ] Vérifier les **Firebase Security Rules** (toujours à jour ?)
- [ ] Tester les **permissions utilisateurs** (rôles correctement appliqués ?)
- [ ] Vérifier les **emails en échec** (tentatives de spam ?)
- [ ] Contrôler l'**accès au worker email** (qui peut le modifier ?)

---

## 7. Maintenance et monitoring

### Checklist hebdomadaire

**Tous les lundis** :

- [ ] 📊 Consulter le **dashboard admin** (statistiques générales)
- [ ] 📧 Vérifier les **logs du worker email** (emails en échec ?)
- [ ] 👥 Consulter les **nouveaux utilisateurs** (vérifier la légitimité)
- [ ] 📄 Vérifier les **documents en attente** (backlog RH)
- [ ] 🗑️ Nettoyer les **documents soft-deleted > 30 jours**
- [ ] 🔍 Consulter les **logs système** (erreurs récurrentes ?)

---

### Checklist mensuelle

**Premier jour du mois** :

- [ ] 📈 **Exporter les statistiques** du mois précédent
- [ ] 🔐 **Audit de sécurité** :
  - Qui a créé/modifié des comptes admin ?
  - Connexions depuis adresses IP inhabituelles ?
  - Tentatives de connexion échouées répétées ?
- [ ] ⚡ **Performance** :
  - Temps de chargement du dashboard
  - Vitesse de téléversement des documents
  - Latence Firebase Database
- [ ] 💾 **Stockage Firebase** :
  - Espace utilisé (Storage)
  - Quota base de données (Database)
  - Projections de croissance
- [ ] 📧 **Emails** :
  - Taux de délivrabilité (sent vs failed)
  - Emails en spam signalés ?
- [ ] 🧹 **Nettoyage** :
  - Comptes inactifs > 6 mois → Désactiver
  - Documents obsolètes → Hard delete
  - Logs > 12 mois → Archiver

---

### Checklist trimestrielle

**Tous les 3 mois** :

- [ ] 🔄 **Rotation des secrets** :
  - Changer l'API key email
  - Réinitialiser mots de passe admins
- [ ] 📦 **Mise à jour dépendances** :
  - Flutter : `flutter pub upgrade`
  - PHP Composer : `composer update`
  - Firebase SDK : Vérifier les nouvelles versions
- [ ] 🧪 **Test de restauration** :
  - Tester la restauration depuis backup
  - Vérifier l'intégrité des données
- [ ] 📚 **Documentation** :
  - Mettre à jour les manuels utilisateur
  - Documenter les nouvelles fonctionnalités
- [ ] 🎓 **Formation** :
  - Former les nouveaux admins/RH
  - Rappel des bonnes pratiques

---

### Surveillance Firebase

#### Firebase Console

**URL** : https://console.firebase.google.com/project/sunlog-portage

**Sections à surveiller** :

1. **Authentication** :
   - Nombre d'utilisateurs actifs
   - Connexions par jour/semaine
   - Méthodes d'authentification utilisées

2. **Realtime Database** :
   - Taille de la base (Go)
   - Opérations de lecture/écriture (quota)
   - Connexions simultanées

3. **Storage** :
   - Espace total utilisé
   - Nombre de fichiers stockés
   - Bande passante de téléchargement

4. **Quotas et facturation** :
   - Plan actuel (Spark gratuit ou Blaze payant)
   - Consommation mensuelle
   - Alertes de dépassement

---

#### Quotas Firebase (Plan gratuit Spark)

| Ressource | Limite gratuite | Au-delà |
|-----------|-----------------|---------|
| **Storage** | 1 GB | Upgrade vers Blaze |
| **Database** | 1 GB | Upgrade vers Blaze |
| **Téléchargements** | 10 GB/mois | Upgrade vers Blaze |
| **Connexions simultanées** | 100 | Automatiquement augmenté |

**⚠️ Upgrade vers Blaze** :
- Plan "pay-as-you-go" (paiement à l'usage)
- Tarification à la demande
- Quotas plus élevés

---

### Monitoring du worker email

#### Vérifier que le worker tourne

**Windows** :
```powershell
Get-Process | Where-Object {$_.ProcessName -eq "php"}
```

**Linux** :
```bash
ps aux | grep email_worker
```

**Supervisor (Linux)** :
```bash
sudo supervisorctl status email-worker
```

---

#### Consulter les logs

**En temps réel** :
```bash
tail -f /var/log/email_worker.log
```

**Rechercher les erreurs** :
```bash
grep "❌" /var/log/email_worker.log
```

**Compter les emails envoyés aujourd'hui** :
```bash
grep "✅ Email envoyé" /var/log/email_worker.log | grep "$(date +%Y-%m-%d)" | wc -l
```

---

## 8. Dépannage technique

### Problème : Les emails ne sont pas envoyés

**Symptôme** : Les emails restent en statut `pending` dans Firebase.

**Diagnostic** :

**1. Le worker est-il en cours d'exécution ?**

Windows :
```powershell
Get-Process | Where-Object {$_.ProcessName -eq "php"}
```

Linux :
```bash
ps aux | grep email_worker
```

❌ **Si aucun processus** : Redémarrer le worker
```bash
php email_worker.php
```

---

**2. Vérifier les logs du worker**

```bash
tail -f /var/log/email_worker.log
```

**Rechercher** :
- `❌ Erreur obtention token` : Problème d'authentification Firebase
- `❌ Échec envoi email` : Problème d'endpoint ou API key
- `⚠️ Réessayera plus tard` : Échec temporaire (réseau)

---

**3. Tester l'accès à Firebase**

Le worker affiche-t-il :
```
[...] 🔑 Nouveau token Firebase obtenu (expire dans 3600s)
```

❌ **Si non** :
- Vérifier `FIREBASE_PRIVATE_KEY` dans `email_worker.php`
- Vérifier que le service account existe dans Firebase Console
- Vérifier que le service account a les permissions "Firebase Realtime Database User"

---

**4. Tester l'endpoint email**

```bash
php test_email_endpoint.php
```

**Résultat attendu** : HTTP 200 + "Email sent successfully"

❌ **Si erreur** :
- Vérifier l'URL : `https://sunlog-portage.fr/send_mail.php`
- Vérifier l'API key : `P0rt@ge2025!`
- Vérifier que le serveur web est accessible

---

**5. Vérifier Firebase Database**

Console Firebase → `/email_queue/`

❓ **Y a-t-il des emails en `pending` ?**
- ✅ Oui : Le problème est dans le worker ou l'endpoint
- ❌ Non : Le problème est dans l'app Flutter (emails non créés)

---

**Solutions** :

| Cause | Solution |
|-------|----------|
| Worker arrêté | Redémarrer : `php email_worker.php` |
| Token Firebase invalide | Régénérer le service account, mettre à jour `email_worker.php` |
| API key incorrecte | Vérifier avec le fournisseur de `send_mail.php` |
| Endpoint indisponible | Vérifier le serveur web, DNS, certificat SSL |
| Quota dépassé | Vérifier avec le fournisseur d'email |

---

### Problème : Utilisateur ne peut pas se connecter

**Symptôme** : Message "Email ou mot de passe incorrect"

**Diagnostic** :

**1. Vérifier que le compte existe**

Firebase Console → Authentication → Rechercher l'email

❌ **Si compte introuvable** :
- Créer le compte depuis l'interface admin
- Vérifier l'orthographe de l'email

---

**2. Vérifier l'état du compte**

Firebase Console → Realtime Database → `/users/{userId}`

**Champs à vérifier** :
- `isActive` : Doit être `true`
- `role` : Doit être `consultant`, `rh` ou `admin`
- `email` : Doit correspondre exactement

❌ **Si `isActive: false`** :
- Réactiver le compte depuis l'interface admin

---

**3. Réinitialiser le mot de passe**

Interface admin → Gestion Utilisateurs → Utilisateur → 🔑 Réinitialiser

- Nouveau mot de passe temporaire envoyé par email
- Vérifier les spams

---

**4. Vérifier les logs d'authentification**

Interface admin → Logs & Activité → Filtrer par "Authentification"

**Rechercher** :
- Tentatives de connexion échouées pour cet email
- Raison de l'échec (mauvais mot de passe, compte désactivé, etc.)

---

### Problème : Document ne se téléverse pas

**Symptôme** : Erreur lors du téléversement ou barre de progression bloquée

**Causes possibles** :

**1. Fichier trop gros (> 10 MB)**

**Solution** :
- Demander à l'utilisateur de compresser le fichier
- Ou augmenter la limite dans le code (si nécessaire)

---

**2. Format non supporté**

**Formats acceptés** : PDF, JPG, PNG, DOC, DOCX

**Solution** :
- Convertir le fichier au bon format
- Ou ajouter le format dans la configuration

---

**3. Quota Firebase Storage dépassé**

Firebase Console → Storage → Vérifier l'espace utilisé

**Solution** :
- Nettoyer les vieux fichiers
- Upgrade vers plan Blaze

---

**4. Permissions Firebase Storage**

Fichier `storage.rules` :

```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /documents/{userId}/{allPaths=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /shared_documents/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        (get(/databases/(default)/documents/users/$(request.auth.uid)).data.role == 'admin' ||
         get(/databases/(default)/documents/users/$(request.auth.uid)).data.role == 'rh');
    }
  }
}
```

**Publier** :
```bash
firebase deploy --only storage
```

---

### Problème : Dashboard admin lent à charger

**Causes** :

**1. Trop de données dans Firebase**

**Solution** :
- Pagination des résultats
- Archivage des vieux documents
- Index Firebase Database

---

**2. Connexion internet lente**

**Solution** :
- Vérifier la vitesse de connexion
- Optimiser les requêtes Firebase (queries plus ciblées)

---

**3. Code Flutter non optimisé**

**Solution** :
- Utiliser `const` widgets
- Lazy loading des listes
- Cache des images

---

### Problème : Statistiques incorrectes

**Symptôme** : Les chiffres affichés ne correspondent pas à la réalité

**Solutions** :

**1. Rafraîchir les données**

Cliquer sur 🔄 Rafraîchir

---

**2. Vérifier les requêtes Firebase**

Code `auth_service.dart` → `getDetailedStats()`

**Vérifier** :
- Les filtres appliqués
- Les champs utilisés pour le comptage

---

**3. Nettoyer les données corrompues**

Firebase Console → Rechercher les entrées invalides

Exemples :
- Utilisateurs sans champ `role`
- Documents sans `isDeleted`

---

## 📞 Support et escalade

### Support technique interne

Pour toute assistance :

📧 **Email** : admin@sunlog-portage.fr  
📞 **Téléphone** : [Numéro à remplir]  
⏰ **Disponibilité** : 24/7 pour les administrateurs

---

### Support Firebase

**Documentation officielle** :
- Firebase : https://firebase.google.com/docs
- Realtime Database : https://firebase.google.com/docs/database
- Authentication : https://firebase.google.com/docs/auth
- Storage : https://firebase.google.com/docs/storage

**Support Google** :
- Plan gratuit (Spark) : Support communautaire uniquement
- Plan payant (Blaze) : Support prioritaire Google

**Communauté** :
- Stack Overflow : Tag `firebase`
- Reddit : r/Firebase
- GitHub : Issues sur les repos Firebase

---

### Support Flutter

**Documentation** :
- Flutter : https://flutter.dev/docs
- Packages : https://pub.dev

**Communauté** :
- Discord : https://discord.gg/flutter
- Stack Overflow : Tag `flutter`

---

## ✅ Checklist de sécurité annuelle

**Tous les 12 mois** :

- [ ] 🔐 **Audit complet** de tous les comptes administrateurs
- [ ] 🔑 **Rotation** complète des clés API et mots de passe
- [ ] 📦 **Mise à jour** majeure de toutes les dépendances
- [ ] 💾 **Test de restauration** complet depuis backup
- [ ] 🛡️ **Revue** des Firebase Security Rules
- [ ] 🎓 **Formation** des nouveaux admins/RH
- [ ] 📚 **Documentation** : Mise à jour complète des manuels
- [ ] 🧪 **Test de pénétration** (si budget disponible)
- [ ] 📊 **Analyse** des performances annuelles
- [ ] 🗑️ **Archivage** des vieux logs et documents

---

## 🎯 Résumé - Actions principales

| Action | Chemin d'accès |
|--------|----------------|
| **Créer un utilisateur** | Dashboard → Gestion Utilisateurs → ➕ Créer |
| **Consulter les logs** | Dashboard → Logs & Activité |
| **Configurer les types** | Dashboard → Types Documents |
| **Voir les statistiques** | Dashboard (section Tableau Analytique) |
| **Rafraîchir les données** | Icône 🔄 ou Pull-to-refresh |
| **Réinitialiser mot de passe** | Gestion Utilisateurs → Utilisateur → 🔑 Réinitialiser |
| **Désactiver un compte** | Gestion Utilisateurs → Utilisateur → 🔴 Désactiver |

---

**Bonne administration de Sunlog Portage !** 🚀

*Ce manuel est mis à jour régulièrement. Version actuelle : 2.0 - Novembre 2025*

*Basé sur l'interface dashboard admin actuelle avec Actions Rapides, Statistiques et Profil Utilisateur.*
