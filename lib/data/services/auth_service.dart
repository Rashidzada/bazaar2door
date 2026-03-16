import 'package:firebase_auth/firebase_auth.dart';
import 'user_service.dart';
import '../models/user_model.dart';

class AuthService {
  FirebaseAuth get _auth => FirebaseAuth.instance;
  final UserService _userService = UserService();

  User? get currentFirebaseUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserModel?> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (cred.user == null) return null;
    return _userService.getUser(cred.user!.uid);
  }

  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = UserModel(
      id: cred.user!.uid,
      name: name,
      email: email,
      passwordHash: '',
      phone: phone,
      role: role,
      createdAt: DateTime.now(),
      synced: true,
    );
    await _userService.createUser(user);
    return user;
  }

  Future<UserModel?> getUserData(String uid) => _userService.getUser(uid);

  Future<void> signOut() => _auth.signOut();

  Future<void> sendPasswordResetEmail(String email) =>
      _auth.sendPasswordResetEmail(email: email);
}
