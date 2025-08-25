import 'dart:io';
import 'package:digitalcashbook/core/constants/api_constants.dart';
import 'package:digitalcashbook/core/network/api_client.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:digitalcashbook/data/models/credit_model.dart';

class CreditService {
  final ApiClient _apiClient;
  String? _cachedToken;
  String? _cachedUserId;

  CreditService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<String?> _getAuthToken() async {
    if (_cachedToken != null) return _cachedToken;
    final prefs = await SharedPreferences.getInstance();
    _cachedToken = prefs.getString('auth_token');
    debugPrint('Retrieved auth token: ${_cachedToken != null ? '***' : null}');
    return _cachedToken;
  }

  Future<String?> _getUserId() async {
    if (_cachedUserId != null) return _cachedUserId;
    final prefs = await SharedPreferences.getInstance();
    _cachedUserId = prefs.getString('user_id');
    debugPrint('Retrieved user_id: ${_cachedUserId != null ? '***' : null}');
    return _cachedUserId;
  }

  Future<List<Credit>> fetchCredits() async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('No auth token found. Please log in.');
      }

      debugPrint('Fetching credits from: ${ApiConstants.getTransactionsUrl()}');
      final response = await _apiClient.get(
        ApiConstants.getTransactionsUrl(),
        headers: {'Authorization': 'Bearer $token'},
      );

      debugPrint('Raw API response in credit: $response');

      if (response is Map<String, dynamic>) {
        if (response['transactions'] is List) {
          return (response['transactions'] as List).map((json) {
            if (json is Map<String, dynamic>) {
              final credit = Credit.fromJson(json);
              debugPrint(
                  'Credit ID: ${credit.id}, Customer name IN CREDIT: ${credit.customerName}, Amount: ${credit.totalAmount}');
              return Credit.fromJson(json);
            } else {
              debugPrint('Invalid transaction item: $json');
              throw Exception('Invalid transaction format: $json');
            }
          }).toList();
        } else if (response['transaction'] is Map<String, dynamic>) {
          return [
            Credit.fromJson(response['transaction'] as Map<String, dynamic>)
          ];
        } else {
          throw Exception('Unexpected response format: $response');
        }
      } else {
        throw Exception('Response is not a map: $response');
      }
    } catch (e) {
      debugPrint('Error fetching credits: $e');
      rethrow;
    }
  }

  Future<void> addCredit({
    required double totalAmount,
    required double receivable,
    required String description,
    required String type,
    required String category,
    required String date,
    required String customerName,
    String? customerId,
    File? image,
    required bool isRecurring,
    String transactionType = 'receivable',
    String? dueDate,
  }) async {
    const int maxRetries = 3;
    int attempt = 0;

    while (attempt < maxRetries) {
      try {
        final token = await _getAuthToken();
        final userId = await _getUserId();
        if (token == null) {
          throw Exception('No auth token found. Please log in.');
        }
        if (userId == null) {
          throw Exception('No user ID found. Please log in again.');
        }
        if (customerName.isEmpty) {
          throw Exception('Customer name is required.');
        }

        String? parsedDate;
        String? parsedDueDate;
        try {
          parsedDate = DateTime.parse(date).toUtc().toIso8601String();
          if (dueDate != null && dueDate.isNotEmpty) {
            parsedDueDate = DateTime.parse(dueDate).toUtc().toIso8601String();
          }
        } catch (e) {
          throw Exception('Invalid date format: $e');
        }

        final fields = {
          'totalAmount': totalAmount.toString(),
          'payable': '0',
          'receivable': receivable.toString(),
          'description': description.trim(),
          'type': type,
          'category': category,
          'date': parsedDate,
          'user': userId,
          'customerName': customerName,
          'isRecurring': isRecurring.toString().toLowerCase(),
          'transactionType': transactionType,
          if (customerId != null && customerId.isNotEmpty)
            'customerId': customerId,
          if (parsedDueDate != null) 'dueDate': parsedDueDate,
        };

        debugPrint('Sending addCredit request with fields: $fields');
        debugPrint('Image provided: ${image != null}');
        dynamic response;
        if (image != null) {
          response = await _apiClient.postMultipartData(
            ApiConstants.getTransactionsUrl(),
            fields,
            {'transactionImage': image},
            headers: {'Authorization': 'Bearer $token'},
          );
        } else {
          response = await _apiClient.postData(
            ApiConstants.getTransactionsUrl(),
            fields,
            headers: {'Authorization': 'Bearer $token'},
          );
        }

        debugPrint('addCredit response: $response');
        if (response is Map<String, dynamic> &&
            response['transaction'] != null) {
          return;
        }
        throw Exception(
            'Failed to add credit: ${response['message'] ?? 'Unknown error'}');
      } catch (e) {
        attempt++;
        if (attempt >= maxRetries ||
            !e.toString().contains('Server error: 500')) {
          debugPrint('Error in addCredit after $attempt attempts: $e');
          throw Exception('Failed to add credit: $e');
        }
        debugPrint('Retrying addCredit ($attempt/$maxRetries)...');
        await Future.delayed(const Duration(seconds: 2));
      }
    }
  }

  Future<void> updateCredit({
    required String id,
    required double totalAmount,
    required double receivable,
    required String description,
    required String type,
    required String category,
    required String date,
    required String customerName,
    String? customerId,
    File? image,
    required bool isRecurring,
    String transactionType = 'receivable',
    String? dueDate,
  }) async {
    try {
      final token = await _getAuthToken();
      final userId = await _getUserId();
      if (token == null) {
        throw Exception('No auth token found. Please log in.');
      }
      if (userId == null) {
        throw Exception('No user ID found. Please log in again.');
      }
      if (customerName.isEmpty) {
        throw Exception('Customer name is required.');
      }
      if (id.isEmpty) {
        throw Exception('Credit ID is required.');
      }

      String? parsedDate;
      String? parsedDueDate;
      try {
        parsedDate = DateTime.parse(date).toUtc().toIso8601String();
        if (dueDate != null && dueDate.isNotEmpty) {
          parsedDueDate = DateTime.parse(dueDate).toUtc().toIso8601String();
        }
      } catch (e) {
        throw Exception('Invalid date format: $e');
      }

      final fields = {
        'totalAmount': totalAmount.toString(),
        'payable': '0',
        'receivable': receivable.toString(),
        'description': description.trim(),
        'type': type,
        'category': category,
        'date': parsedDate,
        'user': userId,
        'customerName': customerName,
        'isRecurring': isRecurring.toString().toLowerCase(),
        'transactionType': transactionType,
        if (customerId != null && customerId.isNotEmpty)
          'customerId': customerId,
        if (parsedDueDate != null) 'dueDate': parsedDueDate,
      };

      debugPrint('Sending updateCredit request with fields: $fields');
      debugPrint('Image provided: ${image != null}');
      final baseUrl =
          ApiConstants.getTransactionsUrl().replaceAll(RegExp(r'/$'), '');
      final url = '$baseUrl/$id';
      final response = await _apiClient.putMultipartData(
        url,
        fields,
        image != null ? {'transactionImage': image} : null,
        headers: {'Authorization': 'Bearer $token'},
      );

      debugPrint('updateCredit response: $response');
      if (response is Map<String, dynamic> && response['_id'] != null) {
        return; // Success
      }
      throw Exception(
          'Failed to update credit: ${response['message'] ?? 'Unknown error'}');
    } catch (e) {
      debugPrint('Error in updateCredit: $e');
      rethrow;
    }
  }

  Future<void> deleteCredit({required String id}) async {
    const int maxRetries = 3;
    int attempt = 0;

    if (!RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(id)) {
      throw Exception('Invalid credit ID format: $id');
    }

    while (attempt < maxRetries) {
      try {
        final token = await _getAuthToken();
        if (token == null) {
          throw Exception('No auth token found. Please log in.');
        }
        if (id.isEmpty) {
          throw Exception('Credit ID is required.');
        }

        final baseUrl =
            ApiConstants.getTransactionsUrl().replaceAll(RegExp(r'/$'), '');
        final url = '$baseUrl/$id';
        debugPrint('Deleting credit with ID: $id');
        debugPrint('DELETE request URL: $url');
        debugPrint('Authorization header: Bearer $token');

        final response = await _apiClient.delete(
          url,
          headers: {'Authorization': 'Bearer $token'},
        );

        debugPrint('deleteCredit response: $response');
        if (response is Map<String, dynamic> &&
            response['message'] == 'Transaction deleted') {
          return;
        }
        throw Exception(
            'Failed to delete credit: ${response['message'] ?? 'Unknown error'}');
      } catch (e) {
        attempt++;
        debugPrint('Error in deleteCredit after $attempt attempts: $e');
        if (attempt >= maxRetries ||
            !e.toString().contains('Server error: 500')) {
          if (e.toString().contains('Resource not found') ||
              e.toString().contains('Cannot DELETE')) {
            throw Exception(
                'Credit not found. It may have been deleted or the ID is invalid.');
          }
          throw Exception('Failed to delete credit: $e');
        }
        debugPrint('Retrying deleteCredit ($attempt/$maxRetries)...');
        await Future.delayed(const Duration(seconds: 2));
      }
    }
  }
}
