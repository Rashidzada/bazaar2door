import 'package:flutter/material.dart';
import '../data/services/order_service.dart';
import '../data/models/order_model.dart';
import '../data/models/user_model.dart';

class OrderProvider extends ChangeNotifier {
  final OrderService _orderService = OrderService();

  List<OrderModel> _orders = [];
  bool _loading = false;
  String? _error;

  List<OrderModel> get orders => _orders;
  bool get loading => _loading;
  String? get error => _error;

  void updateUser(UserModel? user) {
    if (user != null) _subscribeOrders(user);
  }

  void _subscribeOrders(UserModel user) {
    if (user.role == 'admin') {
      _orderService.getAllOrders().listen((list) {
        _orders = list;
        notifyListeners();
      });
    } else if (user.role == 'driver') {
      _orderService.getOrdersByDriver(user.id).listen((list) {
        _orders = list;
        notifyListeners();
      });
    } else {
      _orderService.getOrdersByUser(user.id).listen((list) {
        _orders = list;
        notifyListeners();
      });
    }
  }

  Future<String?> placeOrder(OrderModel order) async {
    _loading = true;
    notifyListeners();
    try {
      final id = await _orderService.createOrder(order);
      _loading = false;
      notifyListeners();
      return id;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return null;
    }
  }

  Future<void> updateStatus(String orderId, String status) async {
    try {
      await _orderService.updateStatus(orderId, status);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> assignDriver(String orderId, String driverUid) async {
    try {
      await _orderService.assignDriver(orderId, driverUid);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Stream<OrderModel?> watchOrder(String orderId) =>
      _orderService.getOrder(orderId);

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
