import 'package:digitalcashbook/core/constants/colors.dart';
import 'package:digitalcashbook/data/models/manage_categories_model.dart';
import 'package:digitalcashbook/providers/login_provider.dart';
import 'package:digitalcashbook/providers/site_setting_provider.dart';
import 'package:digitalcashbook/routes/routes_names.dart';
import 'package:digitalcashbook/views/categoryManagement/category_management_screen.dart';
import 'package:digitalcashbook/views/customerManagement/customer_management_screen.dart';
import 'package:digitalcashbook/views/inventory%20management/inventory_management_screen.dart';
import 'package:digitalcashbook/views/siteSettings/site_setting_screen.dart';
import 'package:digitalcashbook/views/userManagement/user_management_screen.dart';
import 'package:digitalcashbook/views/widgets/custom_bottom_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  @override
  Widget build(BuildContext context) {
    final loginProvider = Provider.of<LoginProvider>(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'Profile Settings',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer<SiteSettingsProvider>(
        builder: (context, settingsProvider, _) {
          // Show loading indicator for the whole screen if settings are not loaded
          if (settingsProvider.siteNameController.text.isEmpty &&
              settingsProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // Handle case where settings failed to load
          if (settingsProvider.siteNameController.text.isEmpty) {
            return const Center(child: Text('Failed to load settings'));
          }

          return SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
              child: Center(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Profile Image Section with Loader
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary,
                          width: 3.w,
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircleAvatar(
                            radius: 60.r,
                            backgroundColor:
                                const Color.fromARGB(255, 255, 252, 252),
                            backgroundImage: settingsProvider.logoPath !=
                                        null &&
                                    settingsProvider.logoPath!
                                        .startsWith('http')
                                ? NetworkImage(settingsProvider.logoPath!)
                                : const AssetImage(
                                        'assets/images/profile_placeholder.png')
                                    as ImageProvider,
                            child: settingsProvider.logoPath == null ||
                                    !settingsProvider.logoPath!
                                        .startsWith('http')
                                ? Icon(
                                    Icons.person,
                                    size: 60.r,
                                    color: AppColors.darkGrey.withOpacity(0.5),
                                  )
                                : null,
                          ),
                          // Show loader only when logo is loading
                          if (settingsProvider.isLoading)
                            CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.primary),
                              strokeWidth: 3.w,
                            ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    // User Name
                    Text(
                      settingsProvider.siteNameController.text,
                      style: TextStyle(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGrey,
                      ),
                    ),
                    SizedBox(height: 24.h),

                    ButtonRow(
                      icon: Icons.person_outline,
                      text: 'user management',
                      onPressed: () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder:
                                (context, animation, secondaryAnimation) =>
                                    UserManagementScreen(),
                            transitionDuration: Duration.zero,
                            reverseTransitionDuration: Duration.zero,
                          ),
                        );
                      },
                    ),

                    SizedBox(height: 12.h),
                    ButtonRow(
                      icon: Icons.people_alt_outlined,
                      text: 'customer management',
                      onPressed: () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder:
                                (context, animation, secondaryAnimation) =>
                                    CustomerManagementScreen(),
                            transitionDuration: Duration.zero,
                            reverseTransitionDuration: Duration.zero,
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 12.h),
                    ButtonRow(
                      icon: Icons.category_outlined,
                      text: 'category management',
                      onPressed: () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder:
                                (context, animation, secondaryAnimation) =>
                                    ManageCategoriesScreen(),
                            transitionDuration: Duration.zero,
                            reverseTransitionDuration: Duration.zero,
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 12.h),
                    ButtonRow(
                      icon: Icons.inventory_2_outlined,
                      text: 'Inventory management',
                      onPressed: () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder:
                                (context, animation, secondaryAnimation) =>
                                    InventoryManagementScreen(),
                            transitionDuration: Duration.zero,
                            reverseTransitionDuration: Duration.zero,
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 12.h),
                    ButtonRow(
                      icon: Icons.settings_outlined,
                      text: 'site setting',
                      onPressed: () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder:
                                (context, animation, secondaryAnimation) =>
                                    SiteSettingsScreen(),
                            transitionDuration: Duration.zero,
                            reverseTransitionDuration: Duration.zero,
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 12.h),
                    ButtonRow(
                      icon: Icons.logout,
                      text: 'LogOut',
                      onPressed: () async {
                        await loginProvider.logout();
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          AppRouteNames.login,
                          (route) => false,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
