import 'package:digitalcashbook/core/constants/colors.dart';
import 'package:digitalcashbook/providers/chart_data_provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class SummaryCard extends StatelessWidget {
  final Map<String, dynamic> periodData;
  final Widget periodSelector;

  const SummaryCard({
    super.key,
    required this.periodData,
    required this.periodSelector,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final alerts = periodData['alerts'] as List<dynamic>? ?? [];
    final totalSales = periodData['totalReceivables'] as String? ?? '₨ 0.00';
    final totalExpenses = periodData['totalPayables'] as String? ?? '₨ 0.00';

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row with Title and PeriodSelector
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'Summary',
                    style: GoogleFonts.poppins(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: theme.primaryColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(
                  width: 170.w,
                  child: periodSelector,
                ),
              ],
            ),
            SizedBox(height: 16.h),
            // Metrics Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildMetric('Credits', totalSales, AppColors.sales),
                _buildMetric('Debets', totalExpenses, AppColors.expenses),
              ],
            ),
            // Pie Chart
            SizedBox(
              height: 120.h,
              child: PieChart(
                PieChartData(
                  sections: Provider.of<ChartDataProvider>(context)
                      .getPieChartData(DateTimeRange(
                    start: DateTime.now().subtract(const Duration(days: 7)),
                    end: DateTime.now(),
                  )),
                  sectionsSpace: 2,
                  centerSpaceRadius: 20.r,
                ),
              ),
            ),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
              childAspectRatio: 8, // Adjust for spacing
              children: [
                _buildLegendItem(Colors.green, 'Credits'),
                _buildLegendItem(Colors.red, 'Debits'),
                _buildLegendItem(Colors.orange, 'Opening Balance'),
                _buildLegendItem(Colors.blue, 'Closing Balance'),
              ],
            ),

            if (alerts.isNotEmpty) ...[
              SizedBox(height: 16.h),
              Text(
                'Alerts:',
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.red,
                ),
              ),
              ...alerts.take(2).map((alert) => Padding(
                    padding: EdgeInsets.symmetric(vertical: 4.h),
                    child: Text(
                      alert.toString(),
                      style: GoogleFonts.poppins(fontSize: 12.sp),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMetric(String title, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 12.sp,
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
