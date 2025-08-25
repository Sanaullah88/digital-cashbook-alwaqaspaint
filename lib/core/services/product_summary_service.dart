// product_summary_service.dart
import 'dart:convert';
import 'package:digitalcashbook/data/models/product_summary_model.dart';
import 'package:http/http.dart' as http;

class ProductSummaryService {
  static const String baseUrl = 'https://digital-cashbook.vercel.app/api/';
  static const String totalsEndpoint = 'product/totals';

  Future<ProductSummaryModel> fetchProductSummary({String search = ''}) async {
    final url = Uri.parse('$baseUrl$totalsEndpoint?search=$search');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ProductSummaryModel.fromJson(data);
      } else {
        throw Exception(
            'Failed to fetch product summary: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching product summary: $e');
    }
  }
}
