import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:badges/badges.dart' as badges;
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../core/localization/app_localizations.dart';
import '../../data/models/product_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    final cart = context.watch<CartProvider>();
    final products = context.watch<ProductProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.get('appName'),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            Text(auth.user?.name ?? '',
                style: const TextStyle(fontSize: 12, color: AppColors.grey)),
          ],
        ),
        actions: [
          badges.Badge(
            badgeContent: Text('${cart.itemCount}',
                style: const TextStyle(color: Colors.white, fontSize: 10)),
            showBadge: cart.itemCount > 0,
            child: IconButton(
              icon: const Icon(Icons.shopping_cart_outlined),
              onPressed: () => Navigator.pushNamed(context, AppRoutes.cartScreen),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: GestureDetector(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: AppColors.grey),
                    const SizedBox(width: 8),
                    Text(l.get('searchHint'),
                        style: const TextStyle(color: AppColors.grey)),
                  ],
                ),
              ),
            ),
          ),
          // Categories
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: products.categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final cat = products.categories[i];
                final selected = products.selectedCategory == cat.id;
                return ChoiceChip(
                  label: Text(cat.name),
                  avatar: Icon(cat.icon, size: 16),
                  selected: selected,
                  onSelected: (_) => products.setCategory(cat.id),
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(color: selected ? Colors.white : null),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          // Products grid
          Expanded(
            child: products.loading
                ? const Center(child: CircularProgressIndicator())
                : products.products.isEmpty
                    ? Center(child: Text(l.get('allProducts')))
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.75,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: products.products.length,
                        itemBuilder: (_, i) =>
                            _ProductCard(product: products.products[i]),
                      ),
          ),
        ],
      ),
      bottomNavigationBar: _BottomNav(currentIndex: 0),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final ProductModel product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final qty = cart.quantityOf(product.id);

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppRoutes.productDetail,
          arguments: product),
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: product.imageUrl!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        placeholder: (_, __) =>
                            const Center(child: CircularProgressIndicator()),
                        errorWidget: (_, __, ___) =>
                            const Icon(Icons.image_not_supported, size: 40),
                      )
                    : Container(
                        color: AppColors.surfaceLight,
                        child: const Center(
                            child: Icon(Icons.shopping_bag, size: 40, color: AppColors.grey)),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  Text('PKR ${product.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                          color: AppColors.primary, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  qty > 0
                      ? Row(
                          children: [
                            InkWell(
                              onTap: () =>
                                  context.read<CartProvider>().decreaseQuantity(product.id),
                              child: const Icon(Icons.remove_circle_outline, color: AppColors.primary),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Text('$qty',
                                  style: const TextStyle(fontWeight: FontWeight.w700)),
                            ),
                            InkWell(
                              onTap: () =>
                                  context.read<CartProvider>().addProduct(product),
                              child: const Icon(Icons.add_circle_outline, color: AppColors.primary),
                            ),
                          ],
                        )
                      : SizedBox(
                          width: double.infinity,
                          height: 30,
                          child: ElevatedButton(
                            onPressed: () =>
                                context.read<CartProvider>().addProduct(product),
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                            ),
                            child: const Text('Add', style: TextStyle(fontSize: 12)),
                          ),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int currentIndex;

  const _BottomNav({required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: (i) {
        switch (i) {
          case 0:
            if (currentIndex != 0) Navigator.pushReplacementNamed(context, AppRoutes.home);
            break;
          case 1:
            Navigator.pushNamed(context, AppRoutes.cartScreen);
            break;
          case 2:
            Navigator.pushNamed(context, AppRoutes.orderHistory);
            break;
          case 3:
            Navigator.pushNamed(context, AppRoutes.profileScreen);
            break;
        }
      },
      items: [
        BottomNavigationBarItem(icon: const Icon(Icons.home_outlined), label: l.get('home')),
        BottomNavigationBarItem(icon: const Icon(Icons.shopping_cart_outlined), label: l.get('cart')),
        BottomNavigationBarItem(icon: const Icon(Icons.receipt_long_outlined), label: l.get('orders')),
        BottomNavigationBarItem(icon: const Icon(Icons.person_outlined), label: l.get('profile')),
      ],
    );
  }
}
