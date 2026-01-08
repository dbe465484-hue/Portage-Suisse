import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LogService {
  static final FirebaseDatabase _database = FirebaseDatabase.instance;

  //Ajoute un log complet avec récupération automatique du fullName et du rôle
  static Future<void> addLog({
    required String action,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final db = _database.ref();
      final userSnapshot = await db.child('users').child(user.uid).get();
      final userData = userSnapshot.value as Map<dynamic, dynamic>? ?? {};

      final fullName = userData['fullName'] ?? user.email ?? 'Utilisateur inconnu';
      final role = userData['role'] ?? 'inconnu';

      final logRef = db.child('logs').push();
      await logRef.set({
        'uid': user.uid,
        'fullName': fullName,
        'role': role,
        'action': action,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Erreur lors de l’ajout du log : $e');
    }
  }

  ///Récupération en temps réel des logs pour affichage
  static Stream<List<Map<String, dynamic>>> getLogsStream() {
    final db = _database.ref().child('logs');
    return db.onValue.map((event) {
      final logsMap = event.snapshot.value as Map<dynamic, dynamic>? ?? {};
      final logs = logsMap.values.map((log) => Map<String, dynamic>.from(log)).toList();
      logs.sort((a, b) => b['timestamp'].compareTo(a['timestamp']));
      return logs;
    });
  }
}
