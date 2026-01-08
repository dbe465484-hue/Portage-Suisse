import 'package:flutter/foundation.dart';

// Import conditionnel selon la plateforme
import 'file_save_web.dart' if (dart.library.io) 'file_save_mobile.dart';

class FileSaveHelper {
  /// Selon la plateforme
  static Future<String> saveFile({
    required Uint8List bytes,
    required String fileName,
  }) async {
    print('FileSaveHelper: Début sauvegarde - $fileName (${bytes.length} bytes)');
    print('FileSaveHelper: Platform - Web: $kIsWeb');
    
    // Appel à l'implémentation spécifique à la plateforme
    return await saveFileImplementation(
      bytes: bytes,
      fileName: fileName,
    );
  }
}
