
class NotificationService {
  // This is a simple list of dummy notifications
  List<String> getNotifications() {
    return [
      "New booking: Wedding for 200 pax",
      "Invoice #001 is overdue",
      "Reminder: Kitchen prep at 8:00 AM"
    ];
  }

  // This tells the app how many unread notifications there are
  int get unreadCount => 3;
}