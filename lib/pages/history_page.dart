import 'package:flutter/material.dart';
import 'dart:convert';
import '../models/order_history.dart';
import '../utils/currency_formatter.dart';

class HistoryPage extends StatelessWidget {
  final List<OrderHistory> orderHistory;

  const HistoryPage({
    super.key,
    required this.orderHistory,
  });

  List<dynamic> _parseOrderItems(String itemsJson) {
    try {
      return jsonDecode(itemsJson) as List<dynamic>;
    } catch (e) {
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF120D0B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A120E),
        title: const Text(
          'Riwayat Pesanan',
          style: TextStyle(
            color: Color(0xFFE5C97B),
            fontSize: 28,
            fontWeight: FontWeight.w700,
          ),
        ),
        elevation: 0,
      ),
      body: orderHistory.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 64,
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada riwayat pesanan',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: orderHistory.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final order = orderHistory[index];
                final items = _parseOrderItems(order.items);
                final dateText = order.orderDate.toString().split('.')[0];

                return Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A120E),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1),
                      width: 1,
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            dateText,
                            style: const TextStyle(
                              color: Color(0xFFE5C97B),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2D2117),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              formatCurrency(order.total),
                              style: const TextStyle(
                                color: Color(0xFFE5C97B),
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Item Pesanan:',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...List.generate(
                            items.length,
                            (i) {
                              final item = items[i];
                              final itemName = item is Map ? item['name'] ?? 'Unknown' : item.toString();
                              final itemQty = item is Map ? item['quantity'] ?? 1 : 1;
                              final itemPrice = item is Map ? item['price'] ?? 0 : 0;
                              
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  '• $itemName x$itemQty - ${formatCurrency(itemPrice * itemQty)}',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.7),
                                    fontSize: 13,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Subtotal: ${formatCurrency(order.subtotal)}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            'Pajak: ${formatCurrency(order.tax)}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
