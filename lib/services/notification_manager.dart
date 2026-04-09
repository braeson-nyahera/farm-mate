import '../services/notification_service.dart';
import '../models/notification.dart';

/// Centralized notification manager for all notification triggers
class NotificationManager {
  static final NotificationManager _instance = NotificationManager._internal();

  factory NotificationManager() {
    return _instance;
  }

  NotificationManager._internal();

  final NotificationService _notificationService = NotificationService();

  /// Emit task creation notification
  Future<void> emitTaskCreatedNotification({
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
      print('✅ Task creation notification sent: $taskTitle');
    } catch (e) {
      print('⚠️ Error emitting task notification: $e');
    }
  }

  /// Emit task due soon notification
  Future<void> emitTaskDueSoonNotification({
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
      print('✅ Task due soon notification sent: $taskTitle');
    } catch (e) {
      print('⚠️ Error emitting task due soon notification: $e');
    }
  }

  /// Emit breeding alert notification
  Future<void> emitBreedingAlert({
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
      print('✅ Breeding alert sent: $animalName - $alertType');
    } catch (e) {
      print('⚠️ Error emitting breeding alert: $e');
    }
  }

  /// Emit heat cycle detected notification
  Future<void> emitHeatCycleNotification({
    required String userId,
    required String animalId,
    required String animalName,
  }) async {
    await emitBreedingAlert(
      userId: userId,
      animalId: animalId,
      animalName: animalName,
      alertType: '🔥 Heat Cycle Detected',
    );
  }

  /// Emit breeding success notification
  Future<void> emitBreedingSuccessNotification({
    required String userId,
    required String animalId,
    required String animalName,
  }) async {
    await emitBreedingAlert(
      userId: userId,
      animalId: animalId,
      animalName: animalName,
      alertType: '✓ Breeding Successful',
    );
  }

  /// Emit pregnancy detected notification
  Future<void> emitPregnancyNotification({
    required String userId,
    required String animalId,
    required String animalName,
  }) async {
    await emitBreedingAlert(
      userId: userId,
      animalId: animalId,
      animalName: animalName,
      alertType: '🤰 Pregnancy Confirmed',
    );
  }

  /// Emit medical reminder notification
  Future<void> emitMedicalReminder({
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
      print('✅ Medical reminder sent: $animalName - $treatmentType');
    } catch (e) {
      print('⚠️ Error emitting medical reminder: $e');
    }
  }

  /// Emit vaccination reminder notification
  Future<void> emitVaccinationReminder({
    required String userId,
    required String animalId,
    required String animalName,
    required DateTime dueDate,
  }) async {
    await emitMedicalReminder(
      userId: userId,
      animalId: animalId,
      animalName: animalName,
      treatmentType: '💉 Vaccination Due',
      dueDate: dueDate,
    );
  }

  /// Emit treatment reminder notification
  Future<void> emitTreatmentReminder({
    required String userId,
    required String animalId,
    required String animalName,
    required String treatmentType,
    required DateTime dueDate,
  }) async {
    await emitMedicalReminder(
      userId: userId,
      animalId: animalId,
      animalName: animalName,
      treatmentType: '💊 $treatmentType',
      dueDate: dueDate,
    );
  }

  /// Emit health check due notification
  Future<void> emitHealthCheckNotification({
    required String userId,
    required String animalId,
    required String animalName,
    required DateTime dueDate,
  }) async {
    await emitMedicalReminder(
      userId: userId,
      animalId: animalId,
      animalName: animalName,
      treatmentType: '🏥 Health Check Due',
      dueDate: dueDate,
    );
  }

  /// Emit task time alert notification (when it's time for the task)
  Future<void> emitTaskTimeAlert({
    required String userId,
    required String taskId,
    required String taskTitle,
    required String taskTime,
    required DateTime dueDate,
  }) async {
    try {
      // Import the notification model
      // Create notification model for task time alert
      final notification = NotificationModel(
        notificationId: '',
        userId: userId,
        title: '⏰ Time for Task: $taskTitle',
        message: 'It\'s now $taskTime - Time to do: $taskTitle',
        notificationType: NotificationType.task,
        sentAt: DateTime.now(),
        isRead: false,
        status: 'sent',
        relatedId: taskId,
        relatedType: 'task',
        actionData: {
          'taskId': taskId,
          'taskTitle': taskTitle,
          'taskTime': taskTime,
        },
        createdAt: DateTime.now(),
      );

      // Save to Firestore
      await _notificationService.createNotification(notification);

      // Show local notification
      await _notificationService.showLocalNotificationAlert(
        title: '⏰ Time for Task: $taskTitle',
        body: 'It\'s now $taskTime - Time to do: $taskTitle',
        payload: {
          'type': 'task_time_alert',
          'taskId': taskId,
          'taskTitle': taskTitle,
        },
      );

      print('✅ Task time alert notification sent for: $taskTitle at $taskTime');
    } catch (e) {
      print('⚠️ Error emitting task time alert: $e');
    }
  }
}
