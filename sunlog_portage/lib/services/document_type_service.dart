import 'package:firebase_database/firebase_database.dart';

class DocumentTypeService {
  final DatabaseReference _ref = FirebaseDatabase.instance.ref('document_types');

  Future<List<String>> getTypes() async {
    final snapshot = await _ref.get();
    if (snapshot.exists) {
      final data = snapshot.value as Map<dynamic, dynamic>?;
      if (data != null) {
        return data.values.map((v) => v.toString()).toList();
      }
    }
    return [];
  }

  Future<void> addType(String name) async {
    await _ref.push().set(name);
  }

  Future<void> deleteType(String name) async {
    final snapshot = await _ref.get();
    if (snapshot.exists) {
      final data = snapshot.value as Map<dynamic, dynamic>?;
      if (data != null) {
        data.forEach((key, value) async {
          if (value == name) {
            await _ref.child(key).remove();
          }
        });
      }
    }
  }
}
