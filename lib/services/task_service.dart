import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

class TaskService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create task
  Future<String> createTask(Task task) async {
    try {
      final DocumentReference docRef = await _firestore
          .collection('tasks')
          .add(task.toMap());
      return docRef.id;
    } catch (e) {
      print('Error creating task: $e');
      rethrow;
    }
  }

  // Get tasks by user ID
  Future<List<Task>> getTasksByUserId(String userId) async {
    try {
      final QuerySnapshot querySnapshot = await _firestore
          .collection('tasks')
          .where('userId', isEqualTo: userId)
          .orderBy('dueDate', descending: false)
          .get();

      return querySnapshot.docs
          .map(
            (doc) => Task.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();
    } catch (e) {
      print('Error getting tasks by user ID: $e');
      return [];
    }
  }

  // Get pending tasks
  Future<List<Task>> getPendingTasks(String userId) async {
    try {
      final QuerySnapshot querySnapshot = await _firestore
          .collection('tasks')
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: 'pending')
          .orderBy('dueDate', descending: false)
          .get();

      return querySnapshot.docs
          .map(
            (doc) => Task.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();
    } catch (e) {
      print('Error getting pending tasks: $e');
      return [];
    }
  }

  // Get overdue tasks
  Future<List<Task>> getOverdueTasks(String userId) async {
    try {
      final QuerySnapshot querySnapshot = await _firestore
          .collection('tasks')
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: 'pending')
          .where('dueDate', isLessThan: Timestamp.fromDate(DateTime.now()))
          .orderBy('dueDate', descending: false)
          .get();

      return querySnapshot.docs
          .map(
            (doc) => Task.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();
    } catch (e) {
      print('Error getting overdue tasks: $e');
      return [];
    }
  }

  // Get tasks due today
  Future<List<Task>> getTasksDueToday(String userId) async {
    try {
      final DateTime now = DateTime.now();
      final DateTime startOfDay = DateTime(now.year, now.month, now.day);
      final DateTime endOfDay = DateTime(
        now.year,
        now.month,
        now.day,
        23,
        59,
        59,
      );

      final QuerySnapshot querySnapshot = await _firestore
          .collection('tasks')
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: 'pending')
          .where(
            'dueDate',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay),
          )
          .where('dueDate', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
          .get();

      return querySnapshot.docs
          .map(
            (doc) => Task.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();
    } catch (e) {
      print('Error getting tasks due today: $e');
      return [];
    }
  }

  // Update task
  Future<void> updateTask(String taskId, Task task) async {
    try {
      await _firestore.collection('tasks').doc(taskId).update(task.toMap());
    } catch (e) {
      print('Error updating task: $e');
      rethrow;
    }
  }

  // Mark task as completed
  Future<void> markTaskAsCompleted(String taskId) async {
    try {
      await _firestore.collection('tasks').doc(taskId).update({
        'status': 'completed',
        'completedDate': Timestamp.fromDate(DateTime.now()),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      print('Error marking task as completed: $e');
      rethrow;
    }
  }

  // Delete task
  Future<void> deleteTask(String taskId) async {
    try {
      await _firestore.collection('tasks').doc(taskId).delete();
    } catch (e) {
      print('Error deleting task: $e');
      rethrow;
    }
  }

  // Get task by ID
  Future<Task?> getTaskById(String taskId) async {
    try {
      final DocumentSnapshot doc = await _firestore
          .collection('tasks')
          .doc(taskId)
          .get();

      if (doc.exists) {
        return Task.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      print('Error getting task by ID: $e');
      return null;
    }
  }

  // Alias methods for compatibility with TaskProvider
  Future<List<Task>> getTodayTasks(String userId) async {
    return getTasksDueToday(userId);
  }

  // Get tasks by animal ID
  Future<List<Task>> getTasksByAnimalId(String animalId) async {
    try {
      final QuerySnapshot querySnapshot = await _firestore
          .collection('tasks')
          .where('animalId', isEqualTo: animalId)
          .orderBy('dueDate', descending: false)
          .get();

      return querySnapshot.docs
          .map(
            (doc) => Task.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();
    } catch (e) {
      print('Error getting tasks by animal ID: $e');
      return [];
    }
  }

  // Get tasks by type
  Future<List<Task>> getTasksByType(String userId, String type) async {
    try {
      final QuerySnapshot querySnapshot = await _firestore
          .collection('tasks')
          .where('userId', isEqualTo: userId)
          .where('type', isEqualTo: type)
          .orderBy('dueDate', descending: false)
          .get();

      return querySnapshot.docs
          .map(
            (doc) => Task.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();
    } catch (e) {
      print('Error getting tasks by type: $e');
      return [];
    }
  }

  // Create recurring task instance
  Future<String?> createRecurringTaskInstance(Task originalTask) async {
    try {
      final Task? nextTask = originalTask.createNextRecurrence();
      if (nextTask != null) {
        return await createTask(nextTask);
      }
      return null;
    } catch (e) {
      print('Error creating recurring task instance: $e');
      rethrow;
    }
  }

  // Get task statistics
  Future<Map<String, dynamic>> getTaskStatistics(String userId) async {
    try {
      final List<Task> allTasks = await getTasksByUserId(userId);
      final List<Task> pendingTasks = allTasks
          .where((t) => t.status == 'pending')
          .toList();
      final List<Task> completedTasks = allTasks
          .where((t) => t.status == 'completed')
          .toList();
      final List<Task> overdueTasks = allTasks
          .where((t) => t.isOverdue)
          .toList();

      final Map<String, int> tasksByType = {};
      for (final task in allTasks) {
        tasksByType[task.category] = (tasksByType[task.category] ?? 0) + 1;
      }

      return {
        'totalTasks': allTasks.length,
        'pendingTasks': pendingTasks.length,
        'completedTasks': completedTasks.length,
        'overdueTasks': overdueTasks.length,
        'tasksByType': tasksByType,
        'completionRate': allTasks.isEmpty
            ? 0.0
            : (completedTasks.length / allTasks.length) * 100,
      };
    } catch (e) {
      print('Error getting task statistics: $e');
      return {
        'totalTasks': 0,
        'pendingTasks': 0,
        'completedTasks': 0,
        'overdueTasks': 0,
        'tasksByType': <String, int>{},
        'completionRate': 0.0,
      };
    }
  }

  // Stream tasks by user ID for real-time updates
  Stream<List<Task>> streamTasksByUserId(String userId) {
    return _firestore
        .collection('tasks')
        .where('userId', isEqualTo: userId)
        .orderBy('dueDate', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Task.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // Stream pending tasks for real-time updates
  Stream<List<Task>> streamPendingTasks(String userId) {
    return _firestore
        .collection('tasks')
        .where('userId', isEqualTo: userId)
        .where('status', isEqualTo: 'pending')
        .orderBy('dueDate', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Task.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }
}
