import 'package:digitalcashbook/providers/chart_data_provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class CashFlowTrendChart extends StatelessWidget {
  final Map<String, dynamic> periodData;
  final ChartDataProvider chartDataProvider;
  final DateTimeRange? selectedPeriod;

  const CashFlowTrendChart({
    required this.periodData,
    required this.chartDataProvider,
    required this.selectedPeriod,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final maxY = [
          _parseCurrency(periodData['totalReceivables'] as String? ?? '₨ 0.00'),
          _parseCurrency(periodData['totalPayables'] as String? ?? '₨ 0.00'),
          _parseCurrency(periodData['closingBalance'] as String? ?? '₨ 0.00'),
          _parseCurrency(periodData['netCashFlow'] as String? ?? '₨ 0.00'),
        ].reduce((a, b) => a > b ? a : b) *
        1.2;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.surface.withOpacity(0.8),
            Theme.of(context).colorScheme.surface.withOpacity(0.4),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 12.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.trending_up,
                  size: 24.r,
                  color: Theme.of(context).colorScheme.primary,
                ),
                SizedBox(width: 8.w),
                Text(
                  'Cash Flow Trends',
                  style: GoogleFonts.poppins(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Container(
              height: 180.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxY > 0 ? maxY : 1000,
                  barGroups: chartDataProvider.getBarChartData(selectedPeriod),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: _calculateReservedSize(maxY),
                        interval: maxY > 0 ? maxY / 4 : 250,
                        getTitlesWidget: (value, meta) {
                          // Skip overlapping labels
                          if (value == meta.max) return const SizedBox.shrink();

                          return Padding(
                            padding: EdgeInsets.only(right: 8.w),
                            child: Text(
                              _formatCurrency(value),
                              style: GoogleFonts.poppins(
                                fontSize: _calculateFontSizeForValue(maxY),
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withOpacity(0.6),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const titles = [
                            'Crredits',
                            'Debits',
                            'Balance',
                            'Net Cash'
                          ];
                          return Padding(
                            padding: EdgeInsets.only(top: 4.h),
                            child: Text(
                              titles[value.toInt() - 1],
                              style: GoogleFonts.poppins(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w500,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withOpacity(0.8),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: Border(
                      bottom: BorderSide(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.2),
                        width: 1.w,
                      ),
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: maxY > 0 ? maxY / 4 : 250,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.1),
                      strokeWidth: 1.w,
                    ),
                  ),
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final titles = [
                          'Sales',
                          'Expenses',
                          'Balance',
                          'Net Cash'
                        ];
                        return BarTooltipItem(
                          '${titles[groupIndex]}\n${_formatCurrency(rod.toY, withSymbol: true, forTooltip: true)}',
                          GoogleFonts.poppins(
                            fontSize: 12.sp,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 8.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'Period: ${selectedPeriod != null ? '${selectedPeriod!.start.day}/${selectedPeriod!.start.month}/${selectedPeriod!.start.year} - ${selectedPeriod!.end.day}/${selectedPeriod!.end.month}/${selectedPeriod!.end.year}' : 'All Time'}',
                  style: GoogleFonts.poppins(
                    fontSize: 10.sp,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  double _parseCurrency(String value) {
    return double.tryParse(value.replaceAll('₨ ', '').replaceAll(',', '')) ??
        0.0;
  }

  String _formatCurrency(double value,
      {bool withSymbol = true, bool forTooltip = false}) {
    if (value >= 1000000) {
      // For millions
      final formatted =
          (value / 1000000).toStringAsFixed(value < 10000000 ? 2 : 1);
      return '${withSymbol ? '₨' : ''}${formatted}m';
    } else if (value >= 1000) {
      // For thousands
      final formatted = (value / 1000).toStringAsFixed(value < 10000 ? 2 : 1);
      return '${withSymbol ? '₨' : ''}${formatted}k';
    } else {
      // For values less than 1000
      return '${withSymbol ? '₨' : ''}${value.toStringAsFixed(forTooltip ? 2 : 0)}';
    }
  }

  double _calculateReservedSize(double maxValue) {
    if (maxValue >= 1000000) return 56.w; // More space for "m" values
    if (maxValue >= 10000) return 48.w; // More space for large "k" values
    return 40.w; // Default space
  }

  double _calculateFontSizeForValue(double maxValue) {
    if (maxValue >= 1000000) return 9.sp; // Smaller font for large values
    if (maxValue >= 10000) return 10.sp;
    return 11.sp;
  }
}
