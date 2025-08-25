import 'package:digitalcashbook/views/debitscreen/debits_screen.dart';
import 'package:digitalcashbook/views/credits%20screen/credit_screen.dart';
import 'package:digitalcashbook/views/categoryManagement/category_management_screen.dart';
import 'package:digitalcashbook/views/customerManagement/customer_management_screen.dart';
import 'package:digitalcashbook/views/homescreen/home_screen.dart';
import 'package:digitalcashbook/views/registrationscreen/login_screen.dart';
import 'package:digitalcashbook/views/reportscreen/report_screen.dart';
import 'package:digitalcashbook/views/settings/setting_screen.dart';
import 'package:digitalcashbook/views/siteSettings/site_setting_screen.dart';
import 'package:digitalcashbook/views/userManagement/user_management_screen.dart';
import 'package:digitalcashbook/views/widgets/custom_bottom_nav.dart';
import 'package:flutter/material.dart';
import 'routes_names.dart';

class AppRoutes {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRouteNames.login:
        return _noAnimationRoute(const LoginScreen());

      case AppRouteNames.home:
        return _noAnimationRoute(const HomePage());
      case AppRouteNames.main:
        return _noAnimationRoute(
          const MainScreen(),
        );
      case AppRouteNames.debits:
        return _noAnimationRoute(const DebitsScreen());

      case AppRouteNames.receipts:
        return _noAnimationRoute(const CreditsScreen());

      case AppRouteNames.reports:
        return _noAnimationRoute(const ReportsScreen());

      case AppRouteNames.settings:
        return _noAnimationRoute(const SettingScreen());

      case AppRouteNames.userManagement:
        return _noAnimationRoute(const UserManagementScreen());
      case AppRouteNames.categoryManagement:
        return _noAnimationRoute(ManageCategoriesScreen());

      case AppRouteNames.customerManagement:
        return _noAnimationRoute(CustomerManagementScreen());

      case AppRouteNames.siteSettings:
        return _noAnimationRoute(const SiteSettingsScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('No route defined for this path')),
          ),
        );
    }
  }

  static PageRouteBuilder _noAnimationRoute(Widget child) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return child;
      },
    );
  }
}
