import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/task.dart';
import '../../models/animal.dart';
import '../../providers/task_provider.dart';
import '../../providers/animal_provider.dart';
import '../../widgets/custom_app_bar.dart';
import 'task_form_screen.dart';

class TaskDetailScreen extends StatelessWidget {
  final Task task;

  const TaskDetailScreen({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: CustomAppBar(
        title: 'Task Details',
        actions: [
          IconButton(
            onPressed: () => _navigateToEdit(context),
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Task',
          ),
          PopupMenuButton<String>(
            onSelected: (value) => _handleMenuAction(context, value),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'toggle_status',
                child: Row(
                  children: [
                    Icon(
                      task.status == TaskStatus.completed
                          ? Icons.undo
                          : Icons.check_circle,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      task.status == TaskStatus.completed
                          ? 'Mark as Pending'
                          : 'Mark as Completed',
                    ),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Delete Task'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Task Header Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              decoration: task.status == TaskStatus.completed
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: task.status == TaskStatus.completed
                                  ? theme.colorScheme.outline
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _PriorityChip(priority: task.priority),
                      ],
                    ),
                    const SizedBox(height: 8),

                    _StatusChip(status: task.status),
                    const SizedBox(height: 16),

                    Text(
                      task.description,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: task.status == TaskStatus.completed
                            ? theme.colorScheme.outline
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Task Information Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Task Information', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 16),

                    _InfoRow(
                      icon: Icons.category,
                      label: 'Category',
                      value: task.category,
                    ),
                    _InfoRow(
                      icon: Icons.calendar_today,
                      label: 'Due Date',
                      value: _formatDate(task.dueDate),
                      isOverdue:
                          task.dueDate.isBefore(DateTime.now()) &&
                          task.status != TaskStatus.completed,
                    ),
                    if (task.taskTime != null)
                      _InfoRow(
                        icon: Icons.access_time,
                        label: 'Task Time',
                        value: task.taskTime!,
                      ),
                    if (task.reminderDate != null)
                      _InfoRow(
                        icon: Icons.notifications,
                        label: 'Reminder',
                        value: _formatDate(task.reminderDate!),
                      ),
                    if (task.reminderMinutesBefore > 0)
                      _InfoRow(
                        icon: Icons.alarm,
                        label: 'Alert Me Before',
                        value: task.reminderMinutesBefore == 1
                            ? '1 minute before'
                            : '${task.reminderMinutesBefore} minutes before',
                      ),
                    _InfoRow(
                      icon: Icons.access_time,
                      label: 'Created',
                      value: _formatDateTime(task.createdAt),
                    ),
                    if (task.completedAt != null)
                      _InfoRow(
                        icon: Icons.check_circle,
                        label: 'Completed',
                        value: _formatDateTime(task.completedAt!),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Animal Information Card
            if (task.animalId != null)
              Consumer<AnimalProvider>(
                builder: (context, animalProvider, child) {
                  final animal = animalProvider.animals.firstWhere(
                    (a) => a.id == task.animalId,
                    orElse: () => Animal(
                      animalId: '',
                      userId: '',
                      name: 'Unknown Animal',
                      species: '',
                      breed: '',
                      gender: 'male',
                      birthDate: DateTime.now(),
                      tagNumber: '',
                      createdAt: DateTime.now(),
                      updatedAt: DateTime.now(),
                    ),
                  );

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Related Animal',
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 16),

                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor:
                                    theme.colorScheme.primaryContainer,
                                child: Icon(
                                  Icons.pets,
                                  color: theme.colorScheme.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      animal.name,
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    Text(
                                      '${animal.species} - ${animal.breed}',
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                    Text(
                                      'ID: ${animal.identificationNumber}',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme.colorScheme.outline,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

            // Recurrence Information Card
            if (task.recurring)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.repeat, color: theme.colorScheme.primary),
                          const SizedBox(width: 8),
                          Text(
                            'Recurring Task',
                            style: theme.textTheme.titleLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      Text(
                        _getRecurrenceDescription(task),
                        style: theme.textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),

            // Notes Card
            if (task.notes.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Notes', style: theme.textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Text(task.notes, style: theme.textTheme.bodyLarge),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _toggleTaskStatus(context),
                    icon: Icon(
                      task.status == TaskStatus.completed
                          ? Icons.undo
                          : Icons.check_circle,
                    ),
                    label: Text(
                      task.status == TaskStatus.completed
                          ? 'Mark as Pending'
                          : 'Mark as Completed',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: task.status == TaskStatus.completed
                          ? theme.colorScheme.surfaceContainerHighest
                          : theme.colorScheme.primary,
                      foregroundColor: task.status == TaskStatus.completed
                          ? theme.colorScheme.onSurfaceVariant
                          : theme.colorScheme.onPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _navigateToEdit(context),
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit Task'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _showDeleteDialog(context),
                icon: const Icon(Icons.delete),
                label: const Text('Delete Task'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                  side: BorderSide(color: theme.colorScheme.error),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatDateTime(DateTime dateTime) {
    return '${_formatDate(dateTime)} at ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _getRecurrenceDescription(Task task) {
    String interval = task.recurrenceInterval == 1
        ? 'Every'
        : 'Every ${task.recurrenceInterval}';
    String period;

    switch (task.recurrenceType) {
      case RecurrenceType.daily:
        period = task.recurrenceInterval == 1 ? 'day' : 'days';
        break;
      case RecurrenceType.weekly:
        period = task.recurrenceInterval == 1 ? 'week' : 'weeks';
        break;
      case RecurrenceType.monthly:
        period = task.recurrenceInterval == 1 ? 'month' : 'months';
        break;
      case RecurrenceType.yearly:
        period = task.recurrenceInterval == 1 ? 'year' : 'years';
        break;
    }

    return '$interval $period';
  }

  void _navigateToEdit(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => TaskFormScreen(task: task)));
  }

  void _handleMenuAction(BuildContext context, String action) {
    switch (action) {
      case 'toggle_status':
        _toggleTaskStatus(context);
        break;
      case 'delete':
        _showDeleteDialog(context);
        break;
    }
  }

  void _toggleTaskStatus(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);

    final newStatus = task.status == TaskStatus.completed
        ? TaskStatus.pending
        : TaskStatus.completed;

    final updatedTask = task.copyWith(
      status: newStatus,
      completedAt: newStatus == TaskStatus.completed ? DateTime.now() : null,
    );

    taskProvider.updateTask(task.id, updatedTask);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          newStatus == TaskStatus.completed
              ? 'Task marked as completed'
              : 'Task marked as pending',
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text(
          'Are you sure you want to delete this task? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => _deleteTask(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteTask(BuildContext context) async {
    Navigator.of(context).pop(); // Close dialog

    try {
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      await taskProvider.deleteTask(task.id);

      if (context.mounted) {
        Navigator.of(context).pop(); // Close screen
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Task deleted successfully'),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting task: ${e.toString()}'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isOverdue;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isOverdue = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: isOverdue
                ? theme.colorScheme.error
                : theme.colorScheme.outline,
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isOverdue
                    ? theme.colorScheme.error
                    : theme.colorScheme.onSurface,
                fontWeight: isOverdue ? FontWeight.bold : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PriorityChip extends StatelessWidget {
  final TaskPriority priority;

  const _PriorityChip({required this.priority});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Color backgroundColor;
    Color textColor;

    switch (priority) {
      case TaskPriority.high:
        backgroundColor = theme.colorScheme.errorContainer;
        textColor = theme.colorScheme.onErrorContainer;
        break;
      case TaskPriority.medium:
        backgroundColor = theme.colorScheme.primaryContainer;
        textColor = theme.colorScheme.onPrimaryContainer;
        break;
      case TaskPriority.low:
        backgroundColor = theme.colorScheme.surfaceContainerHighest;
        textColor = theme.colorScheme.onSurfaceVariant;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        priority.name.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: textColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final TaskStatus status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Color backgroundColor;
    Color textColor;
    IconData icon;

    switch (status) {
      case TaskStatus.pending:
        backgroundColor = theme.colorScheme.surfaceContainerHighest;
        textColor = theme.colorScheme.onSurfaceVariant;
        icon = Icons.schedule;
        break;
      case TaskStatus.inProgress:
        backgroundColor = theme.colorScheme.primaryContainer;
        textColor = theme.colorScheme.onPrimaryContainer;
        icon = Icons.play_circle;
        break;
      case TaskStatus.completed:
        backgroundColor = theme.colorScheme.tertiaryContainer;
        textColor = theme.colorScheme.onTertiaryContainer;
        icon = Icons.check_circle;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: textColor),
          const SizedBox(width: 6),
          Text(
            status.name.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
