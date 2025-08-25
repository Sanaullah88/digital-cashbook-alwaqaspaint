import 'dart:async';
import 'package:flutter/material.dart';
import 'package:digitalcashbook/core/services/manage_product_service.dart';
import 'package:digitalcashbook/data/models/manage_product_model.dart';

class ProductProvider with ChangeNotifier {
  List<Product> _products = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  int _currentPage = 1;
  bool _hasMore = true;
  final int _limit = 10;
  String _searchQuery = '';
  Timer? _debounce;

  List<Product> get products => _products;
  List<Product> get filteredproduct =>
      _products; // Simplified, as server handles filtering
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;
  int get currentPage => _currentPage;

  final ManageProductService _manageProductService = ManageProductService();

  void setSearchQuery(String query) {
    _searchQuery = query;
    debugPrint('Search query updated: $_searchQuery');
    // Cancel any existing debounce timer
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    // Set a new debounce timer
    _debounce = Timer(const Duration(milliseconds: 500), () {
      fetchProducts(search: _searchQuery, reset: true);
    });
    notifyListeners();
  }

  Future<void> fetchProducts({
    String search = '',
    bool reset = false,
  }) async {
    if (reset) {
      debugPrint('Resetting pagination: setting page to 1');
      _currentPage = 1;
      _products = [];
      _hasMore = true;
    }

    if (!_hasMore || _isLoading || _isLoadingMore) {
      debugPrint(
          'Skipping fetch: hasMore=$_hasMore, isLoading=$_isLoading, isLoadingMore=$_isLoadingMore');
      return;
    }

    try {
      _isLoading = reset;
      _isLoadingMore = !reset;
      _errorMessage = null;
      debugPrint(
          'Starting fetch: page=$_currentPage, search=$search, limit=$_limit, reset=$reset');
      notifyListeners();

      final newProducts = await _manageProductService
          .fetchProducts(
        search: search,
        page: _currentPage,
        limit: _limit,
      )
          .timeout(const Duration(seconds: 10), onTimeout: () {
        throw Exception('Request timed out');
      });

      debugPrint(
          'Fetched ${newProducts.length} products for page $_currentPage');

      if (newProducts.isEmpty || newProducts.length < _limit) {
        _hasMore = false;
        debugPrint('No more products to fetch: hasMore set to false');
      }

      _products = reset ? newProducts : [..._products, ...newProducts];
      debugPrint(
          'Updated products list: total=${_products.length}, IDs=${_products.map((p) => p.id).toList()}');

      _currentPage++;
      debugPrint('Incremented page: next page=$_currentPage');
    } catch (e) {
      _errorMessage = 'Failed to load products: $e';
      debugPrint('Error fetching products: $e');
      if (reset) _products = [];
    } finally {
      _isLoading = false;
      _isLoadingMore = false;
      debugPrint(
          'Fetch complete: isLoading=$_isLoading, isLoadingMore=$_isLoadingMore');
      notifyListeners();
    }
  }

  Future<void> loadMoreProducts({String search = ''}) async {
    debugPrint(
        'loadMoreProducts called: current page=$_currentPage, search=$_searchQuery');
    await fetchProducts(search: _searchQuery);
  }

  Future<void> refreshProducts({String search = ''}) async {
    debugPrint('refreshProducts called with search: $search');
    await fetchProducts(search: search, reset: true);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
