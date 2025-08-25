import 'package:digitalcashbook/providers/period_selector_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class PeriodSelector extends StatelessWidget {
  const PeriodSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final periodProvider = Provider.of<PeriodProvider>(context);
    final dateFormat = DateFormat('MMM dd, yyyy');
    final displayText = periodProvider.selectedDateRange != null
        ? '${dateFormat.format(periodProvider.selectedDateRange!.start)} - ${dateFormat.format(periodProvider.selectedDateRange!.end)}'
        : 'Select Date Range';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () async {
            final DateTimeRange? picked = await showDateRangePicker(
              context: context,
              firstDate: DateTime(2000),
              lastDate: DateTime.now(),
              initialDateRange: periodProvider.selectedDateRange,
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: ColorScheme.light(
                      primary: Theme.of(context).primaryColor,
                    ),
                  ),
                  child: child!,
                );
              },
            );
            periodProvider.setCustomDateRange(picked); // Allow null to clear
          },
          child: Container(
            width: 140.w,
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: const Color(0xFFEFEFEF),
              borderRadius: BorderRadius.circular(10.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade200,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            constraints: BoxConstraints(maxWidth: 180.w),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    displayText,
                    style: GoogleFonts.poppins(fontSize: 12.sp),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                SizedBox(width: 4.w),
                Icon(Icons.calendar_today, size: 16.w),
              ],
            ),
          ),
        ),
        if (periodProvider.selectedDateRange != null) ...[
          SizedBox(width: 8.w),
          GestureDetector(
            onTap: () => periodProvider.setCustomDateRange(null),
            child: Icon(Icons.clear, size: 16.w, color: Colors.grey),
          ),
        ],
      ],
    );
  }
}
