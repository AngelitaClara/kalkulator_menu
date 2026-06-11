import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import '../../models/user.dart';

class SupabaseAuthService {
  late SupabaseClient _supabaseClient;
  String? _lastLoginError;

  String? get lastLoginError => _lastLoginError;

  SupabaseAuthService() {
    _supabaseClient = Supabase.instance.client;
  }

  // Get current user
  User? getCurrentUser() {
    final session = _supabaseClient.auth.currentSession;
    if (session == null) return null;

    // Fetch user data from database
    return _getUserFromSession(session);
  }

  User _getUserFromSession(Session session) {
    final user = session.user;
    final metadata = user.userMetadata;
    final role = metadata?['role']?.toString() ?? 'kasir';
    final businessName = metadata?['business_name']?.toString() ?? '';
    final businessAddress = metadata?['business_address']?.toString() ?? '';

    return User(
      id: user.id,
      email: user.email ?? '',
      password: '', // Don't store password
      role: role,
      businessName: businessName,
      businessAddress: businessAddress,
      createdAt: DateTime.tryParse(user.createdAt) ?? DateTime.now(),
    );
  }

  Future<void> _syncUserProfile({
    required String id,
    required String email,
    required String role,
    required String businessName,
    required String businessAddress,
    required DateTime createdAt,
  }) async {
    try {
      // Insert user profile into users table
      final existingUser = await _supabaseClient
          .from('users')
          .select('id')
          .eq('id', id)
          .maybeSingle();

      if (existingUser == null) {
        // User profile doesn't exist, insert it
        await _supabaseClient.from('users').insert({
          'id': id,
          'email': email,
          'role': role,
          'business_name': businessName,
          'business_address': businessAddress,
          'created_at': createdAt.toIso8601String(),
        });
      } else {
        // User profile exists, update it
        await _supabaseClient
            .from('users')
            .update({
              'email': email,
              'role': role,
              'business_name': businessName,
              'business_address': businessAddress,
            })
            .eq('id', id);
      }
    } catch (e) {
      print('Error syncing user profile: $e');
      rethrow; // Re-throw so caller can handle it
    }
  }

  // Register
  // Returns null on success, or an error message string on failure.
  Future<String?> register(
    String email,
    String password,
    String role,
    String businessName,
    String businessAddress,
  ) async {
    // basic email validation
    final trimmed = email.trim();
    final emailRegex = RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+$");
    if (!emailRegex.hasMatch(trimmed)) {
      return 'Email tidak valid';
    }

    try {
      // Sign up with Supabase Auth
      final authResponse = await _supabaseClient.auth.signUp(
        email: trimmed,
        password: password,
        data: {
          'role': role,
          'business_name': businessName,
          'business_address': businessAddress,
        },
      );

      final user = authResponse.user;
      if (user == null) {
        return 'Gagal membuat akun';
      }

      final userId = user.id;
      final createdAt = DateTime.tryParse(user.createdAt) ?? DateTime.now();

      // Sync user profile to users table
      try {
        await _syncUserProfile(
          id: userId,
          email: trimmed,
          role: role,
          businessName: businessName,
          businessAddress: businessAddress,
          createdAt: createdAt,
        );
      } catch (syncError) {
        print('Warning: Failed to sync user profile: $syncError');
        // Don't fail registration if profile sync fails - user can still login
      }

      return null; // success
    } on AuthException catch (e) {
      final msg = e.message;
      final lowerMessage = msg.toLowerCase();
      if (lowerMessage.contains('rate') || lowerMessage.contains('limit')) {
        return 'Terlalu banyak permintaan register. Tunggu beberapa menit sebelum mencoba lagi.';
      }
      if (lowerMessage.contains('already registered')) {
        return 'Email sudah terdaftar. Coba email lain atau login.';
      }
      return msg;
    } catch (e) {
      final err = e.toString();
      final lowerError = err.toLowerCase();
      if (lowerError.contains('rate') || lowerError.contains('limit')) {
        return 'Terlalu banyak permintaan register. Tunggu beberapa menit sebelum mencoba lagi.';
      }
      if (lowerError.contains('invalid')) {
        return 'Email address tidak valid';
      }
      return 'Terjadi kesalahan: $err';
    }
  }

