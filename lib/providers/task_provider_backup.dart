// import 'package:flutter/material.dart';
// import '../models/models.dart';
// import '../services/task_service.dart';

// class TaskProvider extends ChangeNotifier {
//   final TaskService _taskService = TaskService();

//   List<Task> _tasks = [];
//   List<Task> _pendingTasks = [];
//   List<Task> _overdueTasks = [];
//   List<Task> _todayTasks = [];
//   Task? _selectedTask;
//   bool _isLoading = false;
//   String? _errorMessage;
//   Map<String, dynamic> _statistics = {};

//   // Getters
//   List<Task> get tasks => _tasks;
//   List<Task> get pendingTasks => _pendingTasks;
//   List<Task> get overdueTasks => _overdueTasks;
//   List<Task> get todayTasks => _todayTasks;
//   Task? get selectedTask => _selectedTask;
//   bool get isLoading => _isLoading;
//   String? get error => _errorMessage;
//   Map<String, dynamic> get statistics => _statistics;

//   // Load all tasks by user ID
//   Future<void> loadTasks(String userId) async {
//     _setLoading(true);
//     _clearError();

//     try {
//       _tasks = await _taskService.getTasksByUserId(userId);
//       _setLoading(false);
//     } catch (e) {
//       _setError(e.toString());
//       _setLoading(false);
//     }
//   }

//   // Load pending tasks
//   Future<void> loadPendingTasks(String userId) async {
//     _setLoading(true);
//     _clearError();

//     try {
//       _pendingTasks = await _taskService.getPendingTasks(userId);
//       _setLoading(false);
//     } catch (e) {
//       _setError(e.toString());
//       _setLoading(false);
//     }
//   }

//   // Load overdue tasks
//   Future<void> loadOverdueTasks(String userId) async {
//     _setLoading(true);
//     _clearError();

//     try {
//       _overdueTasks = await _taskService.getOverdueTasks(userId);
//       _setLoading(false);
//     } catch (e) {
//       _setError(e.toString());
//       _setLoading(false);
//     }
//   }

//   // Load tasks due today
//   Future<void> loadTodayTasks(String userId) async {
//     _setLoading(true);
//     _clearError();

//     try {
//       _todayTasks = await _taskService.getTasksDueToday(userId);
//       _setLoading(false);
//     } catch (e) {
//       _setError(e.toString());
//       _setLoading(false);
//     }
//   }

//   // Create task
//   Future<bool> createTask(Task task) async {
//     _setLoading(true);
//     _clearError();

//     try {
//       final taskId = await _taskService.createTask(task);
//       final newTask = task.copyWith(taskId: taskId);
//       _tasks.insert(0, newTask);

//       // Add to pending tasks if it's pending
//       if (newTask.status == 'pending') {
//         _pendingTasks.insert(0, newTask);

//         // Add to today tasks if due today
//         if (newTask.isDueToday) {
//           _todayTasks.insert(0, newTask);
//         }
//       }

//       _setLoading(false);
//       return true;
//     } catch (e) {
//       _setError(e.toString());
//       _setLoading(false);
//       return false;
//     }
//   }

//   // Update task
//   Future<bool> updateTask(String taskId, Task task) async {
//     _setLoading(true);
//     _clearError();

//     try {
//       await _taskService.updateTask(taskId, task);

//       // Update in all relevant lists
//       final updatedTask = task.copyWith(taskId: taskId);
//       _updateTaskInLists(updatedTask);

//       // Update selected task if it's the same
//       if (_selectedTask?.taskId == taskId) {
//         _selectedTask = updatedTask;
//       }

//       _setLoading(false);
//       return true;
//     } catch (e) {
//       _setError(e.toString());
//       _setLoading(false);
//       return false;
//     }
//   }

//   // Mark task as completed
//   Future<bool> markTaskAsCompleted(String taskId) async {
//     _setLoading(true);
//     _clearError();

//     try {
//       await _taskService.markTaskAsCompleted(taskId);

//       // Update task status in all lists
//       _updateTaskStatus(taskId, 'completed');

//       _setLoading(false);
//       return true;
//     } catch (e) {
//       _setError(e.toString());
//       _setLoading(false);
//       return false;
//     }
//   }

//   // Delete task
//   Future<bool> deleteTask(String taskId) async {
//     _setLoading(true);
//     _clearError();

//     try {
//       await _taskService.deleteTask(taskId);

//       // Remove from all lists
//       _removeTaskFromLists(taskId);

//       // Clear selected task if it's the same
//       if (_selectedTask?.taskId == taskId) {
//         _selectedTask = null;
//       }

//       _setLoading(false);
//       return true;
//     } catch (e) {
//       _setError(e.toString());
//       _setLoading(false);
//       return false;
//     }
//   }

//   // Get tasks by animal ID
//   Future<void> loadTasksByAnimalId(String animalId) async {
//     _setLoading(true);
//     _clearError();

//     try {
//       _tasks = await _taskService.getTasksByAnimalId(animalId);
//       _setLoading(false);
//     } catch (e) {
//       _setError(e.toString());
//       _setLoading(false);
//     }
//   }

//   // Get tasks by type
//   Future<void> loadTasksByType(String userId, String type) async {
//     _setLoading(true);
//     _clearError();

//     try {
//       _tasks = await _taskService.getTasksByType(userId, type);
//       _setLoading(false);
//     } catch (e) {
//       _setError(e.toString());
//       _setLoading(false);
//     }
//   }

