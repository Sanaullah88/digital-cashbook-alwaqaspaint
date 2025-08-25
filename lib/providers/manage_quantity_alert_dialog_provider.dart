import 'package:digitalcashbook/core/services/manage_quantity_alert_service.dart';
import 'package:digitalcashbook/data/models/manage_quantity_model.dart';
import 'package:flutter/material.dart';

class ManageQuantityAlertProvider with ChangeNotifier {
  final ManageQuantityAlertService _service = ManageQuantityAlertService();
  bool _isUpdating = false;
  String? _error;
  ManageQuantityModel? _updatedItem;
  bool _isUpdateSuccessful = false; // New flag for success

  bool get isUpdating => _isUpdating;
  String? get error => _error;
  ManageQuantityModel? get updatedItem => _updatedItem;
  bool get isUpdateSuccessful => _isUpdateSuccessful;

  Future<void> updateQuantity({
    required String itemId,
    required String operation,
    required int amount,
  }) async {
    debugPrint(
        'Starting updateQuantity: itemId=$itemId, operation=$operation, amount=$amount');
    _isUpdating = true;
    _error = null;
    _updatedItem = null;
    _isUpdateSuccessful = false;
    notifyListeners();

    try {
      _updatedItem = await _service.updateItemQuantity(
        itemId: itemId,
        operation: operation,
        amount: amount,
      );
      _isUpdateSuccessful = true;
      debugPrint('Update successful, updatedItem: ${_updatedItem?.toJson()}');
    } catch (e) {
      _error = e
          .toString()
          .replaceFirst('Exception: ', ''); // Remove "Exception: " prefix
      debugPrint('Update failed with error: $_error');
    } finally {
      _isUpdating = false;
      notifyListeners();
      debugPrint(
          'Update process completed, isUpdating: $_isUpdating, error: $_error, isUpdateSuccessful: $_isUpdateSuccessful');
    }
  }

  void clearError() {
    _error = null;
    _isUpdateSuccessful = false;
    notifyListeners();
    debugPrint('Error and success state cleared');
  }
}
