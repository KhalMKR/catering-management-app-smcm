import 'package:flutter/material.dart';
// This line connects your main file to the dashboard you created
import 'screens/home_dashboard.dart'; 

void main() {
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
      // This tells the app to open your HomeDashboard first
      home: HomeDashboard(),
    );
  }
}