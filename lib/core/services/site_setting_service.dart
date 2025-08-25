import 'dart:io';
import 'package:digitalcashbook/data/models/site_setting_model.dart';
import 'package:http/http.dart' as http;
import 'package:digitalcashbook/core/constants/api_constants.dart';
import 'dart:convert';

class SiteSettingsService {
  Future<SiteSettingsModel> getSiteSettings() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}settings'),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return SiteSettingsModel.fromJson(data);
      } else {
        throw Exception('Failed to load site settings: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load site settings: $e');
    }
  }

  Future<SiteSettingsModel> updateSiteSettings({
    required String siteName,
    required String phone,
    File? logo,
    String? authToken, // Optional auth token
  }) async {
    try {
      var request = http.MultipartRequest(
        'POST', // Changed from PUT to POST
        Uri.parse('${ApiConstants.baseUrl}settings'),
      );

      // Add authentication header if provided
      if (authToken != null) {
        request.headers['Authorization'] = 'Bearer $authToken';
      }

      // Add form fields
      request.fields['siteName'] = siteName;
      request.fields['phone'] = phone;

      // Add logo file if provided
      if (logo != null) {
        request.files.add(
          await http.MultipartFile.fromPath('logo', logo.path),
        );
      }

      // Send the request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return SiteSettingsModel.fromJson(data);
      } else {
        throw Exception(
            'Failed to update site settings: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to update site settings: $e');
    }
  }
}
