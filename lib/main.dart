import 'package:catering_management_app/services/supabase_service.dart';
import 'package:catering_management_app/services/notification_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'pages/authlayout.dart';
import 'package:logger/logger.dart';
import 'services/theme_service.dart';

// Top-level background message handler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Handling background message: ${message.notification?.title}');
  print('Body: ${message.notification?.body}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await SupabaseService.init();

  // Register background message handler BEFORE initializing notifications
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Initialize push notifications
  final notificationService = NotificationService();
  await notificationService.initializeNotifications();
  notificationService.listenToTokenRefresh();

  // Check for today's bookings on app start
  await notificationService.checkAndNotifyTodayBookings();

  // Initialize daily background check for bookings
  await notificationService.initializeDailyBookingCheck();

  // Initialize weekly booking check (runs on Mondays)
  await notificationService.initializeWeeklyBookingCheck();

  final logger = Logger(
    printer: PrettyPrinter(methodCount: 0, colors: true, printEmojis: true),
  );

  logger.i("Firebase, Supabase, and Notifications initialized successfully.");
  runApp(const CateringApp());
}

class CateringApp extends StatelessWidget {
  const CateringApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Wrap MaterialApp with ValueListenableBuilder
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeService.themeMode,
      builder: (context, currentMode, child) {
        return MaterialApp(
          title: 'Aleendz Catering',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: currentMode,
          home: const AuthLayout(),
        );
      },
    );
  }
}
