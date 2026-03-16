import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localizations.dart';
import '../../data/models/order_model.dart';
import '../../providers/order_provider.dart';

class AdminAnalyticsScreen extends StatelessWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final orders = context.watch<OrderProvider>().orders;

    final total = orders.length;
    final processing = orders.where((o) => o.status == 'Processing').length;
    final delivering = orders.where((o) => o.status == 'Out for Delivery').length;
    final delivered = orders.where((o) => o.status == 'Delivered').length;
    final revenue = orders
        .where((o) => o.status == 'Delivered')
        .fold<double>(0, (sum, o) => sum + o.totalPrice);

    return Scaffold(
      appBar: AppBar(title: Text(l.get('analytics'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Revenue card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Revenue',
                      style: TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: 8),
                  Text('PKR ${revenue.toStringAsFixed(0)}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('From $delivered delivered orders',
                      style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Orders donut chart
            if (total > 0) ...[
              const Text('Order Status Breakdown',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 16),
              SizedBox(
                height: 220,
                child: Row(
                  children: [
                    Expanded(
                      child: PieChart(
                        PieChartData(
                          sections: [
                            if (processing > 0)
                              PieChartSectionData(
                                value: processing.toDouble(),
                                color: AppColors.warning,
                                title: '$processing',
                                titleStyle: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700),
                                radius: 70,
                              ),
                            if (delivering > 0)
                              PieChartSectionData(
                                value: delivering.toDouble(),
                                color: AppColors.statusOutForDelivery,
                                title: '$delivering',
                                titleStyle: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700),
                                radius: 70,
                              ),
                            if (delivered > 0)
                              PieChartSectionData(
                                value: delivered.toDouble(),
                                color: AppColors.success,
                                title: '$delivered',
                                titleStyle: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700),
                                radius: 70,
                              ),
                          ],
                          sectionsSpace: 3,
                          centerSpaceRadius: 40,
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Legend(color: AppColors.warning, label: 'Processing ($processing)'),
                        _Legend(color: AppColors.statusOutForDelivery,
                            label: 'Delivering ($delivering)'),
                        _Legend(color: AppColors.success, label: 'Delivered ($delivered)'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            // Daily revenue bar chart
            const Text('Order Volume',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: _RevenueBarChart(orders: orders),
            ),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;

  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}

class _RevenueBarChart extends StatelessWidget {
  final List<OrderModel> orders;

  const _RevenueBarChart({required this.orders});

  @override
  Widget build(BuildContext context) {
    // Group orders by day of week
    final Map<int, int> countByDay = {0: 0, 1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0};
    for (final o in orders) {
      final day = o.createdAt.weekday - 1; // 0=Mon, 6=Sun
      countByDay[day] = (countByDay[day] ?? 0) + 1;
    }

    final bars = List.generate(7, (i) => BarChartGroupData(
      x: i,
      barRods: [
        BarChartRodData(
          toY: countByDay[i]!.toDouble(),
          color: AppColors.primary,
          width: 20,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        ),
      ],
    ));

    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return BarChart(
      BarChartData(
        barGroups: bars,
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          drawVerticalLine: false,
          getDrawingHorizontalLine: (v) => FlLine(
            color: AppColors.divider,
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) => Text(
                days[v.toInt()],
                style: const TextStyle(fontSize: 11, color: AppColors.grey),
              ),
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (v, _) => Text(
                v.toInt().toString(),
                style: const TextStyle(fontSize: 10, color: AppColors.grey),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
