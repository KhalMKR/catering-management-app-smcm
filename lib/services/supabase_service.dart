import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  // Use a static getter for easy access throughout the app
  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> init() async {
    await Supabase.initialize(
      url: 'https://rkfnpwuxlftsghkysxhd.supabase.co',
      anonKey: 'sb_publishable_XAWuR2JWZ585B57hPU_d8g_cKFbPdFf',
    );
  }
}
