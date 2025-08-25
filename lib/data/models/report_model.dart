class ReportResponse {
  final double totalReceipts;
  final double totalPayments;
  final double balance;
  final double openingBalance;
  final Map<String, double> categorySummary;
  final List<Transaction> transactions;

  ReportResponse({
    required this.totalReceipts,
    required this.totalPayments,
    required this.balance,
    required this.openingBalance,
    required this.categorySummary,
    required this.transactions,
  });

  factory ReportResponse.fromJson(Map<String, dynamic> json) {
    return ReportResponse(
      totalReceipts: (json['totalReceipts'] as num).toDouble(),
      totalPayments: (json['totalPayments'] as num).toDouble(),
      balance: (json['balance'] as num).toDouble(),
      openingBalance: (json['openingBalance'] as num).toDouble(),
      categorySummary: Map<String, double>.from(
        json['categorySummary']
            .map((key, value) => MapEntry(key, value.toDouble())),
      ),
      transactions: (json['transactions'] as List)
          .map((transaction) => Transaction.fromJson(transaction))
          .toList(),
    );
  }
}

class Transaction {
  final String id;
  final double amount;
  final String description;
  final String category;
  final String type;
  final Customer customerId;
  final String userId;
  final String? receiptImage;
  final String? paymentImage;
  final bool? isRecurring;
  final DateTime date;
  final DateTime createdAt;

  Transaction({
    required this.id,
    required this.amount,
    required this.description,
    required this.category,
    required this.type,
    required this.customerId,
    required this.userId,
    this.receiptImage,
    this.paymentImage,
    this.isRecurring,
    required this.date,
    required this.createdAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['_id'],
      amount: (json['amount'] as num).toDouble(),
      description: json['description'],
      category: json['category'],
      type: json['type'],
      customerId: Customer.fromJson(json['customerId']),
      userId: json['userId'],
      receiptImage: json['receiptImage'],
      paymentImage: json['paymentImage'],
      isRecurring: json['isRecurring'],
      date: DateTime.parse(json['date']),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class Customer {
  final String id;
  final String name;

  Customer({
    required this.id,
    required this.name,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['_id'],
      name: json['name'],
    );
  }
}
