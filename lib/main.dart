import 'package:catering_management_app/services/supabase_service.dart';
import 'package:flutter/material.dart';
import 'pages/authlayout.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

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
      debugShowCheckedModeBanner: false,
      title: 'Catering App',
      // Change this from LandingPage() to AuthLayout()
      home: const AuthLayout(),
    );
  }
}
