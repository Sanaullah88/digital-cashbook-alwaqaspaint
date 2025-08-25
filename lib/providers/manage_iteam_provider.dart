import 'package:flutter/material.dart';
import 'package:digitalcashbook/core/services/manage_item_service.dart';
import 'package:digitalcashbook/data/models/manage_item_model.dart';

class ManageItemProvider with ChangeNotifier {
  final ManageItemService _service = ManageItemService();
  List<ManageItemModel> _items = [];
  bool _isLoading = false;
  String? _errorMessage;
  int _currentPage = 1;
  final int _limit = 10;
  String _searchQuery = '';

  List<ManageItemModel> get items => _items;
  List<ManageItemModel> get filterediteam => _searchQuery.isEmpty
      ? _items
      : _items
          .where((items) => items.product.name
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()))
          .toList();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> fetchItems({bool reset = false}) async {
    if (reset) {
      _currentPage = 1;
      _items.clear();
    }
    _isLoading = true;
    notifyListeners();

    try {
      final newItems = await _service.fetchItems(_currentPage, _limit);
      _items = reset ? newItems : [..._items, ...newItems];
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreItems() async {
    _currentPage++;
    try {
      final newItems = await _service.fetchItems(_currentPage, _limit);
      _items.addAll(newItems);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      notifyListeners();
    }
  }

  Future<void> refreshItems() async {
    await fetchItems(reset: true);
  }
}
