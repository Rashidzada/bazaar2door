import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localizations.dart';
import '../../data/models/order_model.dart';
import '../../providers/order_provider.dart';
import '../../core/widgets/order_status_badge.dart';

class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orderId = ModalRoute.of(context)!.settings.arguments as String;
    final l = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.get('trackOrder')),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () => Navigator.pushNamed(context, '/chat', arguments: orderId),
          ),
        ],
      ),
      body: StreamBuilder<OrderModel?>(
        stream: context.read<OrderProvider>().watchOrder(orderId),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final order = snap.data;
          if (order == null) {
            return const Center(child: Text('Order not found'));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StatusTimeline(status: order.status),
                const SizedBox(height: 24),
                Card(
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
                        const Divider(height: 20),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined, color: AppColors.grey),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(order.deliveryAddress,
                                  style: const TextStyle(color: AppColors.grey)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text('${order.items.length} items',
                            style: const TextStyle(color: AppColors.grey)),
                        const SizedBox(height: 8),
                        ...order.items.map((item) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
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
          );
        },
      ),
    );
  }
}

class _StatusTimeline extends StatelessWidget {
  final String status;

  const _StatusTimeline({required this.status});

  static const _steps = ['Processing', 'Out for Delivery', 'Delivered'];

  int get _currentStep => _steps.indexOf(status).clamp(0, _steps.length - 1);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Order Status',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 20),
            Row(
              children: List.generate(_steps.length * 2 - 1, (i) {
                if (i.isOdd) {
                  final stepIndex = i ~/ 2;
                  return Expanded(
                    child: Container(
                      height: 3,
                      color: stepIndex < _currentStep
                          ? AppColors.primary
                          : AppColors.divider,
                    ),
                  );
                }
                final stepIndex = i ~/ 2;
                final isActive = stepIndex <= _currentStep;
                return Column(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isActive ? AppColors.primary : AppColors.divider,
                      ),
                      child: Icon(
                        stepIndex == 0
                            ? Icons.receipt_long
                            : stepIndex == 1
                                ? Icons.delivery_dining
                                : Icons.check,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _steps[stepIndex].split(' ').first,
                      style: TextStyle(
                          fontSize: 10,
                          color: isActive ? AppColors.primary : AppColors.grey,
                          fontWeight: isActive ? FontWeight.w600 : FontWeight.w400),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
