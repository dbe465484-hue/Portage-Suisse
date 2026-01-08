import 'dart:typed_data';
import 'dart:convert';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_service.dart';
import 'notification_service.dart';
import 'auth_service.dart';
import 'email_service.dart';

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

  toLowerCase() {}
}

class DocumentModel {
  final String id;
  final String userId;
  final String fileName;
  final String originalName;
  final String type; // Type dynamique
  final DocumentStatus status;
  final DateTime uploadDate;
  final String downloadUrl;
  final int fileSize;
  final String fileType;
  final String? description;
  final DateTime? statusUpdatedAt;
  final String? statusComment;
  final bool isDeleted;
  final DateTime? deletedAt;
  final String? deletedBy;

  DocumentModel({
    required this.id,
    required this.userId,
    required this.fileName,
    required this.originalName,
    required this.type,
    required this.status,
    required this.uploadDate,
    required this.downloadUrl,
    required this.fileSize,
    required this.fileType,
    this.description,
    this.statusUpdatedAt,
    this.statusComment,
    this.isDeleted = false,
    this.deletedAt,
    this.deletedBy,
  });

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      fileName: json['fileName'] ?? '',
      originalName: json['originalName'] ?? '',
      type: json['type'] ?? '',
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
      isDeleted: json['isDeleted'] ?? false,
      deletedAt: json['deletedAt'] != null
          ? DateTime.tryParse(json['deletedAt'])
          : null,
      deletedBy: json['deletedBy'],
    );
  }

  String get category => type;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'fileName': fileName,
      'originalName': originalName,
      'type': type,
      'status': status.name,
      'uploadDate': uploadDate.toIso8601String(),
      'downloadUrl': downloadUrl,
      'fileSize': fileSize,
      'fileType': fileType,
      if (description != null) 'description': description,
      if (statusUpdatedAt != null) 'statusUpdatedAt': statusUpdatedAt!.toIso8601String(),
      if (statusComment != null) 'statusComment': statusComment,
      'isDeleted': isDeleted,
      if (deletedAt != null) 'deletedAt': deletedAt!.toIso8601String(),
      if (deletedBy != null) 'deletedBy': deletedBy,
    };
  }
}

class DocumentService {
  FirebaseDatabase get _database => FirebaseService.database;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final NotificationService _notificationService = NotificationService();
  final EmailService _emailService = EmailService();

  // Formats de fichiers autorisés (réduits pour base64)
  static const List<String> allowedExtensions = ['.pdf', '.jpg', '.jpeg', '.png', '.txt', '.docx'];
  static const int maxFileSize = 2 * 1024 * 1024; // 2MB pour base64

