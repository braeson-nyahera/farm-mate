import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/task.dart';
import '../../models/animal.dart';
import '../../providers/task_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/animal_provider.dart';
import '../../widgets/custom_app_bar.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? task;

  const TaskFormScreen({super.key, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _notesController;

  TaskPriority _priority = TaskPriority.medium;
  TaskStatus _status = TaskStatus.pending;
  String _category = 'General';
  DateTime _dueDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay? _taskTime;
  DateTime? _reminderDate;
  int _reminderMinutesBefore = 0;
  Animal? _selectedAnimal;
  bool _recurring = false;
  RecurrenceType _recurrenceType = RecurrenceType.weekly;
  int _recurrenceInterval = 1;

  bool _isLoading = false;

  final List<String> _categories = [
    'Medical',
    'Breeding',
    'Feeding',
    'Cleaning',
    'Maintenance',
    'General',
  ];

  final List<int> _reminderOffsetOptions = [0, 5, 10, 15, 20, 30, 60];

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _descriptionController = TextEditingController(
      text: widget.task?.description ?? '',
    );
    _notesController = TextEditingController(text: widget.task?.notes ?? '');

    if (widget.task != null) {
      _priority = widget.task!.priority;
      _status = widget.task!.status;
      _category = widget.task!.category;
      _dueDate = widget.task!.dueDate;
      _reminderDate = widget.task!.reminderDate;
      _reminderMinutesBefore = widget.task!.reminderMinutesBefore;
      _recurring = widget.task!.recurring;
      _recurrenceType = widget.task!.recurrenceType;
      _recurrenceInterval = widget.task!.recurrenceInterval;

      // Parse task time if available
      if (widget.task!.taskTime != null) {
        final parts = widget.task!.taskTime!.split(':');
        if (parts.length == 2) {
          _taskTime = TimeOfDay(
            hour: int.parse(parts[0]),
            minute: int.parse(parts[1]),
          );
        }
      }
    }

    // Load animals for selection
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final animalProvider = Provider.of<AnimalProvider>(
        context,
        listen: false,
      );
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      animalProvider.loadAnimals(authProvider.currentUser!.id);

      // Set selected animal if editing
      if (widget.task?.animalId != null) {
        _selectedAnimal = animalProvider.animals.firstWhere(
          (animal) => animal.id == widget.task!.animalId,
          orElse: () => animalProvider.animals.isNotEmpty
              ? animalProvider.animals.first
              : Animal(
                  animalId: '',
                  userId: '',
                  name: '',
                  species: '',
                  breed: '',
                  gender: 'male',
                  birthDate: DateTime.now(),
                  tagNumber: '',
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                ),
        );
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.task != null;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: CustomAppBar(
        title: isEditing ? 'Edit Task' : 'New Task',
        actions: [
          if (isEditing)
            IconButton(
              onPressed: _showDeleteDialog,
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete Task',
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Task Title *',
                  hintText: 'Enter task title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a task title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description *',
                  hintText: 'Enter task description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a task description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Category and Priority Row
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _category,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items: _categories
                          .map(
                            (category) => DropdownMenuItem(
                              value: category,
                              child: Text(category),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _category = value;
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<TaskPriority>(
                      value: _priority,
                      decoration: const InputDecoration(
                        labelText: 'Priority',
                        border: OutlineInputBorder(),
                      ),
                      items: TaskPriority.values
                          .map(
                            (priority) => DropdownMenuItem(
                              value: priority,
                              child: Row(
                                children: [
                                  _PriorityIndicator(priority: priority),
                                  const SizedBox(width: 8),
                                  Text(priority.name),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _priority = value;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Status (only show when editing)
              if (isEditing)
                Column(
                  children: [
                    DropdownButtonFormField<TaskStatus>(
                      value: _status,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(),
                      ),
                      items: TaskStatus.values
                          .map(
                            (status) => DropdownMenuItem(
                              value: status,
                              child: Text(status.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _status = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                ),

              // Due Date and Reminder Date
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _selectDueDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Due Date *',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                        child: Text(
                          '${_dueDate.day}/${_dueDate.month}/${_dueDate.year}',
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: _selectReminderDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Reminder',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.notifications),
                        ),
                        child: Text(
                          _reminderDate != null
                              ? '${_reminderDate!.day}/${_reminderDate!.month}/${_reminderDate!.year}'
                              : 'No reminder',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: _reminderDate != null
                                ? theme.colorScheme.onSurface
                                : theme.colorScheme.outline,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Task Time
              InkWell(
                onTap: _selectTaskTime,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Task Time (Optional)',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.access_time),
                  ),
                  child: Text(
                    _taskTime != null
                        ? '${_taskTime!.hour.toString().padLeft(2, '0')}:${_taskTime!.minute.toString().padLeft(2, '0')}'
                        : 'No specific time',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: _taskTime != null
                          ? theme.colorScheme.onSurface
                          : theme.colorScheme.outline,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Reminder Minutes Before (Alert offset)
              DropdownButtonFormField<int>(
                value: _reminderMinutesBefore,
                decoration: const InputDecoration(
                  labelText: 'Alert me before',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.alarm),
                  helperText:
                      'How many minutes before task time should you be alerted?',
                ),
                items: _reminderOffsetOptions.map((minutes) {
                  String label;
                  if (minutes == 0) {
                    label = 'At task time';
                  } else {
                    label = '$minutes minutes before';
                  }
                  return DropdownMenuItem(value: minutes, child: Text(label));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _reminderMinutesBefore = value ?? 0;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Animal Selection
              Consumer<AnimalProvider>(
                builder: (context, animalProvider, child) {
                  return DropdownButtonFormField<Animal?>(
                    value: _selectedAnimal,
                    decoration: const InputDecoration(
                      labelText: 'Related Animal (Optional)',
                      border: OutlineInputBorder(),
                    ),
                    hint: const Text('Select an animal'),
                    items: [
                      const DropdownMenuItem<Animal?>(
                        value: null,
                        child: Text('No animal selected'),
                      ),
                      ...animalProvider.animals.map(
                        (animal) => DropdownMenuItem(
                          value: animal,
                          child: Text(
                            '${animal.name} (${animal.identificationNumber})',
                          ),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedAnimal = value;
                      });
                    },
                  );
                },
              ),
              const SizedBox(height: 16),

              // Recurring Task Section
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
                            style: theme.textTheme.titleMedium,
                          ),
                          const Spacer(),
                          Switch(
                            value: _recurring,
                            onChanged: (value) {
                              setState(() {
                                _recurring = value;
                              });
                            },
                          ),
                        ],
                      ),

                      if (_recurring) ...[
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<RecurrenceType>(
                                value: _recurrenceType,
                                decoration: const InputDecoration(
                                  labelText: 'Repeat',
                                  border: OutlineInputBorder(),
                                ),
                                items: RecurrenceType.values
                                    .map(
                                      (type) => DropdownMenuItem(
                                        value: type,
                                        child: Text(type.name),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() {
                                      _recurrenceType = value;
                                    });
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                initialValue: _recurrenceInterval.toString(),
                                decoration: const InputDecoration(
                                  labelText: 'Interval',
                                  border: OutlineInputBorder(),
                                ),
                                keyboardType: TextInputType.number,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Required';
                                  }
                                  final interval = int.tryParse(value);
                                  if (interval == null || interval <= 0) {
                                    return 'Invalid';
                                  }
                                  return null;
                                },
                                onChanged: (value) {
                                  final interval = int.tryParse(value);
                                  if (interval != null && interval > 0) {
                                    _recurrenceInterval = interval;
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _getRecurrenceDescription(),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.outline,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Notes
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (Optional)',
                  hintText: 'Additional notes or instructions',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveTask,
                  child: _isLoading
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 8),
                            Text('Saving...'),
                          ],
                        )
                      : Text(isEditing ? 'Update Task' : 'Create Task'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getRecurrenceDescription() {
    String interval = _recurrenceInterval == 1
        ? 'Every'
        : 'Every $_recurrenceInterval';
    String period;

    switch (_recurrenceType) {
      case RecurrenceType.daily:
        period = _recurrenceInterval == 1 ? 'day' : 'days';
        break;
      case RecurrenceType.weekly:
        period = _recurrenceInterval == 1 ? 'week' : 'weeks';
        break;
      case RecurrenceType.monthly:
        period = _recurrenceInterval == 1 ? 'month' : 'months';
        break;
      case RecurrenceType.yearly:
        period = _recurrenceInterval == 1 ? 'year' : 'years';
        break;
    }

    return '$interval $period';
  }

  Future<void> _selectDueDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );

    if (date != null) {
      setState(() {
        _dueDate = date;
        // Adjust reminder date if it's after due date
        if (_reminderDate != null && _reminderDate!.isAfter(date)) {
          _reminderDate = date.subtract(const Duration(days: 1));
        }
      });
    }
  }

  Future<void> _selectReminderDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _reminderDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: _dueDate,
    );

    if (date != null) {
      setState(() {
        _reminderDate = date;
      });
    }
  }

  Future<void> _selectTaskTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _taskTime ?? TimeOfDay.now(),
    );

    if (time != null) {
      setState(() {
        _taskTime = time;
      });
    }
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      final task = Task(
        id: widget.task?.id ?? '',
        userId: authProvider.currentUser!.id,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _category,
        priority: _priority,
        status: _status,
        dueDate: _dueDate,
        taskTime: _taskTime != null
            ? '${_taskTime!.hour.toString().padLeft(2, '0')}:${_taskTime!.minute.toString().padLeft(2, '0')}'
            : null,
        reminderDate: _reminderDate,
        reminderMinutesBefore: _reminderMinutesBefore,
        animalId: _selectedAnimal?.id,
        recurring: _recurring,
        recurrenceType: _recurrenceType,
        recurrenceInterval: _recurrenceInterval,
        notes: _notesController.text.trim(),
        createdAt: widget.task?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
        completedAt: widget.task?.completedAt,
      );

      if (widget.task != null) {
        await taskProvider.updateTask(widget.task!.id, task);
      } else {
        await taskProvider.addTask(task);
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.task != null
                  ? 'Task updated successfully'
                  : 'Task created successfully',
            ),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showDeleteDialog() {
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
            onPressed: _deleteTask,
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

  Future<void> _deleteTask() async {
    Navigator.of(context).pop(); // Close dialog

    setState(() {
      _isLoading = true;
    });

    try {
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      await taskProvider.deleteTask(widget.task!.id);

      if (mounted) {
        Navigator.of(context).pop(); // Close screen
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Task deleted successfully'),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting task: ${e.toString()}'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}

class _PriorityIndicator extends StatelessWidget {
  final TaskPriority priority;

  const _PriorityIndicator({required this.priority});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Color color;
    switch (priority) {
      case TaskPriority.high:
        color = theme.colorScheme.error;
        break;
      case TaskPriority.medium:
        color = theme.colorScheme.primary;
        break;
      case TaskPriority.low:
        color = theme.colorScheme.outline;
        break;
    }

    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
