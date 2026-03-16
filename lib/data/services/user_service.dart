import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class UserService {
  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('users');

  Future<void> createUser(UserModel user) =>
      _col.doc(user.id).set(user.toFirestore());

  Future<UserModel?> getUser(String uid) async {
    final doc = await _col.doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc.data()!, doc.id);
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) =>
      _col.doc(uid).update(data);

  Future<void> updateFcmToken(String uid, String token) =>
      _col.doc(uid).update({'fcmToken': token});

  Stream<List<UserModel>> getUsers() {
    return _col.snapshots().map((snap) =>
        snap.docs.map((d) => UserModel.fromFirestore(d.data(), d.id)).toList());
  }

  Stream<List<UserModel>> getDrivers() {
    return _col
        .where('role', isEqualTo: 'driver')
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => UserModel.fromFirestore(d.data(), d.id)).toList());
  }

  Future<void> updateRole(String uid, String role) =>
      _col.doc(uid).update({'role': role});
}
