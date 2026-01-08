import 'dart:typed_data';
import 'dart:convert';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_service.dart';
import 'notification_service.dart';
import 'auth_service.dart';
import 'email_service.dart';

/// Modèle de document général (accessible à tous les consultants)
class GeneralDocumentModel {
  final String id;
  final String uploadedByUserId;
  final String uploadedByName;
  final String fileName;
  final String originalName;
  final String category; // 'modele_cra', 'modele_notes_frais', 'livret_accueil', 'autre'
  final String title;
  final DateTime uploadDate;
  final DateTime? updatedAt;
  final String downloadUrl;
  final int fileSize;
  final String fileType;
  final String? description;
  final bool isDeleted;
  final DateTime? deletedAt;
  final String? deletedBy;

  GeneralDocumentModel({
    required this.id,
    required this.uploadedByUserId,
    required this.uploadedByName,
    required this.fileName,
    required this.originalName,
    required this.category,
    required this.title,
    required this.uploadDate,
    this.updatedAt,
    required this.downloadUrl,
    required this.fileSize,
    required this.fileType,
    this.description,
    this.isDeleted = false,
    this.deletedAt,
    this.deletedBy,
  });

  factory GeneralDocumentModel.fromJson(Map<String, dynamic> json) {
    return GeneralDocumentModel(
      id: json['id'] ?? '',
      uploadedByUserId: json['uploadedByUserId'] ?? '',
      uploadedByName: json['uploadedByName'] ?? '',
      fileName: json['fileName'] ?? '',
      originalName: json['originalName'] ?? '',
      category: json['category'] ?? 'autre',
      title: json['title'] ?? '',
      uploadDate: DateTime.tryParse(json['uploadDate'] ?? '') ?? DateTime.now(),
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt']) : null,
      downloadUrl: json['downloadUrl'] ?? '',
      fileSize: json['fileSize'] ?? 0,
      fileType: json['fileType'] ?? '',
      description: json['description'],
      isDeleted: json['isDeleted'] ?? false,
      deletedAt: json['deletedAt'] != null ? DateTime.tryParse(json['deletedAt']) : null,
      deletedBy: json['deletedBy'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uploadedByUserId': uploadedByUserId,
      'uploadedByName': uploadedByName,
      'fileName': fileName,
      'originalName': originalName,
      'category': category,
      'title': title,
      'uploadDate': uploadDate.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
      'downloadUrl': downloadUrl,
      'fileSize': fileSize,
      'fileType': fileType,
      if (description != null) 'description': description,
      'isDeleted': isDeleted,
      if (deletedAt != null) 'deletedAt': deletedAt!.toIso8601String(),
      if (deletedBy != null) 'deletedBy': deletedBy,
    };
  }

  /// Retourne le nom d'affichage de la catégorie
  String get categoryDisplayName {
    switch (category) {
      case 'modele_cra':
        return 'Modèle CRA';
      case 'modele_notes_frais':
        return 'Modèle Notes de Frais';
      case 'livret_accueil':
        return 'Livret d\'accueil';
      default:
        return 'Autre';
    }
  }
}

/// Service de gestion des documents généraux
class GeneralDocumentService {
  final FirebaseDatabase _database = FirebaseService.database;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final NotificationService _notificationService = NotificationService();
  final AuthService _authService = AuthService();
  final EmailService _emailService = EmailService();

  static const List<String> allowedExtensions = ['.pdf', '.jpg', '.jpeg', '.png', '.txt', '.docx', '.doc', '.xlsx', '.xls', '.csv'];
  static const int maxFileSize = 20 * 1024 * 1024; // 20MB max

  /// Catégories disponibles pour les documents généraux
  static const Map<String, String> categories = {
    'modele_cra': 'Modèle CRA',
    'modele_notes_frais': 'Modèle Notes de Frais',
    'livret_accueil': 'Livret d\'accueil',
    'autre': 'Autre',
  };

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

