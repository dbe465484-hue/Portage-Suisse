import 'package:firebase_database/firebase_database.dart';

class DocTypeService {
  static final DatabaseReference _ref = FirebaseDatabase.instance.ref().child('DocType');

  static Future<void> addType(String type) async {
    await _ref.push().set({'type': type});
  }

  static Future<List<String>> getTypes() async {
    final snapshot = await _ref.get();
    if (snapshot.exists && snapshot.value is Map) {
      final data = snapshot.value as Map;
      return data.values.map<String>((e) => (e as Map)['type'] as String).toList();
    }
    return [];
  }

  static Stream<List<String>> getTypesStream() {
    return _ref.onValue.map((event) {
      final data = event.snapshot.value;
      if (data is Map) {
        return data.values.map<String>((e) => (e as Map)['type'] as String).toList();
      }
      return [];
    });
  }

  // Supprime un type en cherchant la clé correspondant à la valeur
  static Future<void> deleteType(String type) async {
    final snapshot = await _ref.get();
    if (snapshot.exists && snapshot.value is Map) {
      final data = snapshot.value as Map;
      data.forEach((key, value) async {
        if (value is Map && value['type'] == type) {
          await _ref.child(key).remove();
        }
      });
    }
  }

  // Modifie un type existant (remplace la valeur 'type' par newType)
  static Future<void> updateType(String oldType, String newType) async {
    final snapshot = await _ref.get();
    if (snapshot.exists && snapshot.value is Map) {
      final data = snapshot.value as Map;
      data.forEach((key, value) async {
        if (value is Map && value['type'] == oldType) {
          await _ref.child(key).update({'type': newType});
        }
      });
    }
  }
}
