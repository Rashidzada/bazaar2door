import 'order_item_model.dart';

class OrderModel {
  final String id;
  final String userId;
  final String? driverUid;
  final double totalPrice;
  final String status;
  final String deliveryAddress;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final List<OrderItemModel> items;
  final bool synced;
  String? customerName;
  String? customerEmail;

  OrderModel({
    required this.id,
    required this.userId,
    this.driverUid,
    required this.totalPrice,
    this.status = 'Processing',
    required this.deliveryAddress,
    required this.createdAt,
    this.updatedAt,
    this.items = const [],
    this.synced = false,
    this.customerName,
    this.customerEmail,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'driver_uid': driverUid,
      'total_price': totalPrice,
      'status': status,
      'delivery_address': deliveryAddress,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'synced': synced ? 1 : 0,
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      driverUid: map['driver_uid'] as String?,
      totalPrice: (map['total_price'] as num).toDouble(),
      status: map['status'] as String? ?? 'Processing',
      deliveryAddress: map['delivery_address'] as String? ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: map['updated_at'] != null ? DateTime.tryParse(map['updated_at'] as String) : null,
      synced: (map['synced'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'userId': userId,
      'driverUid': driverUid,
      'totalPrice': totalPrice,
      'status': status,
      'deliveryAddress': deliveryAddress,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'items': items.map((i) => i.toFirestore()).toList(),
    };
  }

  factory OrderModel.fromFirestore(Map<String, dynamic> map, String docId) {
    final rawItems = map['items'] as List<dynamic>? ?? [];
    return OrderModel(
      id: docId,
      userId: map['userId'] as String? ?? '',
      driverUid: map['driverUid'] as String?,
      totalPrice: (map['totalPrice'] as num? ?? 0).toDouble(),
      status: map['status'] as String? ?? 'Processing',
      deliveryAddress: map['deliveryAddress'] as String? ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null ? DateTime.tryParse(map['updatedAt'] as String) : null,
      items: rawItems.map((i) => OrderItemModel.fromFirestore(i as Map<String, dynamic>)).toList(),
      synced: true,
    );
  }

  OrderModel copyWith({
    String? driverUid,
    String? status,
    DateTime? updatedAt,
    bool? synced,
    List<OrderItemModel>? items,
    String? customerName,
    String? customerEmail,
  }) {
    return OrderModel(
      id: id,
      userId: userId,
      driverUid: driverUid ?? this.driverUid,
      totalPrice: totalPrice,
      status: status ?? this.status,
      deliveryAddress: deliveryAddress,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      items: items ?? this.items,
      synced: synced ?? this.synced,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
    );
  }
}
