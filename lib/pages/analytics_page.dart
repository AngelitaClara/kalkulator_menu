import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/analytics_models.dart';
import '../services/report_service.dart';
import '../utils/currency_formatter.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key, this.userId, this.refreshToken = 0});

  final int? userId;
  final int refreshToken;

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  final ReportService _reportService = ReportService();
  late Future<AnalyticsReport> _reportFuture;
  bool _showMonthly = false;

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  @override
  void didUpdateWidget(covariant AnalyticsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId ||
        oldWidget.refreshToken != widget.refreshToken) {
      setState(_loadReport);
    }
  }

  void _loadReport() {
    _reportFuture = _reportService.getAnalyticsReport(userId: widget.userId);
  }

  Future<void> _refresh() async {
    setState(_loadReport);
    await _reportFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF120D0B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A120E),
        title: const Text(
          'Laporan',
          style: TextStyle(
            color: Color(0xFFE5C97B),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        elevation: 0,
      ),
      body: FutureBuilder<AnalyticsReport>(
        future: _reportFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFE5C97B)),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Gagal memuat laporan: ${snapshot.error}',
                style: const TextStyle(color: Color(0xFFE5C97B)),
                textAlign: TextAlign.center,
              ),
            );
          }

          final report = snapshot.data!;
          return RefreshIndicator(
            color: const Color(0xFFE5C97B),
            backgroundColor: const Color(0xFF1A120E),
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SummaryGrid(summary: report.summary),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Grafik Penjualan',
                      style: TextStyle(
                        color: Color(0xFFE5C97B),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Builder(
                      builder: (context) {
                        final toggleSelected = [
                          _showMonthly == false,
                          _showMonthly == true,
                        ];
                        return ToggleButtons(
                          borderColor: const Color(0xFFE5C97B),
                          selectedBorderColor: const Color(0xFFE5C97B),
                          fillColor: const Color(0xFFE5C97B),
                          borderRadius: BorderRadius.circular(12),
                          isSelected: toggleSelected,
                          onPressed: (index) {
                            setState(() {
                              _showMonthly = index == 1;
                            });
                          },
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                'Harian',
                                style: TextStyle(
                                  color: toggleSelected[0]
                                      ? const Color(0xFF120D0B)
                                      : const Color(0xFFE5C97B),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                'Bulanan',
                                style: TextStyle(
                                  color: toggleSelected[1]
                                      ? const Color(0xFF120D0B)
                                      : const Color(0xFFE5C97B),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _ChartPanel(
                  title: _showMonthly
                      ? 'Tren Penjualan Bulanan'
                      : 'Tren Penjualan Harian',
                  child: _SalesLineChart(
                    points: _showMonthly
                        ? report.monthlySales
                        : report.dailySales,
                  ),
                ),
                const SizedBox(height: 16),
                _ChartPanel(
                  title: 'Penjualan Menu',
                  child: _TopMenuBarChart(items: report.topMenus),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.summary});

  final AnalyticsSummary summary;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _MetricCardData(
        title: 'Total Pemasukan',
        value: formatCurrency(summary.totalRevenue),
        icon: Icons.payments_outlined,
      ),
      _MetricCardData(
        title: 'Pajak',
        value: formatCurrency(summary.totalTax),
        icon: Icons.receipt_long_outlined,
      ),
      _MetricCardData(
        title: 'Omzet',
        value: formatCurrency(summary.grossSales),
        icon: Icons.trending_up_rounded,
      ),
      _MetricCardData(
        title: 'Transaksi',
        value: '${summary.transactionCount}',
        icon: Icons.shopping_bag_outlined,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 900
            ? 5
            : constraints.maxWidth > 560
            ? 3
            : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cards.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: constraints.maxWidth < 420 ? 1.35 : 1.7,
          ),
          itemBuilder: (context, index) => _MetricCard(data: cards[index]),
        );
      },
    );
  }
}

class _MetricCardData {
  const _MetricCardData({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.data});

  final _MetricCardData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A120E),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(data.icon, color: const Color(0xFFE5C97B), size: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.title,
                style: const TextStyle(color: Color(0xFFA79B8D), fontSize: 12),
              ),
              const SizedBox(height: 4),
              Text(
                data.value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFE5C97B),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChartPanel extends StatelessWidget {
  const _ChartPanel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A120E),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFFE5C97B),
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(height: 260, child: child),
        ],
      ),
    );
  }
}

class _SalesLineChart extends StatelessWidget {
  const _SalesLineChart({required this.points});

  final List<SalesPoint> points;

  @override
  Widget build(BuildContext context) {
    final maxSales = points.fold<int>(
      0,
      (max, item) => item.sales > max ? item.sales : max,
    );
    final interval = (maxSales / 4).clamp(50000, double.infinity).toDouble();

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: maxSales == 0 ? 100000 : maxSales * 1.2,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: Colors.white.withOpacity(0.08), strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              interval: interval,
              getTitlesWidget: (value, meta) => Text(
                '${(value / 1000).round()}k',
                style: const TextStyle(color: Color(0xFFA79B8D), fontSize: 10),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= points.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    points[index].label,
                    style: const TextStyle(
                      color: Color(0xFFA79B8D),
                      fontSize: 10,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var i = 0; i < points.length; i++)
                FlSpot(i.toDouble(), points[i].sales.toDouble()),
            ],
            isCurved: true,
            color: const Color(0xFFE5C97B),
            barWidth: 4,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: const Color(0xFFE5C97B).withOpacity(0.16),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopMenuBarChart extends StatelessWidget {
  const _TopMenuBarChart({required this.items});

  final List<TopMenuStat> items;

  @override
  Widget build(BuildContext context) {
    final data = items.isEmpty
        ? const [TopMenuStat(name: '-', quantity: 0, revenue: 0)]
        : items;
    final maxQuantity = data.fold<int>(
      0,
      (max, item) => item.quantity > max ? item.quantity : max,
    );

    return BarChart(
      BarChartData(
        maxY: maxQuantity == 0 ? 10 : maxQuantity * 1.25,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: Colors.white.withOpacity(0.08), strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              interval: 5,
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= data.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    data[index].name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFA79B8D),
                      fontSize: 10,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < data.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: data[i].quantity.toDouble(),
                  color: const Color(0xFFE5C97B),
                  width: 18,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _CategoryPieChart extends StatelessWidget {
  const _CategoryPieChart({required this.items});

  final List<CategoryStat> items;

  static const _colors = [
    Color(0xFFE5C97B),
    Color(0xFF8FCB9B),
    Color(0xFFDB8F67),
    Color(0xFF8FA8CB),
    Color(0xFFC48FCB),
  ];

  @override
  Widget build(BuildContext context) {
    final data = items.isEmpty
        ? const [CategoryStat(name: '-', quantity: 1, revenue: 0)]
        : items;
    final total = data.fold<int>(0, (sum, item) => sum + item.quantity);

    return Row(
      children: [
        Expanded(
          child: PieChart(
            PieChartData(
              centerSpaceRadius: 42,
              sectionsSpace: 2,
              sections: [
                for (var i = 0; i < data.length; i++)
                  PieChartSectionData(
                    value: data[i].quantity.toDouble(),
                    title: '${((data[i].quantity / total) * 100).round()}%',
                    color: _colors[i % _colors.length],
                    radius: 78,
                    titleStyle: const TextStyle(
                      color: Color(0xFF120D0B),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < data.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        color: _colors[i % _colors.length],
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${data[i].name} (${data[i].quantity})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFA79B8D),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
