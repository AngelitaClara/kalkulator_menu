import 'dart:convert';

import 'package:intl/intl.dart';

import '../data/menu_data.dart';
import '../models/analytics_models.dart';
import 'database_helper.dart';

class ReportService {
  ReportService({DatabaseHelper? databaseHelper})
    : _databaseHelper = databaseHelper ?? DatabaseHelper();

  final DatabaseHelper _databaseHelper;

  Future<AnalyticsReport> getAnalyticsReport({int? userId}) async {
    final dailySales = await getDailySales(userId: userId);
    final monthlySales = await getMonthlySales(userId: userId);
    final topMenus = await getTopMenus(userId: userId);
    final categoryStats = await getCategoryStats(userId: userId);
    final summary = await getSummary(userId: userId, topMenus: topMenus);

    if (dailySales.isEmpty && topMenus.isEmpty) {
      return _dummyReport();
    }

    return AnalyticsReport(
      summary: summary,
      dailySales: dailySales,
      monthlySales: monthlySales,
      topMenus: topMenus,
      categoryStats: categoryStats,
    );
  }

  Future<AnalyticsSummary> getSummary({
    int? userId,
    List<TopMenuStat>? topMenus,
  }) async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      '''
      SELECT
        COALESCE(SUM(total), 0) AS total_revenue,
        COALESCE(SUM(tax), 0) AS total_tax,
        COALESCE(SUM(subtotal), 0) AS gross_sales,
        COUNT(*) AS transaction_count
      FROM order_history
      WHERE (? IS NULL OR user_id = ?)
    ''',
      [userId, userId],
    );

    final row = result.first;
    final menus = topMenus ?? await getTopMenus(userId: userId);
    return AnalyticsSummary(
      totalRevenue: (row['total_revenue'] as num).toInt(),
      totalTax: (row['total_tax'] as num).toInt(),
      grossSales: (row['gross_sales'] as num).toInt(),
      transactionCount: (row['transaction_count'] as num).toInt(),
      bestSeller: menus.isEmpty ? null : menus.first,
    );
  }

  Future<List<SalesPoint>> getDailySales({int? userId, int days = 7}) async {
    final db = await _databaseHelper.database;
    final start = DateTime.now().subtract(Duration(days: days - 1));
    final startDate = DateTime(start.year, start.month, start.day);
    final result = await db.rawQuery(
      '''
      SELECT
        substr(order_date, 1, 10) AS period,
        COALESCE(SUM(total), 0) AS sales,
        COALESCE(SUM(tax), 0) AS tax,
        COUNT(*) AS transactions
      FROM order_history
      WHERE order_date >= ?
        AND (? IS NULL OR user_id = ?)
      GROUP BY substr(order_date, 1, 10)
      ORDER BY period ASC
    ''',
      [startDate.toIso8601String(), userId, userId],
    );

    final byPeriod = {for (final row in result) row['period'] as String: row};
    final formatter = DateFormat('d/M');

    return List.generate(days, (index) {
      final date = startDate.add(Duration(days: index));
      final key = DateFormat('yyyy-MM-dd').format(date);
      final row = byPeriod[key];
      return SalesPoint(
        label: formatter.format(date),
        date: date,
        sales: ((row?['sales'] ?? 0) as num).toInt(),
        tax: ((row?['tax'] ?? 0) as num).toInt(),
        transactions: ((row?['transactions'] ?? 0) as num).toInt(),
      );
    });
  }

  Future<List<SalesPoint>> getMonthlySales({
    int? userId,
    int months = 6,
  }) async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month - months + 1);
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      '''
      SELECT
        substr(order_date, 1, 7) AS period,
        COALESCE(SUM(total), 0) AS sales,
        COALESCE(SUM(tax), 0) AS tax,
        COUNT(*) AS transactions
      FROM order_history
      WHERE order_date >= ?
        AND (? IS NULL OR user_id = ?)
      GROUP BY substr(order_date, 1, 7)
      ORDER BY period ASC
    ''',
      [start.toIso8601String(), userId, userId],
    );

    final byPeriod = {for (final row in result) row['period'] as String: row};

    return List.generate(months, (index) {
      final date = DateTime(start.year, start.month + index);
      final key = DateFormat('yyyy-MM').format(date);
      final row = byPeriod[key];
      return SalesPoint(
        label: DateFormat('MMM').format(date),
        date: date,
        sales: ((row?['sales'] ?? 0) as num).toInt(),
        tax: ((row?['tax'] ?? 0) as num).toInt(),
        transactions: ((row?['transactions'] ?? 0) as num).toInt(),
      );
    });
  }

  Future<List<TopMenuStat>> getTopMenus({int? userId, int limit = 5}) async {
    final orders = await _databaseHelper.getOrderHistory(
      limit: 1000,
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

  Future<List<CategoryStat>> getCategoryStats({int? userId}) async {
    final orders = await _databaseHelper.getOrderHistory(
      limit: 1000,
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
      final decoded = jsonDecode(itemsJson);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  AnalyticsReport _dummyReport() {
    final now = DateTime.now();
    final daily = List.generate(7, (index) {
      final date = now.subtract(Duration(days: 6 - index));
      final sales = [
        420000,
        380000,
        520000,
        610000,
        570000,
        730000,
        690000,
      ][index];
      return SalesPoint(
        label: DateFormat('d/M').format(date),
        date: date,
        sales: sales,
        transactions: [12, 10, 15, 18, 16, 21, 19][index],
        tax: (sales * 0.1).round(),
      );
    });
    final topMenus = const [
      TopMenuStat(name: 'Latte', quantity: 36, revenue: 900000),
      TopMenuStat(name: 'Americano', quantity: 31, revenue: 558000),
      TopMenuStat(name: 'Croissant', quantity: 24, revenue: 528000),
      TopMenuStat(name: 'Matcha Latte', quantity: 18, revenue: 504000),
    ];
    final categories = const [
      CategoryStat(name: 'Kopi', quantity: 67, revenue: 1458000),
      CategoryStat(name: 'Makanan', quantity: 24, revenue: 528000),
      CategoryStat(name: 'Non-Kopi', quantity: 18, revenue: 504000),
    ];
    return AnalyticsReport(
      summary: AnalyticsSummary(
        totalRevenue: daily.fold(0, (sum, item) => sum + item.sales),
        totalTax: daily.fold(0, (sum, item) => sum + item.tax),
        grossSales: daily.fold(0, (sum, item) => sum + item.sales - item.tax),
        transactionCount: daily.fold(0, (sum, item) => sum + item.transactions),
        bestSeller: topMenus.first,
      ),
      dailySales: daily,
      monthlySales: daily,
      topMenus: topMenus,
      categoryStats: categories,
    );
  }
}
