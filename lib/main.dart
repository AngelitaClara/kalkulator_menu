import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'providers/active_user_provider.dart';
import 'services/supabase/supabase_initializer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  final initialized = await SupabaseInitializer.initialize();

  if (!initialized) {
    print('WARNING: Running without Supabase. Please configure credentials.');
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => ActiveUserProvider(),
      child: const CafeCalculatorApp(),
    ),
  );
}
