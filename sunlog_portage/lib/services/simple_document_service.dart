import 'dart:convert';
import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'notification_service.dart';

enum DocumentStatus {
pending('En attente'),
approved('Validé'),
rejected('Refusé'),
needsRevision('À réviser');
const DocumentStatus(this.displayName);
final String displayName;
}

enum DocumentCategory {
contract('Contrat'),
payslip('Fiche de paie'),
expenses('Note de frais'),
invoice('Facture'),
justification('Justificatif'),
certificate('Attestation'),
other('Autre');
const DocumentCategory(this.displayName);
final String displayName;
}

class DocumentModel {
final String id;
final String userId;
final String fileName;
final String originalName;
final DocumentCategory category;
final DocumentStatus status;
final DateTime uploadDate;
final String downloadUrl;
final int fileSize;
final String fileType;
final String? description;
final DateTime? statusUpdatedAt;
final String? statusComment;

DocumentModel({
required this.id,
required this.userId,
required this.fileName,
required this.originalName,
required this.category,
required this.status,
required this.uploadDate,
required this.downloadUrl,
required this.fileSize,
required this.fileType,
this.description,
this.statusUpdatedAt,
this.statusComment,
});

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
      return DocumentModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      fileName: json['fileName'] ?? '',
      originalName: json['originalName'] ?? '',
      category: DocumentCategory.values.firstWhere(
      (cat) => cat.name == json['category'],
      orElse: () => DocumentCategory.other,
      ),
      status: DocumentStatus.values.firstWhere(
      (stat) => stat.name == json['status'],
      orElse: () => DocumentStatus.pending,
      ),
      uploadDate: DateTime.tryParse(json['uploadDate'] ?? '') ?? DateTime.now(),
      downloadUrl: json['downloadUrl'] ?? '',
      fileSize: json['fileSize'] ?? 0,
      fileType: json['fileType'] ?? '',
      description: json['description'],
      statusUpdatedAt: json['statusUpdatedAt'] != null
      ? DateTime.tryParse(json['statusUpdatedAt'])
     : null,
      statusComment: json['statusComment'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
    'id': id,
    'userId': userId,
    'fileName': fileName,
    'originalName': originalName,
    'category': category.name,
    'status': status.name,
    'uploadDate': uploadDate.toIso8601String(),
    'downloadUrl': downloadUrl,
    'fileSize': fileSize,
    'fileType': fileType,
    if (description != null) 'description': description,
    if (statusUpdatedAt != null) 'statusUpdatedAt': statusUpdatedAt!.toIso8601String(),
    if (statusComment != null) 'statusComment': statusComment,
    };
  }
}

/// Service de gestion des documents - Version simplifiée sans Firebase Storage
/// Pour contourner les problèmes de timeout avec Firebase Storage
class SimpleDocumentService {
final FirebaseAuth _auth = FirebaseAuth.instance;
final FirebaseDatabase _database = FirebaseDatabase.instance;
final NotificationService _notificationService = NotificationService();
// Noté que firebase realtime databse a une limite de taille par entrée
final List<String> _allowedExtensions = ['.pdf', '.jpg', '.jpeg', '.png', '.txt', '.docx'];
  
  // Taille maximale : 2MB pour éviter les problèmes de base64
final int _maxFileSize = 2 * 1024 * 1024; // 2MB

  /// Vérifie si le fichier est valide
bool isValidFile(String fileName, int fileSize) {
    // Vérification de l'extension
final extension = fileName.toLowerCase().substring(fileName.lastIndexOf('.'));
if (!_allowedExtensions.contains(extension)) {
return false;}

    // Vérification de la taille
if (fileSize > _maxFileSize) {
return false;
    }

return true;
  }

  /// Génère un nom de fichier unique
String generateFileName(String userId, String originalName, DocumentCategory category) {
final timestamp = DateTime.now().millisecondsSinceEpoch;
final extension = originalName.substring(originalName.lastIndexOf('.'));
final baseName = originalName.substring(0, originalName.lastIndexOf('.'));
return '${category.name}_${baseName}_${userId}_$timestamp$extension';
  }

