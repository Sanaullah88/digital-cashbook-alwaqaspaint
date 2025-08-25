import 'package:digitalcashbook/data/models/credit_model.dart';
import 'package:digitalcashbook/providers/credit_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'custom_action_button.dart';

class CustomReportCard extends StatelessWidget {
  final Credit? credit;
  final String formattedDate;
  final CreditViewModel viewModel;

  // Make all text values customizable
  final String customerText;
  final String categoryText;
  final String typeText;
  final String amountText;
  final String creditDebitLabel;

  const CustomReportCard({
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
            Container(
              width: 40.w,
              height: 30.w,
              decoration: BoxDecoration(
                color: typeColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isCredit ? Icons.arrow_upward : Icons.arrow_downward,
                color: typeColor,
                size: 20.w,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    credit!.description,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Customer: ${credit!.customerName}',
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
                    categoryText,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    typeText,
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
                    Text(
                      creditDebitLabel,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: typeColor,
                        fontWeight: FontWeight.w500,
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
