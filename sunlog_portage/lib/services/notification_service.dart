import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'firebase_service.dart';

enum NotificationType {
documentUploaded('document_uploaded', 'Document téléversé'),
documentValidated('document_validated', 'Document validé'),
documentRejected('document_rejected', 'Document refusé'),
documentShared('document_shared', 'Document partagé'),
userCreated('user_created', 'Utilisateur créé');

const NotificationType(this.code, this.displayName);
final String code;
final String displayName;
}

class NotificationModel {
final String id;
final String userId;
final String title;
final String message;
final NotificationType type;
final DateTime timestamp;
final bool isRead;
  final Map<String, dynamic>? metadata;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.metadata,
  });

  factory NotificationModel.fromJson(String id, Map<String, dynamic> json) {
    // Gestion sécurisée du metadata qui peut être LinkedMap
    Map<String, dynamic>? safeMetadata;
    if (json['metadata'] != null) {
      try {
        safeMetadata = Map<String, dynamic>.from(json['metadata'] as Map);
      } catch (e) {
        print('Erreur conversion metadata: $e');
        safeMetadata = null;
      }
    }

    return NotificationModel(
      id: id,
      userId: json['userId']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      type: NotificationType.values.firstWhere(
        (type) => type.code == json['type']?.toString(),
        orElse: () => NotificationType.documentUploaded,
      ),
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] ?? 0),
      isRead: json['isRead'] == true,
      metadata: safeMetadata,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'title': title,
      'message': message,
      'type': type.code,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'isRead': isRead,
      'metadata': metadata,
    };
  }

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      userId: userId,
      title: title,
      message: message,
      type: type,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
      metadata: metadata,
    );
  }
}

class NotificationService {
  /// Crée une notification pour tous les RH
  Future<void> createRHNotification({
    required String title,
    required String message,
    required NotificationType type,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      print('[DEBUGING] createRHNotification: Démarrage');
      final usersSnapshot = await _database.ref().child('users').get();
      print('[DEBUGING] createRHNotification: usersSnapshot.exists=${usersSnapshot.exists}');
      if (!usersSnapshot.exists || usersSnapshot.value == null) {
        print('[DEBUGING] createRHNotification: Aucun utilisateur trouvé');
        return;
      }

      final users = Map<String, dynamic>.from(usersSnapshot.value as Map);
      print('[DEBUGING] createRHNotification: Utilisateurs récupérés (${users.length})');
      final List<Future<void>> notificationTasks = [];

      users.forEach((uid, userData) {
        try {
          final user = Map<String, dynamic>.from(userData as Map);
          print('[DEBUGING] createRHNotification: Utilisateur $uid, role=${user['role']}');
          if (user['role'] == 'rh') {
            print('[DEBUGING] createRHNotification: Création notification RH pour $uid');
            notificationTasks.add(
              createNotification(
                userId: uid,
                title: title,
                message: message,
                type: type,
                metadata: metadata,
              ),
            );
          }
        } catch (e) {
          print('[DEBUGINGG] Erreur parsing utilisateur $uid: $e');
        }
      });

      await Future.wait(notificationTasks);
      print('[DEBUGING] Notifications envoyées à tous les RH');
    } catch (e) {
      print('[DEBUGING] Erreur lors de l\'envoi aux RH: $e');
      rethrow;
    }
  }
  FirebaseDatabase get _database => FirebaseService.database;

  /// Crée une notification pour un utilisateur spécifique
  Future<void> createNotification({
    required String userId,
    required String title,
    required String message,
    required NotificationType type,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      print('[DEBUGING] createNotification: Démarrage pour $userId');
      final notificationId = _database.ref().child('notifications').child(userId).push().key!;
      print('[DEBUGING] createNotification: notificationId=$notificationId');
      final notification = NotificationModel(
        id: notificationId,
        userId: userId,
        title: title,
        message: message,
        type: type,
        timestamp: DateTime.now(),
        metadata: metadata,
      );

      print('[DEBUGING] createNotification: toJson=${notification.toJson()}');
      await _database
          .ref()
          .child('notifications')
          .child(userId)
          .child(notificationId)
          .set(notification.toJson());

      print('[DEBUGING] Notification créée pour $userId: $title');
    } catch (e) {
      print('[DEBUGING] Erreur lors de la création de la notification: $e');
      rethrow;
    }
  }

  /// Crée une notification pour tous les administrateurs
  Future<void> createAdminNotification({
    required String title,
    required String message,
    required NotificationType type,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      // Récupérer tous les utilisateurs admin
      final usersSnapshot = await _database.ref().child('users').get();
      if (!usersSnapshot.exists || usersSnapshot.value == null) return;

      final users = Map<String, dynamic>.from(usersSnapshot.value as Map);
      final List<Future<void>> notificationTasks = [];

      users.forEach((uid, userData) {
        try {
          final user = Map<String, dynamic>.from(userData as Map);
          if (user['role'] == 'admin') {
            notificationTasks.add(
              createNotification(
                userId: uid,
                title: title,
                message: message,
                type: type,
                metadata: metadata,
              ),
            );
          }
        } catch (e) {
          print('Erreur lors du parsing de l\'utilisateur $uid: $e');
        }
      });

      await Future.wait(notificationTasks);
      print('Notifications envoyées à tous les administrateurs');
    } catch (e) {
      print('Erreur lors de l\'envoi aux admins: $e');
      rethrow;
    }
  }

