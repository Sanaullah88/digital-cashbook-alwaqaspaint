import 'package:digitalcashbook/data/models/credit_model.dart';
import 'package:digitalcashbook/data/models/customer_managment_model.dart';
import 'package:digitalcashbook/providers/credit_provider.dart';
import 'package:digitalcashbook/providers/customer_management_provider.dart';
import 'package:digitalcashbook/providers/manage_categories_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CreditForm extends StatelessWidget {
  final Credit? credit;

  const CreditForm({super.key, this.credit});

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<CreditViewModel>(context, listen: false);
    final categoryProvider =
        Provider.of<CategoryProvider>(context, listen: false);
    final customerProvider =
        Provider.of<CustomerProvider>(context, listen: false);
    if (credit != null && viewModel.selectedCategory.isEmpty) {
      viewModel.updateCategory(credit!.category ?? '');
    } // Modified to use CategoryProvider categories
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
                  credit == null ? 'Add New Credit' : 'Edit Credit',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              Autocomplete<String>(
                optionsBuilder: (TextEditingValue textEditingValue) {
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
                  // Initialize controller with viewModel's customerNameController text
                  textEditingController.text =
                      viewModel.customerNameController.text;
                  // Sync changes back to viewModel
                  textEditingController.addListener(() {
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
                  });
                  return TextFormField(
                    controller: textEditingController,
                    focusNode: focusNode,
                    decoration: const InputDecoration(
                      labelText: 'Customer Name',
                      border: OutlineInputBorder(),
                      hintText: 'e.g. JHON DOE',
                      prefixIcon: Icon(Icons.person),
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
                controller: viewModel.receivableController,
                decoration: const InputDecoration(
                  labelText: 'Amount Receivable',
                  prefixText: '₨ ',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.account_balance_wallet),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter receivable amount';
                  }
                  final receivable = double.tryParse(value);
                  final totalAmount =
                      double.tryParse(viewModel.totalAmountController.text);
                  if (receivable == null || receivable < 0) {
                    return 'Please enter a valid non-negative receivable amount';
                  }
                  if (totalAmount != null && receivable > totalAmount) {
                    return 'Receivable amount cannot exceed total amount';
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
                  hintText: 'e.g. Paint purchase for ICI Dulux',
                  prefixIcon: Icon(Icons.description),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Consumer<CategoryProvider>(
                builder: (context, categoryProvider, child) {
                  return Autocomplete<String>(
                    key: const ValueKey('category_autocomplete'),
                    optionsBuilder: (TextEditingValue textEditingValue) {
                      final suggestions = categoryProvider.categories
                          .map((c) => c.name)
                          .where((name) => name
                              .toLowerCase()
                              .contains(textEditingValue.text.toLowerCase()))
                          .toList();
                      // Include the user's input as a suggestion if it's not empty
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
                          // ScaffoldMessenger.of(context).showSnackBar(
                          //   SnackBar(
                          //       content: Text('Category "$selection" added')),
                          // );
                        }).catchError((e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text('Failed to add category: $e')),
                          );
                        });
                      }
                      FocusScope.of(context)
                          .requestFocus(FocusNode()); // Unfocus
                    },
                    fieldViewBuilder: (BuildContext context,
                        TextEditingController textEditingController,
                        FocusNode focusNode,
                        VoidCallback onFieldSubmitted) {
                      // Sync controller with viewModel's selectedCategory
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
                          suffixIcon: categoryProvider.isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                )
                              : null,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter or select a category';
                          }
                          return null;
                        },
                        onFieldSubmitted: (value) {
                          if (value.isNotEmpty &&
                              !categoryProvider.categories
                                  .any((c) => c.name == value)) {
                            categoryProvider.addCategory(value, '').then((_) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text('Category "$value" added')),
                              );
                            }).catchError((e) {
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
                    .map<DropdownMenuItem<String>>((type) {
                  return DropdownMenuItem<String>(
                    value: type['name'],
                    child: Row(
                      children: [
                        Icon(type['icon'], size: 20),
                        const SizedBox(width: 8),
                        Text(type['name']),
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
                    return 'Please select a date';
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
                    return null; // Due date is optional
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
              Consumer<CreditViewModel>(
                builder: (context, viewModel, child) {
                  return CheckboxListTile(
                    title: const Text('Is Recurring'),
                    value: viewModel.isRecurring,
                    onChanged: (value) {
                      if (value != null) {
                        viewModel.setIsRecurring(value);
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
                      : () => credit == null
                          ? viewModel.addCredit(context)
                          : viewModel.updateCredit(context, credit!),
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
                          credit == null ? 'Add Credit' : 'Update Credit',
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
