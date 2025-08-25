import 'dart:io';
import 'package:digitalcashbook/core/constants/colors.dart';
import 'package:digitalcashbook/providers/site_setting_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class SiteSettingsScreen extends StatelessWidget {
  const SiteSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SiteSettingsProvider(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Site Settings',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          centerTitle: true,
          elevation: 0,
        ),
        body: Consumer<SiteSettingsProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading &&
                provider.siteNameController.text.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            return SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Configure your site information',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 24.h),
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16.w),
                      child: Column(
                        children: [
                          TextField(
                            controller: provider.siteNameController,
                            decoration: InputDecoration(
                              labelText: 'Site Name',
                              hintText: 'Enter site name',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 14.h,
                              ),
                            ),
                          ),
                          SizedBox(height: 16.h),
                          TextField(
                            controller: provider.phoneController,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              labelText: 'Phone',
                              hintText: 'Enter phone number',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 14.h,
                              ),
                            ),
                          ),
                          SizedBox(height: 16.h),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Site Logo',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey[700],
                                ),
                              ),
                              SizedBox(height: 8.h),
                              GestureDetector(
                                onTap: () async {
                                  final pickedFile =
                                      await ImagePicker().pickImage(
                                    source: ImageSource.gallery,
                                  );
                                  if (pickedFile != null) {
                                    provider.setLogo(pickedFile.path);
                                  }
                                },
                                child: Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(
                                    vertical: 40.h,
                                    horizontal: 16.w,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.grey[300]!,
                                      width: 1,
                                    ),
                                    borderRadius: BorderRadius.circular(8.r),
                                    color: Colors.grey[50],
                                  ),
                                  child: Column(
                                    children: [
                                      if (provider.logoPath != null &&
                                          provider.logoPath!.startsWith('http'))
                                        Image.network(
                                          provider.logoPath!,
                                          height: 80.h,
                                          width: 80.w,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  Icon(
                                            Icons.image,
                                            size: 40.w,
                                            color: Colors.grey[400],
                                          ),
                                        )
                                      else if (provider.logoPath != null)
                                        Image.file(
                                          File(provider.logoPath!),
                                          height: 80.h,
                                          width: 80.w,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  Icon(
                                            Icons.image,
                                            size: 40.w,
                                            color: Colors.grey[400],
                                          ),
                                        )
                                      else
                                        Icon(
                                          Icons.image,
                                          size: 40.w,
                                          color: Colors.grey[400],
                                        ),
                                      SizedBox(height: 8.h),
                                      Text(
                                        provider.logoPath == null
                                            ? 'Choose an image'
                                            : 'Logo selected',
                                        style: TextStyle(
                                          color: provider.logoPath == null
                                              ? Colors.grey[600]
                                              : Colors.green,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 24.h),
                          SizedBox(
                            width: double.infinity,
                            child: provider.isLoading
                                ? const Center(
                                    child: CircularProgressIndicator())
                                : ElevatedButton(
                                    onPressed: () async {
                                      await provider.saveSettings(context);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      padding:
                                          EdgeInsets.symmetric(vertical: 14.h),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(8.r),
                                      ),
                                    ),
                                    child: Text(
                                      'Save Settings',
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
