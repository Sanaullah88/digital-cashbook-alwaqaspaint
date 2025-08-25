import 'package:device_info_plus/device_info_plus.dart';
import 'package:digitalcashbook/core/services/Debit_service.dart';
import 'package:digitalcashbook/data/models/debit_model.dart';
import 'package:digitalcashbook/providers/customer_management_provider.dart';
import 'package:digitalcashbook/providers/manage_categories_provider.dart';
import 'package:digitalcashbook/views/debitscreen/debits_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class PaymentProvider with ChangeNotifier {
  final PaymentService _paymentService;
  List<PaymentModel> _payments = [];
  List<PaymentModel> _filteredPayments = [];
  double _totalExpenses = 0.0;
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  final _formKey = GlobalKey<FormState>();
  final _totalAmountController = TextEditingController();
  final _payableController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _dateController = TextEditingController();
  final _dueDateController = TextEditingController();
  final _customerNameController = TextEditingController();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();
  String? _selectedCustomerId;
  String _selectedCategory = '';
  String _selectedType = 'Cash';
  String _transactionType = 'payable';
  bool _isRecurring = false;
  File? _selectedImage;
  DateTime? _startDate;
  DateTime? _endDate;
  DateTime _selectedDate = DateTime.now();
  DateTime? _selectedDueDate;

  List<PaymentModel> get payments => _filteredPayments;
  double get totalExpenses => _totalExpenses;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  GlobalKey<FormState> get formKey => _formKey;
  TextEditingController get totalAmountController => _totalAmountController;
  TextEditingController get payableController => _payableController;
  TextEditingController get descriptionController => _descriptionController;
  TextEditingController get dateController => _dateController;
  TextEditingController get dueDateController => _dueDateController;
  TextEditingController get customerNameController => _customerNameController;
  TextEditingController get startDateController => _startDateController;
  TextEditingController get endDateController => _endDateController;
  String? get selectedCustomerId => _selectedCustomerId;
  String get selectedCategory => _selectedCategory;
  String get selectedType => _selectedType;
  File? get selectedImage => _selectedImage;
  bool get isRecurring => _isRecurring;
  List<Map<String, dynamic>> get paymentCategories => [];
  List<Map<String, dynamic>> get paymentTypes => _paymentTypes;

  PaymentProvider({PaymentService? paymentService})
      : _paymentService = paymentService ?? PaymentService();

  void updateTransactionType(String type) {
    _transactionType = type;
    notifyListeners();
  }

  Future<void> fetchPayments({int retryCount = 3}) async {
    _isLoading = true;
    notifyListeners();

    try {
      _payments = await _paymentService.getPayments();
      _filteredPayments = List.from(_payments);
      _calculateTotal();
      _errorMessage = null;
    } catch (e) {
      if (retryCount > 0 && e.toString().contains('Server error: 500')) {
        await Future.delayed(const Duration(seconds: 2));
        return fetchPayments(retryCount: retryCount - 1);
      }
      _errorMessage = e
          .toString()
          .replaceFirst('Exception: Failed to fetch payments: ', '');
      if (_errorMessage!.contains('Unauthorized') ||
          _errorMessage!.contains('No auth token found')) {
        _errorMessage = 'Session expired. Please log in again.';
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  void resetFilters() {
    _startDate = null;
    _endDate = null;
    _startDateController.clear();
    _endDateController.clear();
    _customerNameController.clear();
    _filteredPayments = List.from(_payments);
    _calculateTotal();
    notifyListeners();
  }

  Future<void> addPayment(BuildContext context) async {
    if (_isSubmitting) return;
    if (_formKey.currentState!.validate()) {
      _isLoading = true;
      _isSubmitting = true;
      notifyListeners();

      try {
        if (_selectedImage != null) {
          final imageSize = await _selectedImage!.length();
          if (imageSize > 5 * 1024 * 1024) {
            throw Exception('Image size exceeds 5MB limit');
          }
        }

        await _paymentService.addPayment(
          totalAmount: double.parse(_totalAmountController.text),
          payable: double.parse(_payableController.text),
          description: _descriptionController.text,
          type: _selectedType,
          category: _selectedCategory,
          date: _dateController.text,
          dueDate: _dueDateController.text.isNotEmpty
              ? _dueDateController.text
              : null,
          customerName: _customerNameController.text,
          customerId: _selectedCustomerId ?? '',
          image: _selectedImage,
          isRecurring: _isRecurring,
          transactionType: _transactionType,
        );

        await fetchPayments();

        _totalAmountController.clear();
        _payableController.clear();
        _descriptionController.clear();
        _dateController.clear();
        _dueDateController.clear();
        _customerNameController.clear();
        _selectedCustomerId = null;
        _selectedImage = null;
        _isRecurring = false;
        _transactionType = 'payable';
        _errorMessage = null;
        _selectedDate = DateTime.now();
        _selectedDueDate = null;

        _isLoading = false;
        _isSubmitting = false;
        notifyListeners();
        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Payment added successfully')),
          );
        }
      } catch (e) {
        _errorMessage =
            e.toString().replaceFirst('Exception: Failed to add payment: ', '');
        if (_errorMessage!.contains('Unauthorized') ||
            _errorMessage!.contains('No auth token found')) {
          _errorMessage = 'Session expired. Please log in again.';
        }
        _isLoading = false;
        _isSubmitting = false;
        notifyListeners();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(_errorMessage!)),
          );
        }
      }
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill in all required fields')),
        );
      }
    }
  }

  Future<void> updatePayment(BuildContext context, String id) async {
    if (_isSubmitting) return;
    if (_formKey.currentState!.validate()) {
      _isLoading = true;
      _isSubmitting = true;
      notifyListeners();

      try {
        if (_selectedImage != null) {
          final imageSize = await _selectedImage!.length();
          if (imageSize > 5 * 1024 * 1024) {
            throw Exception('Image size exceeds 5MB limit');
          }
        }

        await _paymentService.updatePayment(
          id: id,
          totalAmount: double.parse(_totalAmountController.text),
          payable: double.parse(_payableController.text),
          description: _descriptionController.text,
          type: _selectedType,
          category: _selectedCategory,
          date: _dateController.text,
          dueDate: _dueDateController.text.isNotEmpty
              ? _dueDateController.text
              : null,
          customerName: _customerNameController.text,
          customerId: _selectedCustomerId ?? '',
          image: _selectedImage,
          isRecurring: _isRecurring,
          transactionType: _transactionType,
        );

        await fetchPayments();

        _totalAmountController.clear();
        _payableController.clear();
        _descriptionController.clear();
        _dateController.clear();
        _dueDateController.clear();
        _customerNameController.clear();
        _selectedCustomerId = null;
        _selectedImage = null;
        _isRecurring = false;
        _transactionType = 'payable';
        _errorMessage = null;
        _selectedDate = DateTime.now();
        _selectedDueDate = null;

        _isLoading = false;
        _isSubmitting = false;
        notifyListeners();
        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Payment updated successfully')),
          );
        }
      } catch (e) {
        _errorMessage = e
            .toString()
            .replaceFirst('Exception: Failed to update payment: ', '');
        if (_errorMessage!.contains('Unauthorized') ||
            _errorMessage!.contains('No auth token found')) {
          _errorMessage = 'Session expired. Please log in again.';
        }
        _isLoading = false;
        _isSubmitting = false;
        notifyListeners();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(_errorMessage!)),
          );
        }
      }
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill in all required fields')),
        );
      }
    }
  }

  Future<void> deletePayment(String id) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _paymentService.deletePayment(id);
      _payments.removeWhere((p) => p.id == id);
      _filteredPayments = List.from(_payments);
      _calculateTotal();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e
          .toString()
          .replaceFirst('Exception: Failed to delete payment: ', '');
      if (_errorMessage!.contains('Unauthorized') ||
          _errorMessage!.contains('No auth token found')) {
        _errorMessage = 'Session expired. Please log in again.';
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> showAddPaymentForm(BuildContext context) async {
    _totalAmountController.clear();
    _payableController.clear();
    _descriptionController.clear();
    _dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _dueDateController.clear();
    _selectedCategory = '';
    _selectedType = 'Cash';
    _transactionType = 'payable';
    _selectedImage = null;
    _customerNameController.clear();
    _selectedCustomerId = null;
    _isRecurring = false;
    _selectedDate = DateTime.now();
    _selectedDueDate = null;

    notifyListeners();

    final dialogFuture = showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const PaymentForm(),
    );

    try {
      await Future.wait([
        Provider.of<CustomerProvider>(context, listen: false).fetchCustomers(),
        Provider.of<CategoryProvider>(context, listen: false).fetchCategories(),
      ]);
      if (!context.mounted) return;
      notifyListeners();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
      debugPrint('Error in showAddPaymentForm: $e');
    }

    await dialogFuture;
  }

  Future<void> showEditPaymentForm(
      BuildContext context, PaymentModel payment) async {
    _totalAmountController.text = payment.totalAmount.toStringAsFixed(2);
    _payableController.text = payment.payable.toStringAsFixed(2);
    _descriptionController.text = payment.description;
    _dateController.text = DateFormat('yyyy-MM-dd').format(payment.date);
    _dueDateController.text = payment.dueDate != null
        ? DateFormat('yyyy-MM-dd').format(payment.dueDate!)
        : '';
    _selectedCategory = payment.category;
    _selectedType = payment.type;
    _transactionType = payment.transactionType;
    _selectedImage = null;
    _isRecurring = payment.isRecurring;
    _selectedDate = payment.date;
    _selectedDueDate = payment.dueDate;

    final customerProvider =
        Provider.of<CustomerProvider>(context, listen: false);
    final customerExists =
        customerProvider.customers.any((c) => c.id == payment.customerId);
    if (customerExists) {
      _customerNameController.text = payment.customerName;
      _selectedCustomerId = payment.customerId;
    } else {
      _customerNameController.text = payment.customerName;
      _selectedCustomerId = null;
    }

    notifyListeners();

    final dialogFuture = showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => PaymentForm(payment: payment),
    );

    try {
      await Future.wait([
        Provider.of<CustomerProvider>(context, listen: false).fetchCustomers(),
        Provider.of<CategoryProvider>(context, listen: false).fetchCategories(),
      ]);
      if (!context.mounted) return;
      notifyListeners();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
      debugPrint('Error in showEditPaymentForm: $e');
    }

    await dialogFuture;
  }

  void filterPayments(String query) {
    if (query.isEmpty && _startDate == null && _endDate == null) {
      _filteredPayments = List.from(_payments);
    } else {
      _filteredPayments = _payments.where((payment) {
        final description = payment.description.toLowerCase();
        final category = payment.category.toLowerCase();
        final type = payment.type.toLowerCase();
        final amount = payment.totalAmount.toString();
        final customerName = payment.customerName.toLowerCase();
        final transactionType = payment.transactionType.toLowerCase();
        final matchesQuery = query.isEmpty ||
            description.contains(query.toLowerCase()) ||
            category.contains(query.toLowerCase()) ||
            type.contains(query.toLowerCase()) ||
            amount.contains(query) ||
            customerName.contains(query.toLowerCase()) ||
            transactionType.contains(query.toLowerCase());

        final matchesDateRange = (_startDate == null ||
                payment.date.isAtSameMomentAs(_startDate!) ||
                payment.date.isAfter(_startDate!)) &&
            (_endDate == null ||
                payment.date.isAtSameMomentAs(_endDate!) ||
                payment.date.isBefore(_endDate!.add(const Duration(days: 1))));

        return matchesQuery && matchesDateRange;
      }).toList();
    }

    _filteredPayments.sort((a, b) => a.date.compareTo(b.date));
    _calculateTotal();
    notifyListeners();
  }

  void _calculateTotal() {
    _totalExpenses = _filteredPayments.fold(
        0.0, (sum, payment) => sum + payment.totalAmount);
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> pickImage() async {
    try {
      // For image picking, we don't need storage permissions on modern Android
      // The image_picker plugin handles this automatically with scoped storage

      final pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
        requestFullMetadata: false, // Privacy friendly
      );

      if (pickedFile != null) {
        final file = File(pickedFile.path);
        final sizeInBytes = await file.length();
        const maxSize = 5 * 1024 * 1024; // 5MB limit

        if (sizeInBytes > maxSize) {
          _errorMessage = 'Selected image exceeds 5MB limit';
          _selectedImage = null;
        } else {
          _selectedImage = file;
          _errorMessage = null;
        }
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Error picking image: $e';
      _selectedImage = null;
      notifyListeners();
    }
  }

  void updateCategory(String category) {
    // Allowing empty category to clear the selection
    _selectedCategory = category;
    if (_descriptionController.text.isEmpty) {
      if (category == 'tt') {
        _descriptionController.text = '';
        _isRecurring = true;
      } else {
        _descriptionController.text = '';
        _isRecurring = false;
      }
    }
    notifyListeners();
  }

  void setIsRecurring(bool value) {
    _isRecurring = value;
    notifyListeners();
  }

  void updateType(String type) {
    _selectedType = type;
    notifyListeners();
  }

  void updateCustomer(String name, String? id) {
    _customerNameController.text = name;
    _selectedCustomerId = id;
    notifyListeners();
  }

  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _selectedDate) {
      _selectedDate = picked;
      _dateController.text = DateFormat('yyyy-MM-dd').format(_selectedDate);
      notifyListeners();
    }
  }

  Future<void> selectDueDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? _selectedDate,
      firstDate: _selectedDate,
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _selectedDueDate) {
      _selectedDueDate = picked;
      _dueDateController.text =
          DateFormat('yyyy-MM-dd').format(_selectedDueDate!);
      notifyListeners();
    }
  }

  Future<void> selectStartDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      _startDate = picked;
      _startDateController.text = DateFormat('yyyy-MM-dd').format(_startDate!);
      filterPayments(_customerNameController.text);
      notifyListeners();
    }
  }

  Future<void> selectEndDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? DateTime.now(),
      firstDate: _startDate ?? DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      _endDate = picked;
      _endDateController.text = DateFormat('yyyy-MM-dd').format(_endDate!);
      filterPayments(_customerNameController.text);
      notifyListeners();
    }
  }

  void setDateRange(String startDate, String endDate) {
    _startDateController.text = startDate;
    _endDateController.text = endDate;
    try {
      _startDate = DateFormat('yyyy-MM-dd').parse(startDate);
      _endDate = DateFormat('yyyy-MM-dd').parse(endDate);
    } catch (e) {
      _startDate = null;
      _endDate = null;
    }
    filterPayments(_customerNameController.text);
    notifyListeners();
  }

  void updateRecurring(bool value) {
    _isRecurring = value;
    notifyListeners();
  }

  final List<Map<String, dynamic>> _paymentTypes = [
    {'name': 'Cash', 'icon': Icons.money},
    {'name': 'Bank Transfer', 'icon': Icons.account_balance},
    {'name': 'Mobile Money', 'icon': Icons.phone_android},
    {'name': 'Credit Card', 'icon': Icons.credit_card},
    {'name': 'Debit Card', 'icon': Icons.credit_card},
  ];
}
