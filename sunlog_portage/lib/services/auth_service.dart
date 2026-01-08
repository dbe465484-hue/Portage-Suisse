import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'firebase_service.dart';
import 'email_service.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final EmailService _emailService = EmailService();

  User? get currentUser => _auth.currentUser;
  bool get isAuthenticated => _auth.currentUser != null;

  // Config DB
  static DatabaseReference getDatabaseReference() {
    return FirebaseService.database.ref();
  }

  // Instance shared with base de données
  static FirebaseDatabase get databaseInstance => FirebaseService.database;

  // Stream for auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // CONNEXION
  Future<UserCredential?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      print('Tentative de connexion pour: $email');
      
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      print('Connexion réussie pour: ${result.user?.email}');
      
      // Vérifier existance user
      await _ensureUserExistsInDatabase(result.user!);
      
      return result;
      
    } on FirebaseAuthException catch (e) {
      print('  Erreur Firebase Auth: ${e.code} - ${e.message}');
      throw _handleAuthException(e);
    } catch (e) {
      print('  Erreur connexion: $e');
      throw 'Erreur de connexion inattendue';
    }
  }

  //INSCRIPTION 
  Future<UserCredential?> createUserWithEmailAndPassword({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    try {
      print('Création d\'utilisateur: $email');

      //création user Firebase Auth
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (result.user != null) {
        print('  Utilisateur Firebase créé: ${result.user!.uid}');

        // Màj profil
        await result.user!.updateDisplayName(fullName);

        // Créer le document utilisateur dans Realtime Database
        await _createUserInDatabase(
          uid: result.user!.uid,
          email: email.trim(),
          fullName: fullName,
          role: role,
        );

        print('  Inscription complète réussie pour: $email');
      }

      return result;
    } on FirebaseAuthException catch (e) {
      print('  Erreur Firebase Auth lors de l\'inscription: ${e.code}');
      throw _handleAuthException(e);
    } catch (e) {
      print('  Erreur lors de l\'inscription: $e');
      throw 'Erreur lors de l\'inscription: $e';
    }
  }

  // Création user Realtime Database
  Future<void> _createUserInDatabase({
    required String uid,
    required String email,
    required String fullName,
    required String role,
    String? lastSalary,
    String? currentMission,
  }) async {
    try {
      print('Création utilisateur dans Database: $uid');

      final DatabaseReference userRef = getDatabaseReference().child('users').child(uid);
      
      final userData = {
        'uid': uid,
        'email': email,
        'fullName': fullName,
        'role': role,
        'phone': '', // Champ téléphone par défaut
        'address': '', // Champ adresse par défaut
        'title': role == 'consultant' ? 'Consultant' : 'Employé', // Titre professionnel
        'status': 'Actif', // Statut par défaut
        'avatarIndex': 0, // Avatar par défaut
        'createdAt': ServerValue.timestamp,
        'updatedAt': ServerValue.timestamp,
        'isActive': true,
        if (role == 'consultant') ...{
        'lastSalary': lastSalary ?? '',
        'currentMission': currentMission ?? '',
        }
      };

      await userRef.set(userData);
      print('Utilisateur créé dans Database: $uid');

    } catch (e) {
      print('Erreur création Database: $e');
      throw 'Erreur lors de la sauvegarde des données utilisateur: $e';
    }
  }

  // Vérifier existance user dans la base et le créer si nécessaire
  Future<void> _ensureUserExistsInDatabase(User user) async {
    try {
      final DatabaseReference userRef = getDatabaseReference().child('users').child(user.uid);
      final DatabaseEvent event = await userRef.once();
      
      if (!event.snapshot.exists) {
        print('Utilisateur non trouvé dans Database, création...');
        await _createUserInDatabase(
          uid: user.uid,
          email: user.email ?? '',
          fullName: user.displayName ?? 'Utilisateur',
          role: 'consultant', // Rôle par défaut
        );
      } else {
        print('Utilisateur trouvé dans Database');
      }
    } catch (e) {
      print('Erreur lors de la vérification utilisateur: $e');
    }
  }

  // Obtenir rôle
  Future<String> getUserRole([String? uid]) async {
    try {
      final String userId = uid ?? currentUser?.uid ?? '';
      if (userId.isEmpty) return 'consultant';

      final DatabaseReference userRef = getDatabaseReference().child('users').child(userId);
      final DatabaseEvent event = await userRef.child('role').once();
      
      if (event.snapshot.exists) {
        final role = event.snapshot.value as String?;
        print('  Rôle récupéré: $role pour utilisateur: $userId');
        return role ?? 'consultant';
      } else {
        print('Rôle non trouvé, rôle par défaut: consultant');
        return 'consultant';
      }
    } catch (e) {
      print('  Erreur récupération rôle: $e');
      return 'consultant';
    }
  }

  // Obtenir all data de l'utilisateur
  Future<Map<String, dynamic>?> getUserData([String? uid]) async {
    try {
      final String userId = uid ?? currentUser?.uid ?? '';
      if (userId.isEmpty) return null;

      final DatabaseReference userRef = getDatabaseReference().child('users').child(userId);
      final DatabaseEvent event = await userRef.once();
      
      if (event.snapshot.exists) {
        final userData = Map<String, dynamic>.from(event.snapshot.value as Map);
        print('Données utilisateur récupérées pour: $userId');
        return userData;
      } else {
        print('Aucune donnée trouvée pour l\'utilisateur: $userId');
        return null;
      }
    } catch (e) {
      print('Erreur récupération données utilisateur: $e');
      return null;
    }
  }

  //DÉCONNEXION
  Future<void> signOut() async {
    try {
      print('Déconnexion en cours...');
      await _auth.signOut();
      print('Déconnexion réussie');
      notifyListeners();
    } catch (e) {
      print('Erreur lors de la déconnexion: $e');
      throw 'Erreur lors de la déconnexion';
    }
  }

  // RÉINITIALISATION du mot de passe
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      print('Email de réinitialisation envoyé à: $email');
    } on FirebaseAuthException catch (e) {
      print('Erreur envoi email reset: ${e.code}');
      throw _handleAuthException(e);
    }
  }

  //Gestion erreurs Firebase Auth
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Aucun utilisateur trouvé avec cette adresse email.';
      case 'wrong-password':
        return 'Mot de passe incorrect.';
      case 'email-already-in-use':
        return 'Cette adresse email est déjà utilisée.';
      case 'weak-password':
        return 'Le mot de passe est trop faible.';
      case 'invalid-email':
        return 'Adresse email invalide.';
      case 'user-disabled':
        return 'Ce compte utilisateur a été désactivé.';
      case 'too-many-requests':
        return 'Trop de tentatives. Réessayez plus tard.';
      case 'network-request-failed':
        return 'Erreur de connexion réseau.';
      default:
        return e.message ?? 'Une erreur s\'est produite.';
    }
  }

  //STATISTIQUES (pour les admins)
  Future<Map<String, int>> getStats() async {
    try {
      final DatabaseReference usersRef = getDatabaseReference().child('users');
      final DatabaseEvent event = await usersRef.once();
      
      if (!event.snapshot.exists) {
        return {'total': 0, 'consultants': 0, 'admins': 0};
      }

      final usersData = Map<String, dynamic>.from(event.snapshot.value as Map);
      int totalUsers = usersData.length;
      int consultants = 0;
      int admins = 0;

      usersData.forEach((key, value) {
        final userData = Map<String, dynamic>.from(value as Map);
        final role = userData['role'] as String? ?? 'consultant';
        if (role == 'admin') {
          admins++;
        } else {
          consultants++;
        }
      });

      return {
        'total': totalUsers,
        'consultants': consultants,
        'admins': admins,
      };
    } catch (e) {
      print('Erreur récupération statistiques: $e');
      return {'total': 0, 'consultants': 0, 'admins': 0};
    }
  }

  //LISTE des utilisateurs (pour les admins)
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    try {
      final DatabaseReference usersRef = getDatabaseReference().child('users');
      final DatabaseEvent event = await usersRef.once();
      
      if (!event.snapshot.exists) {
        return [];
      }

      final usersData = Map<String, dynamic>.from(event.snapshot.value as Map);
      List<Map<String, dynamic>> usersList = [];

      usersData.forEach((uid, userData) {
        final user = Map<String, dynamic>.from(userData as Map);
        user['uid'] = uid;
        usersList.add(user);
      });

      // Trier par date de création
      usersList.sort((a, b) {
        final aTime = a['createdAt'] as int? ?? 0;
        final bTime = b['createdAt'] as int? ?? 0;
        return bTime.compareTo(aTime);
      });

      return usersList;
    } catch (e) {
      print('  Erreur récupération utilisateurs: $e');
      return [];
    }
  }

  //LISTE des consultants uniquement (pour partage de documents)
  Future<List<Map<String, dynamic>>> getConsultants() async {
    try {
      final allUsers = await getAllUsers();
      print('  📋 Total users récupérés: ${allUsers.length}');
      
      // Afficher tous les utilisateurs pour debug
      for (final user in allUsers) {
        print('     User: ${user['email']} | role: ${user['role']} | isActive: ${user['isActive']} | uid: ${user['uid']}');
      }
      
      // Filtrer pour ne garder que les consultants actifs
      final consultants = allUsers.where((user) {
        final role = user['role'] as String? ?? 'consultant';
        final isActive = user['isActive'] as bool? ?? true;
        final isConsultant = role == 'consultant' && isActive;
        if (!isConsultant) {
          print('     ❌ Exclu: ${user['email']} (role=$role, isActive=$isActive)');
        }
        return isConsultant;
      }).toList();

      print('  ✅ ${consultants.length} consultants actifs retenus');
      return consultants;
    } catch (e) {
      print('  Erreur récupération consultants: $e');
      return [];
    }
  }

  //MODIFIER un utilisateur (Admin uniquement)
  Future<void> updateUser({
    required String uid,
    required String fullName,
    required String role,
    bool? isActive,
    String? lastSalary,
    String? currentMission,
  }) async {
    try {
      print('Modification utilisateur: $uid');

      final DatabaseReference userRef = getDatabaseReference().child('users').child(uid);
      
      // Vérifier que l'utilisateur existe
      final DatabaseEvent event = await userRef.once();
      if (!event.snapshot.exists) {
        throw 'Utilisateur non trouvé';
      }

      // Préparer les données de mise à jour pour Realtime Database
      final updateData = {
        'fullName': fullName,
        'role': role,
        'updatedAt': ServerValue.timestamp,
      };

      // Ajouter isActive seulement s'il est spécifié
      if (isActive != null) {
        updateData['isActive'] = isActive;
      }

      // Ajouter les nouveaux champs pour les consultants
      if (role == 'consultant') {
        if (lastSalary != null) {
          updateData['lastSalary'] = lastSalary;
        }
        if (currentMission != null) {
          updateData['currentMission'] = currentMission;
        }
      }

      // Mettre à jour dans Realtime Database
      await userRef.update(updateData);
      print('Données utilisateur mises à jour dans Database: $uid');

      print('Utilisateur modifié: $uid');

    } catch (e) {
      print('Erreur modification utilisateur: $e');
      throw 'Erreur lors de la modification: $e';
    }
  }

  //Envoyer email de réinitialisation pour synchronisation Admin
  Future<void> sendPasswordResetForUser(String email) async {
    try {
      print('Envoi email de réinitialisation pour: $email');
      
      await _auth.sendPasswordResetEmail(email: email);
      
      print('Email de réinitialisation envoyé à: $email');
      
    } catch (e) {
      print('Erreur envoi email de réinitialisation: $e');
      throw 'Erreur lors de l\'envoi de l\'email de réinitialisation: $e';
    }
  }

  //CHANGER le statut d'un utilisateur (Activer/Désactiver)
  Future<void> toggleUserStatus(String uid) async {
    try {
      print('Changement statut utilisateur: $uid');

      final DatabaseReference userRef = getDatabaseReference().child('users').child(uid);
      
      // Récupérer le statut actuel
      final DatabaseEvent event = await userRef.child('isActive').once();
      if (!event.snapshot.exists) {
        throw 'Utilisateur non trouvé';
      }

      final currentStatus = event.snapshot.value as bool? ?? true;
      final newStatus = !currentStatus;

      // Mettre à jour le statut
      await userRef.update({
        'isActive': newStatus,
        'updatedAt': ServerValue.timestamp,
      });

      print('Statut utilisateur changé: $uid -> $newStatus');

    } catch (e) {
      print('Erreur changement statut: $e');
      throw 'Erreur lors du changement de statut: $e';
    }
  }

  //SUPPRIMER un utilisateur (Admin uniquement)
  Future<void> deleteUser(String uid) async {
    try {
      print('Suppression utilisateur: $uid');

      final DatabaseReference userRef = getDatabaseReference().child('users').child(uid);
      
      // Vérifier que l'utilisateur existe
      final DatabaseEvent event = await userRef.once();
      if (!event.snapshot.exists) {
        throw 'Utilisateur non trouvé';
      }

      // Récupérer les informations avant suppression pour les logs
      final userData = Map<String, dynamic>.from(event.snapshot.value as Map);
      final email = userData['email'] ?? 'email_inconnu';

      // Supprimer de Realtime Database
      await userRef.remove();

      print('Utilisateur supprimé de Database: $uid ($email)');

      // Note: Pour supprimer complètement l'utilisateur de Firebase Auth,
      // il faudrait utiliser Firebase Admin SDK côté serveur.
      // Ici, on supprime seulement de la base de données.

    } catch (e) {
      print('Erreur suppression utilisateur: $e');
      throw 'Erreur lors de la suppression: $e';
    }
  }

  //CRÉER un utilisateur par l'admin (Firebase Auth + Database)
  Future<String> createUserByAdmin({
    required String email,
    required String password,
    required String fullName,
    required String role,
    String? lastSalary,
    String? currentMission,
  }) async {
    try {
      print('Création utilisateur par admin: $email');

      final dbRef = getDatabaseReference();
      
      // Vérifier si l'email existe déjà dans la Database
      final usersSnapshot = await dbRef.child('users').once();
      if (usersSnapshot.snapshot.exists) {
        final users = Map<String, dynamic>.from(usersSnapshot.snapshot.value as Map);
        for (final userData in users.values) {
          if (userData['email'] == email.trim()) {
            throw 'Un utilisateur avec cet email existe déjà';
          }
        }
      }

      print('Création du compte Firebase Auth...');
      
      // Créer directement le compte Firebase Auth
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (result.user != null) {
        print('Compte Firebase Auth créé: ${result.user!.uid}');

        // Mettre à jour le nom d'affichage
        await result.user!.updateDisplayName(fullName);

        // Créer l'utilisateur dans la Database
        await _createUserInDatabase(
          uid: result.user!.uid,
          email: email.trim(),
          fullName: fullName,
          role: role,
          lastSalary: lastSalary,
          currentMission: currentMission,
        );

        // Envoi email de bienvenue à l'utilisateur créé
        try {
          await _emailService.sendAccountCreatedEmail(
            userEmail: email.trim(),
            userName: fullName,
            userRole: role,
            temporaryPassword: password,
          );
          print('Email de bienvenue envoyé à $email');
        } catch (e) {
          print('Échec envoi email de bienvenue: $e');
        }

        print('Utilisateur créé : $email');
        return result.user!.uid;
      } else {
        throw 'Erreur lors de la création du compte Firebase Auth';
      }
      
    } catch (e) {
      print('Erreur création par admin: $e');
      throw 'Erreur lors de la création: $e';
    }
  }

  // RECHERCHER des utilisateurs
  Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    try {
      final allUsers = await getAllUsers();
      
      if (query.isEmpty) return allUsers;

      final searchQuery = query.toLowerCase();
      return allUsers.where((user) {
        final name = (user['fullName'] ?? '').toLowerCase();
        final email = (user['email'] ?? '').toLowerCase();
        final role = (user['role'] ?? '').toLowerCase();
        
        return name.contains(searchQuery) || 
               email.contains(searchQuery) || 
               role.contains(searchQuery);
      }).toList();

    } catch (e) {
      print('Erreur recherche utilisateurs: $e');
      return [];
    }
  }

  // STATISTIQUES détaillées
  Future<Map<String, dynamic>> getDetailedStats() async {
    try {
      final users = await getAllUsers();
      final now = DateTime.now();
      
      int activeUsers = 0;
      int inactiveUsers = 0;
      int recentUsers = 0; // Créés dans les 30 derniers jours
      
      for (var user in users) {
        // Compter actifs/inactifs
        final isActive = user['isActive'] ?? true;
        if (isActive) {
          activeUsers++;
        } else {
          inactiveUsers++;
        }
        
        // Compter users récents
        final createdAt = user['createdAt'];
        if (createdAt != null) {
          try {
            final createdDate = DateTime.fromMillisecondsSinceEpoch(createdAt as int);
            final daysDiff = now.difference(createdDate).inDays;
            if (daysDiff <= 30) {
              recentUsers++;
            }
          } catch (e) {
            // Ignore les erreurs de date
          }
        }
      }

      return {
        'total': users.length,
        'consultants': users.where((u) => u['role'] == 'consultant').length,
        'admins': users.where((u) => u['role'] == 'admin').length,
        'active': activeUsers,
        'inactive': inactiveUsers,
        'recent': recentUsers,
      };

    } catch (e) {
      print('  Erreur statistiques détaillées: $e');
      return {
        'total': 0,
        'consultants': 0,
        'admins': 0,
        'active': 0,
        'inactive': 0,
        'recent': 0,
      };
    }
  }

  // METTRE À JOUR LE PROFIL UTILISATEUR
  Future<void> updateUserProfile({
    required String uid,
    required Map<String, dynamic> profileData,
  }) async {
    try {
      print('màj du profil utilisateur: $uid');
      
      final DatabaseReference userRef = getDatabaseReference().child('users').child(uid);
      
      // Vérifier que l'utilisateur existe
      final DatabaseEvent event = await userRef.once();
      if (!event.snapshot.exists) {
        throw 'Utilisateur non trouvé';
      }
      
      // Mettre à jour les données du profil
      await userRef.update(profileData);
      
      print('Profil utilisateur màj');
      
    } catch (e) {
      print('Erreur màj du profil: $e');
      throw 'Erreur màj du profil: $e';
    }
  }
}