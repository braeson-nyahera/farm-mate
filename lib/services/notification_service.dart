import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:timezone/timezone.dart' as tz;
import '../models/models.dart';

class NotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  String? _userFCMToken;
  String? get userFCMToken => _userFCMToken;

  // Initialize notifications
  Future<void> initialize() async {
    // Initialize local notifications
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create Android notification channel
    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          'farm_mate_channel',
          'Farm Mate Notifications',
          description: 'Notifications for Farm Mate app',
          importance: Importance.max,
          enableVibration: true,
        ),
      );
      print('✅ Android notification channel created');
    }

    // Request permission for iOS and Android 13+
    await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    // Set up foreground message handler
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Get and store FCM token
    _userFCMToken = await _messaging.getToken();
    print('📱 FCM Token: $_userFCMToken');

    // Listen to token refresh
    _messaging.onTokenRefresh.listen((token) {
      _userFCMToken = token;
      print('🔄 FCM Token refreshed: $token');
    });

    // Set up background message handler
    FirebaseMessaging.onBackgroundMessage(_backgroundMessageHandler);

    print('✅ Notification service fully initialized');
  }

  // Background message handler (static)
  static Future<void> _backgroundMessageHandler(RemoteMessage message) async {
    print('📨 Handling background message: ${message.messageId}');
    // This is called when app is in background/terminated
  }

  // Handle notification tap
  void _onNotificationTapped(NotificationResponse notificationResponse) {
    print('🎯 Notification tapped: ${notificationResponse.payload}');
    // Parse payload to determine action
    if (notificationResponse.payload != null) {
      try {
        final Map<String, dynamic> payloadData = _parsePayload(
          notificationResponse.payload!,
        );
        _handleNotificationAction(payloadData);
      } catch (e) {
        print('⚠️ Error parsing notification payload: $e');
      }
    }
  }

  // Parse payload string
  Map<String, dynamic> _parsePayload(String payload) {
    // Simple payload parsing (can be extended for JSON)
    return {'data': payload};
  }

  // Handle notification actions based on type
  void _handleNotificationAction(Map<String, dynamic> payloadData) {
    final type = payloadData['type'];
    switch (type) {
      case 'task_reminder':
        print('📋 Task reminder action');
        break;
      case 'breeding_alert':
        print('🐄 Breeding alert action');
        break;
      case 'medical_reminder':
        print('💊 Medical reminder action');
        break;
      default:
        print('📬 Default notification action');
    }
  }

  // Handle foreground messages
  void _handleForegroundMessage(RemoteMessage message) {
    print('📬 Received foreground message: ${message.messageId}');
    print('📢 Title: ${message.notification?.title}');
    print('📋 Body: ${message.notification?.body}');
    print('📊 Data: ${message.data}');

    // Show local notification when app is in foreground
    _showLocalNotification(
      message.notification?.title ?? 'Farm Mate',
      message.notification?.body ?? 'You have a new notification',
      message.data,
    );
  }

  // Save FCM token to Firestore for push notifications
  Future<void> saveFCMTokenToFirestore(String userId) async {
    try {
      _userFCMToken ??= await _messaging.getToken();

      if (_userFCMToken != null) {
        await _firestore.collection('users').doc(userId).update({
          'fcmTokens': FieldValue.arrayUnion([_userFCMToken!]),
          'lastFCMTokenUpdate': DateTime.now(),
        });
        print('✅ FCM token saved to Firestore');
      }
    } catch (e) {
      print('⚠️ Error saving FCM token: $e');
    }
  }

  // Remove FCM token from Firestore (on logout)
  Future<void> removeFCMTokenFromFirestore(String userId) async {
    try {
      if (_userFCMToken != null) {
        await _firestore.collection('users').doc(userId).update({
          'fcmTokens': FieldValue.arrayRemove([_userFCMToken!]),
        });
        print('✅ FCM token removed from Firestore');
      }
    } catch (e) {
      print('⚠️ Error removing FCM token: $e');
    }
  }

  // Create notification in Firestore
  Future<String> createNotification(NotificationModel notification) async {
    try {
      final DocumentReference docRef = await _firestore
          .collection('notifications')
          .add(notification.toMap());
      return docRef.id;
    } catch (e) {
      print('Error creating notification: $e');
      rethrow;
    }
  }

  // Get notifications by user ID
  Future<List<NotificationModel>> getNotificationsByUserId(
    String userId,
  ) async {
    try {
      final QuerySnapshot querySnapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .orderBy('sentAt', descending: true)
          .limit(50)
          .get();

      return querySnapshot.docs
          .map(
            (doc) => NotificationModel.fromMap(
              doc.data() as Map<String, dynamic>,
              doc.id,
            ),
          )
          .toList();
    } catch (e) {
      print('Error getting notifications by user ID: $e');
      return [];
    }
  }

  // Get unread notifications
  Future<List<NotificationModel>> getUnreadNotifications(String userId) async {
    try {
      final QuerySnapshot querySnapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .orderBy('sentAt', descending: true)
          .get();

      return querySnapshot.docs
          .map(
            (doc) => NotificationModel.fromMap(
              doc.data() as Map<String, dynamic>,
              doc.id,
            ),
          )
          .toList();
    } catch (e) {
      print('Error getting unread notifications: $e');
      return [];
    }
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).update({
        'isRead': true,
        'status': 'read',
      });
    } catch (e) {
      print('Error marking notification as read: $e');
      rethrow;
    }
  }

  // Mark all notifications as read
  Future<void> markAllAsRead(String userId) async {
    try {
      final QuerySnapshot querySnapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      final WriteBatch batch = _firestore.batch();
      for (final doc in querySnapshot.docs) {
        batch.update(doc.reference, {'isRead': true, 'status': 'read'});
      }
      await batch.commit();
    } catch (e) {
      print('Error marking all notifications as read: $e');
      rethrow;
    }
  }

  // Delete notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).delete();
    } catch (e) {
      print('Error deleting notification: $e');
      rethrow;
    }
  }

  // Show local notification
  Future<void> _showLocalNotification(
    String title,
    String body,
    Map<String, dynamic>? data,
  ) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          'farm_mate_channel',
          'Farm Mate Notifications',
          channelDescription: 'Notifications for Farm Mate app',
          importance: Importance.max,
          priority: Priority.high,
          showWhen: true,
          enableVibration: true,
        );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      platformChannelSpecifics,
      payload: data?.toString(),
    );
  }

  // Schedule local notification
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    try {
      final location = tz.getLocation('UTC');
      final tzDateTime = tz.TZDateTime.from(scheduledDate, location);

      await _localNotifications.zonedSchedule(
        id,
        title,
        body,
        tzDateTime,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'task_reminder',
            'Task Reminders',
            channelDescription: 'Reminders for breeding tasks and medication',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        payload: payload,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.wallClockTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      print('Error scheduling notification: $e');
    }
  }

  // Send task reminder notification
  Future<void> sendTaskReminderNotification({
    required String userId,
    required String taskId,
    required String taskTitle,
    required DateTime dueDate,
  }) async {
    try {
      final NotificationModel notification =
          NotificationModel.createTaskReminder(
            userId: userId,
            taskId: taskId,
            taskTitle: taskTitle,
            dueDate: dueDate,
          );

      await createNotification(notification);

      // Also show local notification
      await _showLocalNotification(
        'Task Reminder',
        'Task "$taskTitle" is due ${_formatDueDate(dueDate)}',
        {'type': 'task_reminder', 'taskId': taskId},
      );
    } catch (e) {
      print('Error sending task reminder notification: $e');
    }
  }

  // Send breeding alert notification
  Future<void> sendBreedingAlertNotification({
    required String userId,
    required String animalId,
    required String animalName,
    required String alertType,
  }) async {
    try {
      final NotificationModel notification =
          NotificationModel.createBreedingAlert(
            userId: userId,
            animalId: animalId,
            animalName: animalName,
            alertType: alertType,
          );

      await createNotification(notification);

      // Also show local notification
      await _showLocalNotification(
        'Breeding Alert',
        '$animalName: $alertType',
        {'type': 'breeding_alert', 'animalId': animalId},
      );
    } catch (e) {
      print('Error sending breeding alert notification: $e');
    }
  }

  // Send medical reminder notification
  Future<void> sendMedicalReminderNotification({
    required String userId,
    required String animalId,
    required String animalName,
    required String treatmentType,
    required DateTime dueDate,
  }) async {
    try {
      final NotificationModel notification =
          NotificationModel.createMedicalReminder(
            userId: userId,
            animalId: animalId,
            animalName: animalName,
            treatmentType: treatmentType,
            dueDate: dueDate,
          );

      await createNotification(notification);

      // Also show local notification
      await _showLocalNotification(
        'Medical Reminder',
        '$animalName needs $treatmentType ${_formatDueDate(dueDate)}',
        {'type': 'medical_reminder', 'animalId': animalId},
      );
    } catch (e) {
      print('Error sending medical reminder notification: $e');
    }
  }

  // Stream notifications for real-time updates
  Stream<List<NotificationModel>> streamNotifications(String userId) {
    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .orderBy('sentAt', descending: true)
        .limit(50)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => NotificationModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  String _formatDueDate(DateTime dueDate) {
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

  // Public method to show a local notification immediately
  Future<void> showLocalNotificationAlert({
    required String title,
    required String body,
    required Map<String, dynamic> payload,
  }) async {
    try {
      await _showLocalNotification(title, body, payload);
    } catch (e) {
      print('⚠️ Error showing local notification: $e');
    }
  }
}
