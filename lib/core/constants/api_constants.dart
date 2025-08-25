class ApiConstants {
  static const String baseUrl = 'https://digital-cashbook.vercel.app/api/';
  static const String dashboardSummaryEndpoint = 'dashboard/summary';
  static const String transactionsEndpoint = 'transactions';

  static const String reportsSummaryEndpoint = 'reports/summary/';
  static const String authRegisterEndpoint = 'auth/register';
  static const String settingsEndpoint = 'settings';
  static const String categoriesEndpoint = 'categories';
  static const String productEndpoint = 'product';
  static String getItemsQuantity({required int page, required int limit}) {
    return '${baseUrl}items/quantity?page=$page&limit=$limit';
  }

  static String updateItemQuantity(String itemId) =>
      '${baseUrl}items/$itemId/quantity';

  static String getDashboardSummaryUrl({
    String? startDate,
    String? endDate,
  }) {
    if (startDate == null ||
        endDate == null ||
        startDate.isEmpty ||
        endDate.isEmpty) {
      return '$baseUrl$dashboardSummaryEndpoint';
    }
    return '$baseUrl$dashboardSummaryEndpoint?startDate=$startDate&endDate=$endDate';
  }

  static String getTransactionsUrl() {
    return '$baseUrl$transactionsEndpoint';
  }

  static String getDebitByIdUrl(String id) {
    return '$baseUrl$transactionsEndpoint$id';
  }

  static String getProductsUrl({
    String search = '',
    int page = 1,
    int limit = 100,
  }) {
    return '$baseUrl$productEndpoint?search=$search&page=$page&limit=$limit';
  }

  static String getReportsSummaryUrl({
    String? startDate,
    String? endDate,
    String? customerId,
  }) {
    String url = '$baseUrl$reportsSummaryEndpoint?role=admin';
    if (startDate != null &&
        endDate != null &&
        startDate.isNotEmpty &&
        endDate.isNotEmpty) {
      url += '&startDate=$startDate&endDate=$endDate';
    }
    if (customerId != null && customerId.isNotEmpty) {
      url += '&customerId=$customerId';
    }
    return url;
  }

  static String getReportPdfUrl({
    String? startDate,
    String? endDate,
    String? customerId,
  }) {
    String url = '$baseUrl$reportsSummaryEndpoint?format=pdf&role=admin';
    if (startDate != null &&
        endDate != null &&
        startDate.isNotEmpty &&
        endDate.isNotEmpty) {
      url += '&startDate=$startDate&endDate=$endDate';
    }
    if (customerId != null && customerId.isNotEmpty) {
      url += '&customerId=$customerId';
    }
    return url;
  }

  static String getReportExcelUrl({
    String? startDate,
    String? endDate,
    String? customerId,
  }) {
    String url = '$baseUrl$reportsSummaryEndpoint?format=excel&role=admin';
    if (startDate != null &&
        endDate != null &&
        startDate.isNotEmpty &&
        endDate.isNotEmpty) {
      url += '&startDate=$startDate&endDate=$endDate';
    }
    if (customerId != null && customerId.isNotEmpty) {
      url += '&customerId=$customerId';
    }
    return url;
  }

  static String getAuthRegisterUrl() {
    return '$baseUrl$authRegisterEndpoint';
  }

  static String getSettingsUrl() {
    return '$baseUrl$settingsEndpoint';
  }

  static String getCategoriesUrl() {
    return '$baseUrl$categoriesEndpoint';
  }

  static String getCategoryByIdUrl(String id) {
    return '$baseUrl$categoriesEndpoint/$id';
  }
}
