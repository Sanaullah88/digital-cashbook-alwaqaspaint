import 'package:digitalcashbook/core/services/customer_Management_Service.dart';
import 'package:digitalcashbook/data/models/customer_managment_model.dart';
import 'package:flutter/material.dart';

class CustomerProvider with ChangeNotifier {
  final CustomerService _customerService = CustomerService();
  List<Customer> _customers = [];
  bool _isFetchingCustomers = false;
  bool _isAddingCustomer = false;
  bool _isDeletingCustomer = false;
  final Map<String, bool> _isGeneratingReport = {};
  String? _errorMessage;
  String _searchQuery = '';

  List<Customer> get customers => _customers;
  List<Customer> get filteredCustomer => _searchQuery.isEmpty
      ? _customers
      : _customers
          .where((customer) =>
              customer.name.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
  bool get isFetchingCustomers => _isFetchingCustomers;
  bool get isAddingCustomer => _isAddingCustomer;
  bool get isDeletingCustomer => _isDeletingCustomer;
  String? get errorMessage => _errorMessage;

  bool isGeneratingReportFor(String customerId) =>
      _isGeneratingReport[customerId] ?? false;

  bool get isLoading =>
      _isFetchingCustomers ||
      _isAddingCustomer ||
      _isDeletingCustomer ||
      _isGeneratingReport.values.any((isGenerating) => isGenerating);

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> fetchCustomers() async {
    _isFetchingCustomers = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _customers = await _customerService.getCustomers();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isFetchingCustomers = false;
      notifyListeners();
    }
  }

  Future<void> addCustomer(Customer customer) async {
    _isAddingCustomer = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newCustomer = await _customerService.addCustomer(customer);
      _customers.add(newCustomer);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isAddingCustomer = false;
      notifyListeners();
    }
  }

  Future<void> deleteCustomer(String id) async {
    _isDeletingCustomer = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _customerService.deleteCustomer(id);
      _customers.removeWhere((c) => c.id == id);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isDeletingCustomer = false;
      notifyListeners();
    }
  }

  Future<String> generateCustomerReport(String customerId) async {
    _isGeneratingReport[customerId] = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final filePath =
          await _customerService.downloadCustomerReport(customerId);
      return filePath;
    } catch (e) {
      _errorMessage = e.toString();
      throw Exception('Failed to generate report: $e');
    } finally {
      _isGeneratingReport[customerId] = false;
      notifyListeners();
    }
  }

  Future<String> generateCustomerReportExcel(String customerId) async {
    _isGeneratingReport[customerId] = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final filePath =
          await _customerService.downloadCustomerReportExcel(customerId);
      return filePath;
    } catch (e) {
      _errorMessage = e.toString();
      throw Exception('Failed to generate report: $e');
    } finally {
      _isGeneratingReport[customerId] = false;
      notifyListeners();
    }
  }

  double get totalBalance => _customers.fold(
      0.0, (double sum, customer) => sum + (customer.balance ?? 0.0));
}
