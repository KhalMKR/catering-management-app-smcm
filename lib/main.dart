import 'package:catering_management_app/services/supabase_service.dart';
import 'package:flutter/material.dart';
import 'pages/landing_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'services/supabase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await SupabaseService.init();

  runApp(const AleendzApp());
}

class AleendzApp extends StatelessWidget {
  const AleendzApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aleendz Grab Foodie',
      debugShowCheckedModeBanner: false,
      // This section sets the global colors for the whole app
      theme: ThemeData(
        primaryColor: const Color(0xFFFFD700), // Gold
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          iconTheme: IconThemeData(color: Color(0xFFFFD700)),
        ),
        // This ensures all buttons follow the gold theme
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFFD700),
            foregroundColor: Colors.black,
          ),
        ),
      ),
      // Changed to start with LandingPage for the new flow
      home: LandingPage(),
    );
  }
}
