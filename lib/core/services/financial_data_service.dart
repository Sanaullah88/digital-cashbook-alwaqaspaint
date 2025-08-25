import 'package:digitalcashbook/core/constants/api_constants.dart';
import 'package:digitalcashbook/core/network/api_client.dart';
import 'package:digitalcashbook/core/network/app_exceptions.dart';
import 'package:digitalcashbook/providers/login_provider.dart';
import 'package:digitalcashbook/providers/period_selector_provider.dart';
import 'package:digitalcashbook/routes/routes_names.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

abstract class FinancialDataSource {
  Map<String, dynamic> getFinancialData(DateTimeRange? dateRange);
  Future<void> fetchData(BuildContext context);
}

class FinancialDataService extends ChangeNotifier
    implements FinancialDataSource {
  final ApiClient apiClient;
  Map<String, dynamic> _financialData = {
    'totalSales': '₨ 0.00',
    'totalExpenses': '₨ 0.00',
    'openingBalance': '₨ 0.00',
    'closingBalance': '₨ 0.00',
    'netCashFlow': '₨ 0.00',
    'chartData': [
      {'color': Colors.green, 'value': 0.0},
      {'color': Colors.red, 'value': 0.0},
      {'color': Colors.orange, 'value': 0.0},
      {'color': Colors.blue, 'value': 0.0},
    ],
    'alerts': [],
    'recentTransactions': [],
  };
  bool _isLoading = false;
  String? _error;

  FinancialDataService({required this.apiClient});

  Map<String, dynamic> get financialData => _financialData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  @override
  Map<String, dynamic> getFinancialData(DateTimeRange? dateRange) {
    return _financialData;
  }

  @override
  Future<void> fetchData(BuildContext context) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final periodProvider = Provider.of<PeriodProvider>(context, listen: false);
    final loginProvider = Provider.of<LoginProvider>(context, listen: false);
    final startDate = periodProvider.formattedStartDate;
    final endDate = periodProvider.formattedEndDate;

    try {
      final headers = loginProvider.loginResponse?.token != null
          ? {'Authorization': 'Bearer ${loginProvider.loginResponse!.token}'}
          : null;
      final url = startDate.isEmpty && endDate.isEmpty
          ? '${ApiConstants.baseUrl}${ApiConstants.dashboardSummaryEndpoint}'
          : ApiConstants.getDashboardSummaryUrl(
              startDate: startDate,
              endDate: endDate,
            );
      final data = await apiClient.get(url, headers: headers);
      _financialData = _mapApiResponseToFinancialData(data);
    } catch (e) {
      _error = e.toString();
      if (e is UnauthorizedException) {
        await loginProvider.logout();
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRouteNames.login,
          (route) => false,
        );
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Map<String, dynamic> _mapApiResponseToFinancialData(
      Map<String, dynamic> apiData) {
    final totalReceipts =
        (apiData['totalReceivables'] as num?)?.toDouble() ?? 0.0;
    final totalPayments = (apiData['totalPayables'] as num?)?.toDouble() ?? 0.0;
    final openingBalance =
        (apiData['openingBalance'] as num?)?.toDouble() ?? 0.0;
    final balance = (apiData['balance'] as num?)?.toDouble() ?? 0.0;

    return {
      'totalReceivables': ' ${totalReceipts.toStringAsFixed(2)}',
      'totalPayables': ' ${totalPayments.toStringAsFixed(2)}',
      'openingBalance': ' ${openingBalance.toStringAsFixed(2)}',
      'closingBalance': ' ${balance.toStringAsFixed(2)}',
      'netCashFlow': ' ${(totalReceipts - totalPayments).toStringAsFixed(2)}',
      'chartData': [
        {'color': Colors.green, 'value': totalReceipts},
        {'color': Colors.red, 'value': totalPayments},
        {'color': Colors.orange, 'value': openingBalance},
        {'color': Colors.blue, 'value': balance},
      ],
      'alerts': apiData['alerts'] ?? [],
      'recentTransactions': apiData['recentTransactions'] ?? [],
    };
  }
}