  /// Upload un document général (RH uniquement)
  Future<String> uploadGeneralDocument({
    required Uint8List fileBytes,
    required String fileName,
    required String category,
    required String title,
    String? description,
    required String uploaderName,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('Utilisateur non connecté');
      
      if (!isValidFile(fileName, fileBytes.length)) {
        throw Exception('Format de fichier non autorisé ou taille trop importante (max 5MB)');
      }

      final documentId = _database.ref().child('general_documents').push().key!;
      final base64Data = base64Encode(fileBytes);
      final extension = fileName.toLowerCase().substring(fileName.lastIndexOf('.'));
      
      String mimeType = 'application/octet-stream';
      switch (extension) {
        case '.pdf': mimeType = 'application/pdf'; break;
        case '.jpg':
        case '.jpeg': mimeType = 'image/jpeg'; break;
        case '.png': mimeType = 'image/png'; break;
        case '.txt': mimeType = 'text/plain'; break;
        case '.csv': mimeType = 'text/csv'; break;
        case '.docx':
        case '.doc': mimeType = 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'; break;
        case '.xlsx':
        case '.xls': mimeType = 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'; break;
      }
      
      final uniqueFileName = 'general_${category}_${DateTime.now().millisecondsSinceEpoch}_$fileName';
      
      final generalDocument = GeneralDocumentModel(
        id: documentId,
        uploadedByUserId: user.uid,
        uploadedByName: uploaderName,
        fileName: uniqueFileName,
        originalName: fileName,
        category: category,
        title: title,
        uploadDate: DateTime.now(),
        downloadUrl: '', // On ne stocke plus l'URL base64 dans les métadonnées
        fileSize: fileBytes.length,
        fileType: extension.replaceAll('.', '').toUpperCase(),
        description: description,
      );

      // Séparer les métadonnées et les données du fichier
      final documentData = generalDocument.toJson();
      documentData['mimeType'] = mimeType;
      documentData['isBase64'] = true;
      
      // Stocker les métadonnées (sans les données du fichier) dans general_documents
      await _database.ref().child('general_documents').child(documentId).set(documentData);
      
      // Stocker les données du fichier séparément dans general_documents_files
      await _database.ref().child('general_documents_files').child(documentId).set({
        'fileData': base64Data,
        'mimeType': mimeType,
      });

      print('✅ Document général uploadé: $title ($category)');
      print('🔔 Début envoi notifications...');
      
      // Envoyer les notifications à tous les consultants
      try {
        await _sendNotificationsToAllConsultants(
          documentTitle: title,
          category: category,
          uploaderName: uploaderName,
        );
        print('🔔 Fin envoi notifications - SUCCÈS');
      } catch (notifError) {
        print('🔔 Erreur envoi notifications: $notifError');
      }
      
      return documentId;
    } catch (e) {
      print('❌ Erreur upload document général: $e');
      rethrow;
    }
  }

  /// Récupère tous les documents généraux (pour les consultants)
  Future<List<GeneralDocumentModel>> getAllGeneralDocuments() async {
    try {
      final snapshot = await _database.ref().child('general_documents').get();
      
      if (!snapshot.exists) {
        print('Aucun document général trouvé');
        return [];
      }

      final documentsData = Map<String, dynamic>.from(snapshot.value as Map);
      final documents = <GeneralDocumentModel>[];

      for (final entry in documentsData.entries) {
        try {
          final docData = Map<String, dynamic>.from(entry.value as Map);
          
          // Exclure les documents supprimés
          if (docData['isDeleted'] == true) continue;
          
          // Retirer les données base64 pour la liste
          final cleanDocData = Map<String, dynamic>.from(docData);
          cleanDocData.remove('fileData');
          
          final document = GeneralDocumentModel.fromJson(cleanDocData);
          documents.add(document);
        } catch (e) {
          print('Erreur parsing document général ${entry.key}: $e');
          continue;
        }
      }

      // Trier par date de mise à jour (plus récent en premier)
      documents.sort((a, b) => (b.updatedAt ?? b.uploadDate).compareTo(a.updatedAt ?? a.uploadDate));
      
      print('📄 ${documents.length} documents généraux récupérés');
      return documents;
    } catch (e) {
      print('❌ Erreur récupération documents généraux: $e');
      rethrow;
    }
  }

