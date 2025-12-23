import 'package:flutter/foundation.dart';

/// A small notification model used by the service.
class NotificationItem {
  final String message;
  bool read;

  NotificationItem({required this.message, this.read = false});
}

/// Simple notification manager.
/// Keeps a list of `NotificationItem` and exposes an unread count.
class NotifyService extends ChangeNotifier {
  final List<NotificationItem> _items = [
    NotificationItem(message: 'New booking: Wedding for 200 pax', read: false),
    NotificationItem(message: 'Invoice #001 is overdue', read: false),
    NotificationItem(message: 'Reminder: Kitchen prep at 8:00 AM', read: true),
  ];

  List<NotificationItem> get items => List.unmodifiable(_items);

  /// Number of unread notifications.
  int get unreadCount => _items.where((n) => !n.read).length;

  /// Add a notification to the top of the list.
  void add(String message) {
    _items.insert(0, NotificationItem(message: message));
    notifyListeners();
  }

  /// Mark a single notification as read.
  void markRead(int index) {
    if (index >= 0 && index < _items.length) {
      _items[index].read = true;
      notifyListeners();
    }
  }

  /// Mark all as read.
  void markAllRead() {
    for (final n in _items) {
      n.read = true;
    }
    notifyListeners();
  }

  /// Remove a notification.
  void removeAt(int index) {
    if (index >= 0 && index < _items.length) {
      _items.removeAt(index);
      notifyListeners();
    }
  }
}
