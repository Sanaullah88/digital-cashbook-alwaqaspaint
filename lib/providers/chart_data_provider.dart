import 'package:digitalcashbook/core/services/financial_data_service.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

abstract class ChartDataProvider {
  List<PieChartSectionData> getPieChartData(DateTimeRange? dateRange);
  List<BarChartGroupData> getBarChartData(DateTimeRange? dateRange);
}

class FinancialChartDataProvider implements ChartDataProvider {
  final FinancialDataService dataService;

  FinancialChartDataProvider(this.dataService);

  @override
  List<PieChartSectionData> getPieChartData(DateTimeRange? dateRange) {
    final periodData = dataService.getFinancialData(dateRange);
    final chartData = periodData['chartData'] as List<Map<String, dynamic>>? ??
        [
          {
            'color': Colors.green,
            'value': _parseCurrency(
                periodData['totalReceivables'] as String? ?? '₨ 0.00')
          },
          {
            'color': Colors.red,
            'value': _parseCurrency(
                periodData['totalPayables'] as String? ?? '₨ 0.00')
          },
          {
            'color': Colors.blue,
            'value': _parseCurrency(
                periodData['closingBalance'] as String? ?? '₨ 0.00')
          },
          {
            'color': Colors.orange,
            'value':
                _parseCurrency(periodData['netCashFlow'] as String? ?? '₨ 0.00')
          },
        ];

    final totalValue = chartData.fold<double>(
      0.0,
      (sum, data) => sum + ((data['value'] as num?)?.toDouble() ?? 0.0).abs(),
    );

    if (totalValue == 0.0) {
      return chartData.asMap().entries.map<PieChartSectionData>((entry) {
        final index = entry.key;
        return PieChartSectionData(
          color: chartData[index]['color'] as Color,
          value: 1.0,
          title: '',
          radius: 35.w,
          showTitle: false,
        );
      }).toList();
    }

    return chartData.asMap().entries.map<PieChartSectionData>((entry) {
      final index = entry.key;
      final value =
          ((chartData[index]['value'] as num?)?.toDouble() ?? 0.0).abs();
      return PieChartSectionData(
        color: chartData[index]['color'] as Color,
        value: value,
        title: value > 0
            ? '${(value / totalValue * 100).toStringAsFixed(0)}%'
            : '',
        radius: 35.w,
        titleStyle: TextStyle(fontSize: 12.sp, color: Colors.white),
        showTitle: value > 0,
      );
    }).toList();
  }

  @override
  List<BarChartGroupData> getBarChartData(DateTimeRange? dateRange) {
    final periodData = dataService.getFinancialData(dateRange);
    return [
      BarChartGroupData(x: 1, barRods: [
        BarChartRodData(
          toY: _parseCurrency(
                  periodData['totalReceivables'] as String? ?? '₨ 0.00')
              .abs(),
          color: Colors.green,
        ),
      ]),
      BarChartGroupData(x: 2, barRods: [
        BarChartRodData(
          toY:
              _parseCurrency(periodData['totalPayables'] as String? ?? '₨ 0.00')
                  .abs(),
          color: Colors.red,
        ),
      ]),
      BarChartGroupData(x: 3, barRods: [
        BarChartRodData(
          toY: _parseCurrency(
                  periodData['closingBalance'] as String? ?? '₨ 0.00')
              .abs(),
          color: Colors.blue,
        ),
      ]),
      BarChartGroupData(x: 4, barRods: [
        BarChartRodData(
          toY: _parseCurrency(periodData['netCashFlow'] as String? ?? '₨ 0.00')
              .abs(),
          color: Colors.orange,
        ),
      ]),
    ];
  }

  double _parseCurrency(String value) {
    return double.tryParse(value.replaceAll('₨ ', '').replaceAll(',', '')) ??
        0.0;
  }
}
