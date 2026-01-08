import 'dart:typed_data';

/// Interface de téléchargement - sera implémentée différemment pour web et mobile
void downloadFileImpl({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
}) {
  throw UnsupportedError('Cannot download without dart:html or dart:io');
}
