import '../models/order_model.dart';
import 'local_data_store.dart';

class OrderService {
  final LocalDataStore _store = LocalDataStore.instance;

  Future<String> createOrder(OrderModel order) => _store.createOrder(order);

  Future<void> updateStatus(String orderId, String status) =>
      _store.updateStatus(orderId, status);

  Future<void> assignDriver(String orderId, String driverUid) =>
      _store.assignDriver(orderId, driverUid);

  Stream<List<OrderModel>> getOrdersByUser(String userId) =>
      _store.watchOrdersByUser(userId);

  Stream<List<OrderModel>> getOrdersByDriver(String driverUid) =>
      _store.watchOrdersByDriver(driverUid);

  Stream<List<OrderModel>> getAllOrders() => _store.watchAllOrders();

  Stream<OrderModel?> getOrder(String orderId) => _store.watchOrder(orderId);
}
