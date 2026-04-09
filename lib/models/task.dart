import 'package:cloud_firestore/cloud_firestore.dart';

enum TaskPriority { low, medium, high }

extension TaskPriorityExtension on TaskPriority {
  String get name {
    switch (this) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
    }
  }

  String get value {
    switch (this) {
      case TaskPriority.low:
        return 'low';
      case TaskPriority.medium:
        return 'medium';
      case TaskPriority.high:
        return 'high';
    }
  }

  static TaskPriority fromString(String value) {
    switch (value.toLowerCase()) {
      case 'low':
        return TaskPriority.low;
      case 'medium':
        return TaskPriority.medium;
      case 'high':
        return TaskPriority.high;
      default:
        return TaskPriority.medium;
    }
  }
}

enum TaskStatus { pending, inProgress, completed }

extension TaskStatusExtension on TaskStatus {
  String get name {
    switch (this) {
      case TaskStatus.pending:
        return 'Pending';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.completed:
        return 'Completed';
    }
  }

  String get value {
    switch (this) {
      case TaskStatus.pending:
        return 'pending';
      case TaskStatus.inProgress:
        return 'in_progress';
      case TaskStatus.completed:
        return 'completed';
    }
  }

  static TaskStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'pending':
        return TaskStatus.pending;
      case 'in_progress':
        return TaskStatus.inProgress;
      case 'completed':
        return TaskStatus.completed;
      default:
        return TaskStatus.pending;
    }
  }
}

enum RecurrenceType { daily, weekly, monthly, yearly }

extension RecurrenceTypeExtension on RecurrenceType {
  String get name {
    switch (this) {
      case RecurrenceType.daily:
        return 'Daily';
      case RecurrenceType.weekly:
        return 'Weekly';
      case RecurrenceType.monthly:
        return 'Monthly';
      case RecurrenceType.yearly:
        return 'Yearly';
    }
  }

  String get value {
    switch (this) {
      case RecurrenceType.daily:
        return 'daily';
      case RecurrenceType.weekly:
        return 'weekly';
      case RecurrenceType.monthly:
        return 'monthly';
      case RecurrenceType.yearly:
        return 'yearly';
    }
  }

  static RecurrenceType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'daily':
        return RecurrenceType.daily;
      case 'weekly':
        return RecurrenceType.weekly;
      case 'monthly':
        return RecurrenceType.monthly;
      case 'yearly':
        return RecurrenceType.yearly;
      default:
        return RecurrenceType.weekly;
    }
  }
}

class Task {
  final String id;
  final String userId;
  final String? animalId; // Optional - some tasks may not be animal-specific
  final String title;
  final String description;
  final String category;
  final TaskPriority priority;
  final TaskStatus status;
  final DateTime dueDate;
  final String? taskTime; // Time of day in "HH:mm" format (e.g., "14:30")
  final DateTime? reminderDate;
  final int
  reminderMinutesBefore; // How many minutes before task time to alert (0, 5, 10, 15, 30, 60)
  final bool recurring;
  final RecurrenceType recurrenceType;
  final int recurrenceInterval;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;

  Task({
    required this.id,
    required this.userId,
    this.animalId,
    required this.title,
    required this.description,
    required this.category,
    this.priority = TaskPriority.medium,
    this.status = TaskStatus.pending,
    required this.dueDate,
    this.taskTime,
    this.reminderDate,
    this.reminderMinutesBefore = 0,
    this.recurring = false,
    this.recurrenceType = RecurrenceType.weekly,
    this.recurrenceInterval = 1,
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
  });

