import 'dart:typed_data';
import 'package:digitalcashbook/core/constants/api_constants.dart';
import 'package:digitalcashbook/data/models/report_model.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ReportService {
  Future<ReportResponse> fetchReportSummary({
    String? startDate,
    String? endDate,
    String? customerId,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token') ?? '';

      if (token.isEmpty) {
        throw Exception('No authentication token found');
      }

      final url = ApiConstants.getReportsSummaryUrl(
        startDate: startDate,
        endDate: endDate,
        customerId: customerId,
      );

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return ReportResponse.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Invalid or missing token');
      } else {
        throw Exception(
            'Failed to load report summary: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching report summary: $e');
    }
  }

  Future<Uint8List> downloadReportPdf({
    String? startDate,
    String? endDate,
    String? customerId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';

    if (token.isEmpty) throw Exception('No authentication token found');

    final url = ApiConstants.getReportPdfUrl(
      startDate: startDate,
      endDate: endDate,
      customerId: customerId,
    );
    print('Generating PDF report at URL: $url');

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        if (jsonResponse is Map<String, dynamic> &&
            jsonResponse['url'] != null) {
          final pdfUrl = jsonResponse['url'] as String;
          print('Downloading PDF from: $pdfUrl');

          final pdfResponse = await http.get(Uri.parse(pdfUrl));
          if (pdfResponse.statusCode == 200) {
            return pdfResponse.bodyBytes;
          } else {
            throw Exception(
                'Failed to download PDF: ${pdfResponse.statusCode} ${pdfResponse.reasonPhrase}');
          }
        } else {
          throw Exception(
              'Invalid response format: Expected a JSON object with a "url" field');
        }
      } else {
        throw Exception(
            'Failed to generate PDF report: ${response.statusCode} ${response.reasonPhrase}');
      }
    } catch (e) {
      print('Error generating PDF report: $e');
      throw Exception('Failed to generate PDF report: $e');
    }
  }

  Future<Uint8List> downloadReportExcel({
    String? startDate,
    String? endDate,
    String? customerId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';

    if (token.isEmpty) throw Exception('No authentication token found');

    final url = ApiConstants.getReportExcelUrl(
      startDate: startDate,
      endDate: endDate,
      customerId: customerId,
    );
    print('Generating Excel report at URL: $url');

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        if (jsonResponse is Map<String, dynamic> &&
            jsonResponse['url'] != null) {
          final excelUrl = jsonResponse['url'] as String;
          print('Downloading Excel from: $excelUrl');

          final excelResponse = await http.get(Uri.parse(excelUrl));
          if (excelResponse.statusCode == 200) {
            return excelResponse.bodyBytes;
          } else {
            throw Exception(
                'Failed to download Excel: ${excelResponse.statusCode} ${excelResponse.reasonPhrase}');
          }
        } else {
          throw Exception(
              'Invalid response format: Expected a JSON object with a "url" field');
        }
      } else {
        throw Exception(
            'Failed to generate Excel report: ${response.statusCode} ${response.reasonPhrase}');
      }
    } catch (e) {
      print('Error generating Excel report: $e');
      throw Exception('Failed to generate Excel report: $e');
    }
  }
}
