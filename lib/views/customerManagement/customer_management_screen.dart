import 'package:digitalcashbook/core/constants/colors.dart';
import 'package:digitalcashbook/data/models/customer_managment_model.dart';
import 'package:digitalcashbook/providers/customer_management_provider.dart';
import 'package:digitalcashbook/views/widgets/custom_action_button.dart';
import 'package:digitalcashbook/views/widgets/custom_search_field.dart';
import 'package:digitalcashbook/views/widgets/pdf_view_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:open_file/open_file.dart';
import 'package:provider/provider.dart';

class CustomerManagementScreen extends StatelessWidget {
  CustomerManagementScreen({super.key});

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final customerProvider = Provider.of<CustomerProvider>(context);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (customerProvider.customers.isEmpty &&
          !customerProvider.isFetchingCustomers) {
        customerProvider.fetchCustomers();
      }
    });

    _searchController.addListener(() {
      customerProvider.setSearchQuery(_searchController.text);
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Customer Management',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: 24.w),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await customerProvider.fetchCustomers();
        },
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16.w),
                      child: Center(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'TOTAL CUSTOMERS',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              customerProvider.filteredCustomer.length
                                  .toString(),
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(16.w),
                      child: Center(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'TOTAL BALANCE',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              'PKR ${customerProvider.filteredCustomer.fold(0.0, (sum, customer) => sum + (customer.balance ?? 0.0)).abs().toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.bold,
                                color: customerProvider.totalBalance < 0
                                    ? Colors.red
                                    : Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24.h),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    children: [
                      Text(
                        'Add New Customer',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      _buildTextField(_nameController, 'Customer Name*'),
                      SizedBox(height: 12.h),
                      _buildTextField(_phoneController, 'Phone (optional)',
                          keyboardType: TextInputType.phone),
                      SizedBox(height: 12.h),
                      _buildTextField(_addressController, 'Address (optional)',
                          maxLines: 2),
                      SizedBox(height: 16.h),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: customerProvider.isAddingCustomer
                              ? null
                              : () => _addCustomer(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 14.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                          ),
                          child: customerProvider.isAddingCustomer
                              ? CircularProgressIndicator(color: Colors.white)
                              : Text(
                                  'Add Customer',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 24.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Customer List',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              CustomSearchField(
                controller: _searchController,
                onChanged: (query) {
                  customerProvider.setSearchQuery(query);
                },
                hintText: 'Search customer by name',
              ),
              SizedBox(height: 12.h),
              if (customerProvider.isFetchingCustomers)
                Center(child: CircularProgressIndicator())
              else if (customerProvider.errorMessage != null)
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Center(
                      child: Text(
                        customerProvider.errorMessage!,
                        style: TextStyle(
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ),
                )
              else if (customerProvider.filteredCustomer.isEmpty)
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Center(
                      child: Text(
                        'No customers found',
                        style: TextStyle(
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                  ),
                )
              else
                ...customerProvider.filteredCustomer
                    .asMap()
                    .entries
                    .toList()
                    .reversed
                    .map((entry) => _buildCustomerCard(context, entry.value)),
              SizedBox(height: 24.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16.w,
          vertical: maxLines > 1 ? 12.h : 14.h,
        ),
      ),
    );
  }

  Widget _buildCustomerCard(BuildContext context, Customer customer) {
    final customerProvider =
        Provider.of<CustomerProvider>(context, listen: false);
    return Card(
      elevation: 2,
      margin: EdgeInsets.only(bottom: 12.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    customer.name,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed:
                          customerProvider.isGeneratingReportFor(customer.id)
                              ? null
                              : () => _generateReportExcel(context, customer),
                      icon:
                          Icon(Icons.download, size: 18.w, color: Colors.blue),
                      label: Text(
                        customerProvider.isGeneratingReportFor(customer.id)
                            ? ''
                            : 'Excel',
                        style: TextStyle(color: Colors.blue),
                      ),
                    ),
                    TextButton.icon(
                      onPressed:
                          customerProvider.isGeneratingReportFor(customer.id)
                              ? null
                              : () => _generateReport(context, customer),
                      icon: Icon(Icons.picture_as_pdf,
                          size: 18.w, color: Colors.blue),
                      label: Text(
                        customerProvider.isGeneratingReportFor(customer.id)
                            ? ''
                            : 'PDF',
                        style: TextStyle(color: Colors.blue),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 8.h),
            if ((customer.phone ?? '').isNotEmpty)
              Padding(
                padding: EdgeInsets.only(bottom: 4.h),
                child: Row(
                  children: [
                    Icon(Icons.phone, size: 16.w, color: Colors.grey),
                    SizedBox(width: 8.w),
                    Text(
                      customer.phone ?? '',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: EdgeInsets.only(bottom: 4.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CustomActionButton(
                    icon: Icons.delete_outline,
                    color: Colors.red,
                    onPressed: customerProvider.isDeletingCustomer
                        ? null
                        : () => _deleteCustomer(context, customer),
                  ),
                ],
              ),
            ),
            if ((customer.address ?? '').isNotEmpty)
              Padding(
                padding: EdgeInsets.only(bottom: 4.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.location_on, size: 16.w, color: Colors.grey),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        customer.address ?? '',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Divider(height: 16.h, thickness: 1),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Balance',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'PKR ${(customer.balance ?? 0).abs().toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color:
                        (customer.balance ?? 0) < 0 ? Colors.red : Colors.green,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _addCustomer(BuildContext context) {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Customer name is required')),
      );
      return;
    }

    final customer = Customer(
      id: '',
      name: name,
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      balance: 0,
      createdAt: '',
    );

    Provider.of<CustomerProvider>(context, listen: false)
        .addCustomer(customer)
        .then((_) {
      _nameController.clear();
      _phoneController.clear();
      _addressController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Customer added successfully')),
      );
    }).catchError((error) {
      String errorMessage = error.toString();
      if (errorMessage.contains('200 OK')) {
        errorMessage =
            'Customer addition failed: Server returned OK but response was invalid. Please try again.';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
        ),
      );
    });
  }

  void _deleteCustomer(BuildContext context, Customer customer) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Customer'),
        content: Text('Are you sure you want to delete ${customer.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Provider.of<CustomerProvider>(context, listen: false)
                  .deleteCustomer(customer.id)
                  .then((_) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Customer deleted successfully')),
                );
              }).catchError((error) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to delete customer: $error'),
                    backgroundColor: Colors.red,
                  ),
                );
              });
            },
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _generateReport(BuildContext context, Customer? customer) async {
    final customerProvider =
        Provider.of<CustomerProvider>(context, listen: false);

    if (customer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a customer to generate a report'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final filePath =
          await customerProvider.generateCustomerReport(customer.id);
      print('PDF saved at: $filePath');
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PDFViewerScreen(
            filePath: filePath,
            customerName: customer.name,
          ),
        ),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(filePath.contains('cache')
              ? 'PDF saved successfully to Downloads'
              : 'PDF saved successfully to Downloads'),
          backgroundColor:
              filePath.contains('cache') ? Colors.orange : Colors.green,
        ),
      );
    } catch (e) {
      String errorMessage = e.toString();
      if (errorMessage.contains('404')) {
        errorMessage = 'Customer not found or report unavailable';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _generateReportExcel(BuildContext context, Customer? customer) async {
    final customerProvider =
        Provider.of<CustomerProvider>(context, listen: false);

    if (customer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a customer to generate a report'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final filePath =
          await customerProvider.generateCustomerReportExcel(customer.id);
      print('Excel saved at: $filePath');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(filePath.contains('cache')
              ? 'Excel saved successfully to Downloads'
              : 'Excel saved successfully to Downloads'),
          backgroundColor:
              filePath.contains('cache') ? Colors.orange : Colors.green,
          action: SnackBarAction(
            label: 'Open',
            textColor: Colors.white,
            onPressed: () async {
              final result = await OpenFile.open(filePath);
              if (result.type != ResultType.done) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to open file: ${result.message}'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
          ),
        ),
      );
    } catch (e) {
      String errorMessage = e.toString();
      if (errorMessage.contains('404')) {
        errorMessage = 'Customer not found or report unavailable';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