  factory Task.fromMap(Map<String, dynamic> map, String id) {
    // Support both 'userId' and 'farmerId' for backward compatibility
    final String userIdValue = map['userId'] ?? map['farmerId'] ?? '';

    return Task(
      id: id,
      userId: userIdValue,
      animalId: map['animalId'],
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? 'General',
      priority: TaskPriorityExtension.fromString(map['priority'] ?? 'medium'),
      status: TaskStatusExtension.fromString(map['status'] ?? 'pending'),
      dueDate: (map['dueDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      taskTime: map['taskTime'],
      reminderDate: (map['reminderDate'] as Timestamp?)?.toDate(),
      reminderMinutesBefore: map['reminderMinutesBefore'] ?? 0,
      recurring: map['recurring'] ?? false,
      recurrenceType: RecurrenceTypeExtension.fromString(
        map['recurrenceType'] ?? 'weekly',
      ),
      recurrenceInterval: map['recurrenceInterval'] ?? 1,
      notes: map['notes'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      completedAt: (map['completedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'animalId': animalId,
      'title': title,
      'description': description,
      'category': category,
      'priority': priority.value,
      'status': status.value,
      'dueDate': Timestamp.fromDate(dueDate),
      'taskTime': taskTime,
      'reminderDate': reminderDate != null
          ? Timestamp.fromDate(reminderDate!)
          : null,
      'reminderMinutesBefore': reminderMinutesBefore,
      'recurring': recurring,
      'recurrenceType': recurrenceType.value,
      'recurrenceInterval': recurrenceInterval,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'completedAt': completedAt != null
          ? Timestamp.fromDate(completedAt!)
          : null,
    };
  }

  Task copyWith({
    String? id,
    String? userId,
    String? animalId,
    String? title,
    String? description,
    String? category,
    TaskPriority? priority,
    TaskStatus? status,
    DateTime? dueDate,
    String? taskTime,
    DateTime? reminderDate,
    int? reminderMinutesBefore,
    bool? recurring,
    RecurrenceType? recurrenceType,
    int? recurrenceInterval,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
  }) {
    return Task(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      animalId: animalId ?? this.animalId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      taskTime: taskTime ?? this.taskTime,
      reminderDate: reminderDate ?? this.reminderDate,
      reminderMinutesBefore:
          reminderMinutesBefore ?? this.reminderMinutesBefore,
      recurring: recurring ?? this.recurring,
      recurrenceType: recurrenceType ?? this.recurrenceType,
      recurrenceInterval: recurrenceInterval ?? this.recurrenceInterval,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  // Calculate if task is overdue
  bool get isOverdue {
    if (status == TaskStatus.completed) return false;

    final now = DateTime.now();

    // If task has a specific time
    if (taskTime != null) {
      try {
        final parts = taskTime!.split(':');
        final taskHour = int.parse(parts[0]);
        final taskMinute = int.parse(parts[1]);

        // Create a DateTime with the task's due date and time
        final taskDateTime = DateTime(
          dueDate.year,
          dueDate.month,
          dueDate.day,
          taskHour,
          taskMinute,
        );

        // Task is overdue only if:
        // 1. Current date is AFTER the due date, OR
        // 2. Current date is the due date AND current time is after the task time

        final currentDate = DateTime(now.year, now.month, now.day);
        final taskDate = DateTime(dueDate.year, dueDate.month, dueDate.day);

        if (currentDate.isAfter(taskDate)) {
          // Current date is after due date
          return true;
        } else if (currentDate.isAtSameMomentAs(taskDate)) {
          // Same date, check if time has passed
          return now.isAfter(taskDateTime);
        } else {
          // Current date is before due date
          return false;
        }
      } catch (e) {
        // If time parsing fails, fall back to date-only comparison
        return now.isAfter(dueDate);
      }
    } else {
      // If no specific time, check if date is in the past
      return now.isAfter(dueDate);
    }
  }

  // Calculate days until due
  int get daysUntilDue {
    return dueDate.difference(DateTime.now()).inDays;
  }

  // Calculate if task is due today
  bool get isDueToday {
    final now = DateTime.now();

    // First check if it's the same calendar day
    if (dueDate.year != now.year ||
        dueDate.month != now.month ||
        dueDate.day != now.day) {
      return false; // Not today
    }

    // If task has a specific time, check if we're at or past that time
    if (taskTime != null) {
      try {
        final parts = taskTime!.split(':');
        final taskHour = int.parse(parts[0]);
        final taskMinute = int.parse(parts[1]);

        // Only consider it "due today" if we've reached or passed the task time
        if (now.hour < taskHour) {
          return false; // Haven't reached the task time yet
        } else if (now.hour == taskHour && now.minute < taskMinute) {
          return false; // Same hour but not yet at the minute
        }

        return true; // We're at or past the task time
      } catch (e) {
        // If time parsing fails, assume it's due today
        return true;
      }
    } else {
      // If no specific time, it's due today once we reach that calendar day
      return true;
    }
  }

  // Check if it's time for the task right now (within 1 minute window)
  bool get isTimeForTaskNow {
    if (status == TaskStatus.completed || taskTime == null) return false;

    try {
      final now = DateTime.now();
      final today = DateTime.now();

      // Check if today is the due date
      if (today.year != dueDate.year ||
          today.month != dueDate.month ||
          today.day != dueDate.day) {
        return false; // Not the due date
      }

      final parts = taskTime!.split(':');
      final taskHour = int.parse(parts[0]);
      final taskMinute = int.parse(parts[1]);

      // Create a DateTime with today's date and the task time
      final taskDateTime = DateTime(
        dueDate.year,
        dueDate.month,
        dueDate.day,
        taskHour,
        taskMinute,
      );

      // Check if current time is within 1 minute window of task time
      final difference = now.difference(taskDateTime).inSeconds.abs();
      return difference <= 60; // Within 1 minute
    } catch (e) {
      return false;
    }
  }

  /// Check if it's time to send the reminder alert (considering reminderMinutesBefore offset)
  bool get isTimeForReminderAlert {
    if (status == TaskStatus.completed || taskTime == null) return false;

    try {
      final now = DateTime.now();

      // Check if today is the due date
      if (now.year != dueDate.year ||
          now.month != dueDate.month ||
          now.day != dueDate.day) {
        return false; // Not the due date
      }

      final parts = taskTime!.split(':');
      final taskHour = int.parse(parts[0]);
      final taskMinute = int.parse(parts[1]);

      // Create a DateTime with today's date and the task time
      var taskDateTime = DateTime(
        dueDate.year,
        dueDate.month,
        dueDate.day,
        taskHour,
        taskMinute,
      );

      // Subtract the reminder offset to get the alert time
      taskDateTime = taskDateTime.subtract(
        Duration(minutes: reminderMinutesBefore),
      );

      // Check if current time is within 1 minute window of alert time
      final difference = now.difference(taskDateTime).inSeconds.abs();
      return difference <= 60; // Within 1 minute
    } catch (e) {
      return false;
    }
  }

  // Mark task as completed
  Task markAsCompleted() {
    return copyWith(
      status: TaskStatus.completed,
      completedAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  // Update task status
  Task updateStatus(TaskStatus newStatus) {
    return copyWith(status: newStatus, updatedAt: DateTime.now());
  }

  // Calculate next occurrence for recurring tasks
  DateTime? getNextOccurrence() {
    if (!recurring) {
      return null;
    }

    switch (recurrenceType) {
      case RecurrenceType.daily:
        return dueDate.add(Duration(days: recurrenceInterval));
      case RecurrenceType.weekly:
        return dueDate.add(Duration(days: recurrenceInterval * 7));
      case RecurrenceType.monthly:
        return DateTime(
          dueDate.year,
          dueDate.month + recurrenceInterval,
          dueDate.day,
          dueDate.hour,
          dueDate.minute,
        );
      case RecurrenceType.yearly:
        return DateTime(
          dueDate.year + recurrenceInterval,
          dueDate.month,
          dueDate.day,
          dueDate.hour,
          dueDate.minute,
        );
    }
  }

  bool get isDueSoon {
    final daysDifference = dueDate.difference(DateTime.now()).inDays;
    return daysDifference >= 0 && daysDifference <= 3;
  }

  int get daysRemaining {
    return dueDate.difference(DateTime.now()).inDays;
  }

  String get priorityColor {
    switch (priority) {
      case TaskPriority.high:
        return '#FF0000'; // Red
      case TaskPriority.medium:
        return '#FF6600'; // Orange
      case TaskPriority.low:
        return '#00CC00'; // Green
    }
  }

  String get statusDisplayText {
    switch (status) {
      case TaskStatus.pending:
        return 'Pending';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.completed:
        return 'Completed';
    }
  }

  String get priorityDisplayName {
    switch (priority) {
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.low:
        return 'Low';
    }
  }

  Task? createNextRecurrence() {
    DateTime nextDueDate;
    final interval = recurrenceInterval.toInt();

    switch (recurrenceType) {
      case RecurrenceType.daily:
        nextDueDate = dueDate.add(Duration(days: interval));
        break;
      case RecurrenceType.weekly:
        nextDueDate = dueDate.add(Duration(days: 7 * interval));
        break;
      case RecurrenceType.monthly:
        nextDueDate = DateTime(
          dueDate.year,
          dueDate.month + interval,
          dueDate.day,
        );
        break;
      case RecurrenceType.yearly:
        nextDueDate = DateTime(
          dueDate.year + interval,
          dueDate.month,
          dueDate.day,
        );
        break;
    }

    return Task(
      id: '', // New task will get a new ID
      userId: userId,
      animalId: animalId,
      title: title,
      description: description,
      category: category,
      dueDate: nextDueDate,
      status: TaskStatus.pending,
      priority: priority,
      recurrenceType: recurrenceType,
      recurrenceInterval: recurrenceInterval,
      notes: notes,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }
}
