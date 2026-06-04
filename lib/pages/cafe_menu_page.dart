import 'package:flutter/material.dart';

import '../models/menu_item.dart';
import '../widgets/category_chip.dart';
import '../widgets/menu_item_card.dart';

class CafeMenuPage extends StatefulWidget {
  final Map<String, int> cart;
  final List<MenuItem> cafeMenuItems;
  final Function(MenuItem) onAddItem;
  final Function(MenuItem) onRemoveItem;
  final int totalItems;
  final VoidCallback? onNoMenuAction;

  const CafeMenuPage({
    super.key,
    required this.cart,
    required this.cafeMenuItems,
    required this.onAddItem,
    required this.onRemoveItem,
    required this.totalItems,
    this.onNoMenuAction,
  });

  @override
  State<CafeMenuPage> createState() => _CafeMenuPageState();
}

class _CafeMenuPageState extends State<CafeMenuPage> {
  String _selectedCategory = 'Semua';

  List<String> get _categories {
    final categories = <String>{};
    categories.addAll(widget.cafeMenuItems.map((item) => item.category));
    return ['Semua', ...categories];
  }

  List<MenuItem> get _filteredMenu {
    if (_selectedCategory == 'Semua') return widget.cafeMenuItems;
    return widget.cafeMenuItems
        .where((item) => item.category == _selectedCategory)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF120D0B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A120E),
        title: const Text(
          'Pilih Menu',
          style: TextStyle(
            color: Color(0xFFE5C97B),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (widget.cafeMenuItems.isNotEmpty)
              Container(
                width: double.infinity,
                color: const Color(0xFF1A120E),
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final category in _categories)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: CategoryChip(
                            label: category,
                            selected: _selectedCategory == category,
                            onTap: () => setState(() {
                              _selectedCategory = category;
                            }),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: widget.cafeMenuItems.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.restaurant_menu_rounded,
                            size: 64,
                            color: Color(0xFF4A3A2E),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Belum ada menu yang terdaftar',
                            style: TextStyle(
                              color: Color(0xFFA79B8D),
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: widget.onNoMenuAction,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFE5C97B),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                            ),
                            child: const Text(
                              'Tambah Menu',
                              style: TextStyle(color: Color(0xFF120D0B)),
                            ),
                          ),
                        ],
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      itemCount: _filteredMenu.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 0.68,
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
