
// Imports
import 'dart:typed_data';
import 'dart:convert';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_service.dart';
import 'notification_service.dart';
import 'auth_service.dart';
import 'email_service.dart';

// Modèle de document partagé
class SharedDocumentModel {
final String id;
final String fromUserId; //  qui partage
final String toUserId; //  qui reçoit
final String fileName;
final String originalName;
final String type; //Doctype
final DateTime sharedDate;
final String downloadUrl;
final int fileSize;
final String fileType;
final String? description;
final bool isDownloaded;
final DateTime? downloadedAt;
final String? status;
final String? rejectionReason;
final bool isDeleted;
final DateTime? deletedAt;
final String? deletedBy;

SharedDocumentModel({
required this.id,
required this.fromUserId,
required this.toUserId,
required this.fileName,
required this.originalName,
required this.type,
required this.sharedDate,
required this.downloadUrl,
required this.fileSize,
required this.fileType,
this.description,
this.isDownloaded = false,
this.downloadedAt,
this.status,
this.rejectionReason,
this.isDeleted = false,
this.deletedAt,
this.deletedBy,
  });

  factory SharedDocumentModel.fromJson(Map<String, dynamic> json) {
      return SharedDocumentModel(
      id: json['id'] ?? '',
      fromUserId: json['fromUserId'] ?? '',
      toUserId: json['toUserId'] ?? '',
      fileName: json['fileName'] ?? '',
      originalName: json['originalName'] ?? '',
      type: json['type'] ?? 'Autre',
      sharedDate: DateTime.tryParse(json['sharedDate'] ?? '') ?? DateTime.now(),
      downloadUrl: json['downloadUrl'] ?? '',
      fileSize: json['fileSize'] ?? 0,
      fileType: json['fileType'] ?? '',
      description: json['description'],
      isDownloaded: json['isDownloaded'] ?? false,
      downloadedAt: json['downloadedAt'] != null
          ? DateTime.tryParse(json['downloadedAt'])
          : null,
      status: json['status'],
      rejectionReason: json['rejectionReason'],
      isDeleted: json['isDeleted'] ?? false,
      deletedAt: json['deletedAt'] != null
          ? DateTime.tryParse(json['deletedAt'])
          : null,
      deletedBy: json['deletedBy'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'fileName': fileName,
      'originalName': originalName,
  'type': type,
      'sharedDate': sharedDate.toIso8601String(),
      'downloadUrl': downloadUrl,
      'fileSize': fileSize,
      'fileType': fileType,
      if (description != null) 'description': description,
      'isDownloaded': isDownloaded,
      if (downloadedAt != null) 'downloadedAt': downloadedAt!.toIso8601String(),
      'isDeleted': isDeleted,
      if (deletedAt != null) 'deletedAt': deletedAt!.toIso8601String(),
      if (deletedBy != null) 'deletedBy': deletedBy,
    };
  }
}

// Service de gestion des documents partagés
class SharedDocumentService {
  final FirebaseDatabase _database = FirebaseService.database;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final NotificationService _notificationService = NotificationService();
  final EmailService _emailService = EmailService();

  static const List<String> allowedExtensions = ['.pdf', '.jpg', '.jpeg', '.png', '.txt', '.docx', '.doc'];
  static const int maxFileSize = 2 * 1024 * 1024; // 2MB pour base64

  /// Vérifie si un fichier est valide
  bool isValidFile(String fileName, int fileSize) {
    final extension = fileName.toLowerCase().substring(fileName.lastIndexOf('.'));
    if (!allowedExtensions.contains(extension)) {
      return false;
    }
    if (fileSize > maxFileSize) {
      return false;
    }
    return true;
  }

  /// Génère un nom de fichier unique pour un document partagé
  String generateFileName(String fromUserId, String toUserId, String originalName, String type) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final extension = originalName.substring(originalName.lastIndexOf('.'));
    final baseName = originalName.substring(0, originalName.lastIndexOf('.'));
    return 'shared_${type}_${baseName}_${fromUserId}_to_${toUserId}_$timestamp$extension';
  }

