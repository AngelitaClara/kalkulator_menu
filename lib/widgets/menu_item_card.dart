import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/menu_item.dart';
import '../utils/currency_formatter.dart';

class MenuItemCard extends StatelessWidget {
  const MenuItemCard({
    super.key,
    required this.item,
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
  });

  final MenuItem item;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2E241A),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            _buildMenuIcon(),
            const SizedBox(height: 4),
            Text(
              item.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFFF8F2E8),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              formatCurrency(item.price),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFF9C8C7B), fontSize: 13),
            ),
            const Spacer(),
            if (quantity == 0)
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onAdd,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFE5C97B),
                    foregroundColor: const Color(0xFF1A120E),
                    minimumSize: const Size.fromHeight(32),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    '+ Tambah',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ),
              )
            else
              SizedBox(
                width: double.infinity,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _qtyButton(icon: Icons.remove, onPressed: onRemove),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        '$quantity',
                        style: const TextStyle(
                          color: Color(0xFFF5E8D2),
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _qtyButton(icon: Icons.add, onPressed: onAdd),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuIcon() {
    // Try to load image if imagePath is provided
    if (item.imagePath != null) {
      final imagePath = item.imagePath!;
      if (imagePath.startsWith('assets/')) {
        return SizedBox(
          width: 54,
          height: 44,
          child: Image.asset(
            imagePath,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Icon(
                item.iconData,
                size: 34,
                color: const Color(0xFFE5C97B),
              );
            },
          ),
        );
      }

      if (imagePath.startsWith(RegExp(r'https?://'))) {
        return SizedBox(
          width: 54,
          height: 44,
          child: Image.network(
            imagePath,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return Icon(
                item.iconData,
                size: 34,
                color: const Color(0xFFE5C97B),
              );
            },
          ),
        );
      }

      if (!kIsWeb) {
        return SizedBox(
          width: 54,
          height: 44,
          child: Image.file(
            File(imagePath),
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Icon(
                item.iconData,
                size: 34,
                color: const Color(0xFFE5C97B),
              );
            },
          ),
        );
      }
    }
    // Use icon if no imagePath
    return Icon(item.iconData, size: 34, color: const Color(0xFFE5C97B));
  }

  Widget _qtyButton({required IconData icon, required VoidCallback onPressed}) {
    return SizedBox(
      width: 34,
      height: 34,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: Color(0xFF1A120E),
          shape: BoxShape.circle,
        ),
        child: IconButton(
          onPressed: onPressed,
          splashRadius: 16,
          padding: EdgeInsets.zero,
          icon: Icon(icon, size: 20, color: const Color(0xFFE5C97B)),
        ),
      ),
    );
  }
}