//   // Create recurring task instance
//   Future<bool> createRecurringTaskInstance(Task originalTask) async {
//     _setLoading(true);
//     _clearError();

//     try {
//       final taskId = await _taskService.createRecurringTaskInstance(
//         originalTask,
//       );
//       final nextTask = originalTask.createNextRecurrence().copyWith(
//         taskId: taskId,
//       );
//       _tasks.insert(0, nextTask);

//       if (nextTask.status == 'pending') {
//         _pendingTasks.insert(0, nextTask);
//       }

//       _setLoading(false);
//       return true;
//     } catch (e) {
//       _setError(e.toString());
//       _setLoading(false);
//       return false;
//     }
//   }

//   // Load task statistics
//   Future<void> loadStatistics(String userId) async {
//     try {
//       _statistics = await _taskService.getTaskStatistics(userId);
//       notifyListeners();
//     } catch (e) {
//       _setError(e.toString());
//     }
//   }

//   // Set selected task
//   void setSelectedTask(Task? task) {
//     _selectedTask = task;
//     notifyListeners();
//   }

//   // Clear selected task
//   void clearSelectedTask() {
//     _selectedTask = null;
//     notifyListeners();
//   }

//   // Get tasks stream
//   Stream<List<Task>> getTasksStream(String userId) {
//     return _taskService.streamTasksByUserId(userId);
//   }

//   // Get pending tasks stream
//   Stream<List<Task>> getPendingTasksStream(String userId) {
//     return _taskService.streamPendingTasks(userId);
//   }

//   // Helper methods
//   void _setLoading(bool loading) {
//     _isLoading = loading;
//     notifyListeners();
//   }

//   void _setError(String error) {
//     _errorMessage = error;
//     notifyListeners();
//   }

//   void _clearError() {
//     _errorMessage = null;
//     notifyListeners();
//   }

//   void _updateTaskInLists(Task updatedTask) {
//     // Update in main tasks list
//     final taskIndex = _tasks.indexWhere((t) => t.taskId == updatedTask.taskId);
//     if (taskIndex != -1) {
//       _tasks[taskIndex] = updatedTask;
//     }

//     // Update in pending tasks list
//     final pendingIndex = _pendingTasks.indexWhere(
//       (t) => t.taskId == updatedTask.taskId,
//     );
//     if (pendingIndex != -1) {
//       if (updatedTask.status == 'pending') {
//         _pendingTasks[pendingIndex] = updatedTask;
//       } else {
//         _pendingTasks.removeAt(pendingIndex);
//       }
//     } else if (updatedTask.status == 'pending') {
//       _pendingTasks.add(updatedTask);
//     }

//     // Update in overdue tasks list
//     final overdueIndex = _overdueTasks.indexWhere(
//       (t) => t.taskId == updatedTask.taskId,
//     );
//     if (overdueIndex != -1) {
//       if (updatedTask.isOverdue) {
//         _overdueTasks[overdueIndex] = updatedTask;
//       } else {
//         _overdueTasks.removeAt(overdueIndex);
//       }
//     } else if (updatedTask.isOverdue) {
//       _overdueTasks.add(updatedTask);
//     }

//     // Update in today tasks list
//     final todayIndex = _todayTasks.indexWhere(
//       (t) => t.taskId == updatedTask.taskId,
//     );
//     if (todayIndex != -1) {
//       if (updatedTask.isDueToday) {
//         _todayTasks[todayIndex] = updatedTask;
//       } else {
//         _todayTasks.removeAt(todayIndex);
//       }
//     } else if (updatedTask.isDueToday) {
//       _todayTasks.add(updatedTask);
//     }
//   }

//   void _updateTaskStatus(String taskId, String status) {
//     // Update in main tasks list
//     final taskIndex = _tasks.indexWhere((t) => t.taskId == taskId);
//     if (taskIndex != -1) {
//       _tasks[taskIndex] = _tasks[taskIndex].copyWith(
//         status: status,
//         completedDate: status == 'completed' ? DateTime.now() : null,
//         updatedAt: DateTime.now(),
//       );
//     }

//     // Remove from pending tasks if completed
//     if (status == 'completed') {
//       _pendingTasks.removeWhere((t) => t.taskId == taskId);
//       _overdueTasks.removeWhere((t) => t.taskId == taskId);
//       _todayTasks.removeWhere((t) => t.taskId == taskId);
//     }
//   }

//   void _removeTaskFromLists(String taskId) {
//     _tasks.removeWhere((t) => t.taskId == taskId);
//     _pendingTasks.removeWhere((t) => t.taskId == taskId);
//     _overdueTasks.removeWhere((t) => t.taskId == taskId);
//     _todayTasks.removeWhere((t) => t.taskId == taskId);
//   }

//   // Clear error message
//   void clearError() {
//     _clearError();
//   }

//   // Get tasks by priority (from current list)
//   List<Task> getTasksByPriority(String priority) {
//     return _tasks.where((task) => task.priority == priority).toList();
//   }

//   // Get upcoming tasks (due in next 7 days)
//   List<Task> getUpcomingTasks() {
//     final now = DateTime.now();
//     final weekFromNow = now.add(const Duration(days: 7));

//     return _tasks
//         .where(
//           (task) =>
//               task.status == 'pending' &&
//               task.dueDate.isAfter(now) &&
//               task.dueDate.isBefore(weekFromNow),
//         )
//         .toList();
//   }

//   // Get completed tasks
//   List<Task> getCompletedTasks() {
//     return _tasks.where((task) => task.status == 'completed').toList();
//   }
// }
