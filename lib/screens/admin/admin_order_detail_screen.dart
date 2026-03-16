import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localizations.dart';
import '../../data/models/order_model.dart';
import '../../providers/order_provider.dart';
import '../../providers/user_provider.dart';
import '../../core/widgets/order_status_badge.dart';

class AdminOrderDetailScreen extends StatefulWidget {
  const AdminOrderDetailScreen({super.key});

  @override
  State<AdminOrderDetailScreen> createState() => _AdminOrderDetailScreenState();
}

class _AdminOrderDetailScreenState extends State<AdminOrderDetailScreen> {
  String? _selectedDriverUid;

  static const _statuses = ['Processing', 'Out for Delivery', 'Delivered'];

  @override
  void initState() {
    super.initState();
    context.read<UserProvider>().loadDrivers();
  }

  @override
  Widget build(BuildContext context) {
    final order = ModalRoute.of(context)!.settings.arguments as OrderModel;
    final l = AppLocalizations.of(context);
    final orderProv = context.watch<OrderProvider>();
    final userProv = context.watch<UserProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Order #${order.id.substring(0, 8).toUpperCase()}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Current Status',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        OrderStatusBadge(status: order.status),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text('Update Status',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: _statuses.map((s) => ChoiceChip(
                        label: Text(s, style: const TextStyle(fontSize: 12)),
                        selected: order.status == s,
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                            color: order.status == s ? Colors.white : null),
                        onSelected: (_) async {
                          await orderProv.updateStatus(order.id, s);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Status updated')),
                          );
                        },
                      )).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Assign driver
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.get('assignDriver'),
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 12),
                    if (userProv.drivers.isEmpty)
                      const Text('No drivers available',
                          style: TextStyle(color: AppColors.grey))
                    else
                      DropdownButtonFormField<String>(
                        value: _selectedDriverUid,
                        hint: Text(l.get('selectDriver')),
                        decoration: const InputDecoration(),
                        items: userProv.drivers
                            .map((d) => DropdownMenuItem(
                                  value: d.id,
                                  child: Text(d.name),
                                ))
                            .toList(),
                        onChanged: (v) => setState(() => _selectedDriverUid = v),
                      ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _selectedDriverUid == null
                          ? null
                          : () async {
                              await orderProv.assignDriver(
                                  order.id, _selectedDriverUid!);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Driver assigned!'),
                                    backgroundColor: AppColors.success),
                              );
                              Navigator.pop(context);
                            },
                      child: Text(l.get('assignDriver')),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Order Items',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 12),
                    ...order.items.map((item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('${item.productName ?? item.productId} x${item.quantity}'),
                              Text('PKR ${item.totalPrice.toStringAsFixed(0)}'),
                            ],
                          ),
                        )),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        Text('PKR ${order.totalPrice.toStringAsFixed(0)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
