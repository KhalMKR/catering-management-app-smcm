import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:logger/logger.dart';
import 'database_service.dart';

@pragma('vm:entry-point')
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  final logger = Logger(
    printer: PrettyPrinter(methodCount: 0, colors: true, printEmojis: true),
  );

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  /// Initialize local notifications
  Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        logger.i('Notification tapped: ${response.payload}');
      },
    );

    // Create Android notification channel
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'default_notification_channel',
      'Default Notifications',
      description: 'This channel is used for general notifications.',
      importance: Importance.max,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

    logger.i('Local notifications initialized');
  }

  /// Display a local notification
  Future<void> _showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'default_notification_channel',
          'Default Notifications',
          channelDescription: 'General notifications',
          importance: Importance.max,
          priority: Priority.high,
          showWhen: true,
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      0,
      title,
      body,
      notificationDetails,
      payload: payload,
    );

    logger.i('Local notification displayed: $title');
  }

  /// Initialize notifications and request permissions
  Future<void> initializeNotifications() async {
    try {
      // Initialize local notifications first
      await _initializeLocalNotifications();

      // Request notification permissions
      NotificationSettings settings = await _firebaseMessaging
          .requestPermission(
            alert: true,
            announcement: false,
            badge: true,
            carPlay: false,
            criticalAlert: false,
            provisional: false,
            sound: true,
          );

      logger.i('User granted permission: ${settings.authorizationStatus}');

      // Get FCM token
      String? token = await _firebaseMessaging.getToken();
      logger.i('FCM Token: $token');

      // Handle foreground messages (app in focus)
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        logger.i('Received foreground message: ${message.notification?.title}');
        if (message.notification != null) {
          _showLocalNotification(
            title: message.notification!.title ?? 'Notification',
            body: message.notification!.body ?? '',
            payload: message.data.toString(),
          );
        }
      });

      // Handle background messages (app in background)
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        logger.i(
          'Message opened from background: ${message.notification?.title}',
        );
        if (message.notification != null) {
          logger.i(
            'Navigating to notification: ${message.notification!.title}',
          );
        }
      });

      // Handle initial message (cold start)
      RemoteMessage? initialMessage = await _firebaseMessaging
          .getInitialMessage();
      if (initialMessage != null) {
        logger.i(
          'App launched from notification: ${initialMessage.notification?.title}',
        );
      }

      logger.i('Notifications initialized successfully');
    } catch (e) {
      logger.e('Error initializing notifications: $e');
    }
  }

  /// Get FCM token for this device
  Future<String?> getFCMToken() async {
    try {
      String? token = await _firebaseMessaging.getToken();
      return token;
    } catch (e) {
      logger.e('Error getting FCM token: $e');
      return null;
    }
  }

  /// Delete FCM token when user logs out
  Future<void> deleteFCMToken() async {
    try {
      await _firebaseMessaging.deleteToken();
      logger.i('FCM token deleted');
    } catch (e) {
      logger.e('Error deleting FCM token: $e');
    }
  }

  /// Listen to token refresh
  void listenToTokenRefresh() {
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      logger.i('FCM Token refreshed: $newToken');
      // Save the new token to your backend/database
    });
  }

  /// Check for today's bookings and send notification
  Future<void> checkAndNotifyTodayBookings() async {
    try {
      final db = DatabaseService();
      final bookings = await db.getBookings();

      // Get today's date in YYYY-MM-DD format
      final today = DateTime.now();
      final todayStr =
          '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      // Filter bookings for today
      final todayBookings = bookings
          .where((b) => b.eventDate.startsWith(todayStr))
          .toList();

      if (todayBookings.isNotEmpty) {
        logger.i('Found ${todayBookings.length} booking(s) for today');

        // Create notification message
        final count = todayBookings.length;
        final title = 'Bookings Today!';
        final body = count == 1
            ? 'You have 1 booking: ${todayBookings.first.eventName}'
            : 'You have $count bookings today';

        await _showLocalNotification(
          title: title,
          body: body,
          payload: 'bookings_today',
        );
      } else {
        logger.i('No bookings found for today');
      }
    } catch (e) {
      logger.e('Error checking today\'s bookings: $e');
    }
  }

  /// Check bookings for the current week and next week
  Future<void> checkAndNotifyWeeklyBookings() async {
    try {
      final db = DatabaseService();
      final bookings = await db.getBookings();

      final today = DateTime.now();

      // Get start of current week (Monday)
      final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
      final endOfWeek = startOfWeek.add(const Duration(days: 6)); // Sunday

      // Get start of next week (Monday)
      final startOfNextWeek = endOfWeek.add(const Duration(days: 1));
      final endOfNextWeek = startOfNextWeek.add(const Duration(days: 6));

      // Format dates as YYYY-MM-DD
      String dateToString(DateTime date) =>
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

      final startStr = dateToString(startOfWeek);
      final endStr = dateToString(endOfWeek);
      final nextStartStr = dateToString(startOfNextWeek);
      final nextEndStr = dateToString(endOfNextWeek);

      // Filter bookings for current week
      final currentWeekBookings = bookings.where((b) {
        return b.eventDate.compareTo(startStr) >= 0 &&
            b.eventDate.compareTo(endStr) <= 0;
      }).toList();

      // Filter bookings for next week
      final nextWeekBookings = bookings.where((b) {
        return b.eventDate.compareTo(nextStartStr) >= 0 &&
            b.eventDate.compareTo(nextEndStr) <= 0;
      }).toList();

      if (currentWeekBookings.isNotEmpty || nextWeekBookings.isNotEmpty) {
        logger.i(
          'Current week: ${currentWeekBookings.length} bookings, Next week: ${nextWeekBookings.length} bookings',
        );

        String title = 'Weekly Bookings Summary';
        String body;

        if (currentWeekBookings.isNotEmpty && nextWeekBookings.isNotEmpty) {
          body =
              'This week: ${currentWeekBookings.length} bookings | Next week: ${nextWeekBookings.length} bookings';
        } else if (currentWeekBookings.isNotEmpty) {
          body =
              'This week: ${currentWeekBookings.length} bookings | Next week: No bookings';
        } else {
          body =
              'This week: No bookings | Next week: ${nextWeekBookings.length} bookings';
        }

        await _showLocalNotification(
          title: title,
          body: body,
          payload: 'weekly_bookings',
        );
      } else {
        logger.i('No bookings for this week or next week');
      }
    } catch (e) {
      logger.e('Error checking weekly bookings: $e');
    }
  }

  /// Initialize background service for periodic booking checks
  Future<void> initializeBackgroundService() async {
    try {
      final service = FlutterBackgroundService();

      // For Android, configure and start the service
      if (defaultTargetPlatform == TargetPlatform.android) {
        await service.configure(
          androidConfiguration: AndroidConfiguration(
            onStart: onStart,
            isForegroundMode: false,
            autoStart: true,
          ),
          iosConfiguration: IosConfiguration(
            autoStart: true,
            onForeground: onStart,
            onBackground: onIosBackground,
          ),
        );
      }

      // Start the background service
      await service.startService();
      logger.i('Background booking check service initialized');
    } catch (e) {
      logger.e('Error initializing background service: $e');
    }
  }

  /// Start background task - checks bookings every 15 minutes
  @pragma('vm:entry-point')
  static void onStart(ServiceInstance service) async {
    // Handle when service is in foreground mode
    if (service is AndroidServiceInstance) {
      service.on('stopService').listen((event) {
        service.stopSelf();
      });
    }

    // Check bookings immediately and then every 15 minutes
    Timer.periodic(const Duration(minutes: 15), (timer) async {
      try {
        final notificationService = NotificationService();
        await notificationService.checkAndNotifyTodayBookings();
      } catch (e) {
        final logger = Logger(
          printer: PrettyPrinter(
            methodCount: 0,
            colors: true,
            printEmojis: true,
          ),
        );
        logger.e('Error in background booking check: $e');
      }
    });
  }

  /// iOS background handler
  @pragma('vm:entry-point')
  static Future<bool> onIosBackground(ServiceInstance service) async {
    try {
      final notificationService = NotificationService();
      await notificationService.checkAndNotifyTodayBookings();
      return true;
    } catch (e) {
      final logger = Logger(
        printer: PrettyPrinter(methodCount: 0, colors: true, printEmojis: true),
      );
      logger.e('Error in iOS background check: $e');
      return false;
    }
  }

  /// Stop the background service
  Future<void> stopBackgroundService() async {
    try {
      final service = FlutterBackgroundService();
      service.invoke('stopService');
      logger.i('Background booking check service stopped');
    } catch (e) {
      logger.e('Error stopping background service: $e');
    }
  }
}
