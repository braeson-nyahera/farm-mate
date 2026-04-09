import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/notification_provider.dart';

/// Extension helper for integrating notifications with providers
extension NotificationHelper on BuildContext {
  /// Send a task reminder notification
  Future<void> sendTaskNotification({
    required String userId,
    required String taskId,
    required String taskTitle,
    required DateTime dueDate,
  }) async {
    final notificationProvider = read<NotificationProvider>();
    await notificationProvider.sendTaskReminderNotification(
      userId: userId,
      taskId: taskId,
      taskTitle: taskTitle,
      dueDate: dueDate,
    );
  }

  /// Send a breeding alert notification
  Future<void> sendBreedingNotification({
    required String userId,
    required String animalId,
    required String animalName,
    required String alertType,
  }) async {
    final notificationProvider = read<NotificationProvider>();
    await notificationProvider.sendBreedingAlertNotification(
      userId: userId,
      animalId: animalId,
      animalName: animalName,
      alertType: alertType,
    );
  }

  /// Send a medical reminder notification
  Future<void> sendMedicalNotification({
    required String userId,
    required String animalId,
    required String animalName,
    required String treatmentType,
    required DateTime dueDate,
  }) async {
    final notificationProvider = read<NotificationProvider>();
    await notificationProvider.sendMedicalReminderNotification(
      userId: userId,
      animalId: animalId,
      animalName: animalName,
      treatmentType: treatmentType,
      dueDate: dueDate,
    );
  }

  /// Mark notification as read
  Future<void> markNotificationAsRead(String notificationId) async {
    final notificationProvider = read<NotificationProvider>();
    await notificationProvider.markAsRead(notificationId);
  }

  /// Mark all notifications as read
  Future<void> markAllNotificationsAsRead(String userId) async {
    final notificationProvider = read<NotificationProvider>();
    await notificationProvider.markAllAsRead(userId);
  }
}
