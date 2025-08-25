import 'dart:io';
import 'package:digitalcashbook/core/constants/string_extension.dart';
import 'package:digitalcashbook/data/models/credit_model.dart';
import 'package:digitalcashbook/providers/credit_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'custom_action_button.dart';

class CustomCreditCard extends StatelessWidget {
  final Credit? credit;
  final String formattedDate;
  final CreditViewModel viewModel;

  // Make all text values customizable
  final String customerText;
  final String categoryText;
  final String typeText;
  final String amountText;
  final String creditDebitLabel;

  const CustomCreditCard({
    super.key,
    required this.credit,
    required this.formattedDate,
    required this.viewModel,
    required this.customerText,
    required this.categoryText,
    required this.typeText,
    required this.amountText,
    required this.creditDebitLabel,
  });

  // Updated function to show image in a dialog with zoom and download
  void _showImageDialog(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            InteractiveViewer(
              panEnabled: true,
              minScale: 0.5,
              maxScale: 4.0,
              child: Image.network(
                imageUrl,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Center(
                  child: Icon(
                    Icons.error,
                    color: Colors.white,
                    size: 50,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Positioned(
              bottom: 10,
              right: 10,
              child: IconButton(
                icon: const Icon(Icons.download, color: Colors.white),
                onPressed: () => _downloadImage(context, imageUrl),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Function to download the image
  Future<void> _downloadImage(BuildContext context, String imageUrl) async {
    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      // Fetch image data
      final response = await http.get(Uri.parse(imageUrl));
      Navigator.pop(context); // Close loading dialog

      if (response.statusCode != 200) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to fetch image')),
          );
        }
        return;
      }

      // Use device's default download behavior (no special permissions needed)
      final fileName =
          'payment_image_${DateTime.now().millisecondsSinceEpoch}.jpg';

      // For Android, use the Downloads directory via SAF
      final result = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Payment Image',
        fileName: fileName,
        type: FileType.image,
        bytes: response.bodyBytes,
      );

      if (result != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Image saved successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      Navigator.of(context, rootNavigator: true).pop(); // Close any dialogs
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error downloading image: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (credit == null) {
      return const SizedBox.shrink(); // Return empty widget if credit is null
    }

    final isCredit = credit!.type.toLowerCase() == 'credit';
    final typeColor = credit!.transactionType.toLowerCase() == 'receivable'
        ? Colors.green
        : Colors.red;

    final isRecurring = credit!.isRecurring;
    final iconBackgroundColor = typeColor.withOpacity(0.1);
    final categoryIcon = isCredit ? Icons.arrow_upward : Icons.arrow_downward;
    final iconColor = typeColor;

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: credit!.image != null
                  ? () => _showImageDialog(context, credit!.image!)
                  : null,
              child: Container(
                width: 40.w,
                height: 40.w, // Adjusted to match DebitsScreen
                decoration: BoxDecoration(
                  color: iconBackgroundColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: credit!.image != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          credit!.image!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            categoryIcon,
                            size: 20.w,
                            color: iconColor,
                          ),
                        ),
                      )
                    : Icon(
                        categoryIcon,
                        size: 20.w,
                        color: iconColor,
                      ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    credit!.description.capitalizeFirstLetter(),
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Customer: ${credit!.customerName.capitalizeFirstLetter()}',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Date: $formattedDate',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    categoryText.capitalizeFirstLetter(),
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    typeText.capitalizeFirstLetter(),
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  children: [
                    if (isRecurring)
                      Padding(
                        padding: EdgeInsets.only(right: 4.w),
                        child: Icon(
                          Icons.repeat,
                          size: 16.w,
                          color: Colors.blue,
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  amountText,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'receivable: ₨${credit!.receivable.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: credit!.transactionType.toLowerCase() == 'receivable'
                        ? Colors.green
                        : Colors.red,
                  ),
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    CustomActionButton(
                      icon: Icons.delete_outline,
                      color: Colors.red,
                      onPressed: () {
                        Future.microtask(() {
                          showDialog(
                            context: context,
                            builder: (dialogContext) {
                              return AlertDialog(
                                title: const Text('Delete Credit'),
                                content: Text(
                                    'Are you sure you want to delete the credit "${credit!.description}"?'),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(dialogContext),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(dialogContext);
                                      debugPrint(
                                          'Calling deleteCredit with ID: ${credit!.id}');
                                      Provider.of<CreditViewModel>(context,
                                              listen: false)
                                          .deleteCredit(context, credit!.id);
                                    },
                                    child: const Text('Delete',
                                        style: TextStyle(color: Colors.red)),
                                  ),
                                ],
                              );
                            },
                          );
                        });
                      },
                    ),
                    SizedBox(width: 10.w),
                    CustomActionButton(
                      icon: Icons.edit_outlined,
                      color: Colors.blue,
                      onPressed: () {
                        viewModel.showEditCreditForm(context, credit!);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
