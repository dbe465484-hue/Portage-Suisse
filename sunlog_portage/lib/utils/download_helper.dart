import 'dart:typed_data';

// Import conditionnel basé sur la plateforme
import 'download_helper_stub.dart'
    if (dart.library.html) 'download_helper_web.dart'
    if (dart.library.io) 'download_helper_mobile.dart';

/// Helper pour télécharger des fichiers de manière cross-platform
class DownloadHelper {
  /// Télécharge un fichier à partir de ses bytes
  /// Fonctionne sur Web, Android et iOS
  static void downloadFile({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) {
    downloadFileImpl(
      bytes: bytes,
      fileName: fileName,
      mimeType: mimeType,
    );
  }
}
