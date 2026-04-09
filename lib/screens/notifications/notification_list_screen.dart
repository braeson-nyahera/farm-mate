import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/notification.dart';
import '../../providers/notification_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common/farm_ui_components.dart';

class NotificationListScreen extends StatefulWidget {
  const NotificationListScreen({super.key});

  @override
  State<NotificationListScreen> createState() => _NotificationListScreenState();
}

class _NotificationListScreenState extends State<NotificationListScreen> {
  NotificationType? _selectedType;
  bool _showUnreadOnly = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notificationProvider = Provider.of<NotificationProvider>(
        context,
        listen: false,
      );
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      notificationProvider.loadNotifications(authProvider.currentUser!.userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: CustomAppBar(
        title: 'Notifications',
        actions: [
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'mark_all_read',
                child: Row(
                  children: [
                    const Icon(Icons.mark_email_read),
                    const SizedBox(width: 8),
                    Text('Mark All as Read'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'clear_all',
                child: Row(
                  children: [
                    const Icon(Icons.clear_all, color: Colors.red),
                    const SizedBox(width: 8),
                    Text('Clear All'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, notificationProvider, child) {
          if (notificationProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (notificationProvider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppTheme.errorColor,
                  ),
                  const SizedBox(height: AppTheme.spacing16),
                  Text(
                    'Error loading notifications',
                    style: AppTheme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppTheme.spacing8),
                  Text(
                    notificationProvider.errorMessage!,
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
                      notificationProvider.loadNotifications(
                        authProvider.currentUser!.userId,
                      );
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spacing24,
                        vertical: AppTheme.spacing12,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          final filteredNotifications = _filterNotifications(
            notificationProvider.notifications,
          );

          if (filteredNotifications.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.notifications_none,
              title: 'No notifications',
              message: _showUnreadOnly
                  ? 'All notifications have been read'
                  : 'No notifications to show',
            );
          }

          return Column(
            children: [
              // Filter Section
              Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Filter chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          FilterChip(
                            label: const Text('Unread Only'),
                            selected: _showUnreadOnly,
                            onSelected: (selected) {
                              setState(() {
                                _showUnreadOnly = selected;
                              });
                            },
                          ),
                          const SizedBox(width: 8),
                          ...NotificationType.values.map(
                            (type) => Container(
                              margin: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(_getTypeDisplayName(type)),
                                selected: _selectedType == type,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedType = selected ? type : null;
                                  });
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Statistics
                    if (notificationProvider.notifications.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(top: AppTheme.spacing8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${filteredNotifications.length} notifications',
                              style: AppTheme.textTheme.bodySmall?.copyWith(
                                color: AppTheme.textSecondaryColor,
                              ),
                            ),
                            Text(
                              '${notificationProvider.notifications.where((n) => !n.isRead).length} unread',
                              style: AppTheme.textTheme.bodySmall?.copyWith(
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              // Notifications list
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    final authProvider = Provider.of<AuthProvider>(
                      context,
                      listen: false,
                    );
                    await notificationProvider.loadNotifications(
                      authProvider.currentUser!.userId,
                    );
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredNotifications.length,
                    itemBuilder: (context, index) {
                      final notification = filteredNotifications[index];
                      return _NotificationListItem(
                        notification: notification,
                        onTap: () => _handleNotificationTap(notification),
                        onMarkAsRead: () => _markAsRead(notification),
                        onDelete: () => _deleteNotification(notification),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _getTypeDisplayName(NotificationType type) {
    switch (type) {
      case NotificationType.task:
        return 'Tasks';
      case NotificationType.medical:
        return 'Medical';
      case NotificationType.breeding:
        return 'Breeding';
      case NotificationType.system:
        return 'System';
    }
  }

  List<AppNotification> _filterNotifications(
    List<AppNotification> notifications,
  ) {
    return notifications.where((notification) {
      // Type filter
      if (_selectedType != null && notification.type != _selectedType) {
        return false;
      }

      // Unread filter
      if (_showUnreadOnly && notification.isRead) {
        return false;
      }

      return true;
    }).toList()..sort(
      (a, b) => b.createdAt.compareTo(a.createdAt),
    ); // Sort by newest first
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'mark_all_read':
        _markAllAsRead();
        break;
      case 'clear_all':
        _showClearAllDialog();
        break;
    }
  }

  void _markAllAsRead() {
    final notificationProvider = Provider.of<NotificationProvider>(
      context,
      listen: false,
    );
    final unreadNotifications = notificationProvider.notifications
        .where((n) => !n.isRead)
        .toList();

    for (final notification in unreadNotifications) {
      notificationProvider.markAsRead(notification.id);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Marked ${unreadNotifications.length} notifications as read',
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  void _showClearAllDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Notifications'),
        content: const Text(
          'Are you sure you want to delete all notifications? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _clearAllNotifications();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
  }

  void _clearAllNotifications() {
    final notificationProvider = Provider.of<NotificationProvider>(
      context,
      listen: false,
    );
    final notifications = List<AppNotification>.from(
      notificationProvider.notifications,
    );

    for (final notification in notifications) {
      notificationProvider.deleteNotification(notification.id);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted ${notifications.length} notifications'),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  void _handleNotificationTap(AppNotification notification) {
    // Mark as read when tapped
    if (!notification.isRead) {
      _markAsRead(notification);
    }

    // Handle navigation based on notification type and data
    if (notification.data != null && notification.data!.containsKey('screen')) {
      final screen = notification.data!['screen'];
      switch (screen) {
        case 'animal_detail':
          // Navigate to animal detail if animal ID is provided
          break;
        case 'medical_detail':
          // Navigate to medical record detail if medical ID is provided
          break;
        case 'task_detail':
          // Navigate to task detail if task ID is provided
          break;
        case 'breeding_detail':
          // Navigate to breeding detail if breeding ID is provided
          break;
      }
    }

    // Show notification details
    _showNotificationDetails(notification);
  }

  void _showNotificationDetails(AppNotification notification) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            _getTypeIcon(notification.notificationType),
            const SizedBox(width: 8),
            Expanded(child: Text(notification.title)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notification.message),
            const SizedBox(height: 16),
            Text(
              'Received: ${_formatDateTime(notification.createdAt)}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
            Text(
              'Scheduled for: ${_formatDateTime(notification.scheduledFor)}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          if (!notification.isRead)
            ElevatedButton(
              onPressed: () {
                _markAsRead(notification);
                Navigator.of(context).pop();
              },
              child: const Text('Mark as Read'),
            ),
        ],
      ),
    );
  }

  Widget _getTypeIcon(NotificationType type) {
    switch (type) {
      case NotificationType.task:
        return Icon(Icons.task_alt, color: AppTheme.accentColor);
      case NotificationType.medical:
        return Icon(Icons.medical_services, color: AppTheme.errorColor);
      case NotificationType.breeding:
        return Icon(Icons.favorite, color: AppTheme.secondaryColor);
      case NotificationType.system:
        return Icon(Icons.info, color: AppTheme.infoColor);
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} at ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void _markAsRead(AppNotification notification) {
    final notificationProvider = Provider.of<NotificationProvider>(
      context,
      listen: false,
    );
    notificationProvider.markAsRead(notification.id);
  }

  void _deleteNotification(AppNotification notification) {
    final notificationProvider = Provider.of<NotificationProvider>(
      context,
      listen: false,
    );
    notificationProvider.deleteNotification(notification.id);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Notification deleted'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            // You could implement undo functionality here if needed
          },
        ),
      ),
    );
  }
}

class _NotificationListItem extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;
  final VoidCallback onMarkAsRead;
  final VoidCallback onDelete;

  const _NotificationListItem({
    required this.notification,
    required this.onTap,
    required this.onMarkAsRead,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUnread = !notification.isRead;
    final isOverdue = notification.scheduledFor.isBefore(DateTime.now());

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: isUnread ? 3 : 1,
      color: isUnread
          ? theme.colorScheme.primaryContainer.withOpacity(0.3)
          : theme.cardColor,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Type indicator
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _getTypeColor(notification.notificationType),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _getTypeIcon(notification.notificationType),
              ),
              const SizedBox(width: 12),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: isUnread
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                        if (isUnread)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    Text(
                      notification.message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),

                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: theme.colorScheme.outline,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatRelativeTime(notification.createdAt),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.outline,
                          ),
                        ),

                        if (isOverdue) ...[
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.errorContainer,
                              borderRadius: BorderRadius.circular(4),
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
                      ],
                    ),
                  ],
                ),
              ),

              // Actions
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'mark_read':
                      onMarkAsRead();
                      break;
                    case 'delete':
                      onDelete();
                      break;
                  }
                },
                itemBuilder: (context) => [
                  if (isUnread)
                    const PopupMenuItem(
                      value: 'mark_read',
                      child: Row(
                        children: [
                          Icon(Icons.mark_email_read),
                          SizedBox(width: 8),
                          Text('Mark as Read'),
                        ],
                      ),
                    ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Delete'),
                      ],
                    ),
                  ),
                ],
                child: Icon(Icons.more_vert, color: theme.colorScheme.outline),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getTypeColor(NotificationType type) {
    switch (type) {
      case NotificationType.task:
        return AppTheme.accentColor.withOpacity(0.1);
      case NotificationType.medical:
        return AppTheme.errorColor.withOpacity(0.1);
      case NotificationType.breeding:
        return AppTheme.secondaryColor.withOpacity(0.1);
      case NotificationType.system:
        return AppTheme.infoColor.withOpacity(0.1);
    }
  }

  Widget _getTypeIcon(NotificationType type) {
    Color iconColor;
    IconData iconData;

    switch (type) {
      case NotificationType.task:
        iconColor = AppTheme.accentColor;
        iconData = Icons.task_alt;
        break;
      case NotificationType.medical:
        iconColor = AppTheme.errorColor;
        iconData = Icons.medical_services;
        break;
      case NotificationType.breeding:
        iconColor = AppTheme.secondaryColor;
        iconData = Icons.favorite;
        break;
      case NotificationType.system:
        iconColor = AppTheme.infoColor;
        iconData = Icons.info;
        break;
    }

    return Icon(iconData, color: iconColor, size: 20);
  }

  String _formatRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 7) {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
