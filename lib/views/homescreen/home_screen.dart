import 'package:digitalcashbook/core/constants/colors.dart';
import 'package:digitalcashbook/core/services/financial_data_service.dart';
import 'package:digitalcashbook/providers/chart_data_provider.dart';
import 'package:digitalcashbook/providers/credit_provider.dart';
import 'package:digitalcashbook/providers/login_provider.dart';
import 'package:digitalcashbook/providers/period_selector_provider.dart';
import 'package:digitalcashbook/providers/site_setting_provider.dart';
import 'package:digitalcashbook/views/widgets/custom_cash_flow_trend_chart.dart';
import 'package:digitalcashbook/views/widgets/custom_period_selector.dart';
import 'package:digitalcashbook/views/widgets/custom_report_cart.dart';
import 'package:digitalcashbook/views/widgets/custom_summary_card.dart';
import 'package:digitalcashbook/views/widgets/custom_summary_metrics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final periodProvider =
          Provider.of<PeriodProvider>(context, listen: false);
      final financialDataService =
          Provider.of<FinancialDataService>(context, listen: false);

      // Fetch initial data without setting a default period
      financialDataService.fetchData(context);

      // Listen to PeriodProvider changes for automatic updates
      periodProvider.addListener(() {
        financialDataService.fetchData(context);
      });
    });
  }

  // Method to handle pull-to-refresh
  Future<void> _onRefresh(BuildContext context) async {
    final financialDataService =
        Provider.of<FinancialDataService>(context, listen: false);
    await financialDataService.fetchData(context);
  }

  @override
  Widget build(BuildContext context) {
    // final theme = Theme.of(context);
    final loginProvider = Provider.of<LoginProvider>(context);
    final creditViewModel = Provider.of<CreditViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Consumer<SiteSettingsProvider>(
          builder: (context, settingsProvider, _) {
            final hasLogo = settingsProvider.logoPath != null &&
                settingsProvider.logoPath!.startsWith('http');
            final siteName = settingsProvider.siteNameController.text.isNotEmpty
                ? settingsProvider.siteNameController.text
                : settingsProvider.siteNameController.text;

            return Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                if (hasLogo) ...[
                  SizedBox(
                    width: 50.w,
                    height: 35.h,
                    child: CircleAvatar(
                      radius: 12.r,
                      backgroundColor: Colors.white,
                      backgroundImage: NetworkImage(settingsProvider.logoPath!),
                    ),
                  ),
                  SizedBox(width: 5.w),
                ],
                Text(
                  siteName,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 20.sp,
                  ),
                ),
              ],
            );
          },
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Consumer2<FinancialDataService, PeriodProvider>(
          builder: (context, dataService, periodProvider, child) {
            if (dataService.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (dataService.error != null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(dataService.error!),
                    ElevatedButton(
                      onPressed: () => dataService.fetchData(context),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }
            final periodData =
                dataService.getFinancialData(periodProvider.selectedDateRange);
            return RefreshIndicator(
              onRefresh: () => _onRefresh(context),
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SummaryCard(
                      periodData: periodData,
                      periodSelector: const PeriodSelector(),
                    ),
                    SizedBox(height: 24.h),
                    SummaryMetrics(metrics: [
                      {
                        'title': 'Total Credits',
                        'value': periodData['totalReceivables'] ?? '₨ 0.00',
                        'color': AppColors.sales,
                      },
                      {
                        'title': 'Total Debits',
                        'value': periodData['totalPayables'] ?? '₨ 0.00',
                        'color': AppColors.expenses,
                      },
                      {
                        'title': 'Opening Balance',
                        'value': periodData['openingBalance'] ?? '₨ 0.00',
                        'color': AppColors.openingBalance,
                      },
                      {
                        'title': 'Closing Balance',
                        'value': periodData['closingBalance'] ?? '₨ 0.00',
                        'color': (periodData['closingBalance'] != null &&
                                double.tryParse(periodData['closingBalance']
                                        .replaceAll('₨ ', '')
                                        .replaceAll(',', ''))! <
                                    0)
                            ? Colors.red
                            : AppColors.closingBalance,
                      },
                    ]),
                    SizedBox(height: 24.h),
                    CashFlowTrendChart(
                      periodData: periodData,
                      chartDataProvider: Provider.of<ChartDataProvider>(context,
                          listen: false),
                      selectedPeriod: periodProvider.selectedDateRange,
                    ),
                    SizedBox(height: 24.h),
                    Text(
                      'Recent Transactions',
                      style: GoogleFonts.poppins(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (periodData['recentTransactions']?.isNotEmpty ??
                        false) ...[
                      creditViewModel.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : creditViewModel.error != null
                              ? Center(child: Text(creditViewModel.error!))
                              : creditViewModel.creditFilteredCredits.isEmpty
                                  ? const Center(
                                      child: Text('No credits found'))
                                  : ListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: creditViewModel
                                                  .creditFilteredCredits
                                                  .length >
                                              10
                                          ? 10
                                          : creditViewModel
                                              .creditFilteredCredits.length,
                                      itemBuilder: (context, index) {
                                        final credit = creditViewModel
                                            .creditFilteredCredits[index];
                                        final formattedDate =
                                            DateFormat('yyyy-MM-dd')
                                                .format(credit.date);
                                        return CustomReportCard(
                                          credit: credit,
                                          formattedDate: formattedDate,
                                          viewModel: creditViewModel,
                                          customerText:
                                              'Customer: ${credit.customerName}',
                                          categoryText:
                                              'Category: ${credit.category}',
                                          typeText: 'Type: ${credit.type}',
                                          amountText:
                                              '₨ ${credit.totalAmount.toStringAsFixed(2)}',
                                          creditDebitLabel: credit
                                                      .transactionType
                                                      .toLowerCase() ==
                                                  'receivable'
                                              ? 'Receivable'
                                              : 'Payable',
                                        );
                                      },
                                    ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
