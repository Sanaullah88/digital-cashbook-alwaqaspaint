// user_list_view_model.dart
import 'package:digitalcashbook/core/services/user_list_service.dart';
import 'package:digitalcashbook/core/utils/helpers.dart';
import 'package:digitalcashbook/data/models/user_list_model.dart'; // Import for StringExtension
import 'package:flutter/material.dart';

class UserListViewModel with ChangeNotifier {
  final UserListService _service;
  List<UserListItem> _users = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  UserListViewModel(this._service);
  List<UserListItem> get filteredUsers => _searchQuery.isEmpty
      ? _users
      : _users
          .where((user) =>
              user.username.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
  List<UserListItem> get users => _users;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> fetchUsers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await AuthHelper.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final userListResponse = await _service.fetchUsers(token);
      _users = userListResponse.users;
    } catch (e) {
      _errorMessage = e.toString();
      if (e.toString().contains('Session expired')) {
        await AuthHelper.clearToken();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteUser(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await AuthHelper.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      await _service.deleteUser(userId, token);
      _users.removeWhere((user) => user.id == userId);
    } catch (e) {
      _errorMessage = e.toString();
      if (e.toString().contains('Session expired')) {
        await AuthHelper.clearToken();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> editUser(
      String userId, String username, String? password, String role) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await AuthHelper.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      await _service.editUser(userId, username, password, role, token);
      // Update the user in the local list
      _users = _users.map((user) {
        if (user.id == userId) {
          return UserListItem(
            id: user.id,
            username: username,
            role: role
                .capitalize(), // Uses StringExtension from user_list_model.dart
            createdAt: user.createdAt,
            version: user.version,
          );
        }
        return user;
      }).toList();
    } catch (e) {
      _errorMessage = e.toString();
      if (e.toString().contains('Session expired')) {
        await AuthHelper.clearToken();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void addUser(UserListItem user) {
    _users.add(user);
    notifyListeners();
  }
}
