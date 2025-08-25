// user_list_service_impl.dart
import 'dart:convert';
import 'package:digitalcashbook/data/models/user_list_model.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:digitalcashbook/core/constants/api_constants.dart';

abstract class UserListService {
  Future<UserListResponse> fetchUsers(String token);
  Future<void> deleteUser(String userId, String token); // New method
  Future<void> editUser(String userId, String username, String? password,
      String role, String token); // New method
}

class UserListServiceImpl implements UserListService {
  final http.Client _client;

  UserListServiceImpl(this._client);

  @override
  Future<UserListResponse> fetchUsers(String token) async {
    if (token.isEmpty) {
      throw Exception('Authentication token is required');
    }

    debugPrint('Fetching users with token: $token');

    final url = Uri.parse('${ApiConstants.baseUrl}users');

    final response = await _client.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    debugPrint('Response status: ${response.statusCode}');
    debugPrint('Response body: ${response.body}');
    // Check if the response is successful
    if (response.statusCode == 200) {
      try {
        final List<dynamic> userList = jsonDecode(response.body);
        return UserListResponse(
            users:
                userList.map((item) => UserListItem.fromJson(item)).toList());
      } catch (e) {
        throw Exception('Failed to parse user data: ${e.toString()}');
      }
    } else if (response.statusCode == 401) {
      throw Exception('Session expired. Please login again.');
    } else {
      throw Exception('Failed to fetch users: ${response.statusCode}');
    }
  }

  @override
  Future<void> deleteUser(String userId, String token) async {
    final url = Uri.parse('${ApiConstants.baseUrl}users/$userId');

    final response = await _client.delete(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      try {
        final responseBody = jsonDecode(response.body);
        if (responseBody['message'] == 'User deleted') {
          return;
        } else {
          throw Exception('Unexpected response: ${response.body}');
        }
      } catch (e) {
        throw Exception('Failed to parse delete response: ${e.toString()}');
      }
    } else if (response.statusCode == 401) {
      throw Exception('Session expired. Please login again.');
    } else {
      throw Exception('Failed to delete user: ${response.statusCode}');
    }
  }

  @override
  Future<void> editUser(String userId, String username, String? password,
      String role, String token) async {
    final url = Uri.parse('${ApiConstants.baseUrl}users/$userId');

    final body = {
      'username': username,
      if (password != null && password.isNotEmpty) 'password': password,
      'role': role,
    };

    final response = await _client.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      try {
        final responseBody = jsonDecode(response.body);
        // Expecting a user object with _id, username, role, createdAt, __v
        if (responseBody['_id'] == userId) {
          return; // Success, user updated
        } else {
          throw Exception('Unexpected response: ${response.body}');
        }
      } catch (e) {
        throw Exception('Failed to parse update response: ${e.toString()}');
      }
    } else if (response.statusCode == 401) {
      throw Exception('Session expired. Please login again.');
    } else {
      throw Exception('Failed to update user: ${response.statusCode}');
    }
  }
}
