import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/order_history.dart';

class SupabaseOrderService {
  late SupabaseClient _supabaseClient;

  SupabaseOrderService() {
    _supabaseClient = Supabase.instance.client;
  }

  // Insert order
  Future<bool> insertOrderHistory(OrderHistory order) async {
    try {
      await _supabaseClient.from('order_history').insert({
        'user_id': order.userId,
        'items': order.items,
        'subtotal': order.subtotal,
        'tax': order.tax,
        'total': order.total,
        'order_date': order.orderDate.toIso8601String(),
        'customer_name': order.customerName,
      });
      return true;
    } catch (e) {
      print('Error inserting order: $e');
      return false;
    }
  }

  // Get order history
  Future<List<OrderHistory>> getOrderHistory({
    int? limit,
    String? userId,
  }) async {
    try {
      late List<dynamic> response;

      if (userId != null) {
        response = await _supabaseClient
            .from('order_history')
            .select()
            .eq('user_id', userId)
            .order('order_date', ascending: false);
      } else {
        response = await _supabaseClient
            .from('order_history')
            .select()
            .isFilter('user_id', null)
            .order('order_date', ascending: false);
      }

      if (limit != null) {
        response = response.take(limit).toList();
      }

      return response
          .map((item) => OrderHistory.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting order history: $e');
      return [];
    }
  }

  // Get order history by date range
  Future<List<OrderHistory>> getOrderHistoryByDate(
    DateTime startDate,
    DateTime endDate, {
    String? userId,
  }) async {
    try {
      late List<dynamic> response;

      if (userId != null) {
        response = await _supabaseClient
            .from('order_history')
            .select()
            .eq('user_id', userId)
            .gte('order_date', startDate.toIso8601String())
            .lte('order_date', endDate.toIso8601String())
            .order('order_date', ascending: false);
      } else {
        response = await _supabaseClient
            .from('order_history')
            .select()
            .isFilter('user_id', null)
            .gte('order_date', startDate.toIso8601String())
            .lte('order_date', endDate.toIso8601String())
            .order('order_date', ascending: false);
      }

      return response
          .map((item) => OrderHistory.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting order history by date: $e');
      return [];
    }
  }

  // Get total sales for a date range
  Future<Map<String, dynamic>> getSalesSummary({
    DateTime? startDate,
    DateTime? endDate,
    String? userId,
  }) async {
    try {
      final orders = await getOrderHistoryByDate(
        startDate ?? DateTime.now().subtract(const Duration(days: 30)),
        endDate ?? DateTime.now(),
        userId: userId,
      );

      int totalRevenue = 0;
      int totalOrders = orders.length;
      int totalItems = 0;

      for (final order in orders) {
        totalRevenue += order.total;
        totalItems += order.items.length;
      }

      return {
        'total_revenue': totalRevenue,
        'total_orders': totalOrders,
        'total_items': totalItems,
        'avg_order_value': totalOrders > 0 ? totalRevenue ~/ totalOrders : 0,
      };
    } catch (e) {
      print('Error getting sales summary: $e');
      return {
        'total_revenue': 0,
        'total_orders': 0,
        'total_items': 0,
        'avg_order_value': 0,
      };
    }
  }
}
