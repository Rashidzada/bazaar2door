import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../core/localization/app_localizations.dart';
import '../../providers/cart_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l.get('myCart')),
        actions: [
          if (cart.items.isNotEmpty)
            TextButton(
              onPressed: cart.clear,
              child: const Text('Clear', style: TextStyle(color: AppColors.error)),
            ),
        ],
      ),
      body: cart.items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.shopping_cart_outlined, size: 80, color: AppColors.grey),
                  const SizedBox(height: 16),
                  Text(l.get('emptyCart'),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  const Text('Add items to get started',
                      style: TextStyle(color: AppColors.grey)),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: cart.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final item = cart.items[i];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: SizedBox(
                                  width: 64,
                                  height: 64,
                                  child: item.product?.imageUrl != null &&
                                          item.product!.imageUrl!.isNotEmpty
                                      ? CachedNetworkImage(
                                          imageUrl: item.product!.imageUrl!,
                                          fit: BoxFit.cover)
                                      : Container(
                                          color: AppColors.surfaceLight,
                                          child: const Icon(Icons.shopping_bag,
                                              color: AppColors.grey)),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.product?.name ?? item.productId,
                                        style: const TextStyle(fontWeight: FontWeight.w600)),
                                    Text(
                                        'PKR ${item.product?.price.toStringAsFixed(0) ?? '0'}',
                                        style: const TextStyle(color: AppColors.primary)),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle_outline,
                                        color: AppColors.primary),
                                    onPressed: () =>
                                        context.read<CartProvider>().decreaseQuantity(item.productId),
                                  ),
                                  Text('${item.quantity}',
                                      style: const TextStyle(fontWeight: FontWeight.w700)),
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline,
                                        color: AppColors.primary),
                                    onPressed: item.product != null
                                        ? () => context.read<CartProvider>().addProduct(item.product!)
                                        : null,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, -2))],
                  ),
                  child: Column(
                    children: [
                      _SummaryRow(label: l.get('subtotal'), amount: cart.subtotal),
                      const SizedBox(height: 8),
                      _SummaryRow(label: l.get('deliveryFee'), amount: cart.deliveryFee),
                      const Divider(height: 20),
                      _SummaryRow(
                          label: l.get('total'),
                          amount: cart.total,
                          isTotal: true),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.checkout),
                        child: Text(l.get('proceedToCheckout')),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final double amount;
  final bool isTotal;

  const _SummaryRow({required this.label, required this.amount, this.isTotal = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
                fontSize: isTotal ? 16 : 14)),
        Text('PKR ${amount.toStringAsFixed(0)}',
            style: TextStyle(
                fontWeight: isTotal ? FontWeight.w700 : FontWeight.w600,
                color: isTotal ? AppColors.primary : null,
                fontSize: isTotal ? 16 : 14)),
      ],
    );
  }
}
