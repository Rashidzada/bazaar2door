import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../core/localization/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final orders = context.watch<OrderProvider>();
    final auth = context.watch<AuthProvider>();

    final total = orders.orders.length;
    final pending = orders.orders.where((o) => o.status == 'Processing').length;
    final delivering = orders.orders.where((o) => o.status == 'Out for Delivery').length;
    final revenue = orders.orders
        .where((o) => o.status == 'Delivered')
        .fold<double>(0, (sum, o) => sum + o.totalPrice);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.get('adminDashboard')),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<AuthProvider>().signOut();
              if (!context.mounted) return;
              Navigator.pushReplacementNamed(context, AppRoutes.login);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Welcome, ${auth.user?.name ?? 'Admin'}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            // Stats grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                _StatCard(
                  label: l.get('totalOrders'),
                  value: '$total',
                  icon: Icons.receipt_long,
                  color: AppColors.secondary,
                ),
                _StatCard(
                  label: l.get('pendingOrders'),
                  value: '$pending',
                  icon: Icons.pending_actions,
                  color: AppColors.warning,
                ),
                _StatCard(
                  label: 'Delivering',
                  value: '$delivering',
                  icon: Icons.delivery_dining,
                  color: AppColors.statusOutForDelivery,
                ),
                _StatCard(
                  label: l.get('totalRevenue'),
                  value: 'PKR ${revenue.toStringAsFixed(0)}',
                  icon: Icons.attach_money,
                  color: AppColors.success,
                  smallValue: true,
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Quick Actions',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 12),
            _ActionTile(
              icon: Icons.receipt_long_outlined,
              label: l.get('manageOrders'),
              subtitle: '$total orders total',
              onTap: () => Navigator.pushNamed(context, AppRoutes.adminOrders),
            ),
            _ActionTile(
              icon: Icons.inventory_2_outlined,
              label: l.get('manageProducts'),
              onTap: () => Navigator.pushNamed(context, AppRoutes.adminProducts),
            ),
            _ActionTile(
              icon: Icons.people_outlined,
              label: l.get('manageUsers'),
              onTap: () => Navigator.pushNamed(context, AppRoutes.adminUsers),
            ),
            _ActionTile(
              icon: Icons.bar_chart_outlined,
              label: l.get('analytics'),
              onTap: () => Navigator.pushNamed(context, AppRoutes.adminAnalytics),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool smallValue;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.smallValue = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const Spacer(),
          Text(value,
              style: TextStyle(
                  fontSize: smallValue ? 14 : 22,
                  fontWeight: FontWeight.w700,
                  color: color)),
          Text(label,
              style: const TextStyle(color: AppColors.grey, fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.primary),
        ),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: subtitle != null ? Text(subtitle!) : null,
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
