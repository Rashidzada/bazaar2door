import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../core/localization/app_localizations.dart';
import '../../data/models/product_model.dart';
import '../../providers/cart_provider.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final product = ModalRoute.of(context)!.settings.arguments as ProductModel;
    final l = AppLocalizations.of(context);
    final cart = context.watch<CartProvider>();
    final qty = cart.quantityOf(product.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: product.imageUrl != null && product.imageUrl!.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: product.imageUrl!,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) =>
                          Container(color: AppColors.surfaceLight,
                              child: const Icon(Icons.shopping_bag, size: 80, color: AppColors.grey)),
                    )
                  : Container(
                      color: AppColors.surfaceLight,
                      child: const Icon(Icons.shopping_bag, size: 80, color: AppColors.grey),
                    ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(product.name,
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.w700)),
                      ),
                      Text('PKR ${product.price.toStringAsFixed(0)}',
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: product.isActive
                          ? AppColors.success.withOpacity(0.1)
                          : AppColors.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      product.isActive ? l.get('inStock') : l.get('outOfStock'),
                      style: TextStyle(
                          color: product.isActive ? AppColors.success : AppColors.error,
                          fontWeight: FontWeight.w600,
                          fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (product.description != null && product.description!.isNotEmpty) ...[
                    Text(l.get('description'),
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    const SizedBox(height: 8),
                    Text(product.description!,
                        style: const TextStyle(color: AppColors.grey, height: 1.5)),
                  ],
                  const SizedBox(height: 32),
                  qty > 0
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              onPressed: () =>
                                  context.read<CartProvider>().decreaseQuantity(product.id),
                              icon: const Icon(Icons.remove_circle, color: AppColors.primary, size: 36),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: Text('$qty',
                                  style: const TextStyle(
                                      fontSize: 22, fontWeight: FontWeight.w700)),
                            ),
                            IconButton(
                              onPressed: () =>
                                  context.read<CartProvider>().addProduct(product),
                              icon: const Icon(Icons.add_circle, color: AppColors.primary, size: 36),
                            ),
                          ],
                        )
                      : ElevatedButton.icon(
                          onPressed: product.isActive
                              ? () => context.read<CartProvider>().addProduct(product)
                              : null,
                          icon: const Icon(Icons.add_shopping_cart),
                          label: Text(l.get('addToCart')),
                        ),
                  if (qty > 0) ...[
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () => Navigator.pushNamed(context, AppRoutes.cartScreen),
                      child: Text(l.get('myCart')),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