  /// Récupère les données complètes d'un document (avec le fichier)
  /// Les données du fichier sont stockées séparément pour optimiser la mémoire
  Future<Map<String, dynamic>?> getDocumentWithData(String documentId) async {
    try {
      // Récupérer les métadonnées
      final metadataSnapshot = await _database.ref().child('general_documents').child(documentId).get();
      if (!metadataSnapshot.exists) return null;
      
      final metadata = Map<String, dynamic>.from(metadataSnapshot.value as Map);
      
      // Récupérer les données du fichier depuis le nœud séparé
      final fileSnapshot = await _database.ref().child('general_documents_files').child(documentId).get();
      if (fileSnapshot.exists) {
        final fileData = Map<String, dynamic>.from(fileSnapshot.value as Map);
        metadata['fileData'] = fileData['fileData'];
        metadata['mimeType'] = fileData['mimeType'];
      } else {
        // Fallback: les anciennes données peuvent être dans le nœud principal
        // (pour la compatibilité avec les documents existants)
      }
      
      return metadata;
    } catch (e) {
      print('❌ Erreur récupération document complet: $e');
      rethrow;
    }
  }

  /// Met à jour un document général (RH uniquement)
  Future<void> updateGeneralDocument({
    required String documentId,
    String? title,
    String? category,
    String? description,
    Uint8List? newFileBytes,
    String? newFileName,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('Utilisateur non connecté');

      final updates = <String, dynamic>{
        'updatedAt': DateTime.now().toIso8601String(),
      };

      if (title != null) updates['title'] = title;
      if (category != null) updates['category'] = category;
      if (description != null) updates['description'] = description;

      // Si nouveau fichier
      if (newFileBytes != null && newFileName != null) {
        if (!isValidFile(newFileName, newFileBytes.length)) {
          throw Exception('Format de fichier non autorisé ou taille trop importante');
        }

        final base64Data = base64Encode(newFileBytes);
        final extension = newFileName.toLowerCase().substring(newFileName.lastIndexOf('.'));
        
        String mimeType = 'application/octet-stream';
        switch (extension) {
          case '.pdf': mimeType = 'application/pdf'; break;
          case '.jpg':
          case '.jpeg': mimeType = 'image/jpeg'; break;
          case '.png': mimeType = 'image/png'; break;
          case '.txt': mimeType = 'text/plain'; break;
          case '.csv': mimeType = 'text/csv'; break;
          case '.docx':
          case '.doc': mimeType = 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'; break;
          case '.xlsx':
          case '.xls': mimeType = 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'; break;
        }

        // Mettre à jour les métadonnées du fichier
        updates['mimeType'] = mimeType;
        updates['originalName'] = newFileName;
        updates['fileSize'] = newFileBytes.length;
        updates['fileType'] = extension.replaceAll('.', '').toUpperCase();
        
        // Stocker les données du fichier dans le nœud séparé
        await _database.ref().child('general_documents_files').child(documentId).set({
          'fileData': base64Data,
          'mimeType': mimeType,
        });
      }

      await _database.ref().child('general_documents').child(documentId).update(updates);
      print('✅ Document général mis à jour: $documentId');
    } catch (e) {
      print('❌ Erreur mise à jour document général: $e');
      rethrow;
    }
  }

  /// Supprime un document général (soft delete)
  Future<void> deleteGeneralDocument(String documentId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('Utilisateur non connecté');

      await _database.ref().child('general_documents').child(documentId).update({
        'isDeleted': true,
        'deletedAt': DateTime.now().toIso8601String(),
        'deletedBy': user.uid,
      });

      print('✅ Document général supprimé: $documentId');
    } catch (e) {
      print('❌ Erreur suppression document général: $e');
      rethrow;
    }
  }

