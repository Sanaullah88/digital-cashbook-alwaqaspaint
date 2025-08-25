import 'dart:convert';
import 'package:digitalcashbook/core/network/api_client.dart';
import 'package:digitalcashbook/data/models/manage_item_model.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ManageItemService {
  final String _baseUrl = 'https://digital-cashbook.vercel.app/api/items';
  final ApiClient _apiClient;
  String? _cachedToken;

  ManageItemService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<String?> _getAuthToken() async {
    if (_cachedToken != null) return _cachedToken;
    final prefs = await SharedPreferences.getInstance();
    _cachedToken = prefs.getString('auth_token');
    debugPrint('Retrieved auth token: ${_cachedToken != null ? '***' : null}');
    return _cachedToken;
  }

  Future<List<ManageItemModel>> fetchItems(int page, int limit) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await http.get(
        Uri.parse('$_baseUrl?page=$page&limit=$limit'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List items = data['items'];
        return items.map((item) => ManageItemModel.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load items: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching items: $e');
    }
  }
}
