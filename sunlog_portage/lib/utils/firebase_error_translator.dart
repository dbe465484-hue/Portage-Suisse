class FirebaseErrorTranslator {
  static String translateError(String errorCode) {
    switch (errorCode) {
      //Authentification
      case 'firebase_auth/email-already-in-use':
        return 'Cette adresse email est déjà utilisée par un autre compte.';
      case 'firebase_auth/invalid-email':
        return 'L\'adresse email n\'est pas valide.';
      case 'firebase_auth/operation-not-allowed':
        return 'Cette opération n\'est pas autorisée.';
      case 'firebase_auth/weak-password':
        return 'Le mot de passe est trop faible. Utilisez au moins 6 caractères.';
      case 'firebase_auth/user-disabled':
        return 'Ce compte utilisateur a été désactivé.';
      case 'firebase_auth/user-not-found':
        return 'Aucun utilisateur trouvé avec cette adresse email.';
      case 'firebase_auth/wrong-password':
        return 'Mot de passe incorrect.';
      case 'firebase_auth/too-many-requests':
        return 'Trop de tentatives. Veuillez réessayer plus tard.';
      case 'firebase_auth/network-request-failed':
        return 'Erreur de connexion réseau. Vérifiez votre connexion internet.';
      
      //base de données
      case 'firebase_database/permission-denied':
        return 'Permissions insuffisantes pour accéder à cette ressource.';
      case 'firebase_database/network-error':
        return 'Erreur de réseau lors de l\'accès à la base de données.';
      case 'firebase_database/disconnected':
        return 'Connexion à la base de données interrompue.';
      
      // GLOBAL
      case 'firebase/app-deleted':
        return 'L\'application Firebase a été supprimée.';
      case 'firebase/invalid-api-key':
        return 'Clé API Firebase invalide.';
      case 'firebase/network-request-failed':
        return 'Échec de la requête réseau.';
      
      default:
        // Méthode pour extraction erreur au cas où elle n'est pas reconnue
        if (errorCode.contains('firebase_auth/')) {
          final cleanCode = errorCode.replaceAll('firebase_auth/', '').replaceAll('-', ' ');
          return 'Erreur d\'authentification: $cleanCode';
        } else if (errorCode.contains('firebase_database/')) {
          final cleanCode = errorCode.replaceAll('firebase_database/', '').replaceAll('-', ' ');
          return 'Erreur de base de données: $cleanCode';
        } else {
          return 'Une erreur inattendue s\'est produite: $errorCode';
        }
    }
  }

  static String extractErrorCode(String fullError) {
    // Extraire le code d'erreur du message complet
    // Format: [firebase_auth/email-already-in-use] Message
    final regExp = RegExp(r'\[([^\]]+)\]');
    final match = regExp.firstMatch(fullError);
    
    if (match != null && match.groupCount >= 1) {
      return match.group(1)!;
    }
    
    // Si pas de format [...], chercher des codes d'erreur connus
    if (fullError.contains('email-already-in-use')) {
      return 'firebase_auth/email-already-in-use';
    } else if (fullError.contains('invalid-email')) {
      return 'firebase_auth/invalid-email';
    } else if (fullError.contains('weak-password')) {
      return 'firebase_auth/weak-password';
    } else if (fullError.contains('user-not-found')) {
      return 'firebase_auth/user-not-found';
    } else if (fullError.contains('wrong-password')) {
      return 'firebase_auth/wrong-password';
    } else if (fullError.contains('permission-denied')) {
      return 'firebase_database/permission-denied';
    }
    
    return fullError; 
  }
}