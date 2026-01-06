import 'package:flutter/material.dart';
import '../services/notify_service.dart';
import '../theme/app_theme.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final NotifyService _notifyService = NotifyService();

  @override
  void initState() {
    super.initState();
    _notifyService.addListener(_onNotifyChanged);
  }

  @override
  void dispose() {
    _notifyService.removeListener(_onNotifyChanged);
    super.dispose();
  }

  void _onNotifyChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final subTextColor = Theme.of(context).textTheme.bodyMedium?.color;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (_notifyService.items.isNotEmpty)
            TextButton(
              onPressed: () {
                _notifyService.markAllRead();
                setState(() {});
              },
              child: const Text(
                'Mark all read',
                style: TextStyle(color: AppTheme.primaryGold),
              ),
            ),
        ],
      ),
      body: _notifyService.items.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: 64,
                    color: subTextColor?.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No notifications yet',
                    style: TextStyle(color: subTextColor),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _notifyService.items.length,
              itemBuilder: (context, index) {
                final notification = _notifyService.items[index];
                return _buildNotificationCard(
                  index: index,
                  notification: notification,
                  cardColor: cardColor,
                  textColor: textColor,
                  subTextColor: subTextColor,
                );
              },
            ),
    );
  }

  Widget _buildNotificationCard({
    required int index,
    required NotificationItem notification,
    required Color cardColor,
    required Color? textColor,
    required Color? subTextColor,
  }) {
    return Card(
      color: cardColor,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: notification.read ? Colors.grey : AppTheme.primaryGold,
          ),
        ),
        title: Text(
          notification.message,
          style: TextStyle(
            color: textColor,
            fontWeight: notification.read ? FontWeight.normal : FontWeight.bold,
          ),
        ),
        subtitle: Text(
          notification.read ? 'Read' : 'Unread',
          style: TextStyle(color: subTextColor?.withOpacity(0.7)),
        ),
        trailing: PopupMenuButton(
          itemBuilder: (BuildContext context) => [
            PopupMenuItem(
              onTap: () {
                _notifyService.markRead(index);
                setState(() {});
              },
              child: const Text('Mark as read'),
            ),
            PopupMenuItem(
              onTap: () {
                _notifyService.removeAt(index);
                setState(() {});
              },
              child: const Text('Delete'),
            ),
          ],
        ),
      ),
    );
  }
}
