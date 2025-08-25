import 'dart:convert';
import 'package:digitalcashbook/core/constants/api_constants.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  final Logger _logger = Logger();
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<Map<String, dynamic>> postData(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    try {
      _logger.i('POST request to: $url, body: $body');
      final response = await _client
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));

      _logger
          .d('Response status: ${response.statusCode}, body: ${response.body}');

      final responseBody = response.body.isNotEmpty
          ? jsonDecode(response.body) as Map<String, dynamic>
          : <String, dynamic>{};

      if (response.statusCode == 200 || response.statusCode == 201) {
        return responseBody;
      } else {
        final errorMessage =
            responseBody['error'] ?? responseBody['message'] ?? 'Unknown error';
        switch (response.statusCode) {
          case 400:
            throw Exception('Bad request: $errorMessage');
          case 401:
            throw Exception('Invalid credentials: $errorMessage');
          case 403:
            throw Exception('Forbidden: $errorMessage');
          case 404:
            throw Exception('Not found: $errorMessage');
          case 500:
            throw Exception('Server error: $errorMessage');
          default:
            throw Exception(
                'Failed to post data: ${response.statusCode} - $errorMessage');
        }
      }
    } catch (e) {
      _logger.e('Error during POST request: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getData(String endpoint) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    try {
      _logger.i(
          'GET request to: $url, token: ${token != null ? 'present' : 'absent'}');
      final response = await _client.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      _logger
          .d('Response status: ${response.statusCode}, body: ${response.body}');

      final responseBody = response.body.isNotEmpty
          ? jsonDecode(response.body) as Map<String, dynamic>
          : <String, dynamic>{};

      if (response.statusCode == 200 || response.statusCode == 201) {
        return responseBody;
      } else {
        final errorMessage =
            responseBody['error'] ?? responseBody['message'] ?? 'Unknown error';
        switch (response.statusCode) {
          case 400:
            throw Exception('Bad request: $errorMessage');
          case 401:
            throw Exception('Unauthorized: $errorMessage');
          case 403:
            throw Exception('Forbidden: $errorMessage');
          case 404:
            throw Exception('Not found: $errorMessage');
          case 500:
            throw Exception('Server error: $errorMessage');
          default:
            throw Exception(
                'Failed to get data: ${response.statusCode} - $errorMessage');
        }
      }
    } catch (e) {
      _logger.e('Error during GET request: $e');
      rethrow;
    }
  }

  void dispose() {
    _client.close();
  }
}
