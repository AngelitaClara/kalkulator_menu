import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_auth_service.dart';
import 'supabase_menu_service.dart';
import 'supabase_order_service.dart';
import 'supabase_storage_service.dart';

class SupabaseServices {
  static late SupabaseAuthService authService;
  static late SupabaseMenuService menuService;
  static late SupabaseOrderService orderService;
  static late SupabaseStorageService storageService;

  static void initialize() {
    authService = SupabaseAuthService();
    menuService = SupabaseMenuService();
    orderService = SupabaseOrderService();
    storageService = SupabaseStorageService();
  }

  static bool isInitialized() {
    return Supabase.instance.client.auth.currentUser != null;
  }

  static String? getCurrentUserId() {
    return Supabase.instance.client.auth.currentUser?.id;
  }

  static Future<bool> isUserLoggedIn() async {
    final session = Supabase.instance.client.auth.currentSession;
    return session != null;
  }

  static Future<void> logout() async {
    await authService.logout();
  }
}
