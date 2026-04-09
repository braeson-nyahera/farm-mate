import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/notification_provider.dart';
import '../utils/app_theme.dart';

/// A badge widget that displays the count of unread notifications.
/// Shows a red badge with white text when there are unread notifications.
/// Displays a number if unread count < 100, otherwise shows "99+"
class NotificationBadge extends StatelessWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final EdgeInsetsGeometry padding;

  const NotificationBadge({
    super.key,
    required this.child,
    this.onPressed,
    this.padding = const EdgeInsets.all(8),
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<NotificationProvider>(
      builder: (context, notificationProvider, _) {
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: padding,
              child: GestureDetector(onTap: onPressed, child: child),
            ),
            if (notificationProvider.hasUnreadNotifications)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.errorColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Text(
                    notificationProvider.unreadCount > 99
                        ? '99+'
                        : '${notificationProvider.unreadCount}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// A simple notification bell icon with badge
class NotificationBellIcon extends StatelessWidget {
  final VoidCallback onPressed;
  final double size;
  final Color? color;

  const NotificationBellIcon({
    super.key,
    required this.onPressed,
    this.size = 24,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return NotificationBadge(
      onPressed: onPressed,
      child: Icon(
        Icons.notifications,
        size: size,
        color: color ?? Colors.white,
      ),
    );
  }
}