  // Login
  Future<User?> login(String email, String password) async {
    _lastLoginError = null;
    try {
      final authResponse = await _supabaseClient.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (authResponse.user == null || authResponse.session == null) {
        _lastLoginError =
            'Login gagal membuat session. Pastikan email sudah dikonfirmasi di Supabase Auth.';
        return null;
      }

      final authUser = authResponse.user!;
      final metadata = authUser.userMetadata;
      final role = metadata?['role']?.toString() ?? 'kasir';
      final businessName = metadata?['business_name']?.toString() ?? '';
      final businessAddress = metadata?['business_address']?.toString() ?? '';
      final createdAt = DateTime.tryParse(authUser.createdAt) ?? DateTime.now();

      await _syncUserProfile(
        id: authUser.id,
        email: authUser.email ?? email,
        role: role,
        businessName: businessName,
        businessAddress: businessAddress,
        createdAt: createdAt,
      );

      try {
        final response = await _supabaseClient
            .from('users')
            .select()
            .eq('id', authUser.id)
            .single();

        return User(
          id: authUser.id,
          email: response['email'],
          password: '',
          role: response['role'],
          businessName: response['business_name'],
          businessAddress: response['business_address'] ?? '',
          createdAt: DateTime.parse(response['created_at']),
        );
      } catch (_) {
        // If the user row isn't found in the users table, fall back to auth metadata.
        return User(
          id: authUser.id,
          email: authUser.email ?? email,
          password: '',
          role: role,
          businessName: businessName,
          businessAddress: businessAddress,
          createdAt: createdAt,
        );
      }
    } on AuthException catch (e) {
      final message = e.message.toLowerCase();
      if (message.contains('email not confirmed') ||
          message.contains('not confirmed')) {
        _lastLoginError =
            'Email belum dikonfirmasi. Cek inbox email atau matikan Confirm email di Supabase saat development.';
      } else if (message.contains('invalid login') ||
          message.contains('invalid credentials')) {
        _lastLoginError =
            'Email atau password salah, atau akun ini dibuat tanpa password.';
      } else if (message.contains('rate') || message.contains('limit')) {
        _lastLoginError =
            'Terlalu banyak percobaan login. Tunggu beberapa menit lalu coba lagi.';
      } else {
        _lastLoginError = e.message;
      }
      return null;
    } catch (e) {
      _lastLoginError = 'Gagal login: $e';
      return null;
    }
  }

  // Update user profile fields in auth metadata and users table.
  Future<bool> updateProfile({
    required String id,
    required String businessName,
    required String businessAddress,
  }) async {
    try {
      await _supabaseClient.auth.updateUser(
        UserAttributes(
          data: {
            'business_name': businessName,
            'business_address': businessAddress,
          },
        ),
      );

      await _supabaseClient
          .from('users')
          .update({
            'business_name': businessName,
            'business_address': businessAddress,
          })
          .eq('id', id);

      return true;
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _supabaseClient.auth.signOut();
    } catch (_) {
      // Ignore logout failures.
    }
  }

  // Email exists check
  Future<bool> emailExists(String email) async {
    try {
      final response = await _supabaseClient
          .from('users')
          .select()
          .eq('email', email)
          .maybeSingle();

      return response != null;
    } catch (_) {
      return false;
    }
  }

  // Get user by ID
  Future<User?> getUserById(String userId) async {
    try {
      final response = await _supabaseClient
          .from('users')
          .select()
          .eq('id', userId)
          .single();

      return User(
        id: response['id'],
        email: response['email'],
        password: '',
        role: response['role'],
        businessName: response['business_name'],
        businessAddress: response['business_address'] ?? '',
        createdAt: DateTime.parse(response['created_at']),
      );
    } catch (_) {
      return null;
    }
  }
}