  /// Vérifie si un fichier est valide
  bool isValidFile(String fileName, int fileSize) {
    // Vérification de l'extension
    final extension = fileName.toLowerCase().substring(fileName.lastIndexOf('.'));
    if (!allowedExtensions.contains(extension)) {
      return false;
    }

    // Vérification de la taille
    if (fileSize > maxFileSize) {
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

  /// Téléverse un document (version Base64 sans Firebase Storage)
  Future<String> uploadDocument({
    required Uint8List fileBytes,
    required String fileName,
    required String type, // Accept type as string
    String? description,
  }) async {
    try {
      print('Début du téléversement de document (Base64): $fileName');
      
      final user = _auth.currentUser;
      if (user == null) throw Exception('Utilisateur non connecté');
      print('Utilisateur authentifié: ${user.uid}');

      // Vérification du fichier
      if (!isValidFile(fileName, fileBytes.length)) {
        throw Exception('Format de fichier non autorisé ou taille trop importante (max 2MB)');
      }
      print('Fichier valide: ${fileBytes.length} bytes, $fileName');

      // Génération du nom unique et de l'ID
      final uniqueFileName = fileName; // Use original fileName, or generate as needed
      final documentId = _database.ref().child('documents').push().key!;
      print('ID de document généré: $documentId');
      print('Nom de fichier unique: $uniqueFileName');

      // Encodage du fichier en base64
      print('Encodage du fichier en base64...');
      final base64Data = base64Encode(fileBytes);
      print('Fichier encodé (${base64Data.length} caractères)');

      // Détermination du type MIME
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
          mimeType = 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
          break;
      }

      // Création de l'URL data
      final dataUrl = 'data:$mimeType;base64,$base64Data';

      // Création du document
      print('Création du modèle de document...');
      final document = DocumentModel(
        id: documentId,
        userId: user.uid,
        fileName: uniqueFileName,
        originalName: fileName,
        type: type, // Save the selected type string
        status: DocumentStatus.pending,
        uploadDate: DateTime.now(),
        downloadUrl: dataUrl,
        fileSize: fileBytes.length,
        fileType: fileName.substring(fileName.lastIndexOf('.') + 1).toUpperCase(),
        description: description,
      );

      // Préparation des données à sauvegarder
      final documentData = document.toJson();
      // Stocker les données base64 séparément pour optimisation
      documentData['fileData'] = base64Data;
      documentData['mimeType'] = mimeType;
      documentData['isBase64'] = true;
      
      print('modèle créé avec ID: ${document.id}');

      // Sauvegarde dans Firebase Realtime Database
      print('Sauvegarde dans Firebase Database...');
      final docRef = _database.ref().child('documents').child(documentId);
      print('référence Firebase: ${docRef.path}');
      
      await docRef.set(documentData);
      print('Document sauvegardé dans la base de données');

      // Vérification que le document a été créé
      print('Vérification de la création dans Firebase...');
      final snapshot = await docRef.get();
      if (snapshot.exists) {
        print('Document confirmé dans Firebase');
      } else {
        print('ERREUR: Document non trouvé dans Firebase après création !');
        throw Exception('Échec de la création du document dans Firebase');
      }

      // Notification à tous les RH
      await _notificationService.createRHNotification(
        title: 'Nouveau document à valider',
        message: 'Un consultant a téléversé un document : $fileName',
        type: NotificationType.documentUploaded,
        metadata: {
          'documentId': documentId,
          'type': type,
          'fileName': fileName,
          'consultantId': user.uid,
        },
      );

      // Envoi d'emails à tous les RH
      try {
        final usersSnapshot = await _database.ref().child('users').get();
        if (usersSnapshot.exists && usersSnapshot.value != null) {
          final users = Map<String, dynamic>.from(usersSnapshot.value as Map);
          final consultantData = await AuthService().getUserData(user.uid);
          final consultantName = consultantData?['fullName']?.toString() ?? 'Consultant';
          final consultantEmail = consultantData?['email']?.toString() ?? 'Non spécifié';
          
          for (final entry in users.entries) {
            try {
              final userData = Map<String, dynamic>.from(entry.value as Map);
              if (userData['role'] == 'rh') {
                final rhEmail = userData['email']?.toString();
                final rhName = userData['fullName']?.toString() ?? 'RH';
                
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
              }
            } catch (e) {
              print('  Erreur envoi email à un RH: $e');
            }
          }
        }
      } catch (e) {
        print('Erreur lors de l\'envoi des emails aux RH: $e');
      }

      print('Document téléversé avec succès: $documentId');
      return documentId;
    } catch (e) {
      print('ERREUR lors du téléversement: $e');
      rethrow;
    }
  }

  /// Récupère les compteurs de documents de l'utilisateur (optimisé - sans charger les fichiers)
  Future<Map<String, int>> getDocumentCounts() async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('Utilisateur non connecté');

      print('📊 Récupération des compteurs pour: ${user.uid}');
      
      // Utiliser l'index des métadonnées si disponible, sinon compter depuis documents_meta
      final metaRef = _database.ref().child('documents_meta').child(user.uid);
      final metaSnapshot = await metaRef.get();
      
      int total = 0;
      int pending = 0;
      int approved = 0;
      
      if (metaSnapshot.exists) {
        // Utiliser les métadonnées légères
        final metaData = Map<String, dynamic>.from(metaSnapshot.value as Map);
        for (final entry in metaData.entries) {
          final docMeta = Map<String, dynamic>.from(entry.value as Map);
          if (docMeta['isDeleted'] == true) continue;
          
          total++;
          final status = docMeta['status'] as String?;
          if (status == 'pending') {
            pending++;
          } else if (status == 'approved') approved++;
        }
      } else {
        // Fallback: utiliser shallow query (ne charge que les clés)
        // puis charger uniquement les champs nécessaires
        final keysSnapshot = await _database.ref()
          .child('documents')
          .orderByChild('userId')
          .equalTo(user.uid)
          .get();
        
        if (keysSnapshot.exists) {
          final docsData = Map<String, dynamic>.from(keysSnapshot.value as Map);
          for (final entry in docsData.entries) {
            final docData = entry.value as Map;
            if (docData['isDeleted'] == true) continue;
            
            total++;
            final status = docData['status'] as String?;
            if (status == 'pending') {
              pending++;
            } else if (status == 'approved') approved++;
          }
        }
      }
      
      print('📊 Compteurs: total=$total, pending=$pending, approved=$approved');
      return {'total': total, 'pending': pending, 'approved': approved};
    } catch (e) {
      print('❌ Erreur comptage documents: $e');
      return {'total': 0, 'pending': 0, 'approved': 0};
    }
  }

  /// Récupère les documents de l'utilisateur connecté
  Future<List<DocumentModel>> getUserDocuments() async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('Utilisateur non connecté');

      print('Récupération des documents pour l\'utilisateur: ${user.uid}');
      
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
          
          // Exclure les documents supprimés
          if (docData['isDeleted'] == true) continue;
          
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

      print('${documents.length} documents récupérés');
      return documents;
    } catch (e) {
      print('Erreur lors de la récupération des documents: $e');
      rethrow;
    }
  }

  /// Récupère tous les documents (pour les admins)
  Future<List<DocumentModel>> getAllDocuments() async {
    try {
      print('Récupération de tous les documents (admin)');
      
      final snapshot = await _database.ref().child('documents').get();
      
      if (!snapshot.exists) {
        print('ℹAucun document trouvé dans la base');
        return [];
      }

      final documentsData = Map<String, dynamic>.from(snapshot.value as Map);
      final documents = <DocumentModel>[];

      for (final entry in documentsData.entries) {
        try {
          final docData = Map<String, dynamic>.from(entry.value as Map);
          
          // Filtrer les documents supprimés (soft delete)
          if (docData['isDeleted'] == true) {
            continue;
          }
          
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

      print('${documents.length} documents récupérés (tous)');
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

      // Récupérer les informations du document pour les notifications
      try {
        final docSnapshot = await _database.ref().child('documents').child(documentId).get();
        if (docSnapshot.exists) {
          final docData = Map<String, dynamic>.from(docSnapshot.value as Map);
          final userId = docData['userId'] as String;
          final documentName = docData['originalName'] as String;
          
          // Messages de notification différents selon le statut
          String notificationTitle;
          String notificationMessage;
          NotificationType notificationType;
          
          // Récupérer les données du consultant
          final consultantData = await AuthService().getUserData(userId);
          final consultantEmail = consultantData?['email']?.toString();
          final consultantName = consultantData?['fullName']?.toString() ?? 'Consultant';
          final documentType = docData['type']?.toString() ?? 'Document';
          
          switch (newStatus) {
            case DocumentStatus.approved:
              notificationTitle = 'Document approuvé';
              notificationMessage = 'Votre document "$documentName" a été approuvé par l\'administrateur.';
              notificationType = NotificationType.documentValidated;
              
              // Envoi email au consultant
              if (consultantEmail != null && consultantEmail.contains('@')) {
                try {
                  await _emailService.sendDocumentValidatedEmail(
                    consultantEmail: consultantEmail,
                    consultantName: consultantName,
                    documentName: documentName,
                    documentType: documentType,
                  );
                  print('  Email de validation envoyé à $consultantEmail');
                } catch (e) {
                  print('  Échec envoi email de validation: $e');
                }
              }
              break;
              
            case DocumentStatus.rejected:
              notificationTitle = 'Document refusé';
              notificationMessage = 'Votre document "$documentName" a été refusé.${comment != null ? ' Raison: $comment' : ''}';
              notificationType = NotificationType.documentRejected;
              
              // Envoi email au consultant
              if (consultantEmail != null && consultantEmail.contains('@') && comment != null) {
                try {
                  await _emailService.sendDocumentRejectedEmail(
                    consultantEmail: consultantEmail,
                    consultantName: consultantName,
                    documentName: documentName,
                    documentType: documentType,
                    rejectionReason: comment,
                  );
                  print('  Email de refus envoyé à $consultantEmail');
                } catch (e) {
                  print('  Échec envoi email de refus: $e');
                }
              }
              break;
              
            case DocumentStatus.needsRevision:
              notificationTitle = 'Document à réviser';
              notificationMessage = 'Votre document "$documentName" nécessite des modifications.${comment != null ? ' Détails: $comment' : ''}';
              notificationType = NotificationType.documentValidated;
              
              // Envoi email au consultant
              if (consultantEmail != null && consultantEmail.contains('@') && comment != null) {
                try {
                  await _emailService.sendDocumentNeedsRevisionEmail(
                    consultantEmail: consultantEmail,
                    consultantName: consultantName,
                    documentName: documentName,
                    documentType: documentType,
                    revisionComment: comment,
                  );
                  print('  Email de révision envoyé à $consultantEmail');
                } catch (e) {
                  print('  Échec envoi email de révision: $e');
                }
              }
              break;
              
            default:
              notificationTitle = 'Statut de document mis à jour';
              notificationMessage = 'Le statut de votre document "$documentName" est maintenant: ${newStatus.displayName}';
              notificationType = NotificationType.documentValidated;
          }
          
          await _notificationService.createNotification(
            userId: userId,
            title: notificationTitle,
            message: notificationMessage,
            type: notificationType,
            metadata: {
              'documentId': documentId,
              'newStatus': newStatus.name,
              'documentName': documentName,
              if (comment != null && comment.isNotEmpty) 'rejectionReason': comment,
            },
          );
          print('Notification utilisateur créée pour statut ${newStatus.name}');
        }
      } catch (notificationError) {
        print('Notification utilisateur ignorée (problème de permissions): $notificationError');
      }
    } catch (e) {
      print('Erreur lors de la mise à jour du statut: $e');
      rethrow;
    }
  }

  /// Refuse un document avec raison obligatoire
  Future<void> rejectDocument(String documentId, String rejectionReason) async {
    if (rejectionReason.trim().isEmpty) {
      throw Exception('Une raison de refus doit être fournie');
    }
    
    await updateDocumentStatus(documentId, DocumentStatus.rejected, comment: rejectionReason.trim());
  }

  /// Supprime un document (soft delete)
  Future<void> deleteDocument(String documentId) async {
    try {
      print('Suppression (soft delete) du document $documentId');
      
      final user = _auth.currentUser;
      if (user == null) throw Exception('Utilisateur non connecté');
      
      await _database.ref().child('documents').child(documentId).update({
        'isDeleted': true,
        'deletedAt': DateTime.now().toIso8601String(),
        'deletedBy': user.uid,
      });
      
      print('Document marqué comme supprimé');
    } catch (e) {
      print('Erreur lors de la suppression du document: $e');
      rethrow;
    }
  }

  /// Restaure un document supprimé
  Future<void> restoreDocument(String documentId) async {
    try {
      print('Restauration du document $documentId');
      
      await _database.ref().child('documents').child(documentId).update({
        'isDeleted': false,
        'deletedAt': null,
        'deletedBy': null,
      });
      
      print('Document restauré');
    } catch (e) {
      print('Erreur lors de la restauration du document: $e');
      rethrow;
    }
  }

  /// Supprime définitivement un document (hard delete)
  Future<void> permanentlyDeleteDocument(String documentId) async {
    try {
      print('Suppression définitive du document $documentId');
      
      await _database.ref().child('documents').child(documentId).remove();
      
      print('Document supprimé définitivement');
    } catch (e) {
      print('Erreur lors de la suppression définitive du document: $e');
      rethrow;
    }
  }

  /// Récupère les documents supprimés (pour la corbeille)
  Future<List<DocumentModel>> getDeletedDocuments() async {
    try {
      print('Récupération des documents supprimés');
      
      final snapshot = await _database.ref().child('documents').get();
      
      if (!snapshot.exists) {
        return [];
      }

      final documentsData = Map<String, dynamic>.from(snapshot.value as Map);
      final documents = <DocumentModel>[];

      for (final entry in documentsData.entries) {
        try {
          final docData = Map<String, dynamic>.from(entry.value as Map);
          
          // Filtrer uniquement les documents supprimés
          if (docData['isDeleted'] == true) {
            // Retirer les données base64 pour la liste
            final cleanDocData = Map<String, dynamic>.from(docData);
            cleanDocData.remove('fileData');
            
            final document = DocumentModel.fromJson(cleanDocData);
            documents.add(document);
          }
        } catch (e) {
          print('Erreur lors du parsing du document ${entry.key}: $e');
          continue;
        }
      }

      print('${documents.length} documents supprimés récupérés');
      return documents;
    } catch (e) {
      print('Erreur lors de la récupération des documents supprimés: $e');
      rethrow;
    }
  }

  /// Télécharge un document (retourne les bytes du fichier)
  Future<Uint8List> downloadDocument(String documentId) async {
    try {
      final fileData = await getFileData(documentId);
      if (fileData == null) {
        throw Exception('Fichier non trouvé');
      }

      return base64Decode(fileData);
    } catch (e) {
      print('Erreur lors du téléchargement: $e');
      rethrow;
    }
  }
}