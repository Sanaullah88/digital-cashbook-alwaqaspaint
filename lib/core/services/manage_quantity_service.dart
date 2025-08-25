import 'dart:convert';
import 'package:digitalcashbook/core/constants/api_constants.dart';
import 'package:digitalcashbook/data/models/manage_quantity_model.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ManageQuantityService {
  String? _cachedToken;

  Future<String?> _getAuthToken() async {
    if (_cachedToken != null) return _cachedToken;
    final prefs = await SharedPreferences.getInstance();
    _cachedToken = prefs.getString('auth_token');
    debugPrint('Retrieved auth token: ${_cachedToken != null ? '***' : null}');
    return _cachedToken;
  }

  Future<Map<String, dynamic>> fetchItemsQuantity({
    required int page,
    required int limit,
  }) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await http.get(
        Uri.parse(ApiConstants.getItemsQuantity(page: page, limit: limit)),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      debugPrint(
          'API URL: ${ApiConstants.getItemsQuantity(page: page, limit: limit)}');
      debugPrint('Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        debugPrint("API Response in Manage Quantity Screen: $jsonResponse");

        final List<dynamic> data = jsonResponse['data'];
        final List<ManageQuantityModel> items =
            data.map((item) => ManageQuantityModel.fromJson(item)).toList();

        // Extract pagination info from response - matching your API structure
        final pagination = jsonResponse['pagination'] ?? {};
        final totalItems = pagination['totalItems'] ?? 0;
        final currentPage = pagination['currentPage'] ?? page;
        final totalPages = pagination['totalPages'] ?? 1;
        final limit = pagination['limit'] ?? 10;

        // Calculate hasNextPage based on current page and total pages
        final hasNextPage = currentPage < totalPages;

        debugPrint("=== Service Pagination Debug ===");
        debugPrint("totalItems: $totalItems");
        debugPrint("currentPage: $currentPage");
        debugPrint("totalPages: $totalPages");
        debugPrint("limit: $limit");
        debugPrint("hasNextPage: $hasNextPage");

        return {
          'items': items,
          'totalItems': totalItems,
          'currentPage': currentPage,
          'totalPages': totalPages,
          'hasNextPage': hasNextPage,
        };
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Invalid or expired token');
      } else {
        throw Exception('Failed to fetch items: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Service error: $e');
      throw Exception('Error fetching items: $e');
    }
  }
}
