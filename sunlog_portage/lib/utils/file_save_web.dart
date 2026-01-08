import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;
import 'dart:typed_data';

/// Sauvegarde Web
Future<String> saveFileImplementation({
  required Uint8List bytes,
  required String fileName,
}) async {
  print('Création du téléchargement navigateur pour: $fileName');
  
  try {
    // Convertir les bytes en base64
    final base64Data = base64Encode(bytes);
    
    // Détecter le type MIME selon l'extension
    final extension = fileName.toLowerCase().substring(fileName.lastIndexOf('.'));
    String mimeType = 'application/octet-stream';
    
    switch (extension) {
      case '.pdf':
        mimeType = 'application/pdf';
        break;
      case '.jpg':
      case '.jpeg':
        mimeType = 'image/jpeg';
        break;
      case '.png':
        mimeType = 'image/png';
        break;
      case '.txt':
        mimeType = 'text/plain';
        break;
      case '.docx':
      case '.doc':
        mimeType = 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
        break;
    }
    
    // Créer l'URL data
    final dataUrl = 'data:$mimeType;base64,$base64Data';
    
    // Créer un lien de téléchargement et le cliquer
    final anchor = html.AnchorElement(href: dataUrl)
      ..setAttribute('download', fileName)
      ..style.display = 'none';
    
    html.document.body?.append(anchor);
    anchor.click();
    
    // Nettoyer
    anchor.remove();
    
    print('Téléchargement déclenché avec succès: $fileName');
    return 'Téléchargement navigateur: $fileName (${bytes.length} bytes)';
  } catch (e) {
    print('ERREUR: $e');
    return 'Erreur lors du téléchargement: ${e.toString()}';
  }
}
