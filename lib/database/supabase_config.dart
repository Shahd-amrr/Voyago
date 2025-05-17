import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String supabaseUrl = 'https://adnltynysytmwxjtrnzv.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFkbmx0eW55c3l0bXd4anRybnp2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDU0NTY1OTcsImV4cCI6MjA2MTAzMjU5N30.faK3T6FDuU7Bhj1TlsKRvBjpjwGaIN2Tfcg318rx3qM';

  static Future<void> initialize() async {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  }

  static SupabaseClient get client => Supabase.instance.client;
}
