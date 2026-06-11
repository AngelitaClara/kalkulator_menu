import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user.dart';
import '../providers/active_user_provider.dart';
import '../services/supabase/supabase_services.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late TextEditingController _businessNameController;
  late TextEditingController _businessAddressController;
  bool _isSaving = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    final activeUser = context.read<ActiveUserProvider>().user;
    _businessNameController = TextEditingController(
      text: activeUser?.businessName ?? '',
    );
    _businessAddressController = TextEditingController(
      text: activeUser?.businessAddress ?? '',
    );
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _businessAddressController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_isSaving) return;

    final name = _businessNameController.text.trim();
    final address = _businessAddressController.text.trim();
    final activeUser = context.read<ActiveUserProvider>().user;

    if (activeUser == null) return;

    if (name.isEmpty || address.isEmpty) {
      setState(() {
        _message = 'Nama usaha dan alamat harus diisi';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _message = null;
    });

    final updated = await SupabaseServices.authService.updateProfile(
      id: activeUser.id ?? '',
      businessName: name,
      businessAddress: address,
    );

    if (updated) {
      final refreshedUser = User(
        id: activeUser.id,
        email: activeUser.email,
        password: activeUser.password,
        role: activeUser.role,
        businessName: name,
        businessAddress: address,
        createdAt: activeUser.createdAt,
      );
      context.read<ActiveUserProvider>().setUser(refreshedUser);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profil usaha berhasil disimpan'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    } else {
      setState(() {
        _message = 'Gagal menyimpan profil. Silakan coba lagi.';
      });
    }

    setState(() {
      _isSaving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeUser = context.watch<ActiveUserProvider>().user;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A120E),
        title: const Text(
          'Profil Usaha',
          style: TextStyle(color: Color(0xFFE5C97B)),
        ),
        iconTheme: const IconThemeData(color: Color(0xFFE5C97B)),
      ),
      backgroundColor: const Color(0xFF120D0B),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              TextFormField(
                initialValue: activeUser?.email ?? '',
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Email',
                  prefixIcon: const Icon(Icons.email, color: Color(0xFFE5C97B)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: const Color(0xFF1A120E),
                ),
                style: const TextStyle(color: Color(0xFFE5C97B)),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _businessNameController,
                decoration: InputDecoration(
                  labelText: 'Nama Usaha',
                  prefixIcon: const Icon(
                    Icons.storefront,
                    color: Color(0xFFE5C97B),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: const Color(0xFF1A120E),
                ),
                style: const TextStyle(color: Color(0xFFE5C97B)),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _businessAddressController,
                decoration: InputDecoration(
                  labelText: 'Alamat Usaha',
                  prefixIcon: const Icon(
                    Icons.location_on,
                    color: Color(0xFFE5C97B),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: const Color(0xFF1A120E),
                ),
                style: const TextStyle(color: Color(0xFFE5C97B)),
                textCapitalization: TextCapitalization.words,
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              if (_message != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red),
                  ),
                  child: Text(
                    _message!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              if (_message != null) const SizedBox(height: 16),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE5C97B),
                    foregroundColor: const Color(0xFF1A120E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSaving
                      ? const CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF1A120E),
                          ),
                        )
                      : const Text(
                          'Simpan Profil',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
