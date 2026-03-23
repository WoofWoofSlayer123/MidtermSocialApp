import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_provider.dart';
import '../theme/app_theme.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  String _timeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  IconData _iconFor(String type) {
    switch (type) {
      case 'save':
        return Icons.bookmark_rounded;
      case 'follow':
        return Icons.person_add_rounded;
      case 'comment':
        return Icons.chat_bubble_rounded;
      default:
        return Icons.favorite_rounded;
    }
  }

  Color _colorFor(String type) {
    switch (type) {
      case 'save':
        return AppTheme.primary;
      case 'follow':
        return Colors.blue;
      case 'comment':
        return Colors.orange;
      default:
        return Colors.pink;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(builder: (_, provider, __) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          title: const Text('Notifications'),
          actions: [
            if (provider.unreadNotifications > 0)
              TextButton(
                onPressed: provider.markAllNotificationsRead,
                child: const Text(
                  'Mark all read',
                  style: TextStyle(color: AppTheme.primary),
                ),
              ),
          ],
        ),
        body: provider.notifications.isEmpty
            ? const Center(
                child: Text(
                  'No notifications yet',
                  style: TextStyle(color: AppTheme.textLight),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: provider.notifications.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final notif = provider.notifications[i];
                  return Container(
                    decoration: BoxDecoration(
                      color: notif.isRead
                          ? Colors.white
                          : AppTheme.primary.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: notif.isRead
                            ? AppTheme.border
                            : AppTheme.primary.withOpacity(0.2),
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: _colorFor(notif.type).withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _iconFor(notif.type),
                          color: _colorFor(notif.type),
                          size: 22,
                        ),
                      ),
                      title: Text(
                        notif.message,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: notif.isRead
                              ? FontWeight.w500
                              : FontWeight.w700,
                          color: AppTheme.textDark,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          _timeAgo(notif.time),
                          style: const TextStyle(
                              color: AppTheme.textLight, fontSize: 12),
                        ),
                      ),
                      trailing: notif.isRead
                          ? null
                          : Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppTheme.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                    ),
                  );
                },
              ),
      );
    });
  }
}