  /// Téléverse un document (version simplifiée avec base64)
Future<String> uploadDocument({
required Uint8List fileBytes,
required String fileName,
required DocumentCategory category,
String? description,
  }) async {
    try {
      print('Starting téléversement simplifié de document: $fileName');
      
      final user = _auth.currentUser;
      if (user == null) throw Exception('Utilisateur non connecté');
      print('Utilisateur authentifié: ${user.uid}');

      // Debbogging 
      if (!isValidFile(fileName, fileBytes.length)) {
        throw Exception('Format de fichier non autorisé ou taille trop importante (max 2MB pour cette version)');
      }
      print('Fichier valide: ${fileBytes.length} bytes, $fileName');
      final uniqueFileName = generateFileName(user.uid, fileName, category);
      final documentId = _database.ref().child('documents').push().key!;
      print('ID de document généré: $documentId');
      print('Nom de fichier unique: $uniqueFileName');

      print('Encodage du fichier en base64...');
      final base64Data = base64Encode(fileBytes);
      print('Fichier encodé (${base64Data.length} caractères)');

      print('Création du modèle de document...');
      final document = DocumentModel(
      id: documentId,
      userId: user.uid,
      fileName: uniqueFileName,
        originalName: fileName,
        category: category,
        status: DocumentStatus.pending,
        uploadDate: DateTime.now(),
        downloadUrl: 'data:application/octet-stream;base64,$base64Data', // Données intégrées
        fileSize: fileBytes.length,
        fileType: fileName.substring(fileName.lastIndexOf('.') + 1).toUpperCase(),
      );

      // Ajout des métadonnées supplémentaires
      final documentData = document.toJson();
      documentData['fileData'] = base64Data; // Stockage séparé des données
      documentData['isBase64'] = true; // Indicateur que c'est du base64
      
      print('Modèle créé avec ID: ${document.id}');

      // Sauvegarde dans Firebase Realtime Database
      print('Sauvegarde dans Firebase Database...');
      final docRef = _database.ref().child('documents').child(documentId);
      print('Référence Firebase: ${docRef.path}');
      
      await docRef.set(documentData);
      print('Document sauvegardé dans la base de données');

      // Vérification que le document a été créé
      final snapshot = await docRef.get();
      if (snapshot.exists) {
        print('Document confirmé dans Firebase');
      } else {
        print('ERREUR: Document non trouvé dans Firebase après création !');
        throw Exception('Échec de la création du document dans Firebase');
      }

      // Notification aux admins
      print('Création de la notification admin...');
      await _notificationService.createAdminNotification(
        title: 'Nouveau document téléversé',
        message: 'Un nouveau document (${category.displayName}) a été téléversé par un consultant',
        type: NotificationType.documentUploaded,
        metadata: {'documentId': documentId, 'category': category.name},
      );
      print('Notification créée');

      print('Document téléversé avec succès: $documentId');
      return documentId;
    } catch (e) {
      print('ERREUR lors du téléversement: $e');
      print('Stack trace: ${StackTrace.current}');
      rethrow;
    }
  }

  /// Récupère les documents de l'utilisateur connecté
  Future<List<DocumentModel>> getUserDocuments() async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('Utilisateur non connecté');

      print('Récupération des documents pour users: ${user.uid}');
      
      // Optimisation: filtrer côté serveur avec orderByChild + equalTo
      final snapshot = await _database.ref()
        .child('documents')
        .orderByChild('userId')
        .equalTo(user.uid)
        .get();
      
      if (!snapshot.exists) {
        print('Aucun document trouvé dans la base');
        return [];
      }

      final documentsData = Map<String, dynamic>.from(snapshot.value as Map);
      final documents = <DocumentModel>[];

