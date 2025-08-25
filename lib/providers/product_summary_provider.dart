// product_summary_provider.dart
import 'package:digitalcashbook/core/services/product_summary_service.dart';
import 'package:flutter/foundation.dart';
import 'package:digitalcashbook/data/models/product_summary_model.dart';

class ProductSummaryProvider with ChangeNotifier {
  ProductSummaryModel? _summary;
  bool _isLoading = false;
  String? _errorMessage;

  ProductSummaryModel? get summary => _summary;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  final ProductSummaryService _service = ProductSummaryService();

  Future<void> fetchProductSummary({String search = ''}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      debugPrint('Fetching product summary with search: $search');
      _summary = await _service.fetchProductSummary(search: search);
      debugPrint('Product summary fetched successfully');
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error fetching product summary: $_errorMessage');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshProductSummary({String search = ''}) async {
    await fetchProductSummary(search: search);
  }
}
