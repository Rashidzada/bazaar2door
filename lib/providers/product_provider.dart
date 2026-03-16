import 'package:flutter/material.dart';
import '../data/services/product_service.dart';
import '../data/models/product_model.dart';
import '../data/models/category_model.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _service = ProductService();

  List<ProductModel> _products = [];
  String _selectedCategory = 'all';
  bool _loading = false;
  String? _error;

  List<ProductModel> get products => _products;
  List<CategoryModel> get categories => _service.categories;
  String get selectedCategory => _selectedCategory;
  bool get loading => _loading;
  String? get error => _error;

  ProductProvider() {
    _subscribe();
  }

  void _subscribe() {
    try {
      _service.getProducts(category: _selectedCategory == 'all' ? null : _selectedCategory)
          .listen((list) {
        _products = list;
        notifyListeners();
      }, onError: (e) {
        _error = e.toString();
        notifyListeners();
      });
    } catch (e) {
      _error = e.toString();
    }
  }

  void setCategory(String category) {
    _selectedCategory = category;
    _subscribe();
    notifyListeners();
  }

  Future<String?> addProduct(ProductModel product) async {
    try {
      return await _service.addProduct(product);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<void> updateProduct(String id, Map<String, dynamic> data) async {
    try {
      await _service.updateProduct(id, data);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      await _service.deleteProduct(id);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Stream<List<ProductModel>> getAllProducts() => _service.getAllProducts();
}
