import 'package:flutter/material.dart';

import '../data/menu_data.dart';
import '../models/menu_item.dart';
import '../widgets/category_chip.dart';
import '../widgets/menu_item_card.dart';

class CafeMenuPage extends StatefulWidget {
  final Map<String, int> cart;
  final List<MenuItem> cafeMenuItems;
  final Function(MenuItem) onAddItem;
  final Function(MenuItem) onRemoveItem;
  final int totalItems;

  const CafeMenuPage({
    super.key,
    required this.cart,
    required this.cafeMenuItems,
    required this.onAddItem,
    required this.onRemoveItem,
    required this.totalItems,
  });

  @override
  State<CafeMenuPage> createState() => _CafeMenuPageState();
}

class _CafeMenuPageState extends State<CafeMenuPage> {
  MenuCategory _selectedCategory = MenuCategory.semua;

  List<MenuItem> get _filteredMenu {
    if (_selectedCategory == MenuCategory.semua) return widget.cafeMenuItems;
    return widget.cafeMenuItems.where((item) => item.category == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF120D0B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A120E),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kopi Nusantara',
              style: TextStyle(
                color: Color(0xFFE5C97B),
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Pilih Menu',
              style: TextStyle(
                color: Color(0xFFA79B8D),
                fontSize: 13,
              ),
            ),
          ],
        ),
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: const Color(0xFF1A120E),
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final category in MenuCategory.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: CategoryChip(
                          label: categoryLabel(category),
                          selected: _selectedCategory == category,
                          onTap: () => setState(() => _selectedCategory = category),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                itemCount: _filteredMenu.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.9,
                ),
                itemBuilder: (context, index) {
                  final item = _filteredMenu[index];
                  final qty = widget.cart[item.id] ?? 0;

                  return MenuItemCard(
                    item: item,
                    quantity: qty,
                    onAdd: () => widget.onAddItem(item),
                    onRemove: () => widget.onRemoveItem(item),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
