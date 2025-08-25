import 'package:flutter/material.dart';

class EditQuantityDialog extends StatefulWidget {
  final String title;
  final int currentQuantity;
  final int? maxStock; // New parameter
  final Function(String operation, int amount) onQuantityUpdated;

  const EditQuantityDialog({
    super.key,
    required this.title,
    required this.currentQuantity,
    this.maxStock, // Optional maxStock
    required this.onQuantityUpdated,
  });

  @override
  State<EditQuantityDialog> createState() => _EditQuantityDialogState();
}

class _EditQuantityDialogState extends State<EditQuantityDialog> {
  late TextEditingController quantityController;
  String action = 'Add';
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    quantityController = TextEditingController(text: '1');
  }

  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text('Current Quantity: ${widget.currentQuantity}'),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: quantityController,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.start,
            decoration: InputDecoration(
              labelText: 'Quantity',
              border: const OutlineInputBorder(),
              errorText: errorMessage,
              suffixIcon: SizedBox(
                width: 36,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () {
                        int current =
                            int.tryParse(quantityController.text) ?? 0;
                        setState(() {
                          quantityController.text = (current + 1).toString();
                          errorMessage = _validateInput(current + 1);
                        });
                      },
                      child: const Icon(Icons.arrow_drop_up, size: 20),
                    ),
                    GestureDetector(
                      onTap: () {
                        int current =
                            int.tryParse(quantityController.text) ?? 0;
                        if (current > 0) {
                          setState(() {
                            quantityController.text = (current - 1).toString();
                            errorMessage = _validateInput(current - 1);
                          });
                        }
                      },
                      child: const Icon(Icons.arrow_drop_down, size: 20),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: action,
            decoration: const InputDecoration(
              labelText: 'Action',
              border: OutlineInputBorder(),
            ),
            items: ['Add', 'Remove'].map((e) {
              return DropdownMenuItem(value: e, child: Text(e));
            }).toList(),
            onChanged: (val) => setState(() {
              action = val ?? 'Add';
              errorMessage =
                  _validateInput(int.tryParse(quantityController.text) ?? 0);
            }),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            int amount = int.tryParse(quantityController.text) ?? 0;
            String? validationError = _validateInput(amount);
            if (validationError == null && amount > 0) {
              String operation = action == 'Add' ? 'add' : 'remove';
              widget.onQuantityUpdated(operation, amount);
              Navigator.of(context).pop();
            } else {
              setState(() {
                errorMessage = validationError ?? 'Please enter a valid amount';
              });
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }

  String? _validateInput(int amount) {
    if (amount <= 0) return 'Amount must be greater than 0';
    if (widget.maxStock != null && action == 'Add') {
      int newQuantity = widget.currentQuantity + amount;
      if (newQuantity > widget.maxStock!) {
        return 'Quantity cannot exceed maxStock of ${widget.maxStock}';
      }
    }
    if (action == 'Remove' && amount > widget.currentQuantity) {
      return 'Cannot remove more than current quantity';
    }
    return null;
  }
}
