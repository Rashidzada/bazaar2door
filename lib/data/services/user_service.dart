import '../models/user_model.dart';
import 'local_data_store.dart';

class UserService {
  final LocalDataStore _store = LocalDataStore.instance;

  Future<void> createUser(UserModel user) => _store.upsertUser(user);

  Future<UserModel?> getUser(String uid) => _store.getUser(uid);

  Future<void> updateUser(String uid, Map<String, dynamic> data) =>
      _store.updateUser(uid, data);

  Future<void> updateFcmToken(String uid, String token) =>
      _store.updateFcmToken(uid, token);

  Stream<List<UserModel>> getUsers() => _store.watchUsers();

  Stream<List<UserModel>> getDrivers() => _store.watchDrivers();

  Future<void> updateRole(String uid, String role) =>
      _store.updateRole(uid, role);
}
