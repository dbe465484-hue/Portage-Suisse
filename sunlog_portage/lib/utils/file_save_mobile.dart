import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';

/// Sauvegarde Native : écrit le fichier dans le dossier Téléchargements (Downloads)
Future<String> saveFileImplementation({
  required Uint8List bytes,
  required String fileName,
}) async {
  try {
    Directory? baseDir;

    // Sur TOUTES les plateformes, essayer d'abord getDownloadsDirectory()
    // desktop (Windows/macOS/Linux) et Android
    print('NATIVE: Tentative getDownloadsDirectory()...');
    try {
      baseDir = await getDownloadsDirectory();
      print('NATIVE: getDownloadsDirectory() OK: ${baseDir?.path}');
    } catch (e) {
      print('NATIVE: getDownloadsDirectory() ECHEC: $e');
      baseDir = null;
    }

    // Si getDownloadsDirectory() échoue (cas iOS ou permissions)
    if (baseDir == null) {
      print('NATIVE: Fallback - Platform.isAndroid: ${Platform.isAndroid}, Platform.isIOS: ${Platform.isIOS}');
      if (Platform.isAndroid) {
        // Fallback Android: utiliser le storage externe de l'app
        baseDir = await getExternalStorageDirectory();
        // Créer un sous-dossier "Download" pour plus de clarté
        if (baseDir != null) {
          baseDir = Directory('${baseDir.path}/Download');
          await baseDir.create(recursive: true);
        }
      } else if (Platform.isIOS) {
        // Sur iOS, getDownloadsDirectory() n'existe pas, utiliser Documents
        baseDir = await getApplicationDocumentsDirectory();
        // Créer un sous-dossier "Downloads" dans Documents
        baseDir = Directory('${baseDir.path}/Downloads');
        await baseDir.create(recursive: true);
      } else {
        // Autre plateforme: utiliser Documents
        baseDir = await getApplicationDocumentsDirectory();
      }
    }

    if (baseDir == null) {
      // Fallback ultime
      print('Fallback : Directory current');
      baseDir = Directory.current;
    }

    final filePath = '${baseDir.path}${Platform.pathSeparator}$fileName';
    print('Chemin final: $filePath');
    final file = File(filePath);
    await file.create(recursive: true);
    await file.writeAsBytes(bytes);
    print('Fichier sauvegardé avec succès: ${file.path}');

    return file.path;
  } catch (e) {
    print('ERREUR: $e');
    return 'Erreur lors de la sauvegarde du fichier: ${e.toString()}';
  }
}
