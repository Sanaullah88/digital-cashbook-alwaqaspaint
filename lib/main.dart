import 'package:digitalcashbook/core/network/api_client.dart';
import 'package:digitalcashbook/core/services/financial_data_service.dart';
import 'package:digitalcashbook/core/services/user_list_service.dart';
import 'package:digitalcashbook/core/services/user_service.dart';
import 'package:digitalcashbook/core/theme/theme.dart';
import 'package:digitalcashbook/providers/chart_data_provider.dart';
import 'package:digitalcashbook/providers/customer_management_provider.dart';
import 'package:digitalcashbook/providers/item_summary_provider.dart';
import 'package:digitalcashbook/providers/login_provider.dart';
import 'package:digitalcashbook/providers/manage_categories_provider.dart';
import 'package:digitalcashbook/providers/debit_provider.dart';
import 'package:digitalcashbook/providers/manage_iteam_provider.dart';
import 'package:digitalcashbook/providers/manage_product_provider.dart';
import 'package:digitalcashbook/providers/manage_quantity_alert_dialog_provider.dart';
import 'package:digitalcashbook/providers/manage_quantity_provider.dart';
import 'package:digitalcashbook/providers/period_selector_provider.dart';
import 'package:digitalcashbook/providers/credit_provider.dart';
import 'package:digitalcashbook/providers/product_summary_provider.dart';
import 'package:digitalcashbook/providers/report_provider.dart';
import 'package:digitalcashbook/providers/site_setting_provider.dart';
import 'package:digitalcashbook/providers/user_list_provider.dart';
import 'package:digitalcashbook/providers/user_provider.dart';
import 'package:digitalcashbook/routes/routes.dart';
import 'package:digitalcashbook/routes/routes_names.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    const MyApp(),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  Future<String> _getInitialRoute() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      debugPrint('Initial token check: $token');

      return (token == null || token.isEmpty)
          ? AppRouteNames.login
          : AppRouteNames.main;
    } catch (e) {
      debugPrint('Error determining initial route: $e');
      return AppRouteNames.login; // Fallback to login if there's an error
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => ApiClient()),
        ChangeNotifierProvider(create: (_) => LoginProvider()),
        ChangeNotifierProvider(create: (_) => PeriodProvider()),
        ChangeNotifierProvider(create: (_) => CreditViewModel()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) => ReportViewModel()),
        ChangeNotifierProvider(create: (_) => CustomerProvider()),
        ChangeNotifierProvider(create: (_) => SiteSettingsProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => ManageItemProvider()),
        ChangeNotifierProvider(create: (_) => ProductSummaryProvider()),
        ChangeNotifierProvider(create: (_) => ItemSummaryProvider()),
        ChangeNotifierProvider(create: (_) => ManageQuantityProvider()),
        ChangeNotifierProvider(create: (_) => ManageQuantityAlertProvider()),
        Provider(create: (_) => UserServiceImpl(http.Client())),
        ChangeNotifierProvider(
            create: (_) => UserViewModel(UserServiceImpl(http.Client()))),
        Provider(create: (_) => UserListServiceImpl(http.Client())),
        ChangeNotifierProvider(
            create: (_) =>
                UserListViewModel(UserListServiceImpl(http.Client()))),
        ChangeNotifierProvider<FinancialDataService>(
          create: (context) => FinancialDataService(
            apiClient: Provider.of<ApiClient>(context, listen: false),
          ),
        ),
        Provider<ChartDataProvider>(
          create: (context) => FinancialChartDataProvider(
            Provider.of<FinancialDataService>(context, listen: false),
          ),
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(360, 640),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return FutureBuilder<String>(
            future: _getInitialRoute(),
            builder: (context, snapshot) {
              // Show loading indicator while waiting
              if (snapshot.connectionState == ConnectionState.waiting) {
                return MaterialApp(
                  debugShowCheckedModeBanner: false,
                  home: Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  ),
                );
              }

              // Handle error case
              if (snapshot.hasError) {
                return MaterialApp(
                  debugShowCheckedModeBanner: false,
                  home: Scaffold(
                    body: Center(child: Text('Error: ${snapshot.error}')),
                  ),
                );
              }

              // When we have data, build the main app
              return MaterialApp(
                debugShowCheckedModeBanner: false,
                title: 'Digital CashBook',
                navigatorKey: navigatorKey,
                theme: appTheme(),
                initialRoute:
                    snapshot.data ?? AppRouteNames.login, // Fallback to login
                onGenerateRoute: AppRoutes.generateRoute,
              );
            },
          );
        },
      ),
    );
  }
}