  /// Supprime définitivement un document (hard delete)
  Future<void> permanentlyDeleteGeneralDocument(String documentId) async {
    try {
      // Supprimer les métadonnées
      await _database.ref().child('general_documents').child(documentId).remove();
      // Supprimer aussi les données du fichier
      await _database.ref().child('general_documents_files').child(documentId).remove();
      print('✅ Document général définitivement supprimé: $documentId');
    } catch (e) {
      print('❌ Erreur suppression définitive: $e');
      rethrow;
    }
  }

  /// Recherche dans les documents généraux
  Future<List<GeneralDocumentModel>> searchGeneralDocuments(String query) async {
    try {
      final allDocs = await getAllGeneralDocuments();
      final lowerQuery = query.toLowerCase();
      
      return allDocs.where((doc) {
        return doc.title.toLowerCase().contains(lowerQuery) ||
               doc.originalName.toLowerCase().contains(lowerQuery) ||
               doc.categoryDisplayName.toLowerCase().contains(lowerQuery) ||
               (doc.description?.toLowerCase().contains(lowerQuery) ?? false);
      }).toList();
    } catch (e) {
      print('❌ Erreur recherche documents généraux: $e');
      rethrow;
    }
  }

  /// Filtre par catégorie
  Future<List<GeneralDocumentModel>> getDocumentsByCategory(String category) async {
    try {
      final allDocs = await getAllGeneralDocuments();
      return allDocs.where((doc) => doc.category == category).toList();
    } catch (e) {
      print('❌ Erreur filtrage par catégorie: $e');
      rethrow;
    }
  }

  /// Envoie des notifications (in-app et email) à tous les consultants
  Future<void> _sendNotificationsToAllConsultants({
    required String documentTitle,
    required String category,
    required String uploaderName,
  }) async {
    try {
      print('📢 ======= DÉBUT ENVOI NOTIFICATIONS =======');
      print('📢 Document: $documentTitle | Catégorie: $category | Par: $uploaderName');
      
      // Récupérer tous les consultants
      final consultants = await _authService.getConsultants();
      print('📢 Nombre de consultants récupérés: ${consultants.length}');
      
      if (consultants.isEmpty) {
        print('⚠️ AUCUN CONSULTANT TROUVÉ - Vérifier la base de données');
        return;
      }
      
      // Debug: afficher les consultants
      for (int i = 0; i < consultants.length; i++) {
        final c = consultants[i];
        print('   📋 Consultant ${i+1}: uid=${c['uid']}, email=${c['email']}, name=${c['fullName']}');
      }
      
      final categoryDisplayName = categories[category] ?? category;
      
      for (final consultant in consultants) {
        final consultantId = consultant['uid'] as String?;
        final consultantEmail = consultant['email'] as String?;
        final consultantName = consultant['fullName'] as String? ?? 'Consultant';
        
        if (consultantId == null) continue;
        
        // 1. Notification in-app
        try {
          await _notificationService.createNotification(
            userId: consultantId,
            title: 'Nouveau document général',
            message: 'Un nouveau document "$documentTitle" ($categoryDisplayName) a été mis à disposition par $uploaderName.',
            type: NotificationType.documentShared,
            metadata: {
              'documentTitle': documentTitle,
              'category': category,
              'categoryDisplayName': categoryDisplayName,
              'uploaderName': uploaderName,
            },
          );
          print('   ✅ Notification in-app envoyée à $consultantName');
        } catch (e) {
          print('   ⚠️ Erreur notification in-app pour $consultantName: $e');
        }
        
        // 2. Notification par email
        if (consultantEmail != null && consultantEmail.isNotEmpty) {
          try {
            await _emailService.sendEmail(
              to: consultantEmail,
              subject: '📄 Nouveau document général disponible - $documentTitle',
              text: '''
Bonjour $consultantName,

Un nouveau document général a été mis à votre disposition :

📄 Document : $documentTitle
📁 Catégorie : $categoryDisplayName
👤 Publié par : $uploaderName

Vous pouvez le consulter et le télécharger depuis la section "Documents Généraux" de votre espace consultant.

Cordialement,
L'équipe Sunlog Portage
''',
              html: '''
<!DOCTYPE html>
<html>
<head>
  <style>
    body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; line-height: 1.6; color: #333; }
    .container { max-width: 600px; margin: 0 auto; padding: 20px; }
    .header { background: linear-gradient(135deg, #057E43, #0a9e5a); color: white; padding: 30px; text-align: center; border-radius: 12px 12px 0 0; }
    .content { background: #f9f9f9; padding: 30px; border-radius: 0 0 12px 12px; }
    .document-card { background: white; border-left: 4px solid #057E43; padding: 20px; margin: 20px 0; border-radius: 8px; box-shadow: 0 2px 8px rgba(0,0,0,0.1); }
    .info-row { display: flex; margin: 10px 0; }
    .info-label { font-weight: bold; color: #666; width: 120px; }
    .info-value { color: #333; }
    .cta-button { display: inline-block; background: #057E43; color: white; padding: 12px 30px; text-decoration: none; border-radius: 8px; margin-top: 20px; }
    .footer { text-align: center; color: #666; font-size: 12px; margin-top: 20px; }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <h1 style="margin: 0;">📄 Nouveau Document Général</h1>
    </div>
    <div class="content">
      <p>Bonjour <strong>$consultantName</strong>,</p>
      <p>Un nouveau document général a été mis à votre disposition :</p>
      
      <div class="document-card">
        <div class="info-row">
          <span class="info-label">📄 Document :</span>
          <span class="info-value"><strong>$documentTitle</strong></span>
        </div>
        <div class="info-row">
          <span class="info-label">📁 Catégorie :</span>
          <span class="info-value">$categoryDisplayName</span>
        </div>
        <div class="info-row">
          <span class="info-label">👤 Publié par :</span>
          <span class="info-value">$uploaderName</span>
        </div>
      </div>
      
      <p>Vous pouvez le consulter et le télécharger depuis la section <strong>"Documents Généraux"</strong> de votre espace consultant.</p>
      
      <p class="footer">
        Cordialement,<br>
        <strong>L'équipe Sunlog Portage</strong>
      </p>
    </div>
  </div>
</body>
</html>
''',
            );
            print('   ✅ Email envoyé à $consultantEmail');
          } catch (e) {
            print('   ⚠️ Erreur email pour $consultantEmail: $e');
          }
        }
      }
      
      print('📢 Notifications terminées: ${consultants.length} consultants notifiés');
    } catch (e) {
      print('❌ Erreur envoi notifications: $e');
      // Ne pas relancer l'erreur - les notifications sont non-bloquantes
    }
  }

