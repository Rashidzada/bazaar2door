import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../core/localization/app_localizations.dart';
import '../../data/models/order_model.dart';
import '../../providers/order_provider.dart';
import '../../core/widgets/order_status_badge.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  String _filter = 'All';
  static const _filters = ['All', 'Processing', 'Out for Delivery', 'Delivered'];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final orders = context.watch<OrderProvider>();

    final filtered = _filter == 'All'
        ? orders.orders
        : orders.orders.where((o) => o.status == _filter).toList();

    return Scaffold(
      appBar: AppBar(title: Text(l.get('manageOrders'))),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ChoiceChip(
                label: Text(_filters[i]),
                selected: _filter == _filters[i],
                onSelected: (_) => setState(() => _filter = _filters[i]),
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                    color: _filter == _filters[i] ? Colors.white : null),
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text('No orders', style: TextStyle(color: AppColors.grey)))
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) => _AdminOrderCard(order: filtered[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _AdminOrderCard extends StatelessWidget {
  final OrderModel order;

  const _AdminOrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.pushNamed(context, AppRoutes.adminOrderDetail,
            arguments: order),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Order #${order.id.substring(0, 8).toUpperCase()}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  OrderStatusBadge(status: order.status),
                ],
              ),
              const SizedBox(height: 8),
              Text('Customer: ${order.customerName ?? order.userId.substring(0, 8)}',
                  style: const TextStyle(color: AppColors.grey, fontSize: 13)),
              Text('PKR ${order.totalPrice.toStringAsFixed(0)} • ${order.items.length} items',
                  style: const TextStyle(color: AppColors.grey, fontSize: 13)),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 14, color: AppColors.grey),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(order.deliveryAddress,
                        style: const TextStyle(color: AppColors.grey, fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
