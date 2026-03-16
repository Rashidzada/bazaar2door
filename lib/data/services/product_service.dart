import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';

class ProductService {
  CollectionReference<Map<String, dynamic>> get _products =>
      FirebaseFirestore.instance.collection('products');

  // Categories use local icons — not stored in Firestore
  List<CategoryModel> get categories => CategoryModel.defaults;

  Stream<List<ProductModel>> getProducts({String? category}) {
    Query<Map<String, dynamic>> q = _products.where('isActive', isEqualTo: true);
    if (category != null && category != 'all') {
      q = q.where('category', isEqualTo: category);
    }
    return q.snapshots().map((snap) =>
        snap.docs.map((d) => ProductModel.fromFirestore(d.data(), d.id)).toList());
  }

  Stream<List<ProductModel>> getAllProducts() {
    return _products.snapshots().map((snap) =>
        snap.docs.map((d) => ProductModel.fromFirestore(d.data(), d.id)).toList());
  }

  Future<String> addProduct(ProductModel product) async {
    final doc = _products.doc();
    final p = ProductModel(
      id: doc.id,
      name: product.name,
      category: product.category,
      price: product.price,
      description: product.description,
      imageUrl: product.imageUrl,
      stockCount: product.stockCount,
      isActive: product.isActive,
      createdAt: DateTime.now(),
      synced: true,
    );
    await doc.set(p.toFirestore());
    return doc.id;
  }

  Future<void> updateProduct(String id, Map<String, dynamic> data) =>
      _products.doc(id).update(data);

  Future<void> deleteProduct(String id) => _products.doc(id).delete();

  Future<void> seedSampleProducts() async {
    final samples = [
      ProductModel(id: '', name: 'Rice 5kg', category: 'groceries', price: 550, stockCount: 100, isActive: true, synced: true),
      ProductModel(id: '', name: 'Cooking Oil 1L', category: 'groceries', price: 320, stockCount: 50, isActive: true, synced: true),
      ProductModel(id: '', name: 'Soap Bar', category: 'personal_care', price: 80, stockCount: 200, isActive: true, synced: true),
      ProductModel(id: '', name: 'Detergent 1kg', category: 'cleaning', price: 180, stockCount: 75, isActive: true, synced: true),
    ];
    for (final p in samples) {
      await addProduct(p);
    }
  }
}
