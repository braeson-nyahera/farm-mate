import 'package:flutter/material.dart';
import 'dart:async';
import '../models/models.dart';
import '../services/task_service.dart';
import '../services/notification_manager.dart';

class TaskProvider extends ChangeNotifier {
  final TaskService _taskService = TaskService();

  List<Task> _tasks = [];
  List<Task> _pendingTasks = [];
  List<Task> _overdueTasks = [];
  List<Task> _todayTasks = [];
  Task? _selectedTask;
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic> _statistics = {};

  // Timer for checking task times
  Timer? _taskTimeCheckTimer;
  final Set<String> _alertedTaskIds = {}; // Track tasks that have been alerted

  // Getters
  List<Task> get tasks => _tasks;
  List<Task> get pendingTasks => _pendingTasks;
  List<Task> get overdueTasks => _overdueTasks;
  List<Task> get todayTasks => _todayTasks;
  Task? get selectedTask => _selectedTask;
  bool get isLoading => _isLoading;
  String? get error => _errorMessage;
  Map<String, dynamic> get statistics => _statistics;

  // Load all tasks by user ID
  Future<void> loadTasks(String farmerId) async {
    _setLoading(true);
    _clearError();

    try {
      final tasks = await _taskService.getTasksByUserId(farmerId);
      _tasks = tasks;

      // Filter tasks into categories
      _pendingTasks = tasks
          .where((t) => t.status == TaskStatus.pending)
          .toList();
      _overdueTasks = tasks.where((t) => t.isOverdue).toList();
      _todayTasks = tasks.where((t) => t.isDueToday).toList();

      await _calculateStatistics();

      // Start checking for task time alerts
      _startTaskTimeCheckTimer(farmerId);

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Start a timer to check for task time alerts every minute
  void _startTaskTimeCheckTimer(String userId) {
    // Cancel existing timer if any
    _taskTimeCheckTimer?.cancel();

    // Check immediately
    _checkForTaskTimeAlerts(userId);

    // Then check every minute
    _taskTimeCheckTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _checkForTaskTimeAlerts(userId),
    );
  }

  // Check if any tasks have times that match current time
  Future<void> _checkForTaskTimeAlerts(String userId) async {
    try {
      for (final task in _tasks) {
        // Skip completed tasks and tasks without time
        if (task.status == TaskStatus.completed || task.taskTime == null) {
          continue;
        }

        // Skip if already alerted for this task
        if (_alertedTaskIds.contains(task.id)) {
          continue;
        }

        // Check if it's time for the reminder alert (considering reminderMinutesBefore offset)
        if (task.isTimeForReminderAlert) {
          print(
            '⏰ It\'s time for task reminder: ${task.title} (${task.reminderMinutesBefore} minutes before)',
          );

          // Emit notification
          await NotificationManager().emitTaskTimeAlert(
            userId: userId,
            taskId: task.id,
            taskTitle: task.title,
            taskTime: task.taskTime!,
            dueDate: task.dueDate,
          );

          // Mark as alerted
          _alertedTaskIds.add(task.id);

          // Reset after 1 hour (in case app stays open)
          Future.delayed(const Duration(hours: 1), () {
            _alertedTaskIds.remove(task.id);
          });
        }
      }
    } catch (e) {
      print('⚠️ Error checking task times: $e');
    }
  }

  // Dispose timer when provider is disposed
  @override
  void dispose() {
    _taskTimeCheckTimer?.cancel();
    super.dispose();
  }

  // Load pending tasks
  Future<void> loadPendingTasks(String farmerId) async {
    _setLoading(true);
    _clearError();

    try {
      final pendingTasks = await _taskService.getPendingTasks(farmerId);
      _pendingTasks = pendingTasks;
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Load overdue tasks
  Future<void> loadOverdueTasks(String farmerId) async {
    _setLoading(true);
    _clearError();

    try {
      final overdueTasks = await _taskService.getOverdueTasks(farmerId);
      _overdueTasks = overdueTasks;
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Load today's tasks
  Future<void> loadTodayTasks(String farmerId) async {
    _setLoading(true);
    _clearError();

    try {
      final todayTasks = await _taskService.getTodayTasks(farmerId);
      _todayTasks = todayTasks;
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Create task
  Future<bool> createTask(Task task) async {
    _setLoading(true);
    _clearError();

    try {
      final taskId = await _taskService.createTask(task);
      final newTask = Task(
        id: taskId,
        userId: task.userId,
        animalId: task.animalId,
        title: task.title,
        description: task.description,
        category: task.category,
        dueDate: task.dueDate,
        taskTime: task.taskTime,
        reminderDate: task.reminderDate,
        reminderMinutesBefore: task.reminderMinutesBefore,
        status: task.status,
        priority: task.priority,
        recurring: task.recurring,
        recurrenceType: task.recurrenceType,
        recurrenceInterval: task.recurrenceInterval,
        notes: task.notes,
        createdAt: task.createdAt,
        updatedAt: DateTime.now(),
      );

      _tasks.insert(0, newTask);

      // Add to pending tasks if it's pending
      if (newTask.status == TaskStatus.pending) {
        _pendingTasks.insert(0, newTask);

        // Add to today tasks if due today
        if (newTask.isDueToday) {
          _todayTasks.insert(0, newTask);
        }
      }

      // Emit notification for task creation
      await NotificationManager().emitTaskCreatedNotification(
        userId: task.userId,
        taskId: taskId,
        taskTitle: task.title,
        dueDate: task.dueDate,
      );

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Add task (alias for createTask for backward compatibility)
  Future<bool> addTask(Task task) async {
    return await createTask(task);
  }

  // Update task
  Future<bool> updateTask(String taskId, Task updatedTask) async {
    _setLoading(true);
    _clearError();

    try {
      await _taskService.updateTask(taskId, updatedTask);

      // Update in all relevant lists
      final taskIndex = _tasks.indexWhere((t) => t.id == taskId);
      if (taskIndex != -1) {
        _tasks[taskIndex] = updatedTask;
      }

      final pendingIndex = _pendingTasks.indexWhere((t) => t.id == taskId);
      if (pendingIndex != -1) {
        if (updatedTask.status == TaskStatus.pending) {
          _pendingTasks[pendingIndex] = updatedTask;
        } else {
          _pendingTasks.removeAt(pendingIndex);
        }
      } else if (updatedTask.status == TaskStatus.pending) {
        _pendingTasks.add(updatedTask);
      }

      final overdueIndex = _overdueTasks.indexWhere((t) => t.id == taskId);
      if (overdueIndex != -1) {
        if (updatedTask.isOverdue) {
          _overdueTasks[overdueIndex] = updatedTask;
        } else {
          _overdueTasks.removeAt(overdueIndex);
        }
      } else if (updatedTask.isOverdue) {
        _overdueTasks.add(updatedTask);
      }

      final todayIndex = _todayTasks.indexWhere((t) => t.id == taskId);
      if (todayIndex != -1) {
        if (updatedTask.isDueToday) {
          _todayTasks[todayIndex] = updatedTask;
        } else {
          _todayTasks.removeAt(todayIndex);
        }
      } else if (updatedTask.isDueToday) {
        _todayTasks.add(updatedTask);
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Delete task
  Future<bool> deleteTask(String taskId) async {
    _setLoading(true);
    _clearError();

    try {
      await _taskService.deleteTask(taskId);

      // Remove from all lists
      _tasks.removeWhere((t) => t.id == taskId);
      _pendingTasks.removeWhere((t) => t.id == taskId);
      _overdueTasks.removeWhere((t) => t.id == taskId);
      _todayTasks.removeWhere((t) => t.id == taskId);

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Get task by ID
  Future<Task?> getTaskById(String taskId) async {
    try {
      // First check if task is in memory
      for (var task in _tasks) {
        if (task.id == taskId) {
          return task;
        }
      }

      // If not in memory, fetch from service
      return await _taskService.getTaskById(taskId);
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  // Mark task as complete
  Future<bool> markTaskAsComplete(String taskId) async {
    _setLoading(true);
    _clearError();

    try {
      final task = await getTaskById(taskId);
      if (task != null) {
        final updatedTask = Task(
          id: task.id,
          userId: task.userId,
          animalId: task.animalId,
          title: task.title,
          description: task.description,
          category: task.category,
          dueDate: task.dueDate,
          status: TaskStatus.completed,
          priority: task.priority,
          recurrenceType: task.recurrenceType,
          recurrenceInterval: task.recurrenceInterval,
          notes: task.notes,
          createdAt: task.createdAt,
          updatedAt: DateTime.now(),
        );

        await _taskService.updateTask(taskId, updatedTask);

        // Generate recurring task if needed
        final nextTask = task.createNextRecurrence();
        if (nextTask != null) {
          await createTask(nextTask);
        }

        // Update in lists
        return await updateTask(taskId, updatedTask);
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Get tasks by category
  List<Task> getTasksByCategory(String category) {
    return _tasks.where((task) => task.category == category).toList();
  }

  // Get tasks by priority
  List<Task> getTasksByPriority(TaskPriority priority) {
    return _tasks.where((task) => task.priority == priority).toList();
  }

  // Get tasks by status
  List<Task> getTasksByStatus(TaskStatus status) {
    return _tasks.where((task) => task.status == status).toList();
  }

  // Filter tasks
  List<Task> filterTasks({
    String? category,
    TaskPriority? priority,
    TaskStatus? status,
    String? searchQuery,
  }) {
    var filteredTasks = List<Task>.from(_tasks);

    if (category != null && category.isNotEmpty) {
      filteredTasks = filteredTasks
          .where((t) => t.category == category)
          .toList();
    }

    if (priority != null) {
      filteredTasks = filteredTasks
          .where((t) => t.priority == priority)
          .toList();
    }

    if (status != null) {
      filteredTasks = filteredTasks.where((t) => t.status == status).toList();
    }

    if (searchQuery != null && searchQuery.isNotEmpty) {
      filteredTasks = filteredTasks
          .where(
            (t) =>
                t.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
                t.description.toLowerCase().contains(searchQuery.toLowerCase()),
          )
          .toList();
    }

    return filteredTasks;
  }

  // Set selected task
  void setSelectedTask(Task? task) {
    _selectedTask = task;
    notifyListeners();
  }

  // Calculate statistics
  Future<void> _calculateStatistics() async {
    final total = _tasks.length;
    final pending = _pendingTasks.length;
    final completed = _tasks
        .where((t) => t.status == TaskStatus.completed)
        .length;
    final overdue = _overdueTasks.length;
    final today = _todayTasks.length;

    _statistics = {
      'total': total,
      'pending': pending,
      'completed': completed,
      'overdue': overdue,
      'today': today,
      'completionRate': total > 0 ? (completed / total * 100).round() : 0,
    };
  }

  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    // Use post-frame callback to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }

  void _setError(String error) {
    _errorMessage = error;
    // Use post-frame callback to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }

  void _clearError() {
    _errorMessage = null;
  }

  // Clear all tasks
  void clearTasks() {
    _tasks.clear();
    _pendingTasks.clear();
    _overdueTasks.clear();
    _todayTasks.clear();
    _selectedTask = null;
    _statistics.clear();
    notifyListeners();
  }

  // Refresh tasks
  Future<void> refreshTasks(String farmerId) async {
    await loadTasks(farmerId);
  }
}
