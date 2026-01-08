import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart' as picker;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'file_picker_helper.dart';

Future<FilePickerResult?> pickFileImplementation({
  List<String>? allowedExtensions,
}) async {
  final result = await picker.FilePicker.platform.pickFiles(
    type: picker.FileType.custom,
    allowedExtensions: allowedExtensions ?? ['pdf', 'jpg', 'jpeg', 'png', 'docx', 'doc'],
    withData: true,
  );

  if (result != null && result.files.isNotEmpty) {
    final file = result.files.first;
    if (file.bytes != null) {
      return FilePickerResult(
        name: file.name,
        bytes: file.bytes!,
        mimeType: _getMimeType(file.extension),
      );
    }
  }
  
  return null;
}

void downloadFileImplementation(String filename, String dataUrl) async {
  try {
    // Pour Android 11+ (API 30+), on a besoin de MANAGE_EXTERNAL_STORAGE
    var status = await Permission.manageExternalStorage.status;
    if (!status.isGranted) {
      status = await Permission.manageExternalStorage.request();
      if (!status.isGranted) {
        // Fallback vers les permissions classiques pour les versions antérieures
        var storageStatus = await Permission.storage.status;
        if (!storageStatus.isGranted) {
          storageStatus = await Permission.storage.request();
          if (!storageStatus.isGranted) {
            print('Permission de stockage refusée');
            return;
          }
        }
      }
    }

    // Décoder fichier (data URL vers bytes)
    final bytes = _decodeDataUrl(dataUrl);
    if (bytes == null) {
      print('Impossible de décoder le fichier: $filename');
      return;
    }

    // Obtenir répertoire de téléchargement
    Directory? downloadsDir;
    if (Platform.isAndroid) {
      downloadsDir = Directory('/storage/emulated/0/Download');
      if (!await downloadsDir.exists()) {
        downloadsDir = await getExternalStorageDirectory();
      }
    } else {
      downloadsDir = await getApplicationDocumentsDirectory();
    }

    if (downloadsDir == null) {
      print('Impossible d\'accéder au répertoire de téléchargement');
      return;
    }

    // Créer le fichier
    final filePath = '${downloadsDir.path}/$filename';
    final file = File(filePath);
    await file.writeAsBytes(bytes);

    print('Fichier téléchargé: $filePath');
  } catch (e) {
    print('Erreur lors du téléchargement: $e');
  }
}

Uint8List? _decodeDataUrl(String dataUrl) {
  try {
    if (dataUrl.startsWith('data:')) {
      final commaIndex = dataUrl.indexOf(',');
      if (commaIndex != -1) {
        final base64Data = dataUrl.substring(commaIndex + 1);
        return base64Decode(base64Data);
      }
    }
    return null;
  } catch (e) {
    print('Erreur de décodage data URL: $e');
    return null;
  }
}

String _getMimeType(String? extension) {
  switch (extension?.toLowerCase()) {
    case 'pdf':
      return 'application/pdf';
    case 'jpg':
    case 'jpeg':
      return 'image/jpeg';
    case 'png':
      return 'image/png';
    case 'docx':
      return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
    case 'doc':
      return 'application/msword';
    default:
      return 'application/octet-stream';
  }
}