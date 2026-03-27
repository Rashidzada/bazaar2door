class OrderItemModel {
  final String id;
  final String orderId;
  final String productId;
  final int quantity;
  final double priceAtTime;
  final String? productName;
  final String? productImageUrl;

  const OrderItemModel({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.quantity,
    required this.priceAtTime,
    this.productName,
    this.productImageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'product_id': productId,
      'quantity': quantity,
      'price_at_time': priceAtTime,
      'product_name': productName,
      'product_image_url': productImageUrl,
    };
  }

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      id: map['id'] as String,
      orderId: map['order_id'] as String,
      productId: map['product_id'] as String,
      quantity: map['quantity'] as int,
      priceAtTime: (map['price_at_time'] as num).toDouble(),
      productName: map['product_name'] as String?,
      productImageUrl: map['product_image_url'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'orderId': orderId,
      'productId': productId,
      'quantity': quantity,
      'priceAtTime': priceAtTime,
      'productName': productName,
    };
  }

  factory OrderItemModel.fromFirestore(Map<String, dynamic> map) {
    return OrderItemModel(
      id: map['id'] as String? ?? '',
      orderId: map['orderId'] as String? ?? '',
      productId: map['productId'] as String? ?? '',
      quantity: map['quantity'] as int? ?? 1,
      priceAtTime: (map['priceAtTime'] as num? ?? 0).toDouble(),
      productName: map['productName'] as String?,
    );
  }

  double get totalPrice => priceAtTime * quantity;
}
