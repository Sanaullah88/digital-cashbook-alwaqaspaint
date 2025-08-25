import 'dart:convert';
import 'package:digitalcashbook/core/constants/api_constants.dart';
import 'package:digitalcashbook/data/models/manage_quantity_alert_model.dart';
import 'package:digitalcashbook/data/models/manage_quantity_model.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ManageQuantityAlertService {
  String? _cachedToken;

  Future<String?> _getAuthToken() async {
    if (_cachedToken != null) return _cachedToken;
    final prefs = await SharedPreferences.getInstance();
    _cachedToken = prefs.getString('auth_token');
    debugPrint('Retrieved auth token: ${_cachedToken != null ? '***' : null}');
    return _cachedToken;
  }

  Future<ManageQuantityModel> updateItemQuantity({
    required String itemId,
    required String operation,
    required int amount,
  }) async {
    final client = http.Client();
    try {
      final token = await _getAuthToken();
      if (token == null) {
        debugPrint('Error: No authentication token found');
        throw Exception('No authentication token found');
      }

      final payload = ManageQuantityAlertModel(
        operation: operation.toLowerCase(),
        amount: amount,
      );

      var url = Uri.parse(ApiConstants.updateItemQuantity(itemId));
      debugPrint('PATCH Request URL: $url');
      debugPrint('PATCH Request Payload: ${jsonEncode(payload.toJson())}');
      debugPrint(
          'PATCH Request Headers: {Authorization: Bearer ***, Content-Type: application/json}');

      const maxRedirects = 5;
      int redirectCount = 0;

      while (redirectCount < maxRedirects) {
        final response = await client.patch(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode(payload.toJson()),
        );

        debugPrint('PATCH Response Status Code: ${response.statusCode}');
        debugPrint('PATCH Response Body: ${response.body}');

        if (response.statusCode >= 300 && response.statusCode < 400) {
          final location = response.headers['location'];
          debugPrint('Redirect detected, Location: $location');
          if (location == null) {
            throw Exception('Redirect response missing Location header');
          }
          url = Uri.parse(
              location.startsWith('/') ? '${url.origin}$location' : location);
          redirectCount++;
          continue;
        }

        if (response.statusCode == 200) {
          final jsonResponse = jsonDecode(response.body);
          debugPrint('Parsed JSON Response: $jsonResponse');
          if (jsonResponse['data'] == null) {
            debugPrint('Error: Response data is null');
            throw Exception('Response data is null');
          }
          return ManageQuantityModel.fromJson(jsonResponse['data']);
        } else if (response.statusCode == 401) {
          debugPrint('Error: Unauthorized - Invalid or expired token');
          throw Exception('Unauthorized: Invalid or expired token');
        } else {
          debugPrint(
              'Error: Failed to update quantity with status ${response.statusCode}');
          // Parse the error message from the response body
          String errorMessage =
              'Failed to update quantity: ${response.statusCode}';
          try {
            final jsonResponse = jsonDecode(response.body);
            errorMessage = jsonResponse['message'] ?? errorMessage;
          } catch (_) {
            debugPrint('Failed to parse error message from response body');
          }
          throw Exception(errorMessage);
        }
      }

      debugPrint('Error: Too many redirects ($redirectCount)');
      throw Exception('Too many redirects');
    } catch (e) {
      debugPrint('Error updating quantity: $e');
      rethrow;
    } finally {
      client.close();
    }
  }
}
