import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String url = 'https://sizqldcysidhjcwgolnp.supabase.co';
  static const String anonKey = 'sb_publishable_N0gmqwREGUlVw1k5uL6Q0A_6sbAaa2Q';
  static const String bucket = 'coffee-images';

  static Future<void> init() async {
    await Supabase.initialize(url: url, anonKey: anonKey);
  }
}
