import 'package:firebase_database/firebase_database.dart';

/// Service centralisé pour gérer l'instance Firebase Database
/// Évite les problèmes de multiple initialisation
class FirebaseService {
  static FirebaseDatabase? _databaseInstance;
  
  /// Obtient l'instance unique de Firebase Database
  static FirebaseDatabase get database {
    _databaseInstance ??= FirebaseDatabase.instance;
    return _databaseInstance!;
  }
  
  /// Force une réinitialisation de l'instance (pour les tests uniquement)
  static void resetInstance() {
    _databaseInstance = null;
  }
}