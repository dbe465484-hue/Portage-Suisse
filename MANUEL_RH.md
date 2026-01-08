# 📗 Manuel d'Utilisation - Ressources Humaines

**Version 1.0 | Novembre 2025**

Guide complet pour les responsables RH utilisant Sunlog Portage pour gérer les documents des consultants.

---

## 📑 Table des matières

1. [Connexion et accès](#1-connexion-et-accès)
2. [Tableau de bord RH](#2-tableau-de-bord-rh)
3. [Validation des documents consultants](#3-validation-des-documents-consultants)
4. [Gestion des documents partagés](#4-gestion-des-documents-partagés)
5. [Communication avec les consultants](#5-communication-avec-les-consultants)
6. [Statistiques et rapports](#6-statistiques-et-rapports)
7. [Bonnes pratiques](#7-bonnes-pratiques)

---

## 1. Connexion et accès

### Identifiants RH

Votre compte RH est créé par un administrateur avec des **permissions spéciales** :
-   Validation/rejet de documents
-   Publication de documents partagés
-   Consultation de tous les documents consultants
-   Pas de gestion des utilisateurs (réservé aux admins)

### Connexion

1. Ouvrez l'application Sunlog Portage
2. Saisissez votre **email RH** et **mot de passe**
3. Vous accédez au **tableau de bord RH**

---

## 2. Tableau de bord RH

### Vue d'ensemble

Le tableau de bord RH affiche :

  **Statistiques en temps réel**
- 📄 Documents en attente de validation
-   Documents validés (ce mois)
-   Documents rejetés (ce mois)
- 👥 Nombre de consultants actifs

📋 **Sections principales**
1. **Validation des Documents** : Examiner les fichiers consultants
2. **Documents Partagés** : Publier des fichiers pour les consultants
3. **Rapports** : Statistiques détaillées

---

## 3. Validation des documents consultants

### Accéder aux documents en attente

1. **Depuis le tableau de bord** → Cliquez sur **"Validation des Documents"**
2. Vous voyez la **liste de tous les documents en attente**

### Interface de validation

Pour chaque document, vous voyez :

| Information | Description |
|-------------|-------------|
| 👤 **Consultant** | Nom et prénom |
| 📄 **Nom du document** | Titre du fichier |
| 📂 **Catégorie** | Type (Fiche de paie, Justificatif, etc.) |
| 📅 **Date d'envoi** | Quand le document a été téléversé |
| 📎 **Fichier** | Aperçu et téléchargement |

### Examiner un document

1. **Cliquer sur le document** pour ouvrir les détails
2. **Consulter** :
   - Nom et description
   - Catégorie
   - Date de téléversement
   - Informations du consultant
3. **Télécharger le fichier** pour examen complet (📥 bouton "Télécharger")

### Actions de validation

Vous avez **3 options** :

####   **1. VALIDER le document**

Quand le document est **conforme et complet** :

1. Cliquez sur **"  Valider"**
2. (Optionnel) Ajoutez un commentaire : "Document conforme, validé"
3. Confirmez

**Résultat** :
- Statut passe à **"Validé"**
- 📧 **Email automatique** envoyé au consultant
- Document archivé dans l'historique

---

####   **2. REJETER le document**

Quand le document est **non conforme** :

1. Cliquez sur **"  Rejeter"**
2. **  OBLIGATOIRE** : Saisissez la **raison du rejet**
   - Exemples :
     - "Document illisible, merci de re-scanner"
     - "Mauvais type de document, nous attendions une fiche de paie"
     - "Informations manquantes (nom, date)"
3. Confirmez

**Résultat** :
- Statut passe à **"Rejeté"**
- 📧 **Email automatique** avec la raison envoyé au consultant
- Le consultant peut re-téléverser une version corrigée

---

####   **3. DEMANDER UNE RÉVISION**

Quand le document nécessite des **modifications mineures** :

1. Cliquez sur **"  Révision demandée"**
2. Saisissez les **modifications nécessaires**
   - Exemples :
     - "Merci d'ajouter votre signature en page 2"
     - "Vérifiez la date, elle semble incorrecte"
3. Confirmez

**Résultat** :
- Statut passe à **"Révision demandée"**
- 📧 **Email avec commentaires** envoyé au consultant
- Le consultant corrige et re-soumet

---

### Filtres et recherche

Pour gérer efficacement les documents :

**Filtrer par** :
- 📂 **Catégorie** : Fiche de paie, Justificatif, Contrat, etc.
- 🏷️ **Statut** : En attente, Validé, Rejeté
- 👤 **Consultant** : Nom du consultant
- 📅 **Date** : Plage de dates

**Recherche rapide** :
- Barre de recherche en haut : tapez un nom de consultant ou de document

---

## 4. Gestion des documents partagés

Les documents partagés sont des fichiers que **TOUS les consultants** peuvent consulter (guides, procédures, modèles, etc.).

### Publier un nouveau document partagé

1. **Accéder à "Documents Partagés"**
2. Cliquer sur **"+ Publier un document"**

3. **Remplir le formulaire** :
   - 📄 **Titre** : Ex. "Guide de la fiche de paie 2025"
   - 📝 **Description** : Résumé du contenu
   - 📂 **Catégorie** : Guide, Procédure, Modèle, etc.
   - 📎 **Fichier** : Sélectionner le document (PDF recommandé)

4. **Choisir la visibilité** :
   -   **Tous les consultants** (par défaut)
   - 🎯 **Consultants spécifiques** : Sélectionner dans la liste

5. **Valider** : Cliquer sur **"Publier"**

**Résultat** :
- Document disponible immédiatement
- 📧 **Email de notification** envoyé aux consultants concernés
- Visible dans la section "Documents Partagés" des consultants

---

### Modifier un document partagé

1. Ouvrir le document dans **"Documents Partagés"**
2. Cliquer sur **"✏️ Modifier"**
3. Changer titre, description ou fichier
4. Valider les modifications

  **Note** : Les consultants ayant déjà téléchargé l'ancienne version ne seront pas notifiés automatiquement.

---

### Supprimer un document partagé

1. Ouvrir le document
2. Cliquer sur **"🗑️ Supprimer"**
3. **  Confirmation requise** : Cette action est **irréversible**
4. Confirmer

Le document disparaît immédiatement pour tous les consultants.

---

### Soft Delete (Suppression douce)

Les documents partagés utilisent le **soft delete** :
- Le document n'est pas définitivement supprimé
- Il est marqué comme **"isDeleted = true"**
- Les admins peuvent **restaurer** les documents supprimés si nécessaire

---

## 5. Communication avec les consultants

### Emails automatiques

Le système envoie automatiquement des emails dans ces cas :

| Événement | Email envoyé au consultant |
|-----------|---------------------------|
|   Document validé | "Votre document [nom] a été validé" |
|   Document rejeté | "Votre document [nom] a été rejeté" + raison |
|   Révision demandée | "Modifications nécessaires sur [nom]" + commentaires |
|   Document partagé | "Nouveau document disponible : [titre]" |

### Personnaliser les messages

Lors de la validation/rejet :
- Ajoutez des **commentaires personnalisés**
- Soyez **clair et précis**
- Indiquez les **actions à effectuer**

**Exemples de bons commentaires** :

  "Fiche de paie validée, conforme aux exigences"

  "Document rejeté : La date affichée est Septembre 2025, nous attendons Octobre 2025. Merci de renvoyer la bonne fiche."

  "Révision nécessaire : Merci d'ajouter votre signature manuscrite en bas de la page 3 avant de re-soumettre."

---

## 6. Statistiques et rapports

### Dashboard RH

Le tableau de bord affiche en temps réel :

  **Métriques clés**
- Documents en attente (nécessitent votre action)
- Documents traités ce mois
- Taux de validation/rejet
- Temps moyen de traitement

### Exporter les rapports

1. **Accéder à "Rapports"**
2. Sélectionner la période (mois, trimestre, année)
3. Choisir les données :
   - Tous les documents
   - Par consultant
   - Par catégorie
4. **Exporter** : PDF ou Excel

---

## 7. Bonnes pratiques

###   Validation efficace

1. **Traitez rapidement** : Visez 24-48h maximum
2. **Soyez précis** : Commentaires clairs et actionnables
3. **Vérifiez la conformité** : Nom, date, signature, format
4. **Catégorisez correctement** : Assurez-vous que la catégorie est bonne

###   Documents partagés

1. **Nommez clairement** : "Guide_Fiche_Paie_2025.pdf" plutôt que "doc.pdf"
2. **Descriptions détaillées** : Expliquez le contenu
3. **Format PDF** : Privilégiez ce format pour compatibilité
4. **Mettez à jour** : Supprimez les versions obsolètes

###   Communication

1. **Professionnalisme** : Ton courtois et respectueux
2. **Clarté** : Expliquez précisément ce qui ne va pas
3. **Solutions** : Indiquez comment corriger
4. **Suivi** : Vérifiez que les consultants ont bien reçu et compris

###   Sécurité

1. **Vérifiez les documents** : Pas de fichiers suspects
2. **Respect de la vie privée** : Ne partagez pas de données personnelles
3. **Déconnexion** : Toujours se déconnecter après utilisation
4. **Mots de passe** : Changez régulièrement

---

## 🚨 Procédures d'urgence

### Document urgent à valider

1. Utilisez le **filtre par date** : "Plus récent"
2. Triez par **consultant** si nécessaire
3. Validez en priorité

### Erreur de validation

Si vous avez validé/rejeté par erreur :
1. **Contactez un administrateur** immédiatement
2. Expliquez la situation
3. L'admin peut modifier le statut manuellement

### Problème technique

En cas de bug ou problème :
1. **Notez** : Heure, action effectuée, message d'erreur
2. **Contactez** : support@sunlog-portage.fr
3. **Screenshot** : Faites une capture d'écran si possible

---

## 📞 Support

Pour toute question technique :

📧 **Email** : support@sunlog-portage.fr  
📞 **Téléphone** : [Numéro à remplir]  
⏰ **Horaires** : Lundi à Vendredi, 9h-17h

---

##   Checklist quotidienne RH

- [ ] Vérifier les **documents en attente**
- [ ] Traiter les **validations urgentes**
- [ ] Répondre aux **demandes consultants**
- [ ] Publier les **nouveaux documents partagés** si nécessaire
- [ ] Consulter les **statistiques** du jour
- [ ] Se **déconnecter** en fin de journée

---

**Merci pour votre travail au sein de Sunlog Portage !** 🎯

*Ce manuel est mis à jour régulièrement. Version actuelle : 1.0 - Novembre 2025*
