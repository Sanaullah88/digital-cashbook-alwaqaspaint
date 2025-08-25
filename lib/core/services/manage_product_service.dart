import 'dart:convert';
import 'package:digitalcashbook/core/network/api_client.dart';
import 'package:digitalcashbook/core/constants/api_constants.dart';
import 'package:digitalcashbook/data/models/manage_product_model.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ManageProductService {
  final ApiClient _apiClient;
  String? _cachedToken;

  ManageProductService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<String?> _getAuthToken() async {
    if (_cachedToken != null) return _cachedToken;
    final prefs = await SharedPreferences.getInstance();
    _cachedToken = prefs.getString('auth_token');
    debugPrint('Retrieved auth token: ${_cachedToken != null ? '***' : null}');
    return _cachedToken;
  }

  Future<List<Product>> fetchProducts({
    String search = '',
    int page = 1,
    int limit = 10,
  }) async {
    final url = ApiConstants.getProductsUrl(
      search: search,
      page: page,
      limit: limit,
    );

    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await _apiClient.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('Parsed response: $response');

      // Since ApiClient returns parsed JSON (Map or List) or {'success': true}
      if (response is Map<String, dynamic>) {
        if (response.containsKey('products')) {
          final productsJson = response['products'];
          if (productsJson is List<dynamic>) {
            return productsJson.map((json) {
              if (json is Map<String, dynamic>) {
                return Product.fromJson(json);
              } else {
                throw Exception(
                    'Invalid product data: Expected Map, got ${json.runtimeType}');
              }
            }).toList();
          } else {
            throw Exception(
                'Invalid API response: "products" is not a List, got ${productsJson.runtimeType}');
          }
        } else {
          throw Exception('Invalid API response: Missing "products" key');
        }
      } else {
        throw Exception(
            'Invalid API response: Expected Map, got ${response.runtimeType}');
      }
    } catch (e) {
      debugPrint('Error in fetchProducts: $e');
      throw Exception('Error fetching products: $e');
    }
  }
}
