import 'package:flutter/material.dart';
import '../services/database_helper.dart';
import '../models/user.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  final DatabaseHelper _db = DatabaseHelper();
  List<User> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    final users = await _db.getAllUsers();
    setState(() {
      _users = users;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Dashboard Admin',
          style: TextStyle(
            color: Color(0xFFE5C97B),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: const Color(0xFF1A120E),
      ),
      backgroundColor: const Color(0xFF120D0B),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFE5C97B)),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: _users.length,
              separatorBuilder: (_, _) =>
                  const Divider(color: Color(0xFF3A3330)),
              itemBuilder: (context, index) {
                final user = _users[index];
                return ListTile(
                  title: Text(
                    user.businessName,
                    style: const TextStyle(color: Color(0xFFE5C97B)),
                  ),
                  subtitle: Text(
                    user.email,
                    style: const TextStyle(color: Color(0xFFA79B8D)),
                  ),
                  trailing: Text(
                    user.role,
                    style: const TextStyle(color: Color(0xFFA79B8D)),
                  ),
                );
              },
            ),
    );
  }
}