  /// Partage un document d'un admin vers un consultant
  Future<String> shareDocument({
    required Uint8List fileBytes,
    required String fileName,
    required String toUserId,
  required String type,
    String? description,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('Utilisateur non connecté');
      if (!isValidFile(fileName, fileBytes.length)) {
        throw Exception('Format de fichier non autorisé ou taille trop importante (max 2MB)');
      }
  final uniqueFileName = generateFileName(user.uid, toUserId, fileName, type);
      final documentId = _database.ref().child('shared_documents').push().key!;
      final base64Data = base64Encode(fileBytes);
      final extension = fileName.toLowerCase().substring(fileName.lastIndexOf('.'));
      String mimeType = 'application/octet-stream';
      switch (extension) {
        case '.pdf': mimeType = 'application/pdf'; break;
        case '.jpg':
        case '.jpeg': mimeType = 'image/jpeg'; break;
        case '.png': mimeType = 'image/png'; break;
        case '.txt': mimeType = 'text/plain'; break;
        case '.docx':
        case '.doc': mimeType = 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'; break;
      }
      final dataUrl = 'data:$mimeType;base64,$base64Data';
      final sharedDocument = SharedDocumentModel(
        id: documentId,
        fromUserId: user.uid,
        toUserId: toUserId,
        fileName: uniqueFileName,
        originalName: fileName,
        type: type,
        sharedDate: DateTime.now(),
        downloadUrl: dataUrl,
        fileSize: fileBytes.length,
        fileType: fileName.substring(fileName.lastIndexOf('.') + 1).toUpperCase(),
        description: description,
      );
      final documentData = sharedDocument.toJson();
      documentData['fileData'] = base64Data;
      documentData['mimeType'] = mimeType;
      documentData['isBase64'] = true;
      final docRef = _database.ref().child('shared_documents').child(documentId);
      await docRef.set(documentData);
      
      // Notification in-app
      try {
        await _notificationService.createNotification(
          userId: toUserId,
          title: 'Nouveau document reçu',
          message: 'Un administrateur vous a envoyé le document "$fileName" ($type)',
          type: NotificationType.documentShared,
          metadata: {
            'sharedDocumentId': documentId,
            'type': type,
            'fileName': fileName,
            'fromAdmin': user.uid,
          },
        );
      } catch (_) {}
      
      // Envoi email au consultant
      try {
        final consultantData = await AuthService().getUserData(toUserId);
        final consultantEmail = consultantData?['email']?.toString();
        final consultantName = consultantData?['fullName']?.toString() ?? 'Consultant';
        
        final sharedByData = await AuthService().getUserData(user.uid);
        final sharedByName = sharedByData?['fullName']?.toString() ?? 'Administrateur';
        
        if (consultantEmail != null && consultantEmail.contains('@')) {
          await _emailService.sendDocumentSharedEmail(
            consultantEmail: consultantEmail,
            consultantName: consultantName,
            documentName: fileName,
            documentType: type,
            sharedBy: sharedByName,
            description: description,
          );
          print('  Email de partage envoyé à $consultantEmail');
        }
      } catch (e) {
        print('  Erreur envoi email de partage: $e');
      }
      
      return documentId;
    } catch (e) {
      rethrow;
    }
  }

/// Récupère les documents destinés au RH connecté (documents à valider)
Future<List<SharedDocumentModel>> getDocumentsToValidateByRH() async {
  try {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Utilisateur non connecté');

    final snapshot = await _database.ref().child('shared_documents').get();
    if (!snapshot.exists) return [];
    final documentsData = Map<String, dynamic>.from(snapshot.value as Map);
    final documents = <SharedDocumentModel>[];
    for (final entry in documentsData.entries) {
      try {
        final docData = Map<String, dynamic>.from(entry.value as Map);
        // Filtrage pour les documents destinés à ce RH
        if (docData['toUserId'] == user.uid && docData['isDeleted'] != true) {
          final cleanDocData = Map<String, dynamic>.from(docData);
          cleanDocData.remove('fileData');
          final document = SharedDocumentModel.fromJson(cleanDocData);
          documents.add(document);
        }
      } catch (_) {
        continue;
      }
    }
    return documents;
  } catch (e) {
    rethrow;
  }
}


  /// Récupère les documents partagés par l'admin connecté
  Future<List<SharedDocumentModel>> getSharedByAdmin() async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('Utilisateur non connecté');

      final snapshot = await _database.ref().child('shared_documents').get();
      
      if (!snapshot.exists) {
        return [];
      }

      final documentsData = Map<String, dynamic>.from(snapshot.value as Map);
      final documents = <SharedDocumentModel>[];

