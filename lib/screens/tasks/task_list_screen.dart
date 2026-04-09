import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/task.dart';
import '../../providers/task_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common/farm_ui_components.dart';
import '../../widgets/custom_app_bar.dart';
import 'task_form_screen.dart';
import 'task_detail_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  String _searchQuery = '';
  TaskPriority? _selectedPriority;
  TaskStatus? _selectedStatus;
  String? _selectedCategory;
  DateTime? _selectedDate;
  bool _showCompleted = false;

  final List<String> _categories = [
    'Medical',
    'Breeding',
    'Feeding',
    'Cleaning',
    'Maintenance',
    'General',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      taskProvider.loadTasks(authProvider.currentUser!.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: CustomAppBar(
        title: 'Farm Tasks',
        actions: [
          IconButton(
            onPressed: _showFilterDialog,
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filter Tasks',
          ),
          IconButton(
            onPressed: () => _navigateToTaskForm(),
            icon: const Icon(Icons.add),
            tooltip: 'Add New Task',
          ),
        ],
      ),
      body: Consumer<TaskProvider>(
        builder: (context, taskProvider, child) {
          if (taskProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (taskProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppTheme.errorColor,
                  ),
                  const SizedBox(height: AppTheme.spacing16),
                  Text(
                    'Error loading tasks',
                    style: AppTheme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppTheme.spacing8),
                  Text(
                    taskProvider.error!,
                    style: AppTheme.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppTheme.spacing16),
                  ElevatedButton.icon(
                    onPressed: () {
                      final authProvider = Provider.of<AuthProvider>(
                        context,
                        listen: false,
                      );
                      taskProvider.loadTasks(authProvider.currentUser!.id);
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            );
          }

          final filteredTasks = _filterTasks(taskProvider.tasks);

          if (filteredTasks.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.task_alt,
              title: 'No tasks found',
              message: 'Add a new task to get started',
              actionLabel: 'Add Task',
              onAction: () => _navigateToTaskForm(),
            );
          }

          return Column(
            children: [
              // Search bar
              Container(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search tasks...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                            icon: const Icon(Icons.clear),
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
              ),

              // Filter chips
              if (_hasActiveFilters())
                Container(
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      if (_selectedPriority != null)
                        _buildFilterChip(
                          'Priority: ${_selectedPriority!.name}',
                          () => setState(() => _selectedPriority = null),
                        ),
                      if (_selectedStatus != null)
                        _buildFilterChip(
                          'Status: ${_selectedStatus!.name}',
                          () => setState(() => _selectedStatus = null),
                        ),
                      if (_selectedCategory != null)
                        _buildFilterChip(
                          'Category: $_selectedCategory',
                          () => setState(() => _selectedCategory = null),
                        ),
                      if (_selectedDate != null)
                        _buildFilterChip(
                          'Date: ${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                          () => setState(() => _selectedDate = null),
                        ),
                      if (_showCompleted)
                        _buildFilterChip(
                          'Show Completed',
                          () => setState(() => _showCompleted = false),
                        ),
                      _buildFilterChip(
                        'Clear All',
                        _clearAllFilters,
                        isAction: true,
                      ),
                    ],
                  ),
                ),

              // Task list
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    final authProvider = Provider.of<AuthProvider>(
                      context,
                      listen: false,
                    );
                    await taskProvider.loadTasks(authProvider.currentUser!.id);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredTasks.length,
                    itemBuilder: (context, index) {
                      final task = filteredTasks[index];
                      return _TaskListItem(
                        task: task,
                        onTap: () => _navigateToTaskDetail(task),
                        onToggleComplete: () => _toggleTaskComplete(task),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToTaskForm(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    VoidCallback onDeleted, {
    bool isAction = false,
  }) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        onSelected: (selected) {}, // Required parameter
        onDeleted: onDeleted,
        deleteIcon: Icon(isAction ? Icons.clear_all : Icons.close, size: 18),
        backgroundColor: isAction ? theme.colorScheme.errorContainer : null,
        labelStyle: isAction
            ? TextStyle(color: theme.colorScheme.onErrorContainer)
            : null,
      ),
    );
  }

  bool _hasActiveFilters() {
    return _selectedPriority != null ||
        _selectedStatus != null ||
        _selectedCategory != null ||
        _selectedDate != null ||
        _showCompleted;
  }

  void _clearAllFilters() {
    setState(() {
      _selectedPriority = null;
      _selectedStatus = null;
      _selectedCategory = null;
      _selectedDate = null;
      _showCompleted = false;
    });
  }

  List<Task> _filterTasks(List<Task> tasks) {
    return tasks.where((task) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        if (!task.title.toLowerCase().contains(query) &&
            !task.description.toLowerCase().contains(query) &&
            !task.category.toLowerCase().contains(query)) {
          return false;
        }
      }

      // Priority filter
      if (_selectedPriority != null && task.priority != _selectedPriority) {
        return false;
      }

      // Status filter
      if (_selectedStatus != null && task.status != _selectedStatus) {
        return false;
      }

      // Category filter
      if (_selectedCategory != null && task.category != _selectedCategory) {
        return false;
      }

      // Date filter
      if (_selectedDate != null) {
        final taskDate = DateTime(
          task.dueDate.year,
          task.dueDate.month,
          task.dueDate.day,
        );
        final filterDate = DateTime(
          _selectedDate!.year,
          _selectedDate!.month,
          _selectedDate!.day,
        );
        if (taskDate != filterDate) {
          return false;
        }
      }

      // Show completed filter
      if (!_showCompleted && task.status == TaskStatus.completed) {
        return false;
      }

      return true;
    }).toList()..sort((a, b) {
      // Sort by due date, then by priority
      final dateComparison = a.dueDate.compareTo(b.dueDate);
      if (dateComparison != 0) return dateComparison;
      return b.priority.index.compareTo(a.priority.index);
    });
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Filter Tasks'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Priority filter
                  Text(
                    'Priority',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  DropdownButton<TaskPriority?>(
                    value: _selectedPriority,
                    isExpanded: true,
                    hint: const Text('All Priorities'),
                    items: [
                      const DropdownMenuItem<TaskPriority?>(
                        value: null,
                        child: Text('All Priorities'),
                      ),
                      ...TaskPriority.values.map(
                        (priority) => DropdownMenuItem(
                          value: priority,
                          child: Text(priority.name),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setDialogState(() {
                        _selectedPriority = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Status filter
                  Text(
                    'Status',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  DropdownButton<TaskStatus?>(
                    value: _selectedStatus,
                    isExpanded: true,
                    hint: const Text('All Statuses'),
                    items: [
                      const DropdownMenuItem<TaskStatus?>(
                        value: null,
                        child: Text('All Statuses'),
                      ),
                      ...TaskStatus.values.map(
                        (status) => DropdownMenuItem(
                          value: status,
                          child: Text(status.name),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setDialogState(() {
                        _selectedStatus = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Category filter
                  Text(
                    'Category',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  DropdownButton<String?>(
                    value: _selectedCategory,
                    isExpanded: true,
                    hint: const Text('All Categories'),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('All Categories'),
                      ),
                      ..._categories.map(
                        (category) => DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setDialogState(() {
                        _selectedCategory = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Date filter
                  Text(
                    'Due Date',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _selectedDate != null
                              ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                              : 'All Dates',
                        ),
                      ),
                      IconButton(
                        onPressed: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: _selectedDate ?? DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (date != null) {
                            setDialogState(() {
                              _selectedDate = date;
                            });
                          }
                        },
                        icon: const Icon(Icons.calendar_today),
                      ),
                      if (_selectedDate != null)
                        IconButton(
                          onPressed: () {
                            setDialogState(() {
                              _selectedDate = null;
                            });
                          },
                          icon: const Icon(Icons.clear),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Show completed checkbox
                  CheckboxListTile(
                    title: const Text('Show Completed Tasks'),
                    value: _showCompleted,
                    onChanged: (value) {
                      setDialogState(() {
                        _showCompleted = value ?? false;
                      });
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  setDialogState(() {
                    _selectedPriority = null;
                    _selectedStatus = null;
                    _selectedCategory = null;
                    _selectedDate = null;
                    _showCompleted = false;
                  });
                },
                child: const Text('Clear All'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {}); // Trigger rebuild with new filters
                  Navigator.of(context).pop();
                },
                child: const Text('Apply'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _navigateToTaskForm([Task? task]) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => TaskFormScreen(task: task)));
  }

  void _navigateToTaskDetail(Task task) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => TaskDetailScreen(task: task)),
    );
  }

  void _toggleTaskComplete(Task task) {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);

    final newStatus = task.status == TaskStatus.completed
        ? TaskStatus.pending
        : TaskStatus.completed;

    final updatedTask = task.copyWith(
      status: newStatus,
      completedAt: newStatus == TaskStatus.completed ? DateTime.now() : null,
    );

    taskProvider.updateTask(task.id, updatedTask);
  }
}

class _TaskListItem extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback onToggleComplete;

  const _TaskListItem({
    required this.task,
    required this.onTap,
    required this.onToggleComplete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOverdue =
        task.dueDate.isBefore(DateTime.now()) &&
        task.status != TaskStatus.completed;
    final isDueToday = DateTime.now().difference(task.dueDate).inDays == 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: task.status == TaskStatus.completed ? 1 : 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Checkbox
                  Checkbox(
                    value: task.status == TaskStatus.completed,
                    onChanged: (_) => onToggleComplete(),
                  ),
                  const SizedBox(width: 12),

                  // Task content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                task.title,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  decoration:
                                      task.status == TaskStatus.completed
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: task.status == TaskStatus.completed
                                      ? theme.colorScheme.outline
                                      : null,
                                ),
                              ),
                            ),
                            _PriorityChip(priority: task.priority),
                          ],
                        ),
                        const SizedBox(height: 4),

                        Text(
                          task.description,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: task.status == TaskStatus.completed
                                ? theme.colorScheme.outline
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),

                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 16,
                              color: isOverdue
                                  ? theme.colorScheme.error
                                  : isDueToday
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.outline,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${task.dueDate.day}/${task.dueDate.month}/${task.dueDate.year}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: isOverdue
                                    ? theme.colorScheme.error
                                    : isDueToday
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.outline,
                                fontWeight: (isOverdue || isDueToday)
                                    ? FontWeight.bold
                                    : null,
                              ),
                            ),
                            if (task.taskTime != null) ...[
                              const SizedBox(width: 8),
                              Icon(
                                Icons.access_time,
                                size: 16,
                                color: theme.colorScheme.outline,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  task.taskTime!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.outline,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (task.reminderMinutesBefore > 0) ...[
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    '(${task.reminderMinutesBefore}m before)',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.outline,
                                      fontSize: 11,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ],
                            const SizedBox(width: 16),

                            Icon(
                              Icons.category,
                              size: 16,
                              color: theme.colorScheme.outline,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              task.category,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.outline,
                              ),
                            ),
                          ],
                        ),

                        if (isOverdue)
                          Container(
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.errorContainer,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Overdue',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onErrorContainer,
                                fontWeight: FontWeight.bold,
                              ),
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        priority.name.toUpperCase(),
        style: theme.textTheme.bodySmall?.copyWith(
          color: textColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
