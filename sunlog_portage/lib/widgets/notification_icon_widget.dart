import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/notification_service.dart';
import '../utils/constants.dart';
import '../screens/notifications_screen.dart';



class NotificationIconWidget extends StatefulWidget {
  const NotificationIconWidget({super.key});
  @override
  State<NotificationIconWidget> createState() => _NotificationIconWidgetState();
}


class _NotificationIconWidgetState extends State<NotificationIconWidget> {
  final NotificationService _notificationService = NotificationService();
  int _unreadCount = 0;
  bool _isLoading = false;
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  StreamSubscription? _subscription;

  @override
  void initState() {
    super.initState();
    _loadUnreadCount();
    _startListening();
  }

  @override
  void dispose() {
    _removeOverlay();
    _subscription?.cancel();
    super.dispose();
  }

  void _startListening() {
    _subscription = _notificationService.getUserNotificationsStream().listen((notifications) {
      if (mounted) {
        setState(() {
          _unreadCount = notifications.where((n) => !n.isRead).length;
        });
      }
    });
  }

  Future<void> _loadUnreadCount() async {
    if (!mounted) return;
    
    setState(() => _isLoading = true);
    
    try {
      final notifications = await _notificationService.getUserNotifications();
      if (mounted) {
        setState(() {
          _unreadCount = notifications.where((n) => !n.isRead).length;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      print('Erreur du chargement notifications: $e');
    }
  }

  void _showNotificationPopup() {
    if (_overlayEntry != null) {
      _removeOverlay();
      return;
    }

    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

OverlayEntry _createOverlayEntry() {
  return OverlayEntry(
    builder: (context) {
      final screenWidth = MediaQuery.of(context).size.width;
      final popupWidth = (screenWidth * 0.85).clamp(280.0, 320.0);
      
      // Position fixe vers la droite - alignement avec le bord droit du bouton notification
      final offsetX = -(popupWidth - 48); // 48 = largeur approximative du bouton notification
      
      // S'assurer que la popup reste dans l'écran
      final finalOffsetX = offsetX.clamp(-(screenWidth - 60), -20.0);

      return Positioned(
        width: popupWidth,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(finalOffsetX, 55),
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
            child: Container(
              constraints: const BoxConstraints(maxHeight: 400),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // head-
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Notifications',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          children: [
                            TextButton(
                              onPressed: () {
                                _removeOverlay();
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const NotificationsScreen(),
                                  ),
                                );
                              },
                              child: Text(
                                'Voir tout',
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: _removeOverlay,
                              icon: const Icon(Icons.close, color: Colors.white, size: 20),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Liste
                  Flexible(
                    child: StreamBuilder<List<NotificationModel>>(
                      stream: _notificationService.getUserNotificationsStream(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Padding(
                            padding: EdgeInsets.all(20),
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              'Aucune notification',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(color: Colors.grey),
                            ),
                          );
                        }

                        final notifications = snapshot.data!.take(5).toList();

                        return ListView.separated(
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          itemCount: notifications.length,
                          separatorBuilder: (context, index) =>
                              const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final notification = notifications[index];
                            return _buildNotificationItem(notification);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

  Widget _buildNotificationItem(NotificationModel notification) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: _getTypeColor(notification.type).withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          _getTypeIcon(notification.type),
          color: _getTypeColor(notification.type),
          size: 20,
        ),
      ),
      title: Text(
        notification.title,
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
          color: notification.isRead ? Colors.grey[600] : Colors.black87,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            notification.message,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            _formatTime(notification.timestamp),
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
      trailing: !notification.isRead 
        ? Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
            ),
          )
        : null,
      onTap: () async {
        if (!notification.isRead) {
          await _notificationService.markAsRead(notification.id);
        }
        _removeOverlay();
      },
    );
  }

  Color _getTypeColor(NotificationType type) {
    switch (type) {
      case NotificationType.documentUploaded:
        return Colors.blue;
      case NotificationType.documentValidated:
        return AppColors.primary;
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

    if (difference.inMinutes < 1) {
      return 'À l\'instant';
    } else if (difference.inHours < 1) {
      return 'Il y a ${difference.inMinutes}min';
    } else if (difference.inDays < 1) {
      return 'Il y a ${difference.inHours}h';
    } else if (difference.inDays < 7) {
      return 'Il y a ${difference.inDays}j';
    } else {
      return '${time.day}/${time.month}/${time.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: Stack(
        children: [
          IconButton(
            onPressed: _isLoading ? null : _showNotificationPopup,
            icon: Icon(
              Icons.notifications_outlined,
              color: AppColors.white,
              size: 24,
            ),
            tooltip: 'Notifications',
          ),
          if (_unreadCount > 0)
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(8),
                ),
                constraints: const BoxConstraints(
                  minWidth: 14,
                  minHeight: 14,
                ),
                child: Text(
                  _unreadCount > 99 ? '99+' : _unreadCount.toString(),
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }
}