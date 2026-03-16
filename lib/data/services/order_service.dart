import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';

class OrderService {
  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('orders');

  Future<String> createOrder(OrderModel order) async {
    final doc = _col.doc();
    final newOrder = OrderModel(
      id: doc.id,
      userId: order.userId,
      totalPrice: order.totalPrice,
      status: 'Processing',
      deliveryAddress: order.deliveryAddress,
      createdAt: DateTime.now(),
      items: order.items,
      synced: true,
    );
    await doc.set(newOrder.toFirestore());
    return doc.id;
  }

  Future<void> updateStatus(String orderId, String status) =>
      _col.doc(orderId).update({'status': status, 'updatedAt': DateTime.now().toIso8601String()});

  Future<void> assignDriver(String orderId, String driverUid) =>
      _col.doc(orderId).update({'driverUid': driverUid, 'status': 'Out for Delivery'});

  Stream<List<OrderModel>> getOrdersByUser(String userId) {
    return _col
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(_toList);
  }

  Stream<List<OrderModel>> getOrdersByDriver(String driverUid) {
    return _col
        .where('driverUid', isEqualTo: driverUid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(_toList);
  }

  Stream<List<OrderModel>> getAllOrders() {
    return _col
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(_toList);
  }

  Stream<OrderModel?> getOrder(String orderId) {
    return _col.doc(orderId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return OrderModel.fromFirestore(doc.data()!, doc.id);
    });
  }

  List<OrderModel> _toList(QuerySnapshot<Map<String, dynamic>> snap) =>
      snap.docs.map((d) => OrderModel.fromFirestore(d.data(), d.id)).toList();
}
