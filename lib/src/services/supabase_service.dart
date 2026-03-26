import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();

  factory SupabaseService() {
    return _instance;
  }

  SupabaseService._internal();

  static const String supabaseUrl = 'https://saalhzvbcmtdkhhusreo.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InNhYWxoenZiY210ZGtoaHVzcmVvIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ1MTY5MTYsImV4cCI6MjA5MDA5MjkxNn0.76Wa7_hzJSKpvcoMya0hZ3CX5vx45p_pLAbyx2ZQSY0';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  SupabaseClient get client => Supabase.instance.client;
}
