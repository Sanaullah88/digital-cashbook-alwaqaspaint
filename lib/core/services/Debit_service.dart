import 'package:digitalcashbook/core/constants/api_constants.dart';
import 'package:digitalcashbook/core/network/api_client.dart';
import 'package:digitalcashbook/data/models/debit_model.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

class PaymentService {
  final ApiClient _apiClient;

  PaymentService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<String?> _getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    debugPrint('Retrieved auth token: $token');
    return token;
  }

  Future<String?> _getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    debugPrint('Retrieved user in PaymentService: $userId');
    return userId;
  }

  Future<List<PaymentModel>> getPayments() async {
    debugPrint('Fetching payments from API...');
    debugPrint('Using API client: $_apiClient');
    debugPrint('API URL: ${ApiConstants.getTransactionsUrl()}');

    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('No auth token found');
      }
      final response = await _apiClient.get(
        ApiConstants.getTransactionsUrl(),
        headers: {'Authorization': 'Bearer $token'},
      );
      debugPrint('Raw API response: $response');

      List<dynamic> data;
      if (response is List) {
        data = response;
      } else if (response is Map<String, dynamic>) {
        if (response.containsKey('transactions')) {
          data = response['transactions'] as List<dynamic>;
        } else if (response.containsKey('data')) {
          data = response['data'] as List<dynamic>;
        } else if (response.containsKey('transaction')) {
          data = [response['transaction']];
        } else {
          throw Exception('Unexpected response format: $response');
        }
      } else {
        throw Exception('Unexpected response type: $response');
      }

      final payments = data
          .where((item) => item is Map<String, dynamic>)
          .map((item) => PaymentModel.fromJson(item))
          .toList();

      if (payments.isEmpty) {
        debugPrint('No valid payments found in response');
      }
      debugPrint('Fetched ${payments.length} payments successfully');
      for (var payment in payments) {
        debugPrint(
            'Payment ID: ${payment.id}, Customer name: ${payment.customerName}, Amount: ${payment.totalAmount}, Image in debit: ${payment.image ?? 'null'}');
      }
      return payments;
    } catch (e) {
      debugPrint('Error fetching payments: $e');
      throw Exception('Failed to fetch payments: $e');
    }
  }

  Future<void> addPayment({
    required double totalAmount,
    required double payable,
    required String description,
    required String type,
    required String category,
    required String date,
    required String customerName,
    String? customerId,
    File? image,
    required bool isRecurring,
    String transactionType = 'payable',
    String? dueDate,
  }) async {
    try {
      final token = await _getAuthToken();
      final userId = await _getUserId();
      if (token == null) {
        throw Exception('No auth token found. Please log in.');
      }
      if (userId == null) {
        throw Exception('No user found. Please log in again.');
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
        'receivable': '0',
        'payable': payable.toString(),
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

      debugPrint('Sending POST request with fields: $fields');
      final response = await _apiClient.postMultipartData(
        ApiConstants.getTransactionsUrl(),
        fields,
        image != null ? {'transactionImage': image} : null,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response == null) {
        throw Exception('Failed to add payment: No response from server');
      }
    } catch (e) {
      debugPrint('Error in addPayment: $e');
      throw Exception('Failed to add payment: $e');
    }
  }

  Future<void> updatePayment({
    required String id,
    required double totalAmount,
    required double payable,
    required String description,
    required String type,
    required String category,
    required String date,
    String? dueDate,
    required String customerName,
    String? customerId,
    File? image,
    required bool isRecurring,
    String transactionType = 'payable',
  }) async {
    try {
      final token = await _getAuthToken();
      final userId = await _getUserId();
      if (token == null) {
        throw Exception('No auth token found. Please log in.');
      }
      if (userId == null) {
        throw Exception('No user found. Please log in again.');
      }
      if (customerName.isEmpty) {
        throw Exception('Customer name is required.');
      }
      debugPrint('Customer name in update. $customerName');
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
        'transactionType': transactionType,
        'totalAmount': totalAmount.toString(),
        'payable': payable.toString(),
        'receivable': '0',
        'description': description.trim(),
        'type': type,
        'category': category,
        'date': parsedDate,
        'user': userId,
        'customerName': customerName,
        'isRecurring': isRecurring.toString(),
        if (parsedDueDate != null) 'dueDate': parsedDueDate,
        if (customerId != null && customerId.isNotEmpty)
          'customerId': customerId,
      };

      final baseUrl =
          ApiConstants.getTransactionsUrl().replaceAll(RegExp(r'/$'), '');
      final url = '$baseUrl/$id';
      final response = await _apiClient.putMultipartData(
        url,
        fields,
        image != null ? {'transactionImage': image} : null,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response == null) {
        throw Exception('Failed to update payment: No response from server');
      }
    } catch (e) {
      debugPrint('Error in updatePayment: $e');
      throw Exception('Failed to update payment: $e');
    }
  }

  Future<void> deletePayment(String id) async {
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
