import 'package:flutter/material.dart';

import '../models/menu_item.dart';
import '../utils/currency_formatter.dart';

class ReceiptDialog extends StatelessWidget {
  const ReceiptDialog({
    super.key,
    required this.dateText,
    required this.orderedItems,
    required this.cart,
    required this.subtotal,
    required this.tax,
    required this.total,
    required this.taxPercent,
    required this.onPrint,
    this.businessName = 'Kalkulator Menu',
    this.businessAddress = '',
  });

  final String businessName;
  final String businessAddress;
  final String dateText;
  final List<MenuItem> orderedItems;
  final Map<String, int> cart;
  final int subtotal;
  final int tax;
  final int total;
  final int taxPercent;
  final Future<void> Function() onPrint;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 460,
        decoration: BoxDecoration(
          color: const Color(0xFFF6F0E7),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
              decoration: const BoxDecoration(
                color: Color(0xFFE5C97B),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  Text(
                    businessName,
                    style: const TextStyle(
                      color: Color(0xFF1A120E),
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (businessAddress.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      businessAddress,
                      style: const TextStyle(
                        color: Color(0xFF1A120E),
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 6),
                  const Text(
                    'STRUK PESANAN',
                    style: TextStyle(
                      color: Color(0xFF1A120E),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Column(
                children: [
                  Text(
                    dateText,
                    style: const TextStyle(
                      color: Color(0xFF796E60),
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: Color(0xFFE6DACA)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
              child: Column(
                children: [
                  for (final item in orderedItems) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    item.iconData,
                                    size: 18,
                                    color: const Color(0xFF261B14),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    item.name,
                                    style: const TextStyle(
                                      color: Color(0xFF261B14),
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'x${cart[item.id]} @ ${formatCurrency(item.price)}',
                                style: const TextStyle(
                                  color: Color(0xFF8C7E70),
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          formatCurrency(item.price * (cart[item.id] ?? 0)),
                          style: const TextStyle(
                            color: Color(0xFF261B14),
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                  ],
                  const Divider(color: Color(0xFFE6DACA)),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEE8DE),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        _billLine(
                          'Subtotal',
                          formatCurrency(subtotal),
                          highlight: false,
                        ),
                        const SizedBox(height: 6),
                        _billLine(
                          'Pajak ($taxPercent%)',
                          formatCurrency(tax),
                          highlight: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Divider(color: Color(0xFF261B14), thickness: 2),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5C97B),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Text(
                          'TOTAL',
                          style: TextStyle(
                            color: Color(0xFF1A120E),
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          formatCurrency(total),
                          style: const TextStyle(
                            color: Color(0xFF1A120E),
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Terima kasih sudah berkunjung! 😊',
                    style: TextStyle(color: Color(0xFF8C7E70), fontSize: 15),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 56,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1A120E),
                              foregroundColor: const Color(0xFFE5C97B),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text(
                              'Tutup',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 56,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFE5C97B),
                              foregroundColor: const Color(0xFF1A120E),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () {
                              Navigator.of(context).pop();
                              onPrint();
                            },
                            icon: const Icon(Icons.print_outlined, size: 24),
                            label: const Text(
                              'Cetak',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _billLine(
    String label,
    String value, {
    required bool highlight,
  }) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF6C6155), fontSize: 16),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            color: highlight
                ? const Color(0xFFE0B954)
                : const Color(0xFF261B14),
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
