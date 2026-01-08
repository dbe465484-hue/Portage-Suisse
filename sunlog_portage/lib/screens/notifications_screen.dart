import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/notification_service.dart';
import '../utils/constants.dart';
import '../utils/firebase_error_translator.dart';

class NotificationsScreen extends StatefulWidget {
const NotificationsScreen({super.key});

@override
State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationService _notificationService = NotificationService();
  List<NotificationModel> _notifications = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);
    
    try {
      final notifications = await _notificationService.getUserNotifications();
      setState(() {
        _notifications = notifications;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorDialog('Erreur', FirebaseErrorTranslator.translateError(e.toString()));
    }
  }

  Future<void> _markAsRead(String notificationId) async {
    try {
      await _notificationService.markAsRead(notificationId);
      _loadNotifications(); // Recharger la liste
    } catch (e) {
      _showErrorDialog('Erreur', FirebaseErrorTranslator.translateError(e.toString()));
    }
  }

  Future<void> _markAllAsRead() async {
    try {
      final unreadIds = _notifications
          .where((n) => !n.isRead)
          .map((n) => n.id)
          .toList();
      
      for (final id in unreadIds) {
        await _notificationService.markAsRead(id);
      }
      
      _loadNotifications();
    } catch (e) {
      _showErrorDialog('Erreur', FirebaseErrorTranslator.translateError(e.toString()));
    }
  }

  Future<void> _deleteNotification(String notificationId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Supprimer notification', style: GoogleFonts.poppins()),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer cette notification ?',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Annuler', style: GoogleFonts.poppins()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text('Supprimer', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _notificationService.deleteNotification(notificationId);
        _loadNotifications();
      } catch (e) {
        _showErrorDialog('Erreur', FirebaseErrorTranslator.translateError(e.toString()));
      }
    }
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text(message, style: GoogleFonts.poppins()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  Color _getTypeColor(NotificationType type) {
    switch (type) {
      case NotificationType.documentUploaded:
        return Colors.blue;
      case NotificationType.documentValidated:
        return const Color.fromARGB(255, 5, 126, 67);
      case NotificationType.documentRejected:
        return Colors.red;
      case NotificationType.documentShared:
        return Colors.purple;
      case NotificationType.userCreated:
        return Colors.orange;
    }
  }

  IconData _getTypeIcon(NotificationType type) {
    switch (type) {
      case NotificationType.documentUploaded:
        return Icons.upload_file;
      case NotificationType.documentValidated:
        return Icons.check_circle;
      case NotificationType.documentRejected:
        return Icons.cancel;
      case NotificationType.documentShared:
        return Icons.share;
      case NotificationType.userCreated:
        return Icons.person_add;
    }
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inDays > 7) {
      return '${time.day}/${time.month}/${time.year}';
    } else if (difference.inDays > 0) {
      return 'Il y a ${difference.inDays} jour${difference.inDays > 1 ? 's' : ''}';
    } else if (difference.inHours > 0) {
      return 'Il y a ${difference.inHours} heure${difference.inHours > 1 ? 's' : ''}';
    } else if (difference.inMinutes > 0) {
      return 'Il y a ${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''}';
    } else {
      return 'À l\'instant';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
        title: Row(
          children: [
            Icon(Icons.notifications, color: AppColors.white, size: 24),
            const SizedBox(width: 12),
            Text(
              'Notifications',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          if (_notifications.any((n) => !n.isRead))
            IconButton(
              onPressed: _markAllAsRead,
              icon: const Icon(Icons.done_all, color: AppColors.white, size: 24),
              tooltip: 'Tout marquer comme lu',
            ),
          IconButton(
            onPressed: _loadNotifications,
            icon: const Icon(Icons.refresh, color: AppColors.white),
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notifications.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.notifications_none,
                        size: 64,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Aucune notification',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Les nouvelles notifications apparaîtront ici',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadNotifications,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _notifications.length,
                    itemBuilder: (context, index) {
                      final notification = _notifications[index];
                      final typeColor = _getTypeColor(notification.type);
                      final typeIcon = _getTypeIcon(notification.type);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: notification.isRead ? 1 : 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: notification.isRead 
                              ? BorderSide.none
                              : BorderSide(color: typeColor.withOpacity(0.3), width: 1),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: notification.isRead 
                                ? AppColors.white
                                : typeColor.withOpacity(0.05),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            leading: CircleAvatar(
                              backgroundColor: typeColor.withOpacity(0.1),
                              child: Icon(
                                typeIcon,
                                color: typeColor,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              notification.title,
                              style: GoogleFonts.poppins(
                                fontWeight: notification.isRead 
                                    ? FontWeight.w500 
                                    : FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  notification.message,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.access_time,
                                      size: 14,
                                      color: AppColors.textSecondary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _formatTime(notification.timestamp),
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const Spacer(),
                                    if (!notification.isRead)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: typeColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                switch (value) {
                                  case 'mark_read':
                                    if (!notification.isRead) {
                                      _markAsRead(notification.id);
                                    }
                                    break;
                                  case 'delete':
                                    _deleteNotification(notification.id);
                                    break;
                                }
                              },
                              itemBuilder: (context) => [
                                if (!notification.isRead)
                                  PopupMenuItem<String>(
                                    value: 'mark_read',
                                    child: Row(
                                      children: [
                                        const Icon(Icons.done, size: 18),
                                        const SizedBox(width: 8),
                                        Text('Marquer comme lu', style: GoogleFonts.poppins()),
                                      ],
                                    ),
                                  ),
                                PopupMenuItem<String>(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      const Icon(Icons.delete, size: 18, color: Colors.red),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Supprimer',
                                        style: GoogleFonts.poppins(color: Colors.red),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            onTap: () {
                              if (!notification.isRead) {
                                _markAsRead(notification.id);
                              }
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}