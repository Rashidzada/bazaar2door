import 'product_model.dart';

class CartItemModel {
  final String id;
  final String userId;
  final String productId;
  final int quantity;
  final DateTime? addedAt;
  ProductModel? product;

  CartItemModel({
    required this.id,
    required this.userId,
    required this.productId,
    required this.quantity,
    this.addedAt,
    this.product,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'product_id': productId,
      'quantity': quantity,
      'added_at': addedAt?.toIso8601String(),
    };
  }

  factory CartItemModel.fromMap(Map<String, dynamic> map) {
    return CartItemModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      productId: map['product_id'] as String,
      quantity: map['quantity'] as int? ?? 1,
      addedAt: map['added_at'] != null ? DateTime.tryParse(map['added_at'] as String) : null,
    );
  }

  CartItemModel copyWith({int? quantity, ProductModel? product}) {
    return CartItemModel(
      id: id,
      userId: userId,
      productId: productId,
      quantity: quantity ?? this.quantity,
      addedAt: addedAt,
      product: product ?? this.product,
    );
  }

  double get totalPrice => (product?.price ?? 0) * quantity;
}
