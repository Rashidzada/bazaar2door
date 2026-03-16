import 'package:flutter/material.dart';
import '../data/models/cart_item_model.dart';
import '../data/models/product_model.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItemModel> _items = [];

  List<CartItemModel> get items => List.unmodifiable(_items);
  int get itemCount => _items.fold(0, (sum, i) => sum + i.quantity);
  double get subtotal => _items.fold(0, (sum, i) => sum + i.totalPrice);
  double get deliveryFee => _items.isEmpty ? 0 : 50.0;
  double get total => subtotal + deliveryFee;

  void addProduct(ProductModel product) {
    final idx = _items.indexWhere((i) => i.productId == product.id);
    if (idx >= 0) {
      _items[idx] = _items[idx].copyWith(quantity: _items[idx].quantity + 1);
    } else {
      _items.add(CartItemModel(
        id: product.id,
        userId: '',
        productId: product.id,
        quantity: 1,
        product: product,
      ));
    }
    notifyListeners();
  }

  void removeProduct(String productId) {
    _items.removeWhere((i) => i.productId == productId);
    notifyListeners();
  }

  void decreaseQuantity(String productId) {
    final idx = _items.indexWhere((i) => i.productId == productId);
    if (idx < 0) return;
    if (_items[idx].quantity <= 1) {
      _items.removeAt(idx);
    } else {
      _items[idx] = _items[idx].copyWith(quantity: _items[idx].quantity - 1);
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  int quantityOf(String productId) {
    final idx = _items.indexWhere((i) => i.productId == productId);
    return idx >= 0 ? _items[idx].quantity : 0;
  }
}
