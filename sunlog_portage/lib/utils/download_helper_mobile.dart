import 'dart:typed_data';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

/// Implémentation mobile du téléchargement
void downloadFileImpl({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
}) async {
  try {
    // Obtenir le répertoire de téléchargement
    final directory = await getApplicationDocumentsDirectory();
    final filePath = '${directory.path}/$fileName';
    
    // Écrire le fichier
    final file = File(filePath);
    await file.writeAsBytes(bytes);
    
    print('📱 Fichier sauvegardé: $filePath');
  } catch (e) {
    print('❌ Erreur téléchargement mobile: $e');
    rethrow;
  }
}
