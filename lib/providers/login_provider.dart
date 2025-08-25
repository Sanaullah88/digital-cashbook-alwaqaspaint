import 'package:digitalcashbook/core/network/api_client.dart';
import 'package:digitalcashbook/data/models/login_response_model.dart';
import 'package:digitalcashbook/main.dart';
import 'package:digitalcashbook/routes/routes_names.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginProvider with ChangeNotifier {
  bool _isLoading = false;
  LoginResponse? _loginResponse;
  bool _isPasswordVisible = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  LoginResponse? get loginResponse => _loginResponse;
  bool get isPasswordVisible => _isPasswordVisible;
  String? get errorMessage => _errorMessage;

  final ApiClient _apiClient;

  LoginProvider({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<void> loginUser(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiClient.postData(
        'https://digital-cashbook.vercel.app/api/auth/login',
        {
          'username': email,
          'password': password,
        },
      );

      _loginResponse = LoginResponse.fromJson(response);

      if (_loginResponse!.success) {
        if (_loginResponse!.token == null || _loginResponse!.user == null) {
          throw Exception('Authentication data incomplete');
        }

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', _loginResponse!.token!);
        await prefs.setString('user_id', _loginResponse!.user!.id);
      } else {
        // Handle server-side validation errors
        _errorMessage =
            _loginResponse!.error ?? 'Please enter correct credentials';
        throw Exception(_errorMessage);
      }
    } on FormatException {
      _errorMessage = 'Invalid server response format';
    } on Exception catch (e) {
      _errorMessage = _errorMessage ?? 'Please enter correct credentials';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_id');
    debugPrint('Cleared auth_token and user_id during logout'); // Debug log
    _loginResponse = null;
    notifyListeners();
    MyApp.navigatorKey.currentState?.pushNamedAndRemoveUntil(
      AppRouteNames.login,
      (route) => false,
    );
  }
}
