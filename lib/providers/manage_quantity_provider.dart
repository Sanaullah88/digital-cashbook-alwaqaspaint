import 'package:digitalcashbook/core/services/manage_quantity_service.dart';
import 'package:digitalcashbook/data/models/manage_quantity_model.dart';
import 'package:flutter/material.dart';

class ManageQuantityProvider with ChangeNotifier {
  final ManageQuantityService _service = ManageQuantityService();

  // Items and filtering
  List<ManageQuantityModel> _items = [];
  List<ManageQuantityModel> _filteredItems = [];
  List<ManageQuantityModel> _allItems = []; // Store all items for search

  // Pagination properties
  int _currentPage = 1;
  int _itemsPerPage = 20;
  int _totalItems = 0;
  int _totalPages = 1;
  bool _hasNextPage = false;

  // Loading and error states
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;

  // Search
  String _currentSearchQuery = '';

  // Getters
  List<ManageQuantityModel> get items =>
      _currentSearchQuery.isNotEmpty ? _filteredItems : _items;

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalItems => _totalItems;
  bool get hasNextPage => _hasNextPage;
  bool get canLoadMore => _hasNextPage && !_isLoadingMore && !_isLoading;

  // Initial fetch
  Future<void> fetchItems({bool refresh = false}) async {
    debugPrint('=== FetchItems Called ===');
    debugPrint('refresh: $refresh');

    if (refresh) {
      _currentPage = 1;
      _items.clear();
      _filteredItems.clear();
      _allItems.clear();
      debugPrint('Reset pagination and cleared items');
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      debugPrint('Fetching page: $_currentPage with limit: $_itemsPerPage');
      final response = await _service.fetchItemsQuantity(
        page: _currentPage,
        limit: _itemsPerPage,
      );

      final newItems = response['items'] as List<ManageQuantityModel>;
      debugPrint(
          'Received ${newItems.length} items from API: ${newItems.map((e) => e.productName).toList()}');

      if (refresh) {
        _items = newItems;
      } else {
        _items.addAll(newItems);
      }

      // Update pagination data
      _totalItems = response['totalItems'] as int;
      _currentPage = response['currentPage'] as int;
      _totalPages = response['totalPages'] as int;
      _hasNextPage = _currentPage < _totalPages;

      debugPrint('=== API Response Data ===');
      debugPrint('Total items from API: $_totalItems');
      debugPrint('Current page: $_currentPage');
      debugPrint('Total pages: $_totalPages');
      debugPrint('Has next page: $_hasNextPage');
      debugPrint('Items in memory: ${_items.length}');
      debugPrint('All items in memory: ${_allItems.length}');
      debugPrint('Can load more: $canLoadMore');

      // Fetch all items for search if not already fetched
      if (_allItems.isEmpty || refresh) {
        await _fetchAllItems();
      }

      // Apply current search filter
      _applySearchFilter(_currentSearchQuery);
      debugPrint('Final items count after filtering: ${items.length}');
      debugPrint(
          'Final item names: ${items.map((e) => e.productName).toList()}');
    } catch (e) {
      _error = e.toString();
      debugPrint('Error in fetchItems: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch all items for search without affecting pagination
  Future<void> _fetchAllItems() async {
    try {
      debugPrint('Fetching all items for search');
      final response = await _service.fetchItemsQuantity(
        page: 1,
        limit: _totalItems > 0 ? _totalItems : 1000,
      );

      _allItems = response['items'] as List<ManageQuantityModel>;
      debugPrint(
          'Fetched ${_allItems.length} items for search: ${_allItems.map((e) => e.productName).toList()}');
    } catch (e) {
      debugPrint('Error fetching all items: $e');
    }
  }

  // Load more items for pagination
  Future<void> loadMoreItems() async {
    debugPrint('=== LoadMoreItems Called ===');
    debugPrint('canLoadMore: $canLoadMore');
    debugPrint('hasNextPage: $_hasNextPage');
    debugPrint('isLoadingMore: $_isLoadingMore');
    debugPrint('isLoading: $_isLoading');
    debugPrint('currentPage: $_currentPage');
    debugPrint('totalPages: $_totalPages');

    if (!canLoadMore) {
      debugPrint('Cannot load more - exiting');
      return;
    }

    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      debugPrint('Loading page: $nextPage with limit: $_itemsPerPage');
      final response = await _service.fetchItemsQuantity(
        page: nextPage,
        limit: _itemsPerPage,
      );

      final newItems = response['items'] as List<ManageQuantityModel>;
      debugPrint(
          'Received ${newItems.length} new items from API: ${newItems.map((e) => e.productName).toList()}');

      if (newItems.isNotEmpty) {
        _items.addAll(newItems);
        // Add new items to _allItems if they don't already exist
        for (var item in newItems) {
          if (!_allItems.any((existing) => existing.id == item.id)) {
            _allItems.add(item);
          }
        }
      } else {
        debugPrint('No new items received from API');
      }

      _currentPage = response['currentPage'] as int;
      _totalItems = response['totalItems'] as int;
      _totalPages = response['totalPages'] as int;
      _hasNextPage = _currentPage < _totalPages;

      debugPrint(
          'Updated state - Total items: ${_items.length}, hasNextPage: $_hasNextPage');
      debugPrint('Current page: $_currentPage, Total pages: $_totalPages');
      debugPrint('Can load more: $canLoadMore');
      debugPrint(
          'Items in memory: ${_items.map((e) => e.productName).toList()}');

      // Apply current search filter
      _applySearchFilter(_currentSearchQuery);
      debugPrint('Final items count after filtering: ${items.length}');
      debugPrint(
          'Final item names: ${items.map((e) => e.productName).toList()}');
    } catch (e) {
      _error = e.toString();
      debugPrint('Error in loadMoreItems: $e');
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // Refresh data
  Future<void> refreshItems() async {
    await fetchItems(refresh: true);
  }

  // Update item quantity
  void updateItemQuantity(String itemId, ManageQuantityModel updatedItem) {
    final index = _items.indexWhere((item) => item.id == itemId);
    if (index != -1) {
      _items[index] = updatedItem;
    }

    final allItemsIndex = _allItems.indexWhere((item) => item.id == itemId);
    if (allItemsIndex != -1) {
      _allItems[allItemsIndex] = updatedItem;
    }

    final filteredIndex =
        _filteredItems.indexWhere((item) => item.id == itemId);
    if (filteredIndex != -1) {
      _filteredItems[filteredIndex] = updatedItem;
    }

    notifyListeners();
    debugPrint('Updated item quantity for itemId: $itemId');
  }

  // Filter items based on search query
  void filterItems(String query) {
    _currentSearchQuery = query;
    _applySearchFilter(query);
    notifyListeners();
  }

  void _applySearchFilter(String query) {
    if (query.isEmpty) {
      _filteredItems = List.from(_items); // Use paginated items when no search
    } else {
      _filteredItems = _allItems
          .where((item) =>
              item.productName.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }

    debugPrint(
        'Filtered items: ${_filteredItems.length} out of ${_allItems.length} total items');
    debugPrint(
        'Filtered item names: ${_filteredItems.map((e) => e.productName).toList()}');
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