      for (final entry in documentsData.entries) {
        try {
          final docData = Map<String, dynamic>.from(entry.value as Map);
          
          // Retirer les données base64 pour la liste (trop volumineux)
          final cleanDocData = Map<String, dynamic>.from(docData);
          cleanDocData.remove('fileData');
          
          final document = DocumentModel.fromJson(cleanDocData);
          documents.add(document);
        } catch (e) {
          print('Erreur lors du parsing du document ${entry.key}: $e');
          continue;
        }
      }

      print('  ${documents.length} documents récupérés');
      return documents;
    } catch (e) {
      print('Erreur lors de la récupération des documents: $e');
      rethrow;
    }
  }

  /// Récupère un document spécifique avec ses données
  Future<DocumentModel?> getDocument(String documentId) async {
    try {
      final snapshot = await _database.ref().child('documents').child(documentId).get();
      
      if (!snapshot.exists) {
        return null;
      }

      final docData = Map<String, dynamic>.from(snapshot.value as Map);
      return DocumentModel.fromJson(docData);
    } catch (e) {
      print('Erreur lors de la récupération du document $documentId: $e');

      rethrow;
    }
  }

  /// Récupère les données du fichier en base64
  Future<String?> getFileData(String documentId) async {
    try {
      final snapshot = await _database.ref().child('documents').child(documentId).child('fileData').get();
      
      if (!snapshot.exists) {
        return null;
      }

      return snapshot.value as String;
    } catch (e) {
      print('Erreur lors de la récupération des données du fichier: $e');
      rethrow;
    }
  }

  /// Récupère tous les documents (pour les admins)
  Future<List<DocumentModel>> getAllDocuments() async {
    try {
      print('Récupération de tous les documents (admin)');
      
      final snapshot = await _database.ref().child('documents').get();
      
      if (!snapshot.exists) {
        print('Aucun document trouvé dans la base');
        return [];
      }

      final documentsData = Map<String, dynamic>.from(snapshot.value as Map);
      final documents = <DocumentModel>[];

      for (final entry in documentsData.entries) {
        try {
          final docData = Map<String, dynamic>.from(entry.value as Map);
          
          // Retirer les données base64 pour la liste (trop volumineux)
          final cleanDocData = Map<String, dynamic>.from(docData);
          cleanDocData.remove('fileData');
          
          final document = DocumentModel.fromJson(cleanDocData);
          documents.add(document);
        } catch (e) {
          print('Erreur lors du parsing du document ${entry.key}: $e');
          continue;
        }
      }

      print('  ${documents.length} documents récupérés (tous)');
      return documents;
    } catch (e) {
      print('Erreur lors de la récupération des documents: $e');
      rethrow;
    }
  }

  /// Met à jour le statut d'un document
  Future<void> updateDocumentStatus(String documentId, DocumentStatus newStatus, {String? comment}) async {
    try {
      print('Mise à jour du statut du document $documentId vers ${newStatus.name}');
      
      final updates = {
        'status': newStatus.name,
        'statusUpdatedAt': DateTime.now().toIso8601String(),
      };
      
      if (comment != null && comment.isNotEmpty) {
        updates['statusComment'] = comment;
      }

      await _database.ref().child('documents').child(documentId).update(updates);
      print('Statut du document mis à jour');

      // Notification au propriétaire du document
      final docSnapshot = await _database.ref().child('documents').child(documentId).get();
      if (docSnapshot.exists) {
        final docData = Map<String, dynamic>.from(docSnapshot.value as Map);
        final userId = docData['userId'] as String;
        
        await _notificationService.createNotification(
          userId: userId,
          title: 'Statut de document mis à jour',
          message: 'Le statut de votre document "${docData['originalName']}" est maintenant: ${newStatus.displayName}',
          type: NotificationType.documentValidated,
          metadata: {
            'documentId': documentId,
            'newStatus': newStatus.name,
            if (comment != null) 'comment': comment,
          },
        );
      }
    } catch (e) {
      print('Erreur lors de la mise à jour du statut: $e');
      rethrow;
    }
  }
}