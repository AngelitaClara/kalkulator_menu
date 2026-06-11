import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/menu_item.dart';
import '../services/supabase/supabase_services.dart';

class MenuManagementPage extends StatefulWidget {
  const MenuManagementPage({
    super.key,
    this.userId,
    this.taxPercent = 10,
    this.onTaxChanged,
    this.onMenuChanged,
  });

  final String? userId;
  final int taxPercent;
  final ValueChanged<int>? onTaxChanged;
  final Future<void> Function()? onMenuChanged;

  @override
  State<MenuManagementPage> createState() => MenuManagementPageState();
}

class MenuManagementPageState extends State<MenuManagementPage> {
  List<MenuItem> _menuItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMenuItems();
  }

  Future<void> _loadMenuItems() async {
    setState(() => _isLoading = true);
    try {
      List<MenuItem> items = [];

      // Load from Supabase if userId is available
      if (widget.userId != null && widget.userId!.isNotEmpty) {
        print('Loading menu items for userId: ${widget.userId}');
        items = await SupabaseServices.menuService.getAllMenuItems(
          userId: widget.userId,
        );
        print('Loaded ${items.length} menu items');
      }

      setState(() {
        _menuItems = items;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading menu items: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading menu: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> refreshMenuItems() => _loadMenuItems();

  Future<void> _showMenuForm({MenuItem? existingItem}) async {
    await showDialog(
      context: context,
      builder: (context) => MenuFormDialog(
        existingItem: existingItem,
        userId: widget.userId,
        onSave: (item) async {
          try {
            if (existingItem != null) {
              // Update ke Supabase
              final updated = await SupabaseServices.menuService.updateMenu(
                item,
              );
              if (!updated) {
                throw Exception('Gagal mengubah menu di Supabase');
              }

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Menu berhasil diubah'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            } else {
              final newItem = widget.userId == null
                  ? item
                  : item.copyWith(
                      id: 'u${widget.userId}_${item.id}',
                      userId: widget.userId,
                    );

              // Insert ke Supabase
              final inserted = await SupabaseServices.menuService.insertMenu(
                newItem,
              );
              if (!inserted) {
                throw Exception('Gagal menyimpan menu ke Supabase');
              }

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Menu berhasil ditambah'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            }
            await _loadMenuItems();
            await widget.onMenuChanged?.call();
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error: $e'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        },
      ),
    );
    await _loadMenuItems();
  }

  void _deleteMenuItem(MenuItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2E241A),
        title: const Text(
          'Hapus Menu?',
          style: TextStyle(color: Color(0xFFE5C97B)),
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus "${item.name}"?',
          style: const TextStyle(color: Color(0xFFA79B8D)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Batal',
              style: TextStyle(color: Color(0xFFE5C97B)),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                // Hapus dari Supabase
                final deleted = await SupabaseServices.menuService.deleteMenu(
                  item.id,
                );
                if (!deleted) {
                  throw Exception('Gagal menghapus menu dari Supabase');
                }

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Menu berhasil dihapus'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
                await _loadMenuItems();
                await widget.onMenuChanged?.call();
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _showTaxDialog() async {
    final controller = TextEditingController(
      text: widget.taxPercent.toString(),
    );

    final result = await showDialog<int?>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2E241A),
        title: const Text(
          'Atur Persentase Pajak',
          style: TextStyle(color: Color(0xFFE5C97B)),
        ),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Color(0xFFE5C97B)),
          decoration: const InputDecoration(
            hintText: 'Contoh: 0 atau 10',
            hintStyle: TextStyle(color: Color(0xFFA79B8D)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Batal',
              style: TextStyle(color: Color(0xFFE5C97B)),
            ),
          ),
          TextButton(
            onPressed: () {
              final value = int.tryParse(controller.text.trim());
              if (value == null || value < 0) return;
              Navigator.pop(context, value);
            },
            child: const Text(
              'Simpan',
              style: TextStyle(color: Color(0xFFE5C97B)),
            ),
          ),
        ],
      ),
    );

    if (result != null) {
      widget.onTaxChanged?.call(result);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Pajak diset ke $result%'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF120D0B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A120E),
        title: const Text(
          'Kelola Menu',
          style: TextStyle(
            color: Color(0xFFE5C97B),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Color(0xFFE5C97B)),
            onPressed: () => _showMenuForm(),
            tooltip: 'Tambah Menu',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFE5C97B)),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A120E),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.08)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Persentase Pajak',
                              style: TextStyle(
                                color: Color(0xFFE5C97B),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${widget.taxPercent}%',
                              style: const TextStyle(
                                color: Color(0xFFA79B8D),
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        FilledButton(
                          onPressed: _showTaxDialog,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFE5C97B),
                            foregroundColor: const Color(0xFF1A120E),
                          ),
                          child: const Text('Edit Pajak'),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: _menuItems.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.menu_book,
                                size: 64,
                                color: Color(0xFF4A3A2E),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Belum ada menu',
                                style: TextStyle(
                                  color: Color(0xFFA79B8D),
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton(
                                onPressed: () => _showMenuForm(),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFE5C97B),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                ),
                                child: const Text(
                                  'Tambah Menu Baru',
                                  style: TextStyle(color: Color(0xFF120D0B)),
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: _menuItems.length,
                          itemBuilder: (context, index) {
                            final item = _menuItems[index];
                            return Container(
                              key: ValueKey(item.id),
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2E241A),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(12),
                                leading: SizedBox(
                                  width: 50,
                                  height: 50,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child:
                                        item.imagePath != null &&
                                            item.imagePath!.isNotEmpty
                                        ? item.imagePath!.startsWith('assets/')
                                              ? Image.asset(
                                                  item.imagePath!,
                                                  fit: BoxFit.contain,
                                                  errorBuilder:
                                                      (
                                                        context,
                                                        error,
                                                        stackTrace,
                                                      ) => Container(
                                                        color: const Color(
                                                          0xFF1A120E,
                                                        ),
                                                        child: Center(
                                                          child: Icon(
                                                            item.iconData,
                                                            color: const Color(
                                                              0xFFE5C97B,
                                                            ),
                                                            size: 28,
                                                          ),
                                                        ),
                                                      ),
                                                )
                                              : item.imagePath!.startsWith(
                                                  RegExp(r'https?://'),
                                                )
                                              ? Image.network(
                                                  item.imagePath!,
                                                  fit: BoxFit.contain,
                                                  loadingBuilder:
                                                      (
                                                        context,
                                                        child,
                                                        progress,
                                                      ) {
                                                        if (progress == null)
                                                          return child;
                                                        return const Center(
                                                          child:
                                                              CircularProgressIndicator(
                                                                strokeWidth: 2,
                                                              ),
                                                        );
                                                      },
                                                  errorBuilder:
                                                      (
                                                        context,
                                                        error,
                                                        stackTrace,
                                                      ) => Container(
                                                        color: const Color(
                                                          0xFF1A120E,
                                                        ),
                                                        child: Center(
                                                          child: Icon(
                                                            item.iconData,
                                                            color: const Color(
                                                              0xFFE5C97B,
                                                            ),
                                                            size: 28,
                                                          ),
                                                        ),
                                                      ),
                                                )
                                              : kIsWeb
                                              ? Container(
                                                  color: const Color(
                                                    0xFF1A120E,
                                                  ),
                                                  child: Center(
                                                    child: Icon(
                                                      item.iconData,
                                                      color: const Color(
                                                        0xFFE5C97B,
                                                      ),
                                                      size: 28,
                                                    ),
                                                  ),
                                                )
                                              : Image.file(
                                                  File(item.imagePath!),
                                                  fit: BoxFit.contain,
                                                  errorBuilder:
                                                      (
                                                        context,
                                                        error,
                                                        stackTrace,
                                                      ) => Container(
                                                        color: const Color(
                                                          0xFF1A120E,
                                                        ),
                                                        child: Center(
                                                          child: Icon(
                                                            item.iconData,
                                                            color: const Color(
                                                              0xFFE5C97B,
                                                            ),
                                                            size: 28,
                                                          ),
                                                        ),
                                                      ),
                                                )
                                        : Container(
                                            color: const Color(0xFF1A120E),
                                            child: Center(
                                              child: Icon(
                                                item.iconData,
                                                color: const Color(0xFFE5C97B),
                                                size: 28,
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                                title: Text(
                                  item.name,
                                  style: const TextStyle(
                                    color: Color(0xFFE5C97B),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Text(
                                  'Rp ${item.price} • ${item.category ?? 'Tanpa kategori'}',
                                  style: const TextStyle(
                                    color: Color(0xFFA79B8D),
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.edit,
                                        color: Color(0xFFE5C97B),
                                      ),
                                      onPressed: () async {
                                        await _showMenuForm(existingItem: item);
                                      },
                                      tooltip: 'Edit',
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () => _deleteMenuItem(item),
                                      tooltip: 'Hapus',
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

class MenuFormDialog extends StatefulWidget {
  final MenuItem? existingItem;
  final Future<void> Function(MenuItem) onSave;
  final String? userId;

  const MenuFormDialog({
    super.key,
    this.existingItem,
    required this.onSave,
    this.userId,
  });

  @override
  State<MenuFormDialog> createState() => _MenuFormDialogState();
}

class _MenuFormDialogState extends State<MenuFormDialog> {
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _imagePathController;
  late TextEditingController _categoryController;
  final ImagePicker _imagePicker = ImagePicker();
  XFile? _pickedImage;
  List<String> _categories = [];
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existingItem?.name ?? '',
    );
    _priceController = TextEditingController(
      text: widget.existingItem?.price.toString() ?? '',
    );
    _imagePathController =
        TextEditingController(text: widget.existingItem?.imagePath ?? '')
          ..addListener(() {
            setState(() {});
          });
    _categoryController = TextEditingController(
      text: widget.existingItem?.category ?? '',
    );
    _selectedCategory = widget.existingItem?.category;
    _loadCategories();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _imagePathController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final cats = await SupabaseServices.menuService.getAllCategories(
        userId: widget.userId,
      );
      final uniqueCategories = Set<String>.from(cats);
      if (widget.existingItem?.category != null) {
        uniqueCategories.add(widget.existingItem!.category!);
      }
      final sortedCategories = uniqueCategories.toList()..sort();
      setState(() {
        _categories = sortedCategories;
      });
    } catch (e) {
      // ignore
    }
  }

  Future<void> _pickMenuImage() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 80,
      );
      if (pickedFile != null) {
        setState(() {
          _pickedImage = pickedFile;
          _imagePathController.text = pickedFile.path;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memilih gambar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildImagePreview() {
    if (_pickedImage != null) {
      if (kIsWeb) {
        return FutureBuilder(
          future: _pickedImage!.readAsBytes(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            return Image.memory(
              snapshot.data!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  _brokenImagePreview(),
            );
          },
        );
      }

      return Image.file(
        File(_pickedImage!.path),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _brokenImagePreview(),
      );
    }

    final imagePath = _imagePathController.text;
    if (imagePath.isNotEmpty) {
      if (imagePath.startsWith('assets/')) {
        return Image.asset(
          imagePath,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: const Color(0xFF1A120E),
              child: const Center(
                child: Icon(
                  Icons.broken_image,
                  color: Color(0xFFE5C97B),
                  size: 40,
                ),
              ),
            );
          },
        );
      }
      if (imagePath.startsWith(RegExp(r'https?://'))) {
        return Image.network(
          imagePath,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return const Center(child: CircularProgressIndicator());
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: const Color(0xFF1A120E),
              child: const Center(
                child: Icon(
                  Icons.broken_image,
                  color: Color(0xFFE5C97B),
                  size: 40,
                ),
              ),
            );
          },
        );
      }
      if (kIsWeb) {
        return _brokenImagePreview();
      }

      return Image.file(
        File(imagePath),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _brokenImagePreview(),
      );
    }

    return Container(
      color: const Color(0xFF1A120E),
      child: const Center(
        child: Icon(Icons.image, color: Color(0xFFA79B8D), size: 40),
      ),
    );
  }

  Widget _brokenImagePreview() {
    return Container(
      color: const Color(0xFF1A120E),
      child: const Center(
        child: Icon(Icons.broken_image, color: Color(0xFFE5C97B), size: 40),
      ),
    );
  }

  Future<void> _showAddCategoryDialog() async {
    final controller = TextEditingController();
    final result = await showDialog<String?>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2E241A),
        title: const Text(
          'Tambah Kategori',
          style: TextStyle(color: Color(0xFFE5C97B)),
        ),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Nama kategori',
            hintStyle: TextStyle(color: Color(0xFFA79B8D)),
          ),
          style: const TextStyle(color: Color(0xFFE5C97B)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Batal',
              style: TextStyle(color: Color(0xFFE5C97B)),
            ),
          ),
          TextButton(
            onPressed: () {
              final v = controller.text.trim();
              if (v.isNotEmpty) Navigator.pop(context, v);
            },
            child: const Text(
              'Tambah',
              style: TextStyle(color: Color(0xFFE5C97B)),
            ),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      try {
        await SupabaseServices.menuService.insertCategory(
          result,
          userId: widget.userId,
        );
        await _loadCategories();
        setState(() {
          _selectedCategory = result;
        });
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  Future<void> _showManageCategoriesDialog() async {
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2E241A),
          title: const Text(
            'Kelola Kategori',
            style: TextStyle(color: Color(0xFFE5C97B)),
          ),
          content: SizedBox(
            width: 320,
            child: FutureBuilder<List<String>>(
              future: SupabaseServices.menuService.getAllCategories(
                userId: widget.userId,
              ),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const SizedBox(
                    height: 60,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final cats = snap.data ?? [];
                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: cats.length,
                  itemBuilder: (context, index) {
                    final name = cats[index];
                    return Container(
                      color: const Color(0xFF2E241A),
                      child: ListTile(
                        title: Text(
                          name,
                          style: const TextStyle(color: Color(0xFFE5C97B)),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: Color(0xFFE5C97B),
                              ),
                              onPressed: () async {
                                final controller = TextEditingController(
                                  text: name,
                                );
                                final newName = await showDialog<String?>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    backgroundColor: const Color(0xFF2E241A),
                                    title: const Text(
                                      'Ubah Kategori',
                                      style: TextStyle(
                                        color: Color(0xFFE5C97B),
                                      ),
                                    ),
                                    content: TextField(
                                      controller: controller,
                                      style: const TextStyle(
                                        color: Color(0xFFE5C97B),
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text(
                                          'Batal',
                                          style: TextStyle(
                                            color: Color(0xFFE5C97B),
                                          ),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          final v = controller.text.trim();
                                          if (v.isNotEmpty) {
                                            Navigator.pop(context, v);
                                          }
                                        },
                                        child: const Text(
                                          'Simpan',
                                          style: TextStyle(
                                            color: Color(0xFFE5C97B),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                                if (newName != null &&
                                    newName.isNotEmpty &&
                                    newName != name) {
                                  try {
                                    final updated = await SupabaseServices
                                        .menuService
                                        .updateCategory(
                                          name,
                                          newName,
                                          userId: widget.userId,
                                        );
                                    if (!updated) {
                                      throw Exception(
                                        'Gagal mengubah kategori',
                                      );
                                    }
                                    await _loadCategories();
                                    setState(() {
                                      if (_selectedCategory == name) {
                                        _selectedCategory = newName;
                                      }
                                    });
                                  } catch (e) {
                                    if (mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text('Error: $e'),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                  }
                                }
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                final confirm = await showDialog<bool?>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    backgroundColor: const Color(0xFF2E241A),
                                    title: const Text(
                                      'Hapus Kategori',
                                      style: TextStyle(
                                        color: Color(0xFFE5C97B),
                                      ),
                                    ),
                                    content: Text(
                                      'Hapus kategori "$name"? Aksi ini akan mengosongkan kategori pada menu terkait.',
                                      style: const TextStyle(
                                        color: Color(0xFFA79B8D),
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, false),
                                        child: const Text(
                                          'Batal',
                                          style: TextStyle(
                                            color: Color(0xFFE5C97B),
                                          ),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, true),
                                        child: const Text(
                                          'Hapus',
                                          style: TextStyle(color: Colors.red),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirm == true) {
                                  try {
                                    final deleted = await SupabaseServices
                                        .menuService
                                        .deleteCategory(
                                          name,
                                          userId: widget.userId,
                                        );
                                    if (!deleted) {
                                      throw Exception(
                                        'Gagal menghapus kategori',
                                      );
                                    }
                                    await _loadCategories();
                                    if (_selectedCategory == name) {
                                      setState(() {
                                        _selectedCategory = null;
                                      });
                                    }
                                  } catch (e) {
                                    if (mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text('Error: $e'),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                  }
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Tutup',
                style: TextStyle(color: Color(0xFFE5C97B)),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _save() async {
    if (_nameController.text.isEmpty || _priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap isi semua field'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final price = int.tryParse(_priceController.text);
    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harga harus berupa angka positif'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final categoryValue = (_selectedCategory ?? _categoryController.text)
        .trim();

    if (categoryValue.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kategori harus diisi'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedCategory == null &&
        categoryValue.isNotEmpty &&
        !_categories.contains(categoryValue)) {
      final inserted = await SupabaseServices.menuService.insertCategory(
        categoryValue,
        userId: widget.userId,
      );
      if (!inserted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Gagal menyimpan kategori baru'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }
      await _loadCategories();
      setState(() {
        _selectedCategory = categoryValue;
      });
    }

    final menuItemId =
        widget.existingItem?.id ??
        DateTime.now().millisecondsSinceEpoch.toString();

    String? imagePath = widget.existingItem?.imagePath;
    if (_pickedImage != null) {
      final uploadedUrl = kIsWeb
          ? await SupabaseServices.storageService.uploadMenuImageBytes(
              await _pickedImage!.readAsBytes(),
              menuItemId,
            )
          : await SupabaseServices.storageService.uploadMenuImage(
              File(_pickedImage!.path),
              menuItemId,
            );
      if (uploadedUrl == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Gagal mengunggah foto menu'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }
      imagePath = uploadedUrl;
      _imagePathController.text = uploadedUrl;
    } else if (_imagePathController.text.isNotEmpty) {
      imagePath = _imagePathController.text;
    } else {
      imagePath = null;
    }

    final item = MenuItem(
      dbId: widget.existingItem?.dbId,
      id: menuItemId,
      name: _nameController.text,
      price: price,
      category: categoryValue,
      iconData: Icons.coffee,
      imagePath: imagePath,
      createdAt: widget.existingItem?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await widget.onSave(item);
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF2E241A),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.existingItem == null ? 'Tambah Menu' : 'Edit Menu',
                style: const TextStyle(
                  color: Color(0xFFE5C97B),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                style: const TextStyle(color: Color(0xFFE5C97B)),
                decoration: InputDecoration(
                  labelText: 'Nama Menu',
                  labelStyle: const TextStyle(color: Color(0xFFA79B8D)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFA79B8D)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFA79B8D)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFE5C97B)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Color(0xFFE5C97B)),
                decoration: InputDecoration(
                  labelText: 'Harga',
                  labelStyle: const TextStyle(color: Color(0xFFA79B8D)),
                  prefixText: 'Rp ',
                  prefixStyle: const TextStyle(color: Color(0xFFE5C97B)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFA79B8D)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFA79B8D)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFE5C97B)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Kategori',
                        labelStyle: const TextStyle(color: Color(0xFFA79B8D)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          value: _selectedCategory,
                          dropdownColor: const Color(0xFF2E241A),
                          hint: const Text(
                            'Pilih kategori',
                            style: TextStyle(color: Color(0xFFA79B8D)),
                          ),
                          items: _categories.map((c) {
                            return DropdownMenuItem<String>(
                              value: c,
                              child: Text(
                                c,
                                style: const TextStyle(
                                  color: Color(0xFFE5C97B),
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (v) {
                            setState(() {
                              _selectedCategory = v;
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.add, color: Color(0xFFE5C97B)),
                        tooltip: 'Tambah Kategori',
                        onPressed: () => _showAddCategoryDialog(),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Color(0xFFE5C97B)),
                        tooltip: 'Kelola Kategori',
                        onPressed: () => _showManageCategoriesDialog(),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _categoryController,
                style: const TextStyle(color: Color(0xFFE5C97B)),
                decoration: InputDecoration(
                  hintText: 'Atau ketik kategori baru',
                  hintStyle: const TextStyle(color: Color(0xFFA79B8D)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: 120,
                height: 120,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _buildImagePreview(),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _pickMenuImage,
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Pilih Foto'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFE5C97B),
                        foregroundColor: const Color(0xFF1A120E),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.clear, color: Color(0xFFE5C97B)),
                    tooltip: 'Hapus Foto',
                    onPressed: () {
                      setState(() {
                        _pickedImage = null;
                        _imagePathController.clear();
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _imagePathController,
                style: const TextStyle(color: Color(0xFFE5C97B)),
                decoration: InputDecoration(
                  labelText: 'Path Gambar (opsional)',
                  hintText:
                      'assets/images/menu/kopi.png atau C:\\path\\to\\image.jpg',
                  labelStyle: const TextStyle(color: Color(0xFFA79B8D)),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear, color: Color(0xFFA79B8D)),
                    onPressed: () {
                      _imagePathController.clear();
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFA79B8D)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFA79B8D)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFE5C97B)),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (_imagePathController.text.isNotEmpty)
                Text(
                  _imagePathController.text,
                  style: const TextStyle(
                    color: Color(0xFFA79B8D),
                    fontSize: 12,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Batal',
                      style: TextStyle(color: Color(0xFFE5C97B)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE5C97B),
                    ),
                    child: const Text(
                      'Simpan',
                      style: TextStyle(color: Color(0xFF120D0B)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
