import 'dart:async';

import 'package:flutter/material.dart';

import '../data/models/user_model.dart';
import '../data/services/user_service.dart';

class UserProvider extends ChangeNotifier {
  final UserService _userService = UserService();

  StreamSubscription<List<UserModel>>? _allUsersSubscription;
  StreamSubscription<List<UserModel>>? _driversSubscription;
  UserModel? _currentUser;
  List<UserModel> _allUsers = [];
  List<UserModel> _drivers = [];
  bool _loading = false;

  UserModel? get currentUser => _currentUser;
  List<UserModel> get allUsers => _allUsers;
  List<UserModel> get drivers => _drivers;
  bool get loading => _loading;

  void updateUser(UserModel? user) {
    _currentUser = user;
    notifyListeners();
  }

  Future<void> loadAllUsers() async {
    _allUsersSubscription?.cancel();
    _allUsersSubscription = _userService.getUsers().listen((users) {
      _allUsers = users;
      notifyListeners();
    });
  }

  Future<void> loadDrivers() async {
    _driversSubscription?.cancel();
    _driversSubscription = _userService.getDrivers().listen((drivers) {
      _drivers = drivers;
      notifyListeners();
    });
  }

  Future<bool> updateProfile({
    required String uid,
    required String name,
    String? phone,
    String? address,
  }) async {
    _loading = true;
    notifyListeners();
    try {
      await _userService.updateUser(uid, {
        'name': name,
        if (phone != null) 'phone': phone,
        if (address != null) 'address': address,
      });
      if (_currentUser != null) {
        _currentUser = _currentUser!.copyWith(
          name: name,
          phone: phone,
          address: address,
        );
      }
      return true;
    } catch (_) {
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> changeRole(String uid, String role) async {
    await _userService.updateRole(uid, role);
  }

  @override
  void dispose() {
    _allUsersSubscription?.cancel();
    _driversSubscription?.cancel();
    super.dispose();
  }
}