  /// Récupère les notifications de l'utilisateur connecté
  Future<List<NotificationModel>> getUserNotifications() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Utilisateur non connecté');

      final snapshot = await _database
          .ref()
          .child('notifications')
          .child(user.uid)
          .orderByChild('timestamp')
          .get();

      if (!snapshot.exists || snapshot.value == null) return [];

      final List<NotificationModel> notifications = [];
      final data = Map<String, dynamic>.from(snapshot.value as Map);

      data.forEach((key, value) {
        try {
          final notificationData = Map<String, dynamic>.from(value as Map);
          notifications.add(NotificationModel.fromJson(key, notificationData));
        } catch (e) {
          print('Erreur lors du parsing de la notification $key: $e');
        }
      });

      // Trier par timestamp décroissant (plus récent en premier)
      notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return notifications;
    } catch (e) {
      print('Erreur lors de la récupération des notifications: $e');
      return [];
    }
  }

  /// Récupère toutes les notifications d'un utilisateur spécifique
  Future<List<NotificationModel>> getUserNotificationsById(String userId) async {
    try {
      final snapshot = await _database
          .ref()
          .child('notifications')
          .child(userId)
          .orderByChild('timestamp')
          .get();

      if (!snapshot.exists || snapshot.value == null) return [];

      final List<NotificationModel> notifications = [];
      final data = Map<String, dynamic>.from(snapshot.value as Map);

      data.forEach((key, value) {
        try {
          final notificationData = Map<String, dynamic>.from(value as Map);
          notifications.add(NotificationModel.fromJson(key, notificationData));
        } catch (e) {
          print('Erreur lors du parsing de la notification $key: $e');
        }
      });

      notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return notifications;
    } catch (e) {
      print('Erreur lors de la récupération des notifications: $e');
      return [];
    }
  }

  /// Marque une notification comme lue (utilisateur connecté)
  Future<void> markAsRead(String notificationId) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Utilisateur non connecté');

      await _database
          .ref()
          .child('notifications')
          .child(user.uid)
          .child(notificationId)
          .update({'isRead': true});
      
      print('Notification marquée comme lue: $notificationId');
    } catch (e) {
      print('Erreur lors du marquage comme lu: $e');
      rethrow;
    }
  }

  /// Marque une notification comme lue pour un utilisateur spécifique
  Future<void> markAsReadForUser(String userId, String notificationId) async {
    try {
      await _database
          .ref()
          .child('notifications')
          .child(userId)
          .child(notificationId)
          .update({'isRead': true});
      
      print('Notification marquée comme lue: $notificationId');
    } catch (e) {
      print('Erreur lors du marquage comme lu: $e');
      rethrow;
    }
  }

  /// Marque toutes les notifications comme lues
  Future<void> markAllAsRead(String userId) async {
    try {
      final snapshot = await _database
          .ref()
          .child('notifications')
          .child(userId)
          .get();

      if (!snapshot.exists || snapshot.value == null) return;

      final data = Map<String, dynamic>.from(snapshot.value as Map);
      final Map<String, Object> updates = {};

      data.forEach((key, value) {
        updates['$key/isRead'] = true;
      });

      if (updates.isNotEmpty) {
        await _database
            .ref()
            .child('notifications')
            .child(userId)
            .update(updates);
      }

      print('Toutes les notifications marquées comme lues pour $userId');
    } catch (e) {
      print('Erreur lors du marquage global: $e');
      rethrow;
    }
  }

  /// Supprime une notification (utilisateur connecté)
  Future<void> deleteNotification(String notificationId) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Utilisateur non connecté');

      await _database
          .ref()
          .child('notifications')
          .child(user.uid)
          .child(notificationId)
          .remove();
      
      print('Notification supprimée: $notificationId');
    } catch (e) {
      print('Erreur lors de la suppression: $e');
      rethrow;
    }
  }

  /// Supprime une notification pour un utilisateur spécifique
  Future<void> deleteNotificationForUser(String userId, String notificationId) async {
    try {
      await _database
          .ref()
          .child('notifications')
          .child(userId)
          .child(notificationId)
          .remove();
      
      print('Notification supprimée: $notificationId');
    } catch (e) {
      print('Erreur lors de la suppression: $e');
      rethrow;
    }
  }

  /// Supprime toutes les notifications d'un utilisateur
  Future<void> deleteAllNotifications(String userId) async {
    try {
      await _database
          .ref()
          .child('notifications')
          .child(userId)
          .remove();
      
      print('Toutes les notifications supprimées pour $userId');
    } catch (e) {
      print('Erreur lors de la suppression globale: $e');
      rethrow;
    }
  }

  /// Compte le nombre de notifications non lues
  Future<int> getUnreadCount(String userId) async {
    try {
      final snapshot = await _database
          .ref()
          .child('notifications')
          .child(userId)
          .orderByChild('isRead')
          .equalTo(false)
          .get();

      if (!snapshot.exists || snapshot.value == null) return 0;
      
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      return data.length;
    } catch (e) {
      print('Erreur lors du comptage: $e');
      return 0;
    }
  }

  /// Écoute les changements de notifications en temps réel
  Stream<List<NotificationModel>> watchUserNotifications(String userId) {
    return _database
        .ref()
        .child('notifications')
        .child(userId)
        .orderByChild('timestamp')
        .onValue
        .map((event) {
      if (!event.snapshot.exists || event.snapshot.value == null) {
        return <NotificationModel>[];
      }

      final List<NotificationModel> notifications = [];
      try {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);

        data.forEach((key, value) {
          try {
            final notificationData = Map<String, dynamic>.from(value as Map);
            notifications.add(NotificationModel.fromJson(key, notificationData));
          } catch (e) {
            print('Erreur lors du parsing de la notification $key: $e');
          }
        });
      } catch (e) {
        print('Erreur lors du parsing des données: $e');
        return <NotificationModel>[];
      }

      notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return notifications;
    });
  }

  /// Écoute le nombre de notifications non lues (utilisateur connecté)
  Stream<int> watchUnreadCount() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return Stream.value(0);

    return _database
        .ref()
        .child('notifications')
        .child(user.uid)
        .onValue
        .map((event) {
      if (!event.snapshot.exists || event.snapshot.value == null) return 0;

      int unreadCount = 0;
      try {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);

        data.forEach((key, value) {
          try {
            final notification = Map<String, dynamic>.from(value as Map);
            if (notification['isRead'] == false || notification['isRead'] == null) {
              unreadCount++;
            }
          } catch (e) {
            print('Erreur lors du parsing de la notification $key: $e');
          }
        });
      } catch (e) {
        print('Erreur lors du parsing des données: $e');
        return 0;
      }

      return unreadCount;
    });
  }

  /// Écoute le nombre de notifications non lues pour un utilisateur spécifique
  Stream<int> watchUnreadCountForUser(String userId) {
    return _database
        .ref()
        .child('notifications')
        .child(userId)
        .onValue
        .map((event) {
      if (!event.snapshot.exists || event.snapshot.value == null) return 0;

      int unreadCount = 0;
      try {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);

        data.forEach((key, value) {
          try {
            final notification = Map<String, dynamic>.from(value as Map);
            if (notification['isRead'] == false || notification['isRead'] == null) {
              unreadCount++;
            }
          } catch (e) {
            print('Erreur lors du parsing de la notification $key: $e');
          }
        });
      } catch (e) {
        print('Erreur lors du parsing des données: $e');
        return 0;
      }

      return unreadCount;
    });
  }

  /// Stream des notifications de l'utilisateur connecté
  Stream<List<NotificationModel>> getUserNotificationsStream() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return Stream.value([]);

    return _database
        .ref()
        .child('notifications')
        .child(user.uid)
        .onValue
        .map((event) {
      if (!event.snapshot.exists || event.snapshot.value == null) {
        return <NotificationModel>[];
      }

      final notifications = <NotificationModel>[];
      try {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);

        data.forEach((key, value) {
          try {
            final notificationData = Map<String, dynamic>.from(value as Map);
            notifications.add(NotificationModel.fromJson(key, notificationData));
          } catch (e) {
            print('Erreur lors du parsing de la notification $key: $e');
          }
        });
      } catch (e) {
        print('Erreur lors du parsing des données: $e');
        return <NotificationModel>[];
      }

      notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return notifications;
    });
  }

  /// Supprime les anciennes notifications (plus de 30 jours)
  Future<void> cleanOldNotifications(String userId) async {
    try {
      final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
      final snapshot = await _database
          .ref()
          .child('notifications')
          .child(userId)
          .orderByChild('timestamp')
          .endAt(thirtyDaysAgo.millisecondsSinceEpoch)
          .get();

      if (!snapshot.exists || snapshot.value == null) return;

      final data = Map<String, dynamic>.from(snapshot.value as Map);
      final List<Future<void>> deleteTasks = [];

      data.forEach((key, value) {
        deleteTasks.add(_database
            .ref()
            .child('notifications')
            .child(userId)
            .child(key)
            .remove());
      });

      await Future.wait(deleteTasks);
      print('Anciennes notifications nettoyées pour $userId');
    } catch (e) {
      print('Erreur lors du nettoyage: $e');
      rethrow;
    }
  }
}