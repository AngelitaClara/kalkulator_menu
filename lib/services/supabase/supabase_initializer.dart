import 'package:supabase_flutter/supabase_flutter.dart';
import '../../config/supabase_config.dart';
import 'supabase_services.dart';

class SupabaseInitializer {
  static bool _initialized = false;

  static Future<bool> initialize() async {
    if (_initialized) return true;

    try {
      // Check if credentials are properly set
      if (SUPABASE_URL.contains('YOUR_') ||
          SUPABASE_ANON_KEY.contains('YOUR_')) {
        print('⚠️  WARNING: Supabase credentials not configured!');
        print(
          'Please update lib/config/supabase_config.dart with your Supabase URL and ANON_KEY',
        );
        print('See QUICKSTART.md for setup instructions');
        return false;
      }

      // Initialize Supabase
      await Supabase.initialize(url: SUPABASE_URL, anonKey: SUPABASE_ANON_KEY);

      // Initialize all services
      SupabaseServices.initialize();

      _initialized = true;
      print('✅ Supabase initialized successfully');
      return true;
    } catch (e) {
      print('❌ Supabase initialization failed: $e');
      return false;
    }
  }

  static bool isInitialized() => _initialized;

  static String getStatus() {
    if (!_initialized) return 'Not initialized';

    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return 'Not logged in';

    return 'Logged in as: ${user.email}';
  }
}
