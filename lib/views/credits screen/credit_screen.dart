import 'package:digitalcashbook/providers/credit_provider.dart';
import 'package:digitalcashbook/views/widgets/custom_credit_cart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class CreditsScreen extends StatefulWidget {
  const CreditsScreen({super.key});

  @override
  _CreditsScreenState createState() => _CreditsScreenState();
}

class _CreditsScreenState extends State<CreditsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = Provider.of<CreditViewModel>(context, listen: false);
      viewModel.fetchCredits();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewModel = Provider.of<CreditViewModel>(context);

    if (viewModel.error != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(viewModel.error!)),
        );
      });
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'Credits',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: theme.primaryColor,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          viewModel.resetDateFilters();
          await viewModel.fetchCredits();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: viewModel.customerNameController,
                  decoration: const InputDecoration(
                    labelText: 'Search credits',
                    border: OutlineInputBorder(),
                    hintText:
                        'Search by description, amount, date, category, or customer',
                  ),
                  onChanged: (value) => viewModel.searchCredits(value),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: viewModel.startDateController,
                        decoration: const InputDecoration(
                          labelText: 'Start Date',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                        readOnly: true,
                        onTap: () => viewModel.selectStartDate(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: viewModel.endDateController,
                        decoration: const InputDecoration(
                          labelText: 'End Date',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                        readOnly: true,
                        onTap: () => viewModel.selectEndDate(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: SizedBox(
                    width: double.infinity,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Text(
                            'Total Receivables',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            NumberFormat.currency(symbol: '₨').format(viewModel
                                .creditFilteredCredits
                                .where((credit) =>
                                    credit.transactionType.toLowerCase() ==
                                    'receivable')
                                .fold(0.0,
                                    (sum, credit) => sum + credit.receivable)),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${viewModel.creditFilteredCredits.where((credit) => credit.transactionType.toLowerCase() == 'receivable').length} receivable credits',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                viewModel.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : viewModel.creditFilteredCredits
                            .where((credit) =>
                                credit.transactionType.toLowerCase() ==
                                'receivable')
                            .isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'No receivable credits found',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: () => viewModel.fetchCredits(),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: viewModel.creditFilteredCredits
                                .where((credit) =>
                                    credit.transactionType.toLowerCase() ==
                                    'receivable')
                                .length,
                            itemBuilder: (context, index) {
                              final receivableCredits = viewModel
                                  .creditFilteredCredits
                                  .where((credit) =>
                                      credit.transactionType.toLowerCase() ==
                                      'receivable')
                                  .toList();
                              final credit = receivableCredits[index];
                              final formattedDate =
                                  DateFormat('yyyy-MM-dd').format(credit.date);
                              return CustomCreditCard(
                                credit: credit,
                                formattedDate: formattedDate,
                                viewModel: viewModel,
                                customerText:
                                    'Customer: ${credit.customerName}',
                                categoryText: 'Category: ${credit.category}',
                                typeText: 'Type: ${credit.type}',
                                amountText:
                                    '₨${credit.totalAmount.toStringAsFixed(2)}',
                                creditDebitLabel: 'Receivable',
                              );
                            },
                          ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'credits_screen_fab',
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => viewModel.showAddCreditForm(context),
      ),
    );
  }
}
