import 'package:digitalcashbook/core/constants/colors.dart';
import 'package:digitalcashbook/core/services/financial_data_service.dart';
import 'package:digitalcashbook/main.dart';
import 'package:digitalcashbook/providers/login_provider.dart';
import 'package:digitalcashbook/providers/site_setting_provider.dart';
import 'package:digitalcashbook/routes/routes_names.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final FocusNode _passwordFocusNode = FocusNode();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _handleLogin(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final loginProvider = Provider.of<LoginProvider>(context, listen: false);
    final financialDataService =
        Provider.of<FinancialDataService>(context, listen: false);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await loginProvider.loginUser(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );

      if (loginProvider.loginResponse?.success ?? false) {
        await financialDataService.fetchData(context);
        Navigator.pop(context);
        MyApp.navigatorKey.currentState?.pushNamedAndRemoveUntil(
          AppRouteNames.main,
          (route) => false,
        );
      } else {
        Navigator.pop(context);

        Future.delayed(const Duration(milliseconds: 100), () {
          _showErrorSnackbar(
              loginProvider.errorMessage ?? 'Please enter correct credentials');
        });
      }
    } catch (e) {
      Navigator.pop(context);

      Future.delayed(const Duration(milliseconds: 100), () {
        _showErrorSnackbar(
            loginProvider.errorMessage ?? 'Please enter correct credentials');
      });
    }
  }

  void _showErrorSnackbar(String message) {
    if (!mounted) return;

    // Ensure keyboard stays dismissed
    FocusScope.of(context).unfocus();

    ScaffoldMessenger.of(context).clearSnackBars();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
        margin: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
        duration: const Duration(seconds: 3),
        elevation: 6,
      ),
    );
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email';
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your password';
    }
    if (value.trim().length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final loginProvider = Provider.of<LoginProvider>(context);
    final settingsProvider = Provider.of<SiteSettingsProvider>(context);
    // HINT: Use hard-coded color as fallback to prevent flash
    final primaryColor =
        Theme.of(context).primaryColor ?? const Color(0xFF008080);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: const Color(0xFF008080).withOpacity(0.8),
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor ??
            const Color(0xFF008080),
        automaticallyImplyLeading: false,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF008080),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top,
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 24.w,
                right: 24.w,
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    SizedBox(height: 40.h),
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
                            // HINT: Hard-code CircleAvatar color to prevent flash
                            backgroundColor:
                                const Color.fromARGB(255, 255, 255, 255),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                if (settingsProvider.logoPath != null &&
                                    settingsProvider.logoPath!
                                        .startsWith('http'))
                                  ClipOval(
                                    child: Image.network(
                                      settingsProvider.logoPath!,
                                      width: 150.r,
                                      height: 150.r,
                                      fit: BoxFit.cover,
                                      // HINT: Add errorBuilder to handle image load failures
                                      errorBuilder:
                                          (context, error, stackTrace) => Icon(
                                        Icons.person,
                                        size: 60.r,
                                        color:
                                            AppColors.darkGrey.withOpacity(0.5),
                                      ),
                                    ),
                                  ),
                                // HINT: Show placeholder icon if no logo
                                if (settingsProvider.logoPath == null ||
                                    !settingsProvider.logoPath!
                                        .startsWith('http'))
                                  Icon(
                                    Icons.person,
                                    size: 60.r,
                                    color: AppColors.darkGrey.withOpacity(0.5),
                                  ),
                              ],
                            ),
                          ),
                          if (settingsProvider.isLoading)
                            CircularProgressIndicator(
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(primaryColor),
                              strokeWidth: 3.w,
                            ),
                        ],
                      ),
                    ),
                    SizedBox(height: 18.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          'Welcome to ',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white70,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(1, 1),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          settingsProvider.siteNameController.text.isNotEmpty
                              ? settingsProvider.siteNameController.text
                              : '',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 6,
                                offset: const Offset(1, 1),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 40.h),
                    Container(
                      padding: EdgeInsets.all(24.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        autovalidateMode: AutovalidateMode.disabled,
                        child: SizedBox(
                          height: 200.h,
                          child: Column(
                            children: [
                              TextFormField(
                                controller: _emailController,
                                decoration: InputDecoration(
                                  labelText: 'Email',
                                  prefixIcon:
                                      Icon(Icons.email_outlined, size: 20.w),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide:
                                        BorderSide(color: Colors.grey.shade300),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide:
                                        BorderSide(color: Colors.grey.shade300),
                                  ),
                                  filled: true,
                                  fillColor: Colors.grey.shade50,
                                ),
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                validator: _validateEmail,
                                onFieldSubmitted: (_) {
                                  FocusScope.of(context)
                                      .requestFocus(_passwordFocusNode);
                                },
                              ),
                              SizedBox(height: 16.h),
                              TextFormField(
                                controller: _passwordController,
                                focusNode: _passwordFocusNode,
                                enableInteractiveSelection: false,
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  prefixIcon:
                                      Icon(Icons.lock_outlined, size: 20.w),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      loginProvider.isPasswordVisible
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      size: 20.w,
                                    ),
                                    onPressed: () {
                                      loginProvider.togglePasswordVisibility();
                                    },
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide:
                                        BorderSide(color: Colors.grey.shade300),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide:
                                        BorderSide(color: Colors.grey.shade300),
                                  ),
                                  filled: true,
                                  fillColor: Colors.grey.shade50,
                                ),
                                obscureText: !loginProvider.isPasswordVisible,
                                validator: _validatePassword,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) {
                                  _handleLogin(context);
                                },
                              ),
                              SizedBox(height: 24.h),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: loginProvider.isLoading
                                      ? null
                                      : () => _handleLogin(context),
                                  style: ButtonStyle(
                                    backgroundColor: WidgetStateProperty.all(
                                        const Color(0xFF008080)), // Always teal
                                    foregroundColor: WidgetStateProperty.all(
                                        Colors.white), // Text color
                                    overlayColor: WidgetStateProperty.all(
                                        Colors.transparent), // No splash color
                                    elevation: WidgetStateProperty.all(2),
                                    padding: WidgetStateProperty.all(
                                        EdgeInsets.symmetric(vertical: 16.h)),
                                    shape: WidgetStateProperty.all(
                                      RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12.r),
                                      ),
                                    ),
                                    textStyle: WidgetStateProperty.all(
                                      const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                  ),
                                  child: const Text('LOGIN'),
                                ),
                              ),
                              SizedBox(height: 16.h),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const Expanded(child: SizedBox()),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
