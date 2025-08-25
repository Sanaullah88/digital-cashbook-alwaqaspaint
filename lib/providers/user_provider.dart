import 'package:digitalcashbook/core/services/user_service.dart';
import 'package:digitalcashbook/data/models/user_model.dart';
import 'package:flutter/material.dart';

class UserViewModel with ChangeNotifier {
  final UserService _repository;
  List<User> _users = [];
  bool _isLoading = false;
  String? _errorMessage;

  UserViewModel(this._repository);

  List<User> get users => _users;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> registerUser(
      String username, String password, String role) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final authResponse =
          await _repository.registerUser(username, password, role);
      _users.add(authResponse.user); // Ensure authResponse.user is a User
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Registration failed: ${e.toString()}';
      notifyListeners();
    }
  }
}