      for (final entry in documentsData.entries) {
        try {
          final docData = Map<String, dynamic>.from(entry.value as Map);
          
          // Filtrage pour les documents partagés par cet admin
          if (docData['fromUserId'] == user.uid && docData['isDeleted'] != true) {
            // Retirer les données base64 pour la liste
            final cleanDocData = Map<String, dynamic>.from(docData);
            cleanDocData.remove('fileData');
            
            final document = SharedDocumentModel.fromJson(cleanDocData);
            documents.add(document);
          }
        } catch (_) {
          continue;
        }
      }

      return documents;
    } catch (e) {
      rethrow;
    }
  }

  /// Récupère les documents reçus par le consultant connecté
  Future<List<SharedDocumentModel>> getReceivedByConsultant() async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('Utilisateur non connecté');

      print('Récupération des documents reçus par consultant: ${user.uid}');
      
      final snapshot = await _database.ref().child('shared_documents').get();
      
      if (!snapshot.exists) {
        print('Aucun document reçu trouvé');
        return [];
      }

      final documentsData = Map<String, dynamic>.from(snapshot.value as Map);
      final documents = <SharedDocumentModel>[];

      for (final entry in documentsData.entries) {
        try {
          final docData = Map<String, dynamic>.from(entry.value as Map);
          
          // Filtrage pour les documents reçus par ce consultant
          if (docData['toUserId'] == user.uid && docData['isDeleted'] != true) {
            // Retirer les données base64 pour la liste
            final cleanDocData = Map<String, dynamic>.from(docData);
            cleanDocData.remove('fileData');
            
            final document = SharedDocumentModel.fromJson(cleanDocData);
            documents.add(document);
          }
        } catch (e) {
          continue;
        }
      }

      print('${documents.length} documents reçus récupérés');
      return documents;
    } catch (e) {
      rethrow;
    }
  }

  /// Marque un document comme téléchargé
  Future<void> markAsDownloaded(String documentId) async {
    try {
      await _database.ref().child('shared_documents').child(documentId).update({
        'isDownloaded': true,
        'downloadedAt': DateTime.now().toIso8601String(),
      });
      print('Document marqué comme téléchargé: $documentId');
    } catch (e) {
      print('Erreur lors du marquage téléchargé: $e');
      rethrow;
    }
  }

  /// Récupère les données du fichier en base64
  Future<String?> getFileData(String documentId) async {
    try {
      final snapshot = await _database.ref().child('shared_documents').child(documentId).child('fileData').get();
      
      if (!snapshot.exists) {
        return null;
      }

      return snapshot.value as String;
    } catch (e) {
      print('Erreur lors de la récupération des données du fichier: $e');
      rethrow;
    }
  }

  /// Télécharge un document partagé (retourne les bytes du fichier)
  Future<Uint8List> downloadSharedDocument(String documentId) async {
    try {
      final fileData = await getFileData(documentId);
      if (fileData == null) {
        throw Exception('Fichier non trouvé');
      }

      // Marquer comme téléchargé
      await markAsDownloaded(documentId);

      return base64Decode(fileData);
    } catch (e) {
      print('Erreur lors du téléchargement du document partagé: $e');
      rethrow;
    }
  }

  /// Supprime un document partagé (soft delete)
  Future<void> deleteSharedDocument(String documentId) async {
    try {
      print('Suppression (soft delete) du document partagé $documentId');
      
      final user = _auth.currentUser;
      if (user == null) throw Exception('Utilisateur non connecté');
      
      await _database.ref().child('shared_documents').child(documentId).update({
        'isDeleted': true,
        'deletedAt': DateTime.now().toIso8601String(),
        'deletedBy': user.uid,
      });
      
      print('Document partagé marqué comme supprimé');
    } catch (e) {
      print('Erreur lors de la suppression du document partagé: $e');
      rethrow;
    }
  }

  /// Restaure un document partagé supprimé
  Future<void> restoreSharedDocument(String documentId) async {
    try {
      print('Restauration du document partagé $documentId');
      
      await _database.ref().child('shared_documents').child(documentId).update({
        'isDeleted': false,
        'deletedAt': null,
        'deletedBy': null,
      });
      
      print('Document partagé restauré');
    } catch (e) {
      print('Erreur lors de la restauration du document partagé: $e');
      rethrow;
    }
  }

  /// Supprime définitivement un document partagé (hard delete)
  Future<void> permanentlyDeleteSharedDocument(String documentId) async {
    try {
      print('Suppression définitive du document partagé $documentId');
      
      await _database.ref().child('shared_documents').child(documentId).remove();
      
      print('Document partagé supprimé définitivement');
    } catch (e) {
      print('Erreur lors de la suppression définitive du document partagé: $e');
      rethrow;
    }
  }

  /// Récupère les documents partagés supprimés (pour la corbeille)
  Future<List<SharedDocumentModel>> getDeletedSharedDocuments() async {
    try {
      print('Récupération des documents partagés supprimés');
      
      final snapshot = await _database.ref().child('shared_documents').get();
      
      if (!snapshot.exists) {
        return [];
      }

      final documentsData = Map<String, dynamic>.from(snapshot.value as Map);
      final documents = <SharedDocumentModel>[];

      for (final entry in documentsData.entries) {
        try {
          final docData = Map<String, dynamic>.from(entry.value as Map);
          
          // Filtrer uniquement les documents supprimés
          if (docData['isDeleted'] == true) {
            // Retirer les données base64 pour la liste
            final cleanDocData = Map<String, dynamic>.from(docData);
            cleanDocData.remove('fileData');
            
            final document = SharedDocumentModel.fromJson(cleanDocData);
            documents.add(document);
          }
        } catch (e) {
          continue;
        }
      }

      print('${documents.length} documents partagés supprimés récupérés');
      return documents;
    } catch (e) {
      print('Erreur lors de la récupération des documents partagés supprimés: $e');
      rethrow;
    }
  }

  /// Valide ou refuse un document partagé
  Future<void> validateDocument({
    required String documentId,
    required String consultantId,
    required bool isValid,
    String? reason,
  }) async {
    final status = isValid ? 'approved' : 'rejected';
    await _database.ref().child('shared_documents').child(documentId).update({
      'status': status,
      if (!isValid && reason != null) 'rejectionReason': reason,
    });
    
    // Notification in-app
    await _notificationService.createNotification(
      userId: consultantId,
      title: isValid ? 'Document validé' : 'Document refusé',
      message: isValid
        ? 'Votre document a été validé par le RH.'
        : 'Votre document a été refusé par le RH. Raison : $reason',
      type: isValid ? NotificationType.documentValidated : NotificationType.documentRejected,
      metadata: {
        'documentId': documentId,
        'status': status,
        if (!isValid && reason != null) 'rejectionReason': reason,
      },
    );
    
    // Envoi email au consultant
    try {
      final docSnapshot = await _database.ref().child('shared_documents').child(documentId).get();
      if (docSnapshot.exists) {
        final docData = Map<String, dynamic>.from(docSnapshot.value as Map);
        final documentName = docData['originalName']?.toString() ?? 'Document';
        final documentType = docData['type']?.toString() ?? 'Document';
        
        final consultantData = await AuthService().getUserData(consultantId);
        final consultantEmail = consultantData?['email']?.toString();
        final consultantName = consultantData?['fullName']?.toString() ?? 'Consultant';
        
        if (consultantEmail != null && consultantEmail.contains('@')) {
          if (isValid) {
            await _emailService.sendDocumentValidatedEmail(
              consultantEmail: consultantEmail,
              consultantName: consultantName,
              documentName: documentName,
              documentType: documentType,
            );
            print('  Email de validation envoyé à $consultantEmail');
          } else if (reason != null) {
            await _emailService.sendDocumentRejectedEmail(
              consultantEmail: consultantEmail,
              consultantName: consultantName,
              documentName: documentName,
              documentType: documentType,
              rejectionReason: reason,
            );
            print('  Email de refus envoyé à $consultantEmail');
          }
        }
      }
    } catch (e) {
      print('  Erreur envoi email de validation/refus: $e');
    }
  }

