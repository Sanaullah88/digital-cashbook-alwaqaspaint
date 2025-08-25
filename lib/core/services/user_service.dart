import 'dart:convert';
import 'package:digitalcashbook/data/models/user_model.dart';
import 'package:http/http.dart' as http;
import 'package:digitalcashbook/core/constants/api_constants.dart';

abstract class UserService {
  Future<AuthResponse> registerUser(
      String username, String password, String role);
}

class UserServiceImpl implements UserService {
  final http.Client _client;

  UserServiceImpl(this._client);

  @override
  Future<AuthResponse> registerUser(
      String username, String password, String role) async {
    final url = Uri.parse(ApiConstants.getAuthRegisterUrl());

    final response = await _client.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        // Add any additional headers used in Postman if applicable
      },
      body: jsonEncode({
        'username': username,
        'password': password,
        'role': role.toLowerCase(),
      }),
    );

    print('Response Status: ${response.statusCode}'); // Debug log
    print('Response Body: ${response.body}'); // Debug log

    if (response.statusCode == 200 || response.statusCode == 201) {
      try {
        final decodedResponse = jsonDecode(response.body);
        return AuthResponse.fromJson(decodedResponse);
      } catch (e) {
        print('JSON Decode Error: $e');
        throw Exception('Invalid response format: ${response.body}');
      }
    } else {
      print('Server Error Details: ${response.statusCode} - ${response.body}');
      throw Exception(
          'Failed to register user: ${response.statusCode} - ${response.body}');
    }
  }
}
