import 'dart:convert';
import 'dart:io';
import 'package:digitalcashbook/core/utils/helpers.dart';
import 'package:digitalcashbook/data/models/customer_managment_model.dart';
import 'package:http/http.dart' as http;
import 'package:digitalcashbook/core/constants/api_constants.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';

class CustomerService {
  Future<List<Customer>> getCustomers() async {
    final token = await AuthHelper.getToken();
    if (token == null) throw Exception('No auth token found');

    final response = await http.get(
      Uri.parse('${ApiConstants.baseUrl}customers/'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Customer.fromJson(json)).toList();
    } else {
      throw Exception('Failed to fetch customers: ${response.reasonPhrase}');
    }
  }

  Future<Customer> addCustomer(Customer customer) async {
    final token = await AuthHelper.getToken();
    if (token == null) throw Exception('No auth token found');

    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}customers/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(customer.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        if (jsonResponse is Map<String, dynamic>) {
          return Customer.fromJson(jsonResponse);
        } else {
          throw Exception('Invalid response format: Expected a JSON object');
        }
      } else {
        throw Exception(
            'Failed to add customer: ${response.statusCode} ${response.reasonPhrase}');
      }
    } catch (e) {
      print('Error adding customer: $e');
      print('Request body: ${jsonEncode(customer.toJson())}');
      throw Exception('Failed to add customer: $e');
    }
  }

  Future<void> deleteCustomer(String id) async {
    final token = await AuthHelper.getToken();
    if (token == null) throw Exception('No auth token found');

    final response = await http.delete(
      Uri.parse('${ApiConstants.baseUrl}customers/$id'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete customer: ${response.reasonPhrase}');
    }
  }

  Future<String> downloadCustomerReport(String customerId) async {
    final token = await AuthHelper.getToken();
    if (token == null) throw Exception('No auth token found');

    final url =
        '${ApiConstants.baseUrl}reports/summary?customerId=$customerId&format=pdf';
    print('Generating report at URL: $url');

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
            final dir = await getTemporaryDirectory();
            final fileName =
                'customer_report_${DateTime.now().millisecondsSinceEpoch}.pdf';
            final filePath = '${dir.path}/$fileName';
            final file = File(filePath);
            await file.writeAsBytes(pdfResponse.bodyBytes);
            print('PDF saved at: $filePath');

            // Use file_picker for SAF
            try {
              final savePath = await FilePicker.platform.saveFile(
                dialogTitle: 'Save PDF Report',
                fileName: fileName,
                type: FileType.custom,
                allowedExtensions: ['pdf'],
                bytes: pdfResponse.bodyBytes,
              );
              print('SAF PDF File Path: $savePath');

              if (savePath != null) {
                final saveFile = File(savePath);
                await saveFile.writeAsBytes(pdfResponse.bodyBytes, flush: true);
                print('Saved PDF to: $savePath');
                return savePath;
              }
            } catch (e) {
              print('SAF PDF Error: $e');
            }

            return filePath; // Return temp file path if SAF fails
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
            'Failed to generate report: ${response.statusCode} ${response.reasonPhrase}');
      }
    } catch (e) {
      print('Error generating report: $e');
      throw Exception('Failed to generate report: $e');
    }
  }

  Future<String> downloadCustomerReportExcel(String customerId) async {
    final token = await AuthHelper.getToken();
    if (token == null) throw Exception('No auth token found');

    final url =
        '${ApiConstants.baseUrl}reports/summary?customerId=$customerId&format=excel';
    print('Generating report at URL: $url');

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
            final dir = await getTemporaryDirectory();
            final fileName =
                'customer_report_${DateTime.now().millisecondsSinceEpoch}.xlsx';
            final filePath = '${dir.path}/$fileName';
            final file = File(filePath);
            await file.writeAsBytes(excelResponse.bodyBytes);
            print('Excel saved at: $filePath');

            // Use file_picker for SAF
            try {
              final savePath = await FilePicker.platform.saveFile(
                dialogTitle: 'Save Excel Report',
                fileName: fileName,
                type: FileType.custom,
                allowedExtensions: ['xlsx'],
                bytes: excelResponse.bodyBytes,
              );
              print('SAF Excel File Path: $savePath');

              if (savePath != null) {
                final saveFile = File(savePath);
                await saveFile.writeAsBytes(excelResponse.bodyBytes,
                    flush: true);
                print('Saved Excel to: $savePath');
                return savePath;
              }
            } catch (e) {
              print('SAF Excel Error: $e');
            }

            return filePath; // Return temp file path if SAF fails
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
            'Failed to generate report: ${response.statusCode} ${response.reasonPhrase}');
      }
    } catch (e) {
      print('Error generating Excel report: $e');
      throw Exception('Failed to generate report: $e');
    }
  }
}
