// lib/providers/item_summary_provider.dart
import 'package:digitalcashbook/core/services/item_summary_service.dart';
import 'package:digitalcashbook/data/models/item_summary_model.dart';
import 'package:flutter/material.dart';

class ItemSummaryProvider with ChangeNotifier {
  final ItemSummaryService _service = ItemSummaryService();
  ItemSummaryModel? _itemSummary;
  bool _isLoading = false;
  String? _errorMessage;

  ItemSummaryModel? get itemSummary => _itemSummary;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchItemSummary({String search = ''}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _itemSummary = await _service.fetchItemSummary(search: search);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshItemSummary({String search = ''}) async {
    await fetchItemSummary(search: search);
  }
}
