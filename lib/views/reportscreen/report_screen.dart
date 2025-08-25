import 'package:animate_do/animate_do.dart';
import 'package:digitalcashbook/core/constants/colors.dart';
import 'package:digitalcashbook/providers/period_selector_provider.dart';
import 'package:digitalcashbook/providers/report_provider.dart';
import 'package:digitalcashbook/providers/credit_provider.dart';
import 'package:digitalcashbook/views/widgets/custom_credit_cart.dart';
import 'package:digitalcashbook/views/widgets/custom_report_cart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:digitalcashbook/views/widgets/pdf_view_screen.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reportViewModel = Provider.of<ReportViewModel>(context);
    final creditViewModel = Provider.of<CreditViewModel>(context);
    final periodProvider = Provider.of<PeriodProvider>(context);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'Reports',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer3<ReportViewModel, CreditViewModel, PeriodProvider>(
        builder:
            (context, reportViewModel, creditViewModel, periodProvider, _) {
          return RefreshIndicator(
            onRefresh: () async {
              creditViewModel.resetDateFilters();
              await creditViewModel.fetchCredits();
              await reportViewModel.fetchReport(
                startDate: periodProvider.selectedDateRange != null
                    ? DateFormat('yyyy-MM-dd')
                        .format(periodProvider.selectedDateRange!.start)
                    : null,
                endDate: periodProvider.selectedDateRange != null
                    ? DateFormat('yyyy-MM-dd')
                        .format(periodProvider.selectedDateRange!.end)
                    : null,
              );
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: TextFormField(
                        controller: creditViewModel.reportSearchController,
                        decoration: const InputDecoration(
                          labelText: 'Search receipts',
                          border: OutlineInputBorder(),
                          hintText:
                              'Search by description, amount, date, category, or customer',
                        ),
                        onChanged: (value) =>
                            creditViewModel.searchCreditsReport(value),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Date Range Selector
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller:
                                  creditViewModel.reportStartDateController,
                              decoration: const InputDecoration(
                                labelText: 'Start Date',
                                border: OutlineInputBorder(),
                                suffixIcon: Icon(Icons.calendar_today),
                              ),
                              readOnly: true,
                              onTap: () => creditViewModel
                                  .selectStartDateReport(context),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller:
                                  creditViewModel.reportEndDateController,
                              decoration: const InputDecoration(
                                labelText: 'End Date',
                                border: OutlineInputBorder(),
                                suffixIcon: Icon(Icons.calendar_today),
                              ),
                              readOnly: true,
                              onTap: () =>
                                  creditViewModel.selectEndDateReport(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Export Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          onPressed:
                              !reportViewModel.isGeneratingReportFor('pdf')
                                  ? () => _generateReportPdf(
                                        context,
                                        reportViewModel,
                                        periodProvider,
                                      )
                                  : null,
                          icon: reportViewModel.isGeneratingReportFor('pdf')
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.picture_as_pdf),
                          label: Text(
                            reportViewModel.isGeneratingReportFor('pdf')
                                ? 'Generating...'
                                : 'Export PDF',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade600,
                            foregroundColor: Colors.white,
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed:
                              !reportViewModel.isGeneratingReportFor('excel')
                                  ? () => _generateReportExcel(
                                        context,
                                        reportViewModel,
                                        periodProvider,
                                      )
                                  : null,
                          icon: reportViewModel.isGeneratingReportFor('excel')
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.table_chart),
                          label: Text(
                            reportViewModel.isGeneratingReportFor('excel')
                                ? 'Generating...'
                                : 'Export Excel',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade600,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Financial Summary
                    if (reportViewModel.report != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: Card(
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Financial Summary',
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                    'Total Sales: ${reportViewModel.getFinancialData()['totalSales']}'),
                                Text(
                                    'Total Expenses: ${reportViewModel.getFinancialData()['totalExpenses']}'),
                                Text(
                                    'Opening Balance: ${reportViewModel.getFinancialData()['openingBalance']}'),
                                Text(
                                    'Closing Balance: ${reportViewModel.getFinancialData()['closingBalance']}'),
                              ],
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                    // Credit List
                    creditViewModel.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : creditViewModel.error != null
                            ? Center(child: Text(creditViewModel.error!))
                            : creditViewModel.reportFilteredCredits.isEmpty
                                ? Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Text('No credits found'),
                                        const SizedBox(height: 16),
                                        ElevatedButton.icon(
                                          onPressed: () async {
                                            creditViewModel.resetDateFilters();
                                            await creditViewModel
                                                .fetchCredits();
                                            await reportViewModel.fetchReport(
                                              startDate: periodProvider
                                                          .selectedDateRange !=
                                                      null
                                                  ? DateFormat('yyyy-MM-dd')
                                                      .format(periodProvider
                                                          .selectedDateRange!
                                                          .start)
                                                  : null,
                                              endDate: periodProvider
                                                          .selectedDateRange !=
                                                      null
                                                  ? DateFormat('yyyy-MM-dd')
                                                      .format(periodProvider
                                                          .selectedDateRange!
                                                          .end)
                                                  : null,
                                            );
                                          },
                                          icon: const Icon(Icons.refresh),
                                          label: const Text('Retry'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: theme.primaryColor,
                                            foregroundColor: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : ListView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: creditViewModel
                                        .reportFilteredCredits.length,
                                    itemBuilder: (context, index) {
                                      final credit = creditViewModel
                                          .reportFilteredCredits[index];
                                      final formattedDate =
                                          DateFormat('yyyy-MM-dd')
                                              .format(credit.date);
                                      return FadeInUp(
                                        child: CustomReportCard(
                                          credit: credit,
                                          formattedDate: formattedDate,
                                          viewModel: creditViewModel,
                                          customerText:
                                              'Customer: ${credit.customerName}',
                                          categoryText:
                                              'Category: ${credit.category}',
                                          typeText: 'Type: ${credit.type}',
                                          amountText: '₨ ${credit.totalAmount}',
                                          creditDebitLabel: credit
                                                      .transactionType
                                                      .toLowerCase() ==
                                                  'receivable'
                                              ? 'Receivable'
                                              : 'Payable',
                                        ),
                                      );
                                    },
                                  ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _generateReportPdf(BuildContext context, ReportViewModel viewModel,
      PeriodProvider periodProvider) async {
    try {
      final filePath = await viewModel.generateReportPdf(
        startDate: periodProvider.selectedDateRange != null
            ? DateFormat('yyyy-MM-dd')
                .format(periodProvider.selectedDateRange!.start)
            : null,
        endDate: periodProvider.selectedDateRange != null
            ? DateFormat('yyyy-MM-dd')
                .format(periodProvider.selectedDateRange!.end)
            : null,
        context: context,
      );

      if (filePath.isNotEmpty) {
        print('Navigating to PDFViewerScreen with path: $filePath');
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PDFViewerScreen(
              filePath: filePath,
              customerName: 'Financial Report',
            ),
          ),
        );
        // Show success SnackBar for SAF saves, warning for temp saves
        if (!filePath.contains('cache')) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('PDF saved successfully to Downloads'),
              backgroundColor: Colors.green,
              action: SnackBarAction(
                label: 'OK',
                textColor: Colors.white,
                onPressed: () {
                  viewModel.clearError();
                },
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('PDF saved Successfully.'),
              backgroundColor: Colors.orange,
              action: SnackBarAction(
                label: 'OK',
                textColor: Colors.white,
                onPressed: () {
                  viewModel.clearError();
                },
              ),
            ),
          );
        }
      } else {
        throw Exception('Failed to generate PDF file');
      }
    } catch (e) {
      String errorMessage = e.toString();
      if (errorMessage.contains('404')) {
        errorMessage = 'Report unavailable';
      } else if (errorMessage.contains('Unable to write PDF')) {
        errorMessage = 'Unable to save PDF to storage. Please try again.';
      } else if (errorMessage.contains('Empty PDF data')) {
        errorMessage = 'No PDF data received from server';
      } else if (errorMessage.contains('Temporary PDF file not found')) {
        errorMessage = 'PDF file could not be created';
      } else {
        errorMessage = 'Error generating PDF: $e';
      }
      print('PDF Error: $errorMessage');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
          action: SnackBarAction(
            label: 'OK',
            textColor: Colors.white,
            onPressed: () {
              viewModel.clearError();
            },
          ),
        ),
      );
    }
  }

  void _generateReportExcel(BuildContext context, ReportViewModel viewModel,
      PeriodProvider periodProvider) async {
    try {
      final filePath = await viewModel.generateReportExcel(
        startDate: periodProvider.selectedDateRange != null
            ? DateFormat('yyyy-MM-dd')
                .format(periodProvider.selectedDateRange!.start)
            : null,
        endDate: periodProvider.selectedDateRange != null
            ? DateFormat('yyyy-MM-dd')
                .format(periodProvider.selectedDateRange!.end)
            : null,
        context: context,
      );

      if (filePath.isNotEmpty) {
        print('Excel file saved: $filePath');
        // Show success SnackBar for SAF saves, warning for temp saves
        if (!filePath.contains('cache')) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Excel saved successfully to Downloads'),
              backgroundColor: Colors.green,
              action: SnackBarAction(
                label: 'OK',
                textColor: Colors.white,
                onPressed: () {
                  viewModel.clearError();
                },
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Excel saved Successfully.'),
              backgroundColor: Colors.orange,
              action: SnackBarAction(
                label: 'OK',
                textColor: Colors.white,
                onPressed: () {
                  viewModel.clearError();
                },
              ),
            ),
          );
        }
      } else {
        throw Exception('Failed to generate Excel file');
      }
    } catch (e) {
      String errorMessage = e.toString();
      if (errorMessage.contains('404')) {
        errorMessage = 'Report unavailable';
      } else if (errorMessage.contains('Unable to write Excel')) {
        errorMessage = 'Unable to save Excel to storage. Please try again.';
      } else if (errorMessage.contains('Empty Excel data')) {
        errorMessage = 'No Excel data received from server';
      } else if (errorMessage.contains('Temporary Excel file not found')) {
        errorMessage = 'Excel file could not be created';
      } else {
        errorMessage = 'Error generating Excel: $e';
      }
      print('Excel Error: $errorMessage');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
          action: SnackBarAction(
            label: 'OK',
            textColor: Colors.white,
            onPressed: () {
              viewModel.clearError();
            },
          ),
        ),
      );
    }
  }
}