  /// Migre les anciens documents pour séparer les données base64
  /// À appeler une seule fois pour nettoyer les données existantes
  Future<void> migrateOldDocuments() async {
    try {
      print('🔄 Migration des anciens documents généraux...');
      
      final snapshot = await _database.ref().child('general_documents').get();
      if (!snapshot.exists) {
        print('Aucun document à migrer');
        return;
      }
      
      final documentsData = Map<String, dynamic>.from(snapshot.value as Map);
      int migratedCount = 0;
      
      for (final entry in documentsData.entries) {
        try {
          final docData = Map<String, dynamic>.from(entry.value as Map);
          final documentId = entry.key;
          
          // Vérifier si le document a des données fileData dans le nœud principal
          if (docData.containsKey('fileData') && docData['fileData'] != null) {
            final fileData = docData['fileData'];
            final mimeType = docData['mimeType'] ?? 'application/octet-stream';
            
            // Déplacer les données vers le nœud séparé
            await _database.ref().child('general_documents_files').child(documentId).set({
              'fileData': fileData,
              'mimeType': mimeType,
            });
            
            // Supprimer les données du nœud principal
            await _database.ref().child('general_documents').child(documentId).child('fileData').remove();
            
            migratedCount++;
            print('   ✅ Document migré: $documentId');
          }
        } catch (e) {
          print('   ⚠️ Erreur migration ${entry.key}: $e');
        }
      }
      
      print('🔄 Migration terminée: $migratedCount documents migrés');
    } catch (e) {
      print('❌ Erreur migration: $e');
    }
  }
}
