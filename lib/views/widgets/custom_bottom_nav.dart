import 'package:digitalcashbook/core/constants/colors.dart';
import 'package:digitalcashbook/views/credits%20screen/credit_screen.dart';
import 'package:digitalcashbook/views/debitscreen/debits_screen.dart';
import 'package:digitalcashbook/views/homescreen/home_screen.dart';
import 'package:digitalcashbook/views/reportscreen/report_screen.dart';
import 'package:digitalcashbook/views/settings/setting_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  DateTime? _lastBackPressTime;

  // Key for each navigator to maintain separate navigation stacks
  final List<GlobalKey<NavigatorState>> _navigatorKeys = [
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
  ];

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: [
            _buildNavigator(0, const HomePage()),
            _buildNavigator(1, const CreditsScreen()),
            _buildNavigator(2, const DebitsScreen()),
            _buildNavigator(3, const ReportsScreen()),
            _buildNavigator(4, const SettingScreen()),
          ],
        ),
        bottomNavigationBar: _buildBottomNavBar(),
      ),
    );
  }

  Widget _buildNavigator(int index, Widget screen) {
    return Navigator(
      key: _navigatorKeys[index],
      onGenerateRoute: (settings) => MaterialPageRoute(
        builder: (context) => screen,
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (index) {
        if (index == _currentIndex) {
          // Pop to first route if we're already on this tab
          _navigatorKeys[index]
              .currentState
              ?.popUntil((route) => route.isFirst);
        } else {
          setState(() => _currentIndex = index);
        }
      },
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppColors.closingBalance,
      unselectedItemColor: Colors.grey,
      items: const [
        BottomNavigationBarItem(
            icon: Icon(Icons.dashboard), label: 'Dashboard'),
        BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long), label: 'Credits'),
        BottomNavigationBarItem(icon: Icon(Icons.payment), label: 'Debits'),
        BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'Reports'),
        BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
      ],
    );
  }

  Future<bool> _onWillPop() async {
    final currentNavigator = _navigatorKeys[_currentIndex].currentState;

    // First try popping the current navigator
    if (currentNavigator?.canPop() ?? false) {
      currentNavigator?.pop();
      return false;
    }

    // If on home tab and nothing to pop, do double-tap exit
    if (_currentIndex == 0) {
      final now = DateTime.now();
      if (_lastBackPressTime == null ||
          now.difference(_lastBackPressTime!) > const Duration(seconds: 2)) {
        _lastBackPressTime = now;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Press back again to exit'),
            duration: Duration(seconds: 2),
          ),
        );
        return false;
      }
      // Exit the app
      SystemNavigator.pop(); // This is better for Android
      return true;
    }

    // If on other tabs, switch to home tab
    setState(() => _currentIndex = 0);
    return false;
  }
}
