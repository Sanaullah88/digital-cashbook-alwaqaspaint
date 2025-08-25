import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class SummaryMetrics extends StatelessWidget {
  final List<Map<String, dynamic>> metrics;

  const SummaryMetrics({required this.metrics, super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
        childAspectRatio: 1.1,
      ),
      itemCount: metrics.length,
      itemBuilder: (context, index) {
        final metric = metrics[index];
        return _buildSummaryCardItem(
          metric['title'] as String,
          metric['value'] as String,
          metric['color'] as Color,
        );
      },
    );
  }

  Widget _buildSummaryCardItem(String title, String value, Color color) {
    // Format the value to ensure it starts with PKR
    String formattedValue = value;
    if (!value.startsWith('Pkr: ')) {
      if (value.startsWith('₨ ')) {
        formattedValue = value.replaceFirst('₨ ', 'Pkr: ');
      } else if (value.isNotEmpty && value != '0.00') {
        formattedValue = 'Pkr: $value';
      } else {
        formattedValue = 'Pkr: 0.00';
      }
    }

    // Get appropriate icon based on title
    IconData iconData;
    switch (title) {
      case 'Total Credits':
        iconData = Icons.arrow_circle_up_rounded;
        break;
      case 'Total Debits':
        iconData = Icons.arrow_circle_down_rounded;
        break;
      case 'Opening Balance':
        iconData = Icons.account_balance_wallet_rounded;
        break;
      case 'Closing Balance':
        iconData = Icons.account_balance_rounded;
        break;
      default:
        iconData = Icons.attach_money_rounded;
    }

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1.2.w,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsets.all(6.w),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      iconData,
                      size: 18.w,
                      color: color,
                    ),
                  ),
                  if (title == 'Closing Balance' &&
                      formattedValue.contains('-'))
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        'Deficit',
                        style: GoogleFonts.poppins(
                          fontSize: 9.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.red,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 8.h),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 4.h),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formattedValue,
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: color,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
