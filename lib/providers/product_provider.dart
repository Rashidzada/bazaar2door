import 'dart:async';

import 'package:flutter/material.dart';

import '../data/models/category_model.dart';
import '../data/models/product_model.dart';
import '../data/services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _service = ProductService();

  StreamSubscription<List<ProductModel>>? _productsSubscription;
  List<ProductModel> _products = [];
  String _selectedCategory = 'all';
  String _searchQuery = '';
  bool _loading = true;
  String? _error;

  List<ProductModel> get products => _products;
  List<ProductModel> get filteredProducts {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return _products;
    return _products.where((product) {
      final name = product.name.toLowerCase();
      final category = product.category.toLowerCase();
      final description = product.description?.toLowerCase() ?? '';
      return name.contains(query) ||
          category.contains(query) ||
          description.contains(query);
    }).toList();
  }
  List<CategoryModel> get categories => _service.categories;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get loading => _loading;
  String? get error => _error;

  ProductProvider() {
    _subscribe();
  }

  void _subscribe() {
    _loading = true;
    _error = null;
    _productsSubscription?.cancel();
    _productsSubscription = _service
        .getProducts(
          category: _selectedCategory == 'all' ? null : _selectedCategory,
        )
        .listen(
      (list) {
        _products = list;
        _loading = false;
        notifyListeners();
      },
      onError: (Object error) {
        _error = error.toString();
        _loading = false;
        notifyListeners();
      },
    );
  }

  void setCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    _subscribe();
    notifyListeners();
  }

  void setSearchQuery(String value) {
    final normalized = value.trimLeft();
    if (_searchQuery == normalized) return;
    _searchQuery = normalized;
    notifyListeners();
  }

  void clearSearch() {
    if (_searchQuery.isEmpty) return;
    _searchQuery = '';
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

  @override
  void dispose() {
    _productsSubscription?.cancel();
    super.dispose();
  }
}
