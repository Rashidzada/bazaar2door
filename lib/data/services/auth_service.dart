import '../models/user_model.dart';
import 'local_data_store.dart';

class AuthService {
  final LocalDataStore _store = LocalDataStore.instance;

  Stream<UserModel?> get authStateChanges => _store.watchCurrentUser();

  Future<UserModel?> signIn(String email, String password) =>
      _store.signIn(email, password);

  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
  }) {
    return _store.signUp(
      name: name,
      email: email,
      password: password,
      phone: phone,
      role: role,
    );
  }

  Future<UserModel?> getUserData(String uid) => _store.getUser(uid);

  Future<void> signOut() => _store.signOut();

  Future<void> sendPasswordResetEmail(String email) =>
      _store.sendPasswordResetEmail(email);
}
