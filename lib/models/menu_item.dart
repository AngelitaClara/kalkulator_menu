import 'package:flutter/material.dart';

class MenuItem {
  const MenuItem({
    this.dbId,
    this.userId,
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.iconData,
    this.imagePath,
    this.createdAt,
    this.updatedAt,
  });

  final int? dbId; // Database ID
  final String? userId;
  final String id; // Unique identifier
  final String name;
  final int price;
  final String category;
  final IconData iconData;
  final String? imagePath;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // Factory constructor from database map
  factory MenuItem.fromMap(Map<String, dynamic> map) {
    final categoryRaw = map['category'];
    final category = categoryRaw is int
        ? _categoryFromIndex(categoryRaw)
        : categoryRaw?.toString() ?? 'Lainnya';

    return MenuItem(
      dbId: map['db_id'] as int?,
      userId: map['user_id']?.toString(),
      id: map['id'] as String,
      name: map['name'] as String,
      price: map['price'] as int,
      category: category,
      iconData: Icons.coffee, // Default icon
      imagePath: map['image_path'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
    );
  }

  static String _categoryFromIndex(int index) {
    const defaultCategories = ['Semua', 'Kopi', 'Non-Kopi', 'Makanan', 'Snack'];
    if (index >= 0 && index < defaultCategories.length) {
      return defaultCategories[index];
    }
    return 'Lainnya';
  }

  // Convert to database map
  Map<String, dynamic> toMap() {
    return {
      if (dbId != null) 'db_id': dbId,
      if (userId != null) 'user_id': userId,
      'id': id,
      'name': name,
      'price': price,
      'category': category,
      'image_path': imagePath,
      'created_at':
          createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
      'updated_at':
          updatedAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }

  // Create a copy with updated fields
  MenuItem copyWith({
    int? dbId,
    String? userId,
    String? id,
    String? name,
    int? price,
    String? category,
    IconData? iconData,
    String? imagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MenuItem(
      dbId: dbId ?? this.dbId,
      userId: userId ?? this.userId,
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      category: category ?? this.category,
      iconData: iconData ?? this.iconData,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
