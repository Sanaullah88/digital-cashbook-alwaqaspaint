import 'dart:io';
import 'package:digitalcashbook/core/services/credit_service.dart';
import 'package:digitalcashbook/providers/customer_management_provider.dart';
import 'package:digitalcashbook/views/widgets/custom_receipt_form.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:digitalcashbook/data/models/credit_model.dart';
import 'package:digitalcashbook/providers/login_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CreditViewModel extends ChangeNotifier {
  final CreditService _creditService;
  List<Credit> _credits = [];
  List<Credit> _creditFilteredCredits = [];
  List<Credit> _reportFilteredCredits = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _error;
  final _formKey = GlobalKey<FormState>();
  final _totalAmountController = TextEditingController();
  final _receivableController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _dateController = TextEditingController();
  final _dueDateController = TextEditingController();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();
  final _customerNameController = TextEditingController();

  final _reportSearchController = TextEditingController();
  final _reportStartDateController = TextEditingController();
  final _reportEndDateController = TextEditingController();
  String? _selectedCustomerId;
  bool _isRecurring = false;
  String? _userId; // Added to store userId from SharedPreferences

  DateTime _selectedDate = DateTime.now();
  DateTime? _selectedDueDate;
  DateTime? _startDate;
  DateTime? _endDate;
  DateTime? _reportStartDate;
  DateTime? _reportEndDate;
  String _selectedCategory = '';
  String _selectedType = 'Cash';
  File? _selectedImage;

  final List<Map<String, dynamic>> _paymentTypes = [
    {'name': 'Cash', 'icon': Icons.money},
    {'name': 'Bank Transfer', 'icon': Icons.account_balance},
    {'name': 'Mobile Money', 'icon': Icons.phone_android},
    {'name': 'Credit Card', 'icon': Icons.credit_card},
    {'name': 'Debit Card', 'icon': Icons.credit_card},
  ];

  List<Credit> get creditFilteredCredits => _creditFilteredCredits;
  List<Credit> get reportFilteredCredits => _reportFilteredCredits;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  String? get error => _error;
  GlobalKey<FormState> get formKey => _formKey;
  TextEditingController get totalAmountController => _totalAmountController;
  TextEditingController get receivableController => _receivableController;
  TextEditingController get descriptionController => _descriptionController;
  TextEditingController get dateController => _dateController;
  TextEditingController get dueDateController => _dueDateController;
  TextEditingController get startDateController => _startDateController;
  TextEditingController get endDateController => _endDateController;
  TextEditingController get reportSearchController => _reportSearchController;
  TextEditingController get reportStartDateController =>
      _reportStartDateController;
  TextEditingController get reportEndDateController => _reportEndDateController;
  TextEditingController get customerNameController => _customerNameController;
  String? get selectedCustomerId => _selectedCustomerId;
  String get selectedCategory => _selectedCategory;
  String get selectedType => _selectedType;
  File? get selectedImage => _selectedImage;
  bool get isRecurring => _isRecurring;
  List<Map<String, dynamic>> get paymentTypes => _paymentTypes;

  CreditViewModel({CreditService? creditService})
      : _creditService = creditService ?? CreditService() {
    _loadUserId();
    fetchCredits();
  }

  Future<void> _loadUserId() async {
    final prefs = await SharedPreferences.getInstance();
    _userId = prefs.getString('user_id');
    debugPrint('Loaded userId: ${_userId != null ? '***' : null}');
    notifyListeners();
  }

  void setIsRecurring(bool value) {
    _isRecurring = value;
    notifyListeners();
  }

  Future<void> fetchCredits({int retryCount = 3}) async {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isLoading = true;
      notifyListeners();
    });

    try {
      _credits = await _creditService.fetchCredits();
      _creditFilteredCredits = _credits;
      _reportFilteredCredits = _credits;
      _error = null;
    } catch (e) {
      if (retryCount > 0 && e.toString().contains('Server error: 500')) {
        await Future.delayed(const Duration(seconds: 2));
        return fetchCredits(retryCount: retryCount - 1);
      }
      _error = e.toString();
      if (_error!.contains('No auth token found')) {
        _error = 'Session expired. Please log in again.';
      } else if (_error!.contains('Server error')) {
        _error = 'Server error. Please try again later.';
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isLoading = false;
      notifyListeners();
    });
  }

  void resetDateFilters() {
    _startDate = null;
    _endDate = null;
    _startDateController.clear();
    _endDateController.clear();
    _creditFilteredCredits = _credits;
    notifyListeners();
  }

  void resetReportDateFilters() {
    _reportStartDate = null;
    _reportEndDate = null;
    _reportStartDateController.clear();
    _reportEndDateController.clear();
    _reportFilteredCredits = _credits;
    notifyListeners();
  }

  void searchCredits(String query) {
    if (query.isEmpty && _startDate == null && _endDate == null) {
      _creditFilteredCredits = _credits;
    } else {
      _creditFilteredCredits = _credits.where((credit) {
        final matchesQuery = query.isEmpty ||
            credit.description.toLowerCase().contains(query.toLowerCase()) ||
            credit.totalAmount.toString().contains(query) ||
            credit.receivable.toString().contains(query) ||
            credit.date.toIso8601String().contains(query) ||
            credit.category.toLowerCase().contains(query.toLowerCase()) ||
            credit.type.toLowerCase().contains(query.toLowerCase()) ||
            credit.customerName.toLowerCase().contains(query.toLowerCase());

        final matchesDateRange = (_startDate == null ||
                credit.date.isAtSameMomentAs(_startDate!) ||
                credit.date.isAfter(_startDate!)) &&
            (_endDate == null ||
                credit.date.isAtSameMomentAs(_endDate!) ||
                credit.date.isBefore(_endDate!.add(const Duration(days: 1))));

        return matchesQuery && matchesDateRange;
      }).toList();
    }
    notifyListeners();
  }

  void searchCreditsReport(String query) {
    if (query.isEmpty && _reportStartDate == null && _reportEndDate == null) {
      _reportFilteredCredits = _credits;
    } else {
      _reportFilteredCredits = _credits.where((credit) {
        final matchesQuery = query.isEmpty ||
            credit.description.toLowerCase().contains(query.toLowerCase()) ||
            credit.totalAmount.toString().contains(query) ||
            credit.receivable.toString().contains(query) ||
            credit.date.toIso8601String().contains(query) ||
            credit.category.toLowerCase().contains(query.toLowerCase()) ||
            credit.type.toLowerCase().contains(query.toLowerCase()) ||
            credit.customerName.toLowerCase().contains(query.toLowerCase());

        final matchesDateRange = (_reportStartDate == null ||
                credit.date.isAtSameMomentAs(_reportStartDate!) ||
                credit.date.isAfter(_reportStartDate!)) &&
            (_reportEndDate == null ||
                credit.date.isAtSameMomentAs(_reportEndDate!) ||
                credit.date
                    .isBefore(_reportEndDate!.add(const Duration(days: 1))));

        return matchesQuery && matchesDateRange;
      }).toList();
    }
    notifyListeners();
  }

  void sortByDate() {
    _creditFilteredCredits.sort((a, b) => b.date.compareTo(a.date));
    _reportFilteredCredits.sort((a, b) => b.date.compareTo(a.date));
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
    if (picked != null && picked != _startDate) {
      _startDate = picked;
      _startDateController.text = DateFormat('yyyy-MM-dd').format(_startDate!);
      searchCredits('');
      notifyListeners();
    }
  }

  Future<void> selectStartDateReport(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _reportStartDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _reportStartDate) {
      _reportStartDate = picked;
      _reportStartDateController.text =
          DateFormat('yyyy-MM-dd').format(_reportStartDate!);
      searchCreditsReport('');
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
    if (picked != null && picked != _endDate) {
      _endDate = picked;
      _endDateController.text = DateFormat('yyyy-MM-dd').format(_endDate!);
      searchCredits('');
      notifyListeners();
    }
  }

  Future<void> selectEndDateReport(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _reportEndDate ?? DateTime.now(),
      firstDate: _reportStartDate ?? DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _reportEndDate) {
      _reportEndDate = picked;
      _reportEndDateController.text =
          DateFormat('yyyy-MM-dd').format(_reportEndDate!);
      searchCreditsReport('');
      notifyListeners();
    }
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
    _selectedCategory = category;
    if (category == 'ttes') {
      _descriptionController.text = '';
    } else if (category == 'j') {
      _descriptionController.text = '';
    }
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

  Future<void> showAddCreditForm(BuildContext context) async {
    try {
      // Initialize form fields immediately
      _totalAmountController.clear();
      _receivableController.clear();
      _descriptionController.clear();
      _dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
      _dueDateController.clear();
      _selectedCategory = '';
      _selectedType = 'Cash';
      _selectedImage = null;
      _customerNameController.clear();
      _selectedCustomerId = null;
      _isRecurring = false;
      _selectedDate = DateTime.now();
      _selectedDueDate = null;

      // Show the form immediately
      if (!context.mounted) return;
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (context) => const CreditForm(),
      );

      // Fetch customers in the background
      final customerProvider =
          Provider.of<CustomerProvider>(context, listen: false);
      if (customerProvider.customers.isEmpty) {
        // Only fetch if customer list is empty to avoid redundant network calls
        await customerProvider.fetchCustomers();
        if (!context.mounted) return;
        notifyListeners(); // Update UI if customers are loaded after form display
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading customers: $e')),
        );
      }
      debugPrint('Error in showAddCreditForm: $e');
    }
  }

  Future<void> showEditCreditForm(BuildContext context, Credit credit) async {
    try {
      // Initialize form fields immediately
      _totalAmountController.text = credit.totalAmount.toStringAsFixed(2);
      _receivableController.text = credit.receivable.toStringAsFixed(2);
      _descriptionController.text = credit.description;
      _dateController.text = DateFormat('yyyy-MM-dd').format(credit.date);
      _dueDateController.text = credit.dueDate != null
          ? DateFormat('yyyy-MM-dd').format(credit.dueDate!)
          : '';
      _selectedDate = credit.date;
      _selectedDueDate = credit.dueDate;
      _selectedType = _paymentTypes.any((type) => type['name'] == credit.type)
          ? credit.type
          : _paymentTypes.first['name'];
      _selectedImage = null;
      _isRecurring = credit.isRecurring;

      final customerProvider =
          Provider.of<CustomerProvider>(context, listen: false);
      final customerExists =
          customerProvider.customers.any((c) => c.id == credit.customerId);
      if (customerExists) {
        _customerNameController.text = credit.customerName;
        _selectedCustomerId = credit.customerId;
      } else {
        _customerNameController.text = credit.customerName;
        _selectedCustomerId = null;
        debugPrint(
            'Customer not found for ID: ${credit.customerId}. Using customer name.');
      }

      // Show the form immediately
      if (!context.mounted) return;
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (context) => CreditForm(credit: credit),
      );

      // Fetch customers in the background if necessary
      if (customerProvider.customers.isEmpty) {
        await customerProvider.fetchCustomers();
        if (!context.mounted) return;
        // Update customer selection if the customer is found after fetching
        final updatedCustomerExists =
            customerProvider.customers.any((c) => c.id == credit.customerId);
        if (updatedCustomerExists && _selectedCustomerId == null) {
          _customerNameController.text = credit.customerName;
          _selectedCustomerId = credit.customerId;
          notifyListeners();
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading customers: $e')),
        );
      }
      debugPrint('Error in showEditCreditForm: $e');
    }
  }

  Future<void> addCredit(BuildContext context) async {
    if (_isSubmitting) return;
    if (_formKey.currentState!.validate()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _isLoading = true;
        _isSubmitting = true;
        notifyListeners();
      });

      try {
        if (_userId == null) {
          throw Exception('User ID not found. Please log in again.');
        }

        debugPrint('Adding credit with:');
        debugPrint('Total Amount: ${_totalAmountController.text}');
        debugPrint('Receivable: ${_receivableController.text}');
        debugPrint('Description: ${_descriptionController.text}');
        debugPrint('Type: $_selectedType');
        debugPrint('Category: $_selectedCategory');
        debugPrint('Date: ${_dateController.text}');
        debugPrint('Due Date: ${_dueDateController.text}');
        debugPrint('Customer Name: ${_customerNameController.text}');
        debugPrint('Customer ID: $_selectedCustomerId');
        debugPrint('Is Recurring: $_isRecurring');
        debugPrint('Image: ${_selectedImage?.path}');
        debugPrint('User ID: $_userId');

        await _creditService.addCredit(
          totalAmount: double.parse(_totalAmountController.text),
          receivable: double.parse(_receivableController.text),
          description: _descriptionController.text,
          type: _selectedType,
          category: _selectedCategory,
          date: _dateController.text,
          customerName: _customerNameController.text,
          customerId: _selectedCustomerId,
          image: _selectedImage,
          isRecurring: _isRecurring,
          transactionType: 'receivable',
          dueDate: _dueDateController.text.isNotEmpty
              ? _dueDateController.text
              : null,
        );

        await fetchCredits();

        _totalAmountController.clear();
        _receivableController.clear();
        _descriptionController.clear();
        _dateController.clear();
        _dueDateController.clear();
        _customerNameController.clear();
        _selectedCustomerId = null;
        _selectedImage = null;
        _isRecurring = false;
        _error = null;

        WidgetsBinding.instance.addPostFrameCallback((_) {
          _isLoading = false;
          _isSubmitting = false;
          notifyListeners();
          if (context.mounted) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Credit added successfully')),
            );
          }
        });
      } catch (e) {
        _error = e.toString();
        if (_error!.contains('No auth token found') ||
            _error!.contains('No user ID found')) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _isLoading = false;
            _isSubmitting = false;
            notifyListeners();
            if (context.mounted) {
              handleUnauthorized(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Session expired. Please log in again.')),
              );
            }
          });
          return;
        } else if (_error!.contains('Invalid date format')) {
          _error = 'Please enter a valid date format (YYYY-MM-DD).';
        } else if (_error!.contains('Server error')) {
          _error = 'Server error. Please try again later.';
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _isLoading = false;
          _isSubmitting = false;
          notifyListeners();
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(_error!)),
            );
          }
        });
      }
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please fill in all required fields')),
          );
        }
      });
    }
  }

  Future<void> updateCredit(BuildContext context, Credit credit) async {
    if (_isSubmitting) return;
    if (_formKey.currentState!.validate()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _isLoading = true;
        _isSubmitting = true;
        notifyListeners();
      });

      try {
        if (_userId == null) {
          throw Exception('User ID not found. Please log in again.');
        }

        debugPrint('Updating credit with:');
        debugPrint('ID: ${credit.id}');
        debugPrint('Total Amount: ${_totalAmountController.text}');
        debugPrint('Receivable: ${_receivableController.text}');
        debugPrint('Description: ${_descriptionController.text}');
        debugPrint('Type: $_selectedType');
        debugPrint('Category: $_selectedCategory');
        debugPrint('Date: ${_dateController.text}');
        debugPrint('Due Date: ${_dueDateController.text}');
        debugPrint('Customer Name: ${_customerNameController.text}');
        debugPrint('Customer ID: $_selectedCustomerId');
        debugPrint('Is Recurring: $_isRecurring');
        debugPrint('Image: ${_selectedImage?.path}');
        debugPrint('User ID: $_userId');

        await _creditService.updateCredit(
          id: credit.id,
          totalAmount: double.parse(_totalAmountController.text),
          receivable: double.parse(_receivableController.text),
          description: _descriptionController.text,
          type: _selectedType,
          category: _selectedCategory,
          date: _dateController.text,
          customerName: _customerNameController.text,
          customerId: _selectedCustomerId,
          image: _selectedImage,
          isRecurring: _isRecurring,
          transactionType: 'receivable',
          dueDate: _dueDateController.text.isNotEmpty
              ? _dueDateController.text
              : null,
        );

        await fetchCredits();

        _totalAmountController.clear();
        _receivableController.clear();
        _descriptionController.clear();
        _dateController.clear();
        _dueDateController.clear();
        _customerNameController.clear();
        _selectedCustomerId = null;
        _selectedImage = null;
        _isRecurring = false;
        _error = null;

        WidgetsBinding.instance.addPostFrameCallback((_) {
          _isLoading = false;
          _isSubmitting = false;
          notifyListeners();
          if (context.mounted) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Credit updated successfully')),
            );
          }
        });
      } catch (e) {
        _error = e.toString();
        if (_error!.contains('No auth token found') ||
            _error!.contains('No user ID found')) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _isLoading = false;
            _isSubmitting = false;
            notifyListeners();
            if (context.mounted) {
              handleUnauthorized(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Session expired. Please log in again.')),
              );
            }
          });
          return;
        } else if (_error!.contains('Invalid date format')) {
          _error = 'Please enter a valid date format (YYYY-MM-DD).';
        } else if (_error!.contains('Resource not found')) {
          _error =
              'Credit not found. It may have been deleted or the ID is invalid.';
        } else if (_error!.contains('Server error')) {
          _error = 'Server error. Please try again later.';
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _isLoading = false;
          _isSubmitting = false;
          notifyListeners();
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(_error!)),
            );
          }
        });
      }
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please fill in all required fields')),
          );
        }
      });
    }
  }

  Future<void> deleteCredit(BuildContext context, String creditId) async {
    if (_isSubmitting) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isLoading = true;
      _isSubmitting = true;
      notifyListeners();
    });

    try {
      if (!RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(creditId)) {
        throw Exception('Invalid credit ID format: $creditId');
      }
      debugPrint('Attempting to delete credit with ID: $creditId');
      await _creditService.deleteCredit(id: creditId);

      await fetchCredits();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _isLoading = false;
        _isSubmitting = false;
        notifyListeners();
        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Credit deleted successfully')),
          );
        }
      });
    } catch (e) {
      _error = e.toString();
      debugPrint('Error in deleteCredit: $_error');
      if (_error!.contains('No auth token found')) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _isLoading = false;
          _isSubmitting = false;
          notifyListeners();
          if (context.mounted) {
            handleUnauthorized(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Session expired. Please log in again.')),
            );
          }
        });
        return;
      } else if (_error!.contains('Credit not found') ||
          _error!.contains('Resource not found')) {
        _error =
            'Credit not found. It may have been deleted or the ID is invalid.';
      } else if (_error!.contains('Server error')) {
        _error = 'Server error. Please try again later or contact support.';
      } else if (_error!.contains('Invalid credit ID format')) {
        _error = 'Invalid credit ID. Please select a valid transaction.';
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _isLoading = false;
        _isSubmitting = false;
        notifyListeners();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(_error!)),
          );
        }
      });
    }
  }

  Future<void> handleUnauthorized(BuildContext context) async {
    final loginProvider = Provider.of<LoginProvider>(context, listen: false);
    await loginProvider.logout();
    if (context.mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  void setDateRange(String startDate, String endDate) {
    if (startDate.isNotEmpty) {
      _startDate = DateTime.tryParse(startDate);
      _startDateController.text = startDate;
    } else {
      _startDate = null;
      _startDateController.clear();
    }
    if (endDate.isNotEmpty) {
      _endDate = DateTime.tryParse(endDate);
      _endDateController.text = endDate;
    } else {
      _endDate = null;
      _endDateController.clear();
    }
    searchCredits('');
  }

  void setReportDateRange(String startDate, String endDate) {
    if (startDate.isNotEmpty) {
      _reportStartDate = DateTime.tryParse(startDate);
      _reportStartDateController.text = startDate;
    } else {
      _reportStartDate = null;
      _reportStartDateController.clear();
    }
    if (endDate.isNotEmpty) {
      _reportEndDate = DateTime.tryParse(endDate);
      _reportEndDateController.text = endDate;
    } else {
      _reportEndDate = null;
      _reportEndDateController.clear();
    }
    searchCreditsReport('');
  }
}
