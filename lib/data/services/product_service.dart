import '../models/category_model.dart';
import '../models/product_model.dart';
import 'local_data_store.dart';

class ProductService {
  final LocalDataStore _store = LocalDataStore.instance;

  List<CategoryModel> get categories => CategoryModel.defaults;

  Stream<List<ProductModel>> getProducts({String? category}) =>
      _store.watchProducts(category: category);

  Stream<List<ProductModel>> getAllProducts() => _store.watchAllProducts();

  Future<String> addProduct(ProductModel product) => _store.addProduct(product);

  Future<void> updateProduct(String id, Map<String, dynamic> data) =>
      _store.updateProduct(id, data);

  Future<void> deleteProduct(String id) => _store.deleteProduct(id);

  Future<void> seedSampleProducts() => _store.seedSampleProducts();
}
