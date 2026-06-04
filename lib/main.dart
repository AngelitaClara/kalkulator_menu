import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'providers/active_user_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ActiveUserProvider(),
      child: const CafeCalculatorApp(),
    ),
  );
}
