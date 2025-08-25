import 'dart:io';
import 'package:digitalcashbook/core/services/site_setting_service.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SiteSettingsProvider extends ChangeNotifier {
  final SiteSettingsService _service = SiteSettingsService();
  final TextEditingController siteNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  String? logoPath;
  bool isLoading = false;

  // Keys for SharedPreferences
  static const String _siteNameKey = 'site_name';
  static const String _phoneKey = 'phone';
  static const String _logoPathKey = 'logo_path';

  SiteSettingsProvider() {
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      isLoading = true;
      notifyListeners();

      // First try to load from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final cachedSiteName = prefs.getString(_siteNameKey);
      final cachedPhone = prefs.getString(_phoneKey);
      final cachedLogoPath = prefs.getString(_logoPathKey);

      if (cachedSiteName != null ||
          cachedPhone != null ||
          cachedLogoPath != null) {
        siteNameController.text = cachedSiteName ?? '';
        phoneController.text = cachedPhone ?? '';
        logoPath = cachedLogoPath;
      }

      // Then try to load from network
      final settings = await _service.getSiteSettings();
      siteNameController.text = settings.siteName;
      phoneController.text = settings.phone;
      logoPath = settings.logo;

      // Update SharedPreferences with fresh data
      await prefs.setString(_siteNameKey, settings.siteName);
      await prefs.setString(_phoneKey, settings.phone);
      if (settings.logo != null) {
        await prefs.setString(_logoPathKey, settings.logo!);
      }
    } catch (e) {
      print('Error loading settings: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setLogo(String path) async {
    logoPath = path;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_logoPathKey, path);
    notifyListeners();
  }

  Future<void> saveSettings(BuildContext context) async {
    final siteName = siteNameController.text.trim();
    final phone = phoneController.text.trim();

    if (siteName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a site name')),
      );
      return;
    }

    try {
      isLoading = true;
      notifyListeners();

      final updatedSettings = await _service.updateSiteSettings(
        siteName: siteName,
        phone: phone,
        logo: logoPath != null ? File(logoPath!) : null,
      );

      // Update local state
      siteNameController.text = updatedSettings.siteName;
      phoneController.text = updatedSettings.phone;
      logoPath = updatedSettings.logo;

      // Update SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_siteNameKey, updatedSettings.siteName);
      await prefs.setString(_phoneKey, updatedSettings.phone);
      if (updatedSettings.logo != null) {
        await prefs.setString(_logoPathKey, updatedSettings.logo!);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings saved successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save settings: $e')),
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    siteNameController.dispose();
    phoneController.dispose();
    super.dispose();
  }
}
