import 'dart:async';
import 'dart:typed_data';


//selon la plateforme
import 'file_picker_web.dart' if (dart.library.io) 'file_picker_mobile.dart';



class FilePickerResult {
  final String name;
  final Uint8List bytes;
  final String mimeType;

  FilePickerResult({
    required this.name,
    required this.bytes,
    required this.mimeType,
  });
}

class FilePickerHelper {
  static Future<FilePickerResult?> pickFile({
    List<String>? allowedExtensions,
  }) async {
    return await pickFileImplementation(allowedExtensions: allowedExtensions);
  }

  static void downloadFile(String filename, String dataUrl) {
    downloadFileImplementation(filename, dataUrl);
  }
}