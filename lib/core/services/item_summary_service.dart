// lib/services/item_summary_service.dart
import 'dart:convert';
import 'package:digitalcashbook/data/models/item_summary_model.dart';
import 'package:http/http.dart' as http;

class ItemSummaryService {
  static const String _baseUrl =
      'https://digital-cashbook.vercel.app/api/items/totals';

  Future<ItemSummaryModel> fetchItemSummary({String search = ''}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl?search=$search'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        return ItemSummaryModel.fromJson(jsonData);
      } else {
        throw Exception('Failed to load item summary: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching item summary: $e');
    }
  }
}
