class ProductModel {
  final String id;
  final String name;
  final String category;
  final double price;
  final String? description;
  final String? imageUrl;
  final int stockCount;
  final bool isActive;
  final DateTime? createdAt;
  final bool synced;

  const ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.description,
    this.imageUrl,
    this.stockCount = 0,
    this.isActive = true,
    this.createdAt,
    this.synced = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'description': description,
      'image_url': imageUrl,
      'stock_count': stockCount,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt?.toIso8601String(),
      'synced': synced ? 1 : 0,
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as String,
      name: map['name'] as String,
      category: map['category'] as String,
      price: (map['price'] as num).toDouble(),
      description: map['description'] as String?,
      imageUrl: map['image_url'] as String?,
      stockCount: map['stock_count'] as int? ?? 0,
      isActive: (map['is_active'] as int? ?? 1) == 1,
      createdAt: map['created_at'] != null ? DateTime.tryParse(map['created_at'] as String) : null,
      synced: (map['synced'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'description': description,
      'imageUrl': imageUrl,
      'stockCount': stockCount,
      'isActive': isActive,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  factory ProductModel.fromFirestore(Map<String, dynamic> map, String docId) {
    return ProductModel(
      id: docId,
      name: map['name'] as String? ?? '',
      category: map['category'] as String? ?? '',
      price: (map['price'] as num? ?? 0).toDouble(),
      description: map['description'] as String?,
      imageUrl: map['imageUrl'] as String?,
      stockCount: map['stockCount'] as int? ?? 0,
      isActive: map['isActive'] as bool? ?? true,
      createdAt: map['createdAt'] != null ? DateTime.tryParse(map['createdAt'] as String) : null,
      synced: true,
    );
  }

  ProductModel copyWith({
    String? name,
    String? category,
    double? price,
    String? description,
    String? imageUrl,
    int? stockCount,
    bool? isActive,
    bool? synced,
  }) {
    return ProductModel(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      stockCount: stockCount ?? this.stockCount,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      synced: synced ?? this.synced,
    );
  }
}
