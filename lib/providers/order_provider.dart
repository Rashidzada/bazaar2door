import 'dart:async';

import 'package:flutter/material.dart';

import '../data/models/order_model.dart';
import '../data/models/user_model.dart';
import '../data/services/order_service.dart';

class OrderProvider extends ChangeNotifier {
  final OrderService _orderService = OrderService();

  StreamSubscription<List<OrderModel>>? _ordersSubscription;
  List<OrderModel> _orders = [];
  bool _loading = false;
  String? _error;

  List<OrderModel> get orders => _orders;
  bool get loading => _loading;
  String? get error => _error;

  void updateUser(UserModel? user) {
    _ordersSubscription?.cancel();
    if (user == null) {
      _orders = [];
      _loading = false;
      notifyListeners();
      return;
    }
    _subscribeOrders(user);
  }

  void _subscribeOrders(UserModel user) {
    _loading = true;
    notifyListeners();

    Stream<List<OrderModel>> stream;
    if (user.role == 'admin') {
      stream = _orderService.getAllOrders();
    } else if (user.role == 'driver') {
      stream = _orderService.getOrdersByDriver(user.id);
    } else {
      stream = _orderService.getOrdersByUser(user.id);
    }

    _ordersSubscription = stream.listen(
      (list) {
        _orders = list;
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object error) {
        _error = error.toString();
        _loading = false;
        notifyListeners();
      },
    );
  }

  Future<String?> placeOrder(OrderModel order) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      return await _orderService.createOrder(order);
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _loading = false;
      notifyListeners();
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

  Stream<OrderModel?> watchOrder(String orderId) => _orderService.getOrder(orderId);

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _ordersSubscription?.cancel();
    super.dispose();
  }
}
