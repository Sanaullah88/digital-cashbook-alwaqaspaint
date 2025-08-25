import 'dart:convert';
import 'dart:io';
import 'package:digitalcashbook/main.dart';
import 'package:digitalcashbook/routes/routes_names.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_exceptions.dart';

class ApiClient {
  final http.Client _client;
  final Logger _logger;
  static const int _maxRetries = 3;
  static const Duration _retryDelay = Duration(seconds: 2);

  ApiClient({http.Client? client})
      : _client = client ?? http.Client(),
        _logger = Logger();

  // Hint: Fetches auth token and merges with provided headers
  Future<Map<String, String>> _getAuthHeaders(
      Map<String, String>? headers) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    _logger.d('Retrieved auth_token: ${token != null ? 'present' : 'null'}');
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      ...?headers,
    };
  }

  Future<dynamic> get(String url, {Map<String, String>? headers}) async {
    int attempt = 0;
    while (attempt < _maxRetries) {
      try {
        // Hint: Use authHeaders for the request
        final authHeaders = await _getAuthHeaders(headers);
        _logger.i('Making GET request to: $url with headers: $authHeaders');
        final response = await _client
            .get(
              Uri.parse(url),
              headers: authHeaders, // Hint: Use authHeaders instead of headers
            )
            .timeout(const Duration(seconds: 30));

        _logger.d(
            'Response status: ${response.statusCode}, body: ${response.body}');
        return _handleResponse(response);
      } catch (e, stackTrace) {
        attempt++;
        _logger.e('Attempt $attempt failed for GET request to $url: $e');
        _logger.e('Stack trace: $stackTrace');

        if (attempt >= _maxRetries || e is! ServerException) {
          throw _mapException(e);
        }

        _logger.i('Retrying GET request ($attempt/$_maxRetries)...');
        await Future.delayed(_retryDelay);
      }
    }
    throw ServerException('Failed after $_maxRetries retries');
  }

  Future<dynamic> postData(String url, Map<String, dynamic> data,
      {Map<String, String>? headers}) async {
    try {
      // Hint: Use authHeaders for the request
      final authHeaders = await _getAuthHeaders(headers);
      _logger.i('Making POST request to: $url with data: $data');
      final response = await _client
          .post(
            Uri.parse(url),
            headers: authHeaders, // Hint: Use authHeaders instead of headers
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 30));

      _logger
          .d('Response status: ${response.statusCode}, body: ${response.body}');
      return _handleResponse(response);
    } catch (e, stackTrace) {
      _logger.e('Error during POST request: $e');
      _logger.e('Stack trace: $stackTrace');
      throw _mapException(e);
    }
  }

  Future<dynamic> putData(String url, Map<String, dynamic> data,
      {Map<String, String>? headers}) async {
    try {
      // Hint: Use authHeaders for the request
      final authHeaders = await _getAuthHeaders(headers);
      _logger.i('Making PUT request to: $url with data: $data');
      final response = await _client
          .put(
            Uri.parse(url),
            headers: authHeaders, // Hint: Use authHeaders instead of headers
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 30));

      _logger
          .d('Response status: ${response.statusCode}, body: ${response.body}');
      return _handleResponse(response);
    } catch (e, stackTrace) {
      _logger.e('Error during PUT request: $e');
      _logger.e('Stack trace: $stackTrace');
      throw _mapException(e);
    }
  }

  Future<dynamic> delete(String url, {Map<String, String>? headers}) async {
    try {
      final authHeaders = await _getAuthHeaders(headers);
      _logger.i('Making DELETE request to: $url with headers: $authHeaders');
      final response = await _client
          .delete(
            Uri.parse(url),
            headers: authHeaders,
          )
          .timeout(const Duration(seconds: 30));

      _logger
          .d('Response status: ${response.statusCode}, body: ${response.body}');
      return _handleResponse(response);
    } catch (e, stackTrace) {
      _logger.e('Error during DELETE request: $e');
      _logger.e('Stack trace: $stackTrace');
      throw _mapException(e);
    }
  }

  Future<dynamic> postMultipartData(
    String url,
    Map<String, String> fields,
    Map<String, File>? files, {
    Map<String, String>? headers,
  }) async {
    try {
      // Hint: Use authHeaders for the request
      final authHeaders = await _getAuthHeaders(headers);
      _logger.i('Making POST multipart request to: $url with fields: $fields');
      var request = http.MultipartRequest('POST', Uri.parse(url));
      request.headers.addAll(authHeaders); // Hint: Use authHeaders
      request.fields.addAll(fields);
      if (files != null) {
        for (var entry in files.entries) {
          request.files.add(
              await http.MultipartFile.fromPath(entry.key, entry.value.path));
        }
      }

      final streamedResponse =
          await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamedResponse);

      _logger
          .d('Response status: ${response.statusCode}, body: ${response.body}');
      return _handleResponse(response);
    } catch (e, stackTrace) {
      _logger.e('Error during POST multipart request: $e');
      _logger.e('Stack trace: $stackTrace');
      throw _mapException(e);
    }
  }

  Future<dynamic> putMultipartData(
    String url,
    Map<String, String> fields,
    Map<String, File>? files, {
    Map<String, String>? headers,
  }) async {
    try {
      // Hint: Use authHeaders for the request
      final authHeaders = await _getAuthHeaders(headers);
      _logger.i('Making PUT multipart request to: $url with fields: $fields');
      var request = http.MultipartRequest('PUT', Uri.parse(url));
      request.headers.addAll(authHeaders); // Hint: Use authHeaders
      request.fields.addAll(fields);
      if (files != null) {
        for (var entry in files.entries) {
          request.files.add(
              await http.MultipartFile.fromPath(entry.key, entry.value.path));
        }
      }

      final streamedResponse =
          await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamedResponse);

      _logger
          .d('Response status: ${response.statusCode}, body: ${response.body}');
      return _handleResponse(response);
    } catch (e, stackTrace) {
      _logger.e('Error during PUT multipart request: $e');
      _logger.e('Stack trace: $stackTrace');
      throw _mapException(e);
    }
  }

  Future<dynamic> patchMultipartData(
    String url,
    Map<String, String> fields,
    Map<String, File>? files, {
    Map<String, String>? headers,
  }) async {
    try {
      // Hint: Use authHeaders for the request
      final authHeaders = await _getAuthHeaders(headers);
      _logger.i('Making PATCH multipart request to: $url with fields: $fields');
      var request = http.MultipartRequest('PATCH', Uri.parse(url));
      request.headers.addAll(authHeaders); // Hint: Use authHeaders
      request.fields.addAll(fields);
      if (files != null) {
        for (var entry in files.entries) {
          request.files.add(
              await http.MultipartFile.fromPath(entry.key, entry.value.path));
        }
      }

      final streamedResponse =
          await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamedResponse);

      _logger
          .d('Response status: ${response.statusCode}, body: ${response.body}');
      return _handleResponse(response);
    } catch (e, stackTrace) {
      _logger.e('Error during PATCH multipart request: $e');
      _logger.e('Stack trace: $stackTrace');
      throw _mapException(e);
    }
  }

  dynamic _handleResponse(http.Response response) {
    try {
      switch (response.statusCode) {
        case 200:
        case 201:
        case 204:
          if (response.body.isEmpty) {
            return {'success': true};
          }
          final decoded = jsonDecode(response.body);
          return decoded;
        case 400:
          throw BadRequestException('Bad request: ${response.body}');
        case 401:
          // Hint: Clear token and redirect on 401
          SharedPreferences.getInstance().then((prefs) async {
            await prefs.remove('auth_token');
            await prefs.remove('user_id');
            _logger.d('Cleared auth_token and user_id due to 401');
            await Future.delayed(Duration(milliseconds: 100));
            MyApp.navigatorKey.currentState?.pushNamedAndRemoveUntil(
              AppRouteNames.login,
              (route) => false,
            );
          });
          throw UnauthorizedException('Unauthorized access');
        case 403:
          throw ForbiddenException('Forbidden access');
        case 404:
          throw NotFoundException('Resource not found');
        case 500:
          throw ServerException(
              'Server error: ${response.statusCode} - ${response.body}');
        default:
          throw AppException(
              'Unexpected error: ${response.statusCode} - ${response.body}');
      }
    } catch (e, stackTrace) {
      _logger.e('Error in _handleResponse: $e');
      _logger.e('Stack trace: $stackTrace');
      throw _mapException(e);
    }
  }

  AppException _mapException(dynamic error) {
    if (error is http.ClientException) {
      return NetworkException('Network error: $error');
    } else if (error is FormatException) {
      return InvalidFormatException('Invalid response format: $error');
    } else if (error is TimeoutException) {
      return TimeoutException('Request timed out');
    }
    return AppException('Unknown error: $error');
  }

  void dispose() {
    _client.close();
  }
}