/// Téléverse un document par le consultant et notifie les RH
Future<void> uploadDocumentByConsultant({
  required Uint8List fileBytes,
  required String fileName,
  required String type,
  String? description,
}) async {
  final user = _auth.currentUser;
  if (user == null) throw Exception('Utilisateur non connecté');

  // Validation
  if (!isValidFile(fileName, fileBytes.length)) {
    throw Exception('Format de fichier non autorisé ou taille trop importante (max 2MB)');
  }

  // Génération des données du document
  final documentId = _database.ref().child('documents').push().key!;
  final base64Data = base64Encode(fileBytes);
  final mimeType = _guessMimeType(fileName);

  final documentData = {
    'id': documentId,
    'userId': user.uid, // consultant
    'fileName': fileName,
    'type': type,
    'description': description ?? '',
    'fileData': base64Data,
    'mimeType': mimeType,
    'timestamp': DateTime.now().toIso8601String(),
    'status': 'pending',
  };

  // Enregistrer dans la base
  await _database.ref().child('documents').child(documentId).set(documentData);

  // Récupérer les RH
  final rhSnapshot = await _database.ref().child('users').orderByChild('role').equalTo('rh').get();

  // Récupérer le nom et email du consultant
  String consultantName = '';
  String consultantEmail = '';
  final consultantData = await AuthService().getUserData(user.uid);
  if (consultantData != null) {
    consultantName = consultantData['fullName'] ?? 'Consultant';
    consultantEmail = consultantData['email'] ?? '';
  }

  // Envoyer une notification à chaque RH
    if (rhSnapshot.exists && rhSnapshot.value != null) {
      await _notificationService.createRHNotification(
        title: 'Nouveau document à valider',
        message: '$consultantName a téléversé un document : $fileName',
        type: NotificationType.documentUploaded,
        metadata: {
          'documentId': documentId,
          'type': type,
          'fileName': fileName,
          'consultantId': user.uid,
          'consultantName': consultantName,
        },
      );
      
      // Envoi emails aux RH
      try {
        final rhUsers = Map<String, dynamic>.from(rhSnapshot.value as Map);
        for (final entry in rhUsers.entries) {
          try {
            final rhData = Map<String, dynamic>.from(entry.value as Map);
            final rhEmail = rhData['email']?.toString();
            final rhName = rhData['fullName']?.toString() ?? 'RH';
            
            if (rhEmail != null && rhEmail.contains('@')) {
              await _emailService.sendNewDocumentNotificationToRH(
                rhEmail: rhEmail,
                rhName: rhName,
                consultantName: consultantName,
                consultantEmail: consultantEmail,
                documentName: fileName,
                documentType: type,
              );
              print('  Email envoyé au RH: $rhEmail');
            }
          } catch (e) {
            print('  Erreur envoi email à un RH: $e');
          }
        }
      } catch (e) {
        print('  Erreur lors de l\'envoi des emails aux RH: $e');
      }
    }

  // Notification de confirmation pour le consultant
  await _notificationService.createNotification(
    userId: user.uid,
    title: 'Document envoyé',
    message: 'Votre document "$fileName" a été envoyé aux RH pour validation.',
    type: NotificationType.documentUploaded,
    metadata: {
      'documentId': documentId,
      'type': type,
      'fileName': fileName,
    },
  );
}

