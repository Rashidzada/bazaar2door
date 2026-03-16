import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/utils/validators.dart';
import '../../data/models/order_model.dart';
import '../../data/models/order_item_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    if (user?.address != null) _addressCtrl.text = user!.address!;
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final cart = context.read<CartProvider>();
    final orders = context.read<OrderProvider>();

    final items = cart.items.map((ci) => OrderItemModel(
      id: const Uuid().v4(),
      orderId: '',
      productId: ci.productId,
      quantity: ci.quantity,
      priceAtTime: ci.product?.price ?? 0,
      productName: ci.product?.name,
    )).toList();

    final order = OrderModel(
      id: '',
      userId: auth.user!.id,
      totalPrice: cart.total,
      deliveryAddress: _addressCtrl.text.trim(),
      createdAt: DateTime.now(),
      items: items,
    );

    final orderId = await orders.placeOrder(order);
    if (!mounted) return;

    if (orderId != null) {
      cart.clear();
      Navigator.pushReplacementNamed(context, AppRoutes.orderTracking,
          arguments: orderId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Order placed successfully!'),
            backgroundColor: AppColors.success),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(orders.error ?? 'Failed to place order'),
            backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cart = context.watch<CartProvider>();
    final orders = context.watch<OrderProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(l.get('checkout'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.get('deliveryAddress'),
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Enter full delivery address',
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 40),
                    child: Icon(Icons.location_on_outlined),
                  ),
                ),
                validator: (v) => Validators.required(v, 'Address'),
              ),
              const SizedBox(height: 24),
              Text(l.get('paymentMethod'),
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.payments_outlined, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Text(l.get('cashOnDelivery'),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    const Spacer(),
                    const Icon(Icons.check_circle, color: AppColors.primary),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(l.get('orderSummary'),
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
              const SizedBox(height: 12),
              ...cart.items.map((item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${item.product?.name ?? item.productId} x${item.quantity}',
                            style: const TextStyle(color: AppColors.grey)),
                        Text('PKR ${item.totalPrice.toStringAsFixed(0)}'),
                      ],
                    ),
                  )),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Delivery Fee'),
                  Text('PKR ${cart.deliveryFee.toStringAsFixed(0)}'),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(l.get('total'),
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  Text('PKR ${cart.total.toStringAsFixed(0)}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: AppColors.primary)),
                ],
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: orders.loading ? null : _placeOrder,
                child: orders.loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(l.get('placeOrder')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
