import 'dart:convert';

import 'package:intl/intl.dart';

import '../data/menu_data.dart';
import '../models/analytics_models.dart';
import 'supabase/supabase_services.dart';

class ReportService {
  ReportService();

  Future<AnalyticsReport> getAnalyticsReport({String? userId}) async {
    final dailySales = await getDailySales(userId: userId);
    final monthlySales = await getMonthlySales(userId: userId);
    final topMenus = await getTopMenus(userId: userId);
    final categoryStats = await getCategoryStats(userId: userId);
    final summary = await getSummary(userId: userId, topMenus: topMenus);

    return AnalyticsReport(
      summary: summary,
      dailySales: dailySales,
      monthlySales: monthlySales,
      topMenus: topMenus,
      categoryStats: categoryStats,
    );
  }

  Future<AnalyticsSummary> getSummary({
    String? userId,
    List<TopMenuStat>? topMenus,
  }) async {
    final orders = await SupabaseServices.orderService.getOrderHistory(
      userId: userId,
    );

    int totalRevenue = 0;
    int totalTax = 0;
    int grossSales = 0;

    for (final order in orders) {
      totalRevenue += order.total;
      totalTax += order.tax;
      grossSales += order.subtotal;
    }

    final menus = topMenus ?? await getTopMenus(userId: userId);
    return AnalyticsSummary(
      totalRevenue: totalRevenue,
      totalTax: totalTax,
      grossSales: grossSales,
      transactionCount: orders.length,
      bestSeller: menus.isEmpty ? null : menus.first,
    );
  }

  Future<List<SalesPoint>> getDailySales({String? userId, int days = 7}) async {
    final orders = await SupabaseServices.orderService.getOrderHistory(
      userId: userId,
    );
    final start = DateTime.now().subtract(Duration(days: days - 1));
    final startDate = DateTime(start.year, start.month, start.day);

    final byPeriod = <String, Map<String, int>>{};

    for (final order in orders) {
      final orderDateTime = order.orderDate;
      if (orderDateTime.isBefore(startDate)) continue;

      final key = DateFormat('yyyy-MM-dd').format(orderDateTime);
      byPeriod.putIfAbsent(
        key,
        () => {'sales': 0, 'tax': 0, 'transactions': 0},
      );
      byPeriod[key]!['sales'] = (byPeriod[key]!['sales'] ?? 0) + order.total;
      byPeriod[key]!['tax'] = (byPeriod[key]!['tax'] ?? 0) + order.tax;
      byPeriod[key]!['transactions'] =
          (byPeriod[key]!['transactions'] ?? 0) + 1;
    }

    final formatter = DateFormat('d/M');

    return List.generate(days, (index) {
      final date = startDate.add(Duration(days: index));
      final key = DateFormat('yyyy-MM-dd').format(date);
      final row = byPeriod[key];
      return SalesPoint(
        label: formatter.format(date),
        date: date,
        sales: row?['sales'] ?? 0,
        tax: row?['tax'] ?? 0,
        transactions: row?['transactions'] ?? 0,
      );
    });
  }

  Future<List<SalesPoint>> getMonthlySales({
    String? userId,
    int months = 6,
  }) async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month - months + 1);
    final orders = await SupabaseServices.orderService.getOrderHistory(
      userId: userId,
    );

    final byPeriod = <String, Map<String, int>>{};

    for (final order in orders) {
      final orderDateTime = order.orderDate;
      if (orderDateTime.isBefore(start)) continue;

      final key = DateFormat('yyyy-MM').format(orderDateTime);
      byPeriod.putIfAbsent(
        key,
        () => {'sales': 0, 'tax': 0, 'transactions': 0},
      );
      byPeriod[key]!['sales'] = (byPeriod[key]!['sales'] ?? 0) + order.total;
      byPeriod[key]!['tax'] = (byPeriod[key]!['tax'] ?? 0) + order.tax;
      byPeriod[key]!['transactions'] =
          (byPeriod[key]!['transactions'] ?? 0) + 1;
    }

    return List.generate(months, (index) {
      final date = DateTime(start.year, start.month + index);
      final key = DateFormat('yyyy-MM').format(date);
      final row = byPeriod[key];
      return SalesPoint(
        label: DateFormat('MMM').format(date),
        date: date,
        sales: row?['sales'] ?? 0,
        tax: row?['tax'] ?? 0,
        transactions: row?['transactions'] ?? 0,
      );
    });
  }

  Future<List<TopMenuStat>> getTopMenus({String? userId, int limit = 5}) async {
    final orders = await SupabaseServices.orderService.getOrderHistory(
      userId: userId,
    );
    final stats = <String, ({int quantity, int revenue})>{};

    for (final order in orders) {
      for (final item in _parseItems(order.items)) {
        final name = item['name']?.toString() ?? 'Menu';
        final quantity = (item['quantity'] as num?)?.toInt() ?? 0;
        final price = (item['price'] as num?)?.toInt() ?? 0;
        final current = stats[name] ?? (quantity: 0, revenue: 0);
        stats[name] = (
          quantity: current.quantity + quantity,
          revenue: current.revenue + (price * quantity),
        );
      }
    }

    final result =
        stats.entries
            .map(
              (entry) => TopMenuStat(
                name: entry.key,
                quantity: entry.value.quantity,
                revenue: entry.value.revenue,
              ),
            )
            .toList()
          ..sort((a, b) => b.quantity.compareTo(a.quantity));

    return result.take(limit).toList();
  }

  Future<List<CategoryStat>> getCategoryStats({String? userId}) async {
    final orders = await SupabaseServices.orderService.getOrderHistory(
      userId: userId,
    );
    final menuByName = {
      for (final item in cafeMenuItems) item.name: item.category,
    };
    final stats = <String, ({int quantity, int revenue})>{};

    for (final order in orders) {
      for (final item in _parseItems(order.items)) {
        final name = item['name']?.toString() ?? 'Menu';
        final category =
            item['category']?.toString() ?? menuByName[name] ?? 'Lainnya';
        final quantity = (item['quantity'] as num?)?.toInt() ?? 0;
        final price = (item['price'] as num?)?.toInt() ?? 0;
        final current = stats[category] ?? (quantity: 0, revenue: 0);
        stats[category] = (
          quantity: current.quantity + quantity,
          revenue: current.revenue + (price * quantity),
        );
      }
    }

    final result =
        stats.entries
            .map(
              (entry) => CategoryStat(
                name: entry.key,
                quantity: entry.value.quantity,
                revenue: entry.value.revenue,
              ),
            )
            .toList()
          ..sort((a, b) => b.revenue.compareTo(a.revenue));
    return result;
  }

  List<Map<String, dynamic>> _parseItems(String itemsJson) {
    try {
      dynamic decoded = jsonDecode(itemsJson);
      if (decoded is String) {
        decoded = jsonDecode(decoded);
      }
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }
    } catch (_) {}
    return [];
  }
}
