import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _notificationService = NotificationService();

  List<NotificationModel> _notifications = [];
  List<NotificationModel> _unreadNotifications = [];
  bool _isLoading = false;
  String? _errorMessage;
  Stream<List<NotificationModel>>? _notificationStream;

  // Getters
  List<NotificationModel> get notifications => _notifications;
  List<NotificationModel> get unreadNotifications => _unreadNotifications;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get unreadCount => _unreadNotifications.length;
  bool get hasUnreadNotifications => _unreadNotifications.isNotEmpty;
  Stream<List<NotificationModel>>? get notificationStream =>
      _notificationStream;

  // Load notifications by user ID
  Future<void> loadNotifications(String userId) async {
    _setLoading(true);
    _clearError();

    try {
      _notifications = await _notificationService.getNotificationsByUserId(
        userId,
      );
      // Start real-time listener after initial load
      _startRealtimeListener(userId);
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Start real-time listener for notifications
  void _startRealtimeListener(String userId) {
    _notificationStream = _notificationService.streamNotifications(userId);
    // Listen to stream and update notifications
    _notificationStream?.listen(
      (List<NotificationModel> updatedNotifications) {
        _notifications = updatedNotifications;
        // Update unread notifications
        _unreadNotifications = _notifications
            .where((notification) => !notification.isRead)
            .toList();
        notifyListeners();
      },
      onError: (error) {
        _setError('Real-time update error: $error');
      },
    );
  }

  // Setup FCM token for this user
  Future<void> setupFCMToken(String userId) async {
    try {
      await _notificationService.saveFCMTokenToFirestore(userId);
    } catch (e) {
      print('Error setting up FCM: $e');
    }
  }

  // Clean up FCM token (on logout)
  Future<void> cleanupFCMToken(String userId) async {
    try {
      await _notificationService.removeFCMTokenFromFirestore(userId);
    } catch (e) {
      print('Error cleaning up FCM: $e');
    }
  }

  // Load unread notifications
  Future<void> loadUnreadNotifications(String userId) async {
    _setLoading(true);
    _clearError();

    try {
      _unreadNotifications = await _notificationService.getUnreadNotifications(
        userId,
      );
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Create notification
  Future<bool> createNotification(NotificationModel notification) async {
    _setLoading(true);
    _clearError();

    try {
      final notificationId = await _notificationService.createNotification(
        notification,
      );
      final newNotification = notification.copyWith(
        notificationId: notificationId,
      );

      _notifications.insert(0, newNotification);

      if (!newNotification.isRead) {
        _unreadNotifications.insert(0, newNotification);
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Mark notification as read
  Future<bool> markAsRead(String notificationId) async {
    _setLoading(true);
    _clearError();

    try {
      await _notificationService.markAsRead(notificationId);

      // Update local lists
      _updateNotificationReadStatus(notificationId, true);

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Mark all notifications as read
  Future<bool> markAllAsRead(String userId) async {
    _setLoading(true);
    _clearError();

    try {
      await _notificationService.markAllAsRead(userId);

      // Update local lists
      for (int i = 0; i < _notifications.length; i++) {
        if (!_notifications[i].isRead) {
          _notifications[i] = _notifications[i].copyWith(
            isRead: true,
            status: 'read',
          );
        }
      }

      _unreadNotifications.clear();

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Delete notification
  Future<bool> deleteNotification(String notificationId) async {
    _setLoading(true);
    _clearError();

    try {
      await _notificationService.deleteNotification(notificationId);

      // Remove from local lists
      _notifications.removeWhere((n) => n.notificationId == notificationId);
      _unreadNotifications.removeWhere(
        (n) => n.notificationId == notificationId,
      );

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Send task reminder notification
  Future<bool> sendTaskReminderNotification({
    required String userId,
    required String taskId,
    required String taskTitle,
    required DateTime dueDate,
  }) async {
    try {
      await _notificationService.sendTaskReminderNotification(
        userId: userId,
        taskId: taskId,
        taskTitle: taskTitle,
        dueDate: dueDate,
      );

      // Reload notifications to include the new one
      await loadNotifications(userId);
      await loadUnreadNotifications(userId);

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Send breeding alert notification
  Future<bool> sendBreedingAlertNotification({
    required String userId,
    required String animalId,
    required String animalName,
    required String alertType,
  }) async {
    try {
      await _notificationService.sendBreedingAlertNotification(
        userId: userId,
        animalId: animalId,
        animalName: animalName,
        alertType: alertType,
      );

      // Reload notifications to include the new one
      await loadNotifications(userId);
      await loadUnreadNotifications(userId);

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Send medical reminder notification
  Future<bool> sendMedicalReminderNotification({
    required String userId,
    required String animalId,
    required String animalName,
    required String treatmentType,
    required DateTime dueDate,
  }) async {
    try {
      await _notificationService.sendMedicalReminderNotification(
        userId: userId,
        animalId: animalId,
        animalName: animalName,
        treatmentType: treatmentType,
        dueDate: dueDate,
      );

      // Reload notifications to include the new one
      await loadNotifications(userId);
      await loadUnreadNotifications(userId);

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Get notifications stream
  Stream<List<NotificationModel>> getNotificationsStream(String userId) {
    return _notificationService.streamNotifications(userId);
  }

  // Get notifications by type
  List<NotificationModel> getNotificationsByType(String type) {
    return _notifications
        .where((notification) => notification.type == type)
        .toList();
  }

  // Get recent notifications (last 24 hours)
  List<NotificationModel> getRecentNotifications() {
    return _notifications
        .where((notification) => notification.isRecent)
        .toList();
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _updateNotificationReadStatus(String notificationId, bool isRead) {
    // Update in main notifications list
    final index = _notifications.indexWhere(
      (n) => n.notificationId == notificationId,
    );
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(
        isRead: isRead,
        status: isRead ? 'read' : 'sent',
      );
    }

    // Remove from unread notifications if marked as read
    if (isRead) {
      _unreadNotifications.removeWhere(
        (n) => n.notificationId == notificationId,
      );
    }
  }

  // Clear error message
  void clearError() {
    _clearError();
  }

  // Clear all notifications locally (useful for logout)
  void clearNotifications() {
    _notifications.clear();
    _unreadNotifications.clear();
    notifyListeners();
  }

  // Add notification locally (useful for real-time updates)
  void addNotification(NotificationModel notification) {
    _notifications.insert(0, notification);

    if (!notification.isRead) {
      _unreadNotifications.insert(0, notification);
    }

    notifyListeners();
  }

  // Update notification locally
  void updateNotification(NotificationModel notification) {
    final index = _notifications.indexWhere(
      (n) => n.notificationId == notification.notificationId,
    );
    if (index != -1) {
      _notifications[index] = notification;
    }

    final unreadIndex = _unreadNotifications.indexWhere(
      (n) => n.notificationId == notification.notificationId,
    );
    if (unreadIndex != -1) {
      if (notification.isRead) {
        _unreadNotifications.removeAt(unreadIndex);
      } else {
        _unreadNotifications[unreadIndex] = notification;
      }
    }

    notifyListeners();
  }

  // Initialize notifications for user (call after login)
  Future<void> initializeNotificationsForUser(String userId) async {
    try {
      print('🔔 Initializing notifications for user: $userId');
      await loadNotifications(userId);
      await setupFCMToken(userId);
      print('✅ Notifications initialized for user: $userId');
    } catch (e) {
      print('❌ Error initializing notifications: $e');
      _setError('Failed to initialize notifications: $e');
    }
  }

  // Cleanup notifications on logout (call before logout)
  Future<void> cleanupNotificationsOnLogout(String userId) async {
    try {
      print('🧹 Cleaning up notifications for user: $userId');
      await cleanupFCMToken(userId);
      clearNotifications();
      print('✅ Notifications cleaned up for user: $userId');
    } catch (e) {
      print('❌ Error cleaning up notifications: $e');
    }
  }
}