// Petit helper pour le MIME type
String _guessMimeType(String fileName) {
  final extension = fileName.toLowerCase().substring(fileName.lastIndexOf('.'));
  switch (extension) {
    case '.pdf':
      return 'application/pdf';
    case '.jpg':
    case '.jpeg':
      return 'image/jpeg';
    case '.png':
      return 'image/png';
    case '.txt':
      return 'text/plain';
    case '.doc':
    case '.docx':
      return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
    default:
      return 'application/octet-stream';
  }
}
/// Récupère les documents partagés par le RH connecté (RH → Consultant)
Future<List<SharedDocumentModel>> getSharedByRH() async {
  try {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Utilisateur non connecté');

    final snapshot = await _database.ref().child('shared_documents').get();
    if (!snapshot.exists) return [];

    final documentsData = Map<String, dynamic>.from(snapshot.value as Map);
    final documents = <SharedDocumentModel>[];

    for (final entry in documentsData.entries) {
      final docData = Map<String, dynamic>.from(entry.value as Map);
      // Filtrer : documents envoyés par ce RH
      if (docData['fromUserId'] == user.uid && docData['isDeleted'] != true) {
        final cleanDocData = Map<String, dynamic>.from(docData);
        cleanDocData.remove('fileData');
        final document = SharedDocumentModel.fromJson(cleanDocData);
        documents.add(document);
      }
    }

    return documents;
  } catch (e) {
    print('Erreur getSharedByRH: $e');
    rethrow;
  }
}

}
