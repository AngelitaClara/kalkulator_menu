import 'package:flutter/material.dart';

enum MenuCategory { semua, kopi, nonKopi, makanan, snack }

class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.iconData,
    this.imagePath,
  });

  final String id;
  final String name;
  final int price;
  final MenuCategory category;
  final IconData iconData;
  final String? imagePath;
}
