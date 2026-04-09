import 'package:cloud_firestore/cloud_firestore.dart';

enum NotificationType { task, medical, breeding, system }

extension NotificationTypeExtension on NotificationType {
  String get name {
    switch (this) {
      case NotificationType.task:
        return 'Task';
      case NotificationType.medical:
        return 'Medical';
      case NotificationType.breeding:
        return 'Breeding';
      case NotificationType.system:
        return 'System';
    }
  }

  String get value {
    switch (this) {
      case NotificationType.task:
        return 'task_reminder';
      case NotificationType.medical:
        return 'medical_reminder';
      case NotificationType.breeding:
        return 'breeding_alert';
      case NotificationType.system:
        return 'general';
    }
  }

  static NotificationType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'task_reminder':
        return NotificationType.task;
      case 'medical_reminder':
        return NotificationType.medical;
      case 'breeding_alert':
        return NotificationType.breeding;
      case 'general':
        return NotificationType.system;
      default:
        return NotificationType.system;
    }
  }
}

// Alias for better compatibility with the UI
typedef AppNotification = NotificationModel;

class NotificationModel {
  final String notificationId;
  final String userId;
  final String title;
  final String message;
  final NotificationType notificationType;
  final DateTime sentAt;
  final bool isRead;
  final String status; // 'sent', 'delivered', 'read'
  final String? relatedId; // ID of related task, animal, or record
  final String? relatedType; // 'task', 'animal', 'breeding', 'medical'
  final Map<String, dynamic>? actionData; // Additional data for actions
  final DateTime createdAt;

  // Backward compatibility - keep the old 'type' property
  String get type => notificationType.name;

  // Convenient getters for UI compatibility
  String get id => notificationId;
  Map<String, dynamic>? get data => actionData;
  DateTime get scheduledFor => sentAt;

  NotificationModel({
    required this.notificationId,
    required this.userId,
    required this.title,
    required this.message,
    required this.notificationType,
    required this.sentAt,
    this.isRead = false,
    this.status = 'sent',
    this.relatedId,
    this.relatedType,
    this.actionData,
    required this.createdAt,
  });

  // Helper method to convert string to NotificationType
  static NotificationType _typeFromString(String type) {
    switch (type.toLowerCase()) {
      case 'task_reminder':
      case 'task':
        return NotificationType.task;
      case 'breeding_alert':
      case 'breeding':
        return NotificationType.breeding;
      case 'medical_reminder':
      case 'medical':
        return NotificationType.medical;
      case 'general':
      case 'system':
        return NotificationType.system;
      default:
        return NotificationType.system;
    }
  }

  factory NotificationModel.fromMap(Map<String, dynamic> map, String id) {
    return NotificationModel(
      notificationId: id,
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      notificationType: _typeFromString(map['type'] ?? 'general'),
      sentAt: (map['sentAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isRead: map['isRead'] ?? false,
      status: map['status'] ?? 'sent',
      relatedId: map['relatedId'],
      relatedType: map['relatedType'],
      actionData: map['actionData'] != null
          ? Map<String, dynamic>.from(map['actionData'])
          : null,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'message': message,
      'type': type,
      'sentAt': Timestamp.fromDate(sentAt),
      'isRead': isRead,
      'status': status,
      'relatedId': relatedId,
      'relatedType': relatedType,
      'actionData': actionData,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  NotificationModel copyWith({
    String? notificationId,
    String? userId,
    String? title,
    String? message,
    NotificationType? notificationType,
    DateTime? sentAt,
    bool? isRead,
    String? status,
    String? relatedId,
    String? relatedType,
    Map<String, dynamic>? actionData,
    DateTime? createdAt,
  }) {
    return NotificationModel(
      notificationId: notificationId ?? this.notificationId,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      message: message ?? this.message,
      notificationType: notificationType ?? this.notificationType,
      sentAt: sentAt ?? this.sentAt,
      isRead: isRead ?? this.isRead,
      status: status ?? this.status,
      relatedId: relatedId ?? this.relatedId,
      relatedType: relatedType ?? this.relatedType,
      actionData: actionData ?? this.actionData,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  void send() {
    // Send notification logic will be implemented in the notification service
  }

  void markAsRead() {
    // Mark as read logic will be implemented in the notification service
  }

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(sentAt);

    if (difference.inDays > 0) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago';
    } else {
      return 'Just now';
    }
  }

  String get typeDisplayText {
    switch (type.toLowerCase()) {
      case 'task_reminder':
        return 'Task Reminder';
      case 'breeding_alert':
        return 'Breeding Alert';
      case 'medical_reminder':
        return 'Medical Reminder';
      case 'general':
        return 'General';
      default:
        return 'Notification';
    }
  }

  String get iconName {
    switch (type.toLowerCase()) {
      case 'task_reminder':
        return 'task_alt';
      case 'breeding_alert':
        return 'pets';
      case 'medical_reminder':
        return 'medical_services';
      case 'general':
        return 'notifications';
      default:
        return 'notification_important';
    }
  }

  bool get isRecent {
    return DateTime.now().difference(sentAt).inHours <= 24;
  }

  static NotificationModel createTaskReminder({
    required String userId,
    required String taskId,
    required String taskTitle,
    required DateTime dueDate,
  }) {
    return NotificationModel(
      notificationId: '',
      userId: userId,
      title: 'Task Reminder',
      message: 'Task "$taskTitle" is due ${_formatDueDate(dueDate)}',
      notificationType: NotificationType.task,
      sentAt: DateTime.now(),
      relatedId: taskId,
      relatedType: 'task',
      createdAt: DateTime.now(),
    );
  }

  static NotificationModel createBreedingAlert({
    required String userId,
    required String animalId,
    required String animalName,
    required String alertType,
  }) {
    return NotificationModel(
      notificationId: '',
      userId: userId,
      title: 'Breeding Alert',
      message: '$animalName: $alertType',
      notificationType: NotificationType.breeding,
      sentAt: DateTime.now(),
      relatedId: animalId,
      relatedType: 'animal',
      createdAt: DateTime.now(),
    );
  }

  static NotificationModel createMedicalReminder({
    required String userId,
    required String animalId,
    required String animalName,
    required String treatmentType,
    required DateTime dueDate,
  }) {
    return NotificationModel(
      notificationId: '',
      userId: userId,
      title: 'Medical Reminder',
      message: '$animalName needs $treatmentType ${_formatDueDate(dueDate)}',
      notificationType: NotificationType.medical,
      sentAt: DateTime.now(),
      relatedId: animalId,
      relatedType: 'animal',
      createdAt: DateTime.now(),
    );
  }

  static String _formatDueDate(DateTime dueDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final dueDateOnly = DateTime(dueDate.year, dueDate.month, dueDate.day);

    if (dueDateOnly == today) {
      return 'today';
    } else if (dueDateOnly == tomorrow) {
      return 'tomorrow';
    } else if (dueDateOnly.isBefore(today)) {
      final daysPast = today.difference(dueDateOnly).inDays;
      return '$daysPast ${daysPast == 1 ? 'day' : 'days'} ago';
    } else {
      final daysAhead = dueDateOnly.difference(today).inDays;
      return 'in $daysAhead ${daysAhead == 1 ? 'day' : 'days'}';
    }
  }
}
