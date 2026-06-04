class SalesPoint {
  const SalesPoint({
    required this.label,
    required this.date,
    required this.sales,
    required this.transactions,
    required this.tax,
  });

  final String label;
  final DateTime date;
  final int sales;
  final int transactions;
  final int tax;
}

class TopMenuStat {
  const TopMenuStat({
    required this.name,
    required this.quantity,
    required this.revenue,
  });

  final String name;
  final int quantity;
  final int revenue;
}

class CategoryStat {
  const CategoryStat({
    required this.name,
    required this.quantity,
    required this.revenue,
  });

  final String name;
  final int quantity;
  final int revenue;
}

class AnalyticsSummary {
  const AnalyticsSummary({
    required this.totalRevenue,
    required this.totalTax,
    required this.grossSales,
    required this.transactionCount,
    required this.bestSeller,
  });

  final int totalRevenue;
  final int totalTax;
  final int grossSales;
  final int transactionCount;
  final TopMenuStat? bestSeller;
}

class AnalyticsReport {
  const AnalyticsReport({
    required this.summary,
    required this.dailySales,
    required this.monthlySales,
    required this.topMenus,
    required this.categoryStats,
  });

  final AnalyticsSummary summary;
  final List<SalesPoint> dailySales;
  final List<SalesPoint> monthlySales;
  final List<TopMenuStat> topMenus;
  final List<CategoryStat> categoryStats;
}
