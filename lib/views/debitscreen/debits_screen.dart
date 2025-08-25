import 'dart:io';
import 'package:digitalcashbook/core/constants/string_extension.dart';
import 'package:digitalcashbook/data/models/customer_managment_model.dart';
import 'package:digitalcashbook/data/models/debit_model.dart';
import 'package:digitalcashbook/providers/customer_management_provider.dart';
import 'package:digitalcashbook/providers/debit_provider.dart';
import 'package:digitalcashbook/providers/manage_categories_provider.dart';
import 'package:digitalcashbook/views/widgets/custom_action_button.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:path_provider/path_provider.dart';

class DebitsScreen extends StatefulWidget {
  const DebitsScreen({super.key});

  @override
  _DebitsScreenState createState() => _DebitsScreenState();
}

class _DebitsScreenState extends State<DebitsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final paymentProvider =
          Provider.of<PaymentProvider>(context, listen: false);
      paymentProvider.fetchPayments();
    });
  }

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
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.contain,
                placeholder: (context, url) => const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
                errorWidget: (context, url, error) => const Center(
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
                icon: const Icon(Icons.download, color: Colors.red),
                onPressed: () => _downloadImage(context, imageUrl),
              ),
            ),
          ],
        ),
      ),
    );
  }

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
    final theme = Theme.of(context);
    final paymentProvider = Provider.of<PaymentProvider>(context);
    final categoryProvider = Provider.of<CategoryProvider>(context);

    if (paymentProvider.errorMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(paymentProvider.errorMessage!)),
          );
          paymentProvider.clearError();
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'Debits',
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
          paymentProvider.resetFilters();
          await paymentProvider.fetchPayments();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: paymentProvider.customerNameController,
                  decoration: const InputDecoration(
                    labelText: 'Search payments',
                    border: OutlineInputBorder(),
                    hintText:
                        'Search by description, amount, category, or customer',
                  ),
                  onChanged: paymentProvider.filterPayments,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: paymentProvider.startDateController,
                        decoration: const InputDecoration(
                          labelText: 'Start Date',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                        readOnly: true,
                        onTap: () => paymentProvider.selectStartDate(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: paymentProvider.endDateController,
                        decoration: const InputDecoration(
                          labelText: 'End Date',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                        readOnly: true,
                        onTap: () => paymentProvider.selectEndDate(context),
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
                            'Total Expenses',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            NumberFormat.currency(symbol: '₨').format(
                                paymentProvider.payments
                                    .where((payment) =>
                                        payment.transactionType.toLowerCase() ==
                                        'payable')
                                    .fold(
                                        0.0,
                                        (sum, payment) =>
                                            sum + payment.payable)),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${paymentProvider.payments.where((payment) => payment.transactionType.toLowerCase() == 'payable').length} payable payments',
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
                paymentProvider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : paymentProvider.payments
                            .where((payment) =>
                                payment.transactionType.toLowerCase() ==
                                'payable')
                            .isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'No payable payments found',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: () =>
                                      paymentProvider.fetchPayments(),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: paymentProvider.payments
                                .where((payment) =>
                                    payment.transactionType.toLowerCase() ==
                                    'payable')
                                .length,
                            itemBuilder: (context, index) {
                              final payment = paymentProvider.payments
                                  .where((payment) =>
                                      payment.transactionType.toLowerCase() ==
                                      'payable')
                                  .toList()[index];
                              final formattedDate =
                                  DateFormat('yyyy-MM-dd').format(payment.date);
                              final formattedDueDate = payment.dueDate != null
                                  ? DateFormat('yyyy-MM-dd')
                                      .format(payment.dueDate!)
                                  : 'N/A';
                              final categoryIcon = Icons.category;
                              final iconColor = Colors.red;
                              final iconBackgroundColor =
                                  Colors.red.withOpacity(0.1);

                              return Container(
                                margin: const EdgeInsets.symmetric(
                                    vertical: 6, horizontal: 16),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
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
                                      onTap: payment.image != null
                                          ? () => _showImageDialog(
                                              context, payment.image!)
                                          : null,
                                      child: Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: iconBackgroundColor,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: payment.image != null
                                            ? ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                child: CachedNetworkImage(
                                                  imageUrl: payment.image!,
                                                  fit: BoxFit.cover,
                                                  placeholder: (context, url) =>
                                                      const SizedBox.shrink(),
                                                  errorWidget:
                                                      (context, url, error) =>
                                                          Icon(
                                                    categoryIcon,
                                                    size: 20,
                                                    color: iconColor,
                                                  ),
                                                ),
                                              )
                                            : Icon(
                                                categoryIcon,
                                                size: 20,
                                                color: iconColor,
                                              ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Text(
                                          //   payment.description
                                          //       .capitalizeFirstLetter(),
                                          //   style: const TextStyle(
                                          //     fontSize: 16,
                                          //     fontWeight: FontWeight.w600,
                                          //   ),
                                          // ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Customer: ${payment.customerName.capitalizeFirstLetter()}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Date: $formattedDate',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Due Date: $formattedDueDate',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Category: ${payment.category}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Type: ${payment.type}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Row(
                                          children: [
                                            if (payment.isRecurring)
                                              Icon(Icons.repeat,
                                                  color: iconColor, size: 18),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Total: ₨${payment.totalAmount.toStringAsFixed(2)}',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Payable: ₨${payment.payable.toStringAsFixed(2)}',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.red,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const SizedBox(width: 6),
                                            CustomActionButton(
                                              icon: Icons.delete_outline,
                                              color: Colors.red,
                                              onPressed: () async {
                                                final confirmed =
                                                    await showDialog<bool>(
                                                  context: context,
                                                  builder: (context) =>
                                                      AlertDialog(
                                                    title: const Text(
                                                        'Confirm Delete'),
                                                    content: const Text(
                                                        'Are you sure you want to delete this payment?'),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                                context, false),
                                                        child: const Text(
                                                            'Cancel'),
                                                      ),
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                                context, true),
                                                        child: const Text(
                                                            'Delete',
                                                            style: TextStyle(
                                                                color: Colors
                                                                    .red)),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                                if (confirmed == true &&
                                                    context.mounted) {
                                                  await paymentProvider
                                                      .deletePayment(
                                                          payment.id);
                                                  if (context.mounted) {
                                                    ScaffoldMessenger.of(
                                                            context)
                                                        .showSnackBar(
                                                      const SnackBar(
                                                          content: Text(
                                                              'Payment deleted successfully')),
                                                    );
                                                  }
                                                }
                                              },
                                            ),
                                            const SizedBox(width: 10),
                                            CustomActionButton(
                                              icon: Icons.edit_outlined,
                                              color: Colors.blue,
                                              onPressed: () {
                                                paymentProvider
                                                    .showEditPaymentForm(
                                                        context, payment);
                                              },
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'payment_fab',
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => paymentProvider.showAddPaymentForm(context),
      ),
    );
  }
}

class PaymentForm extends StatelessWidget {
  final PaymentModel? payment;

  const PaymentForm({super.key, this.payment});

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<PaymentProvider>(context, listen: false);
    final customerProvider =
        Provider.of<CustomerProvider>(context, listen: false);
    final categoryProvider =
        Provider.of<CategoryProvider>(context, listen: false);

    // Change: Initialize selectedCategory to ensure it’s set in edit mode, matching CreditForm
    if (payment != null && viewModel.selectedCategory.isEmpty) {
      viewModel.updateCategory(payment!.category ?? '');
    }

    // Change: Ensure validType is set correctly, matching CreditForm
    final validType = viewModel.paymentTypes
            .any((type) => type['name'] == viewModel.selectedType)
        ? viewModel.selectedType
        : viewModel.paymentTypes.first['name'];

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: viewModel.formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  payment == null ? 'Add New Debit' : 'Edit Debit',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              // Change: Aligned Autocomplete for customer with CreditForm
              Autocomplete<String>(
                optionsBuilder: (TextEditingValue textEditingValue) {
                  // Change: Return empty iterable for empty input, matching CreditForm
                  if (textEditingValue.text.isEmpty) {
                    return const Iterable<String>.empty();
                  }
                  return customerProvider.customers.map((c) => c.name).where(
                      (name) => name
                          .toLowerCase()
                          .contains(textEditingValue.text.toLowerCase()));
                },
                onSelected: (String selection) {
                  final selectedCustomer =
                      customerProvider.customers.firstWhere(
                    (c) => c.name == selection,
                    orElse: () => Customer(
                      createdAt: '',
                      id: '',
                      name: selection,
                      phone: '',
                      balance: 0,
                    ),
                  );
                  viewModel.updateCustomer(
                    selectedCustomer.name,
                    selectedCustomer.id.isNotEmpty ? selectedCustomer.id : null,
                  );
                },
                fieldViewBuilder: (BuildContext context,
                    TextEditingController textEditingController,
                    FocusNode focusNode,
                    VoidCallback onFieldSubmitted) {
                  // Change: Sync controller with customerNameController, matching CreditForm
                  textEditingController.text =
                      viewModel.customerNameController.text;
                  textEditingController.selection = TextSelection.fromPosition(
                      TextPosition(offset: textEditingController.text.length));

                  void updateCustomerText() {
                    if (textEditingController.text !=
                        viewModel.customerNameController.text) {
                      viewModel.customerNameController.text =
                          textEditingController.text;
                      final customerExists = customerProvider.customers
                          .any((c) => c.name == textEditingController.text);
                      viewModel.updateCustomer(
                        textEditingController.text,
                        customerExists
                            ? customerProvider.customers
                                .firstWhere(
                                    (c) => c.name == textEditingController.text)
                                .id
                            : null,
                      );
                    }
                  }

                  textEditingController.removeListener(updateCustomerText);
                  textEditingController.addListener(updateCustomerText);

                  return TextFormField(
                    controller: textEditingController,
                    focusNode: focusNode,
                    decoration: InputDecoration(
                      labelText: 'Customer Name',
                      border: const OutlineInputBorder(),
                      hintText: 'e.g. John Doe',
                      prefixIcon: const Icon(Icons.person),
                      // Change: Added clear button for customer field
                      suffixIcon: textEditingController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                textEditingController.clear();
                                viewModel.updateCustomer('', null);
                              },
                            )
                          : null,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a customer name';
                      }
                      return null;
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: viewModel.totalAmountController,
                decoration: const InputDecoration(
                  labelText: 'Total Amount',
                  prefixText: '₨ ',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter total amount';
                  }
                  if (double.tryParse(value) == null ||
                      double.parse(value) <= 0) {
                    return 'Please enter a valid positive amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: viewModel.payableController,
                decoration: const InputDecoration(
                  labelText: 'Payable Amount',
                  prefixText: '₨ ',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.account_balance_wallet),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter payable amount';
                  }
                  final payable = double.tryParse(value);
                  final totalAmount =
                      double.tryParse(viewModel.totalAmountController.text);
                  if (payable == null || payable < 0) {
                    return 'Please enter a valid non-negative payable amount';
                  }
                  if (totalAmount != null && payable > totalAmount) {
                    return 'Payable amount cannot exceed total amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: viewModel.descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                  hintText: 'e.g. Office supplies for May',
                  prefixIcon: Icon(Icons.description),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Change: Updated Autocomplete for category to fully match CreditForm
              Consumer<CategoryProvider>(
                builder: (context, categoryProvider, child) {
                  return Autocomplete<String>(
                    key: const ValueKey('category_autocomplete'),
                    optionsBuilder: (TextEditingValue textEditingValue) {
                      // Change: Return empty iterable for empty input, matching CreditForm
                      if (textEditingValue.text.isEmpty) {
                        return const Iterable<String>.empty();
                      }
                      final suggestions = categoryProvider.categories
                          .map((c) => c.name)
                          .where((name) => name
                              .toLowerCase()
                              .contains(textEditingValue.text.toLowerCase()))
                          .toList();
                      if (textEditingValue.text.isNotEmpty &&
                          !suggestions.contains(textEditingValue.text)) {
                        suggestions.add(textEditingValue.text);
                      }
                      return suggestions;
                    },
                    onSelected: (String selection) {
                      viewModel.updateCategory(selection);
                      if (!categoryProvider.categories
                          .any((c) => c.name == selection)) {
                        categoryProvider.addCategory(selection, '').then((_) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text('Category "$selection" added')),
                          );
                        }).catchError((e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text('Failed to add category: $e')),
                          );
                        });
                      }
                      // Change: Clear focus after selection, matching CreditForm
                      FocusScope.of(context).requestFocus(FocusNode());
                    },
                    fieldViewBuilder: (BuildContext context,
                        TextEditingController textEditingController,
                        FocusNode focusNode,
                        VoidCallback onFieldSubmitted) {
                      // Change: Sync controller with selectedCategory, matching CreditForm
                      textEditingController.text = viewModel.selectedCategory;
                      textEditingController.selection =
                          TextSelection.fromPosition(TextPosition(
                              offset: textEditingController.text.length));

                      void updateCategoryText() {
                        final newText = textEditingController.text;
                        if (viewModel.selectedCategory != newText) {
                          viewModel.updateCategory(newText);
                        }
                      }

                      textEditingController.removeListener(updateCategoryText);
                      textEditingController.addListener(updateCategoryText);

                      return TextFormField(
                        controller: textEditingController,
                        focusNode: focusNode,
                        decoration: InputDecoration(
                          labelText: 'Category',
                          border: const OutlineInputBorder(),
                          hintText: 'Select or type a category',
                          prefixIcon: const Icon(Icons.category),
                          // Change: Added clear button, matching CreditForm
                          suffixIcon: textEditingController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    textEditingController.clear();
                                    viewModel.updateCategory('');
                                  },
                                )
                              : categoryProvider.isLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                    )
                                  : null,
                        ),
                        // Change: Relaxed validator to allow empty category, matching CreditForm
                        validator: (value) => null,
                        onFieldSubmitted: (value) {
                          if (value.isNotEmpty &&
                              !categoryProvider.categories
                                  .any((c) => c.name == value)) {
                            categoryProvider
                                .addCategory(value, '')
                                .then((_) {})
                                .catchError((e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content:
                                        Text('Failed to add category: $e')),
                              );
                            });
                          }
                          viewModel.updateCategory(value);
                        },
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: validType,
                decoration: const InputDecoration(
                  labelText: 'Payment Type',
                  border: OutlineInputBorder(),
                ),
                items: viewModel.paymentTypes
                    .map<DropdownMenuItem<String>>((method) {
                  return DropdownMenuItem<String>(
                    value: method['name'],
                    child: Row(
                      children: [
                        Icon(method['icon']),
                        const SizedBox(width: 8),
                        Text(method['name']),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    viewModel.updateType(value);
                  }
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select a payment type';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: viewModel.dateController,
                decoration: const InputDecoration(
                  labelText: 'Date',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                  prefixIcon: Icon(Icons.event),
                ),
                readOnly: true,
                onTap: () => viewModel.selectDate(context),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select date';
                  }
                  if (DateTime.tryParse(value) == null) {
                    return 'Please enter a valid date (YYYY-MM-DD)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: viewModel.dueDateController,
                decoration: const InputDecoration(
                  labelText: 'Due Date (Optional)',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                  prefixIcon: Icon(Icons.event_available),
                ),
                readOnly: true,
                onTap: () => viewModel.selectDueDate(context),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return null;
                  }
                  final dueDate = DateTime.tryParse(value);
                  if (dueDate == null) {
                    return 'Please enter a valid due date (YYYY-MM-DD)';
                  }
                  final selectedDate =
                      DateTime.tryParse(viewModel.dateController.text);
                  if (selectedDate != null && dueDate.isBefore(selectedDate)) {
                    return 'Due date cannot be before the selected date';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Consumer<PaymentProvider>(
                builder: (context, paymentProvider, child) {
                  return CheckboxListTile(
                    title: const Text('Is Recurring'),
                    value: paymentProvider.isRecurring,
                    onChanged: (value) {
                      if (value != null) {
                        paymentProvider.setIsRecurring(value);
                      }
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                  );
                },
              ),

              const SizedBox(height: 10),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: viewModel.isSubmitting
                        ? null
                        : () => viewModel.pickImage(),
                    icon: const Icon(Icons.image),
                    label: const Text('Select Image'),
                  ),
                  const SizedBox(width: 12),
                  if (viewModel.selectedImage != null)
                    SizedBox(
                      width: 50,
                      height: 50,
                      child: Image.file(
                        viewModel.selectedImage!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.error, color: Colors.red),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(150, 50),
                    backgroundColor: Theme.of(context).primaryColor,
                  ),
                  onPressed: viewModel.isSubmitting
                      ? null
                      : () => payment == null
                          ? viewModel.addPayment(context)
                          : viewModel.updatePayment(context, payment!.id!),
                  child: viewModel.isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          payment == null ? 'Add Debit' : 'Update Debit',
                          style: const TextStyle(color: Colors.white),
                        ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
